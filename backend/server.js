const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const mysql = require('mysql2/promise');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

dotenv.config();


const app = express();
app.use(cors({
    origin: process.env.CORS_ORIGIN || '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(express.json());

// Database connection pool (supports both custom DB_* and Railway MYSQL* env vars)
const pool = mysql.createPool({
    host: process.env.DB_HOST || process.env.MYSQLHOST,
    port: Number(process.env.DB_PORT || process.env.MYSQLPORT) || 3306,
    user: process.env.DB_USER || process.env.MYSQLUSER,
    password: process.env.DB_PASSWORD || process.env.MYSQLPASSWORD,
    database: process.env.DB_NAME || process.env.MYSQLDATABASE,
    ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: true } : undefined,
    allowPublicKeyRetrieval: process.env.DB_SSL !== 'true',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

const fs = require('fs');
const path = require('path');

// Test database connection and ensure schema tables exist
async function testConnection() {
    try {
        const connection = await pool.getConnection();
        console.log('✅ MySQL Database connected successfully');
        const schemaPath = path.join(__dirname, 'schema.sql');
        if (fs.existsSync(schemaPath)) {
            const rawSql = fs.readFileSync(schemaPath, 'utf8')
                .replace(/CREATE DATABASE IF NOT EXISTS.*?;/gi, '')
                .replace(/USE\s+\w+\s*;/gi, '');
            const statements = rawSql.split(';').map(s => s.trim()).filter(Boolean);
            for (const stmt of statements) {
                await connection.query(stmt);
            }
            console.log('✅ Database schema verified');
        }
        connection.release();
    } catch (error) {
        console.error('❌ Database connection failed:', error.message);
    }
}
testConnection();


// AUTHENTICATION MIDDLEWARE


const authenticateToken = (req, res, next) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) {
        return res.status(401).json({ success: false, message: 'Access denied' });
    }

    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.userId = decoded.id;
        req.userRole = decoded.role;
        next();
    } catch (error) {
        return res.status(403).json({ success: false, message: 'Invalid token' });
    }
};

// REGISTER API


app.post('/api/register', async (req, res) => {

    console.log("📥 Register API Called");
    console.log(req.body);

    const { full_name, phone, email, password, role } = req.body;

    try {

        // Check existing user
        const [existing] = await pool.query(
            'SELECT id FROM users WHERE phone = ?',
            [phone]
        );

        if (existing.length > 0) {

            return res.status(400).json({
                success: false,
                message: 'User already exists with this phone number'
            });
        }

        console.log("✅ User check passed");

        // Hash password
        const hashedPassword = await bcrypt.hash(password, 10);

        console.log("✅ Password hashed");

        // Create DB transaction connection
        const connection = await pool.getConnection();

        try {

            await connection.beginTransaction();

            console.log("✅ Transaction started");

            // Insert user
            const [userResult] = await connection.query(
                `INSERT INTO users 
                (full_name, phone, email, password_hash, role)
                VALUES (?, ?, ?, ?, ?)`,
                [
                    full_name,
                    phone,
                    email || null,
                    hashedPassword,
                    role
                ]
            );

            const userId = userResult.insertId;

            console.log("✅ User inserted:", userId);

            // Create farmer or buyer profile
            if (role === 'farmer') {

                await connection.query(
                    `INSERT INTO farmers (user_id) VALUES (?)`,
                    [userId]
                );

                console.log("✅ Farmer profile created");

            } else {

                await connection.query(
                    `INSERT INTO buyers (user_id) VALUES (?)`,
                    [userId]
                );

                console.log("✅ Buyer profile created");
            }

            // Commit transaction
            await connection.commit();

            console.log("✅ Transaction committed");

            // Generate JWT token
            const token = jwt.sign(
                {
                    id: userId,
                    role: role
                },
                process.env.JWT_SECRET,
                {
                    expiresIn: '7d'
                }
            );

            console.log("✅ Token generated");

            // Send response
            res.status(201).json({
                success: true,
                message: 'Registration successful',
                token,
                user: {
                    id: userId,
                    name: full_name,
                    phone,
                    email,
                    role
                }
            });

        } catch (error) {

            await connection.rollback();

            console.log(" Transaction rollback");
            console.error(error);

            res.status(500).json({
                success: false,
                message: 'Database transaction failed'
            });

        } finally {

            connection.release();
        }

    } catch (error) {

        console.error('Registration error:', error);

        res.status(500).json({
            success: false,
            message: 'Internal server error'
        });
    }
});

// LOGIN API


app.post('/api/login', async (req, res) => {

    console.log("📥 Login API Called");
    console.log(req.body);

    const { phone, password } = req.body;

    try {

        console.log("Step 1");

        const [users] = await pool.query(
            `SELECT id, full_name, phone, email, password_hash, role
             FROM users WHERE phone = ?`,
            [phone]
        );

        console.log("Step 2");

        if (users.length === 0) {

            return res.status(401).json({
                success: false,
                message: 'Invalid phone number or password'
            });
        }

        const user = users[0];

        console.log("User Found");

        console.log("Stored Hash:", user.password_hash);

        const validPassword = await bcrypt.compare(
            password,
            user.password_hash
        );

        console.log("Password Compare Done");

        if (!validPassword) {

            return res.status(401).json({
                success: false,
                message: 'Invalid phone number or password'
            });
        }

        console.log("Password Correct");

        await pool.query(
            `UPDATE users SET last_login = NOW() WHERE id = ?`,
            [user.id]
        );

        console.log("Login Updated");

        let roleData = null;

        if (user.role === 'farmer') {

            const [farmers] = await pool.query(
                `SELECT * FROM farmers WHERE user_id = ?`,
                [user.id]
            );

            roleData = farmers[0];

            console.log(" Farmer Data Loaded");

        } else {

            const [buyers] = await pool.query(
                `SELECT * FROM buyers WHERE user_id = ?`,
                [user.id]
            );

            roleData = buyers[0];

            console.log("Buyer Data Loaded");
        }

        const token = jwt.sign(
            {
                id: user.id,
                role: user.role
            },
            process.env.JWT_SECRET,
            {
                expiresIn: '7d'
            }
        );

        console.log("Token Generated");

        res.json({
            success: true,
            message: 'Login successful',
            token,
            user: {
                id: user.id,
                name: user.full_name,
                phone: user.phone,
                email: user.email,
                role: user.role,
                roleData
            }
        });

    } catch (error) {

        console.error("LOGIN ERROR:", error);

        res.status(500).json({
            success: false,
            message: 'Internal server error'
        });
    }
});

// GET PROFILE API


app.get('/api/profile', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const role = req.userRole;

    try {
        const [users] = await pool.query(
            `SELECT id, full_name, phone, email, profile_pic, created_at 
             FROM users WHERE id = ?`,
            [userId]
        );

        if (users.length === 0) {
            return res.status(404).json({ success: false, message: 'User not found' });
        }

        const user = users[0];
        const responseData = { user: user };

        if (role === 'farmer') {
            const [farmers] = await pool.query(
                `SELECT farm_name, farm_size, city, state, address, pincode,
                        bank_account_name, bank_account_number, bank_ifsc, upi_id,
                        rating, total_sales, total_orders
                 FROM farmers WHERE user_id = ?`,
                [userId]
            );
            
            const farmerData = farmers[0] || {};
            responseData.farmer = {
                farm_name: farmerData.farm_name || '',
                farm_size: farmerData.farm_size,
                city: farmerData.city || '',
                state: farmerData.state || '',
                address: farmerData.address || '',
                pincode: farmerData.pincode || '',
            };
            
            responseData.bank = {
                bank_account_name: farmerData.bank_account_name || '',
                bank_account_number: farmerData.bank_account_number || '',
                bank_ifsc: farmerData.bank_ifsc || '',
                upi_id: farmerData.upi_id || '',
            };
            
            responseData.stats = {
                total_sales: farmerData.total_sales || 0,
                total_orders: farmerData.total_orders || 0,
                rating: farmerData.rating || 0,
                created_at: user.created_at,
            };
            
        } else {
            const [buyers] = await pool.query(
                `SELECT business_name, business_type, city, state, address, pincode, gst_number,
                        total_purchases, total_orders
                 FROM buyers WHERE user_id = ?`,
                [userId]
            );
            
            const buyerData = buyers[0] || {};
            responseData.buyer = {
                business_name: buyerData.business_name || '',
                business_type: buyerData.business_type || '',
                city: buyerData.city || '',
                state: buyerData.state || '',
                address: buyerData.address || '',
                pincode: buyerData.pincode || '',
                gst_number: buyerData.gst_number || '',
            };
            
            responseData.stats = {
                total_sales: buyerData.total_purchases || 0,
                total_orders: buyerData.total_orders || 0,
                rating: 0,
                created_at: user.created_at,
            };
        }

        res.json({ success: true, data: responseData });

    } catch (error) {
        console.error('Profile fetch error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});


// UPDATE PROFILE API


app.put('/api/profile', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const role = req.userRole;
    const { field, value } = req.body;

    const allowedFields = {
        farmer: ['farm_name', 'farm_size', 'city', 'state', 'address', 'pincode',
                 'bank_account_name', 'bank_account_number', 'bank_ifsc', 'upi_id'],
        buyer: ['business_name', 'business_type', 'city', 'state', 'address', 'pincode', 'gst_number']
    };

    if (!allowedFields[role] || !allowedFields[role].includes(field)) {
        return res.status(400).json({ success: false, message: 'Invalid field' });
    }

    try {
        const table = role === 'farmer' ? 'farmers' : 'buyers';
        
        await pool.query(
            `UPDATE ${table} SET ${field} = ?, updated_at = NOW() WHERE user_id = ?`,
            [value, userId]
        );
        
        res.json({ success: true, message: 'Profile updated successfully' });

    } catch (error) {
        console.error('Profile update error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// ============================================
// TEST API
// ============================================

app.get('/', (req, res) => {
    res.json({ success: true, message: 'AgriNet Backend API is running' });
});

app.get('/api/test', (req, res) => {
    res.json({ success: true, message: 'Backend is working!' });
});


// Create soil test booking
app.post('/api/soil-tests', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const { crop_type, lab_name, area } = req.body;

    try {
        // Get farmer_id from user_id
        const [farmers] = await pool.query(
            'SELECT id FROM farmers WHERE user_id = ?',
            [userId]
        );
        
        if (farmers.length === 0) {
            return res.status(404).json({ success: false, message: 'Farmer profile not found' });
        }
        
        const farmerId = farmers[0].id;
        
        const [result] = await pool.query(
            `INSERT INTO soil_tests (farmer_id, crop_type, lab_name, area, status) 
             VALUES (?, ?, ?, ?, 'pending')`,
            [farmerId, crop_type, lab_name, area]
        );
        
        res.json({ 
            success: true, 
            message: 'Soil test booked successfully',
            data: { id: result.insertId }
        });
    } catch (error) {
        console.error('Soil test booking error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Get farmer's soil test history
app.get('/api/soil-tests', authenticateToken, async (req, res) => {
    const userId = req.userId;

    try {
        const [farmers] = await pool.query(
            'SELECT id FROM farmers WHERE user_id = ?',
            [userId]
        );
        
        if (farmers.length === 0) {
            return res.status(404).json({ success: false, message: 'Farmer profile not found' });
        }
        
        const farmerId = farmers[0].id;
        
        const [tests] = await pool.query(
            `SELECT * FROM soil_tests WHERE farmer_id = ? ORDER BY created_at DESC`,
            [farmerId]
        );
        
        res.json({ success: true, data: tests });
    } catch (error) {
        console.error('Get soil tests error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Update soil test result (admin only - will implement later)
app.put('/api/soil-tests/:id', authenticateToken, async (req, res) => {
    const testId = req.params.id;
    const { ph_level, nitrogen, phosphorus, potassium, recommendation } = req.body;

    try {
        await pool.query(
            `UPDATE soil_tests 
             SET ph_level = ?, nitrogen = ?, phosphorus = ?, potassium = ?, 
                 recommendation = ?, status = 'completed', updated_at = NOW()
             WHERE id = ?`,
            [ph_level, nitrogen, phosphorus, potassium, recommendation, testId]
        );
        
        res.json({ success: true, message: 'Test results updated' });
    } catch (error) {
        console.error('Update soil test error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// ============================================
// 2. CROP LISTINGS APIs
// ============================================

// Create crop listing
app.post('/api/crop-listings', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const { crop_type, variety, quantity, unit, price, quality_grade, images, description } = req.body;

    try {
        const [farmers] = await pool.query(
            'SELECT id FROM farmers WHERE user_id = ?',
            [userId]
        );
        
        if (farmers.length === 0) {
            return res.status(404).json({ success: false, message: 'Farmer profile not found' });
        }
        
        const farmerId = farmers[0].id;
        
        // Set expiry date (30 days from now)
        const expiryDate = new Date();
        expiryDate.setDate(expiryDate.getDate() + 30);
        
        const [result] = await pool.query(
            `INSERT INTO crop_listings 
             (farmer_id, crop_type, variety, quantity, unit, price, quality_grade, images, description, expiry_date, status) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active')`,
            [farmerId, crop_type, variety, quantity, unit, price, quality_grade, JSON.stringify(images), description, expiryDate]
        );
        
        res.json({ 
            success: true, 
            message: 'Crop listed successfully',
            data: { id: result.insertId }
        });
    } catch (error) {
        console.error('Create listing error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Get all active crop listings for marketplace
app.get('/api/marketplace', async (req, res) => {
    const { category, min_price, max_price, quality } = req.query;

    try {
        let query = `
            SELECT cl.*, u.full_name as farmer_name, f.city, f.state, f.rating
            FROM crop_listings cl
            JOIN farmers f ON cl.farmer_id = f.id
            JOIN users u ON f.user_id = u.id
            WHERE cl.status = 'active' AND cl.expiry_date > NOW()
        `;
        let params = [];
        
        if (category && category !== 'all') {
            query += ` AND cl.crop_type = ?`;
            params.push(category);
        }
        
        if (min_price) {
            query += ` AND cl.price >= ?`;
            params.push(min_price);
        }
        
        if (max_price) {
            query += ` AND cl.price <= ?`;
            params.push(max_price);
        }
        
        if (quality && quality !== 'all') {
            query += ` AND cl.quality_grade = ?`;
            params.push(quality);
        }
        
        query += ` ORDER BY cl.created_at DESC LIMIT 50`;
        
        const [listings] = await pool.query(query, params);
        
        // Parse images JSON for each listing
        const parsedListings = listings.map(listing => ({
            ...listing,
            images: listing.images ? JSON.parse(listing.images) : []
        }));
        
        res.json({ success: true, data: parsedListings });
    } catch (error) {
        console.error('Marketplace error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Get farmer's own listings
app.get('/api/farmer/listings', authenticateToken, async (req, res) => {
    const userId = req.userId;

    try {
        const [farmers] = await pool.query(
            'SELECT id FROM farmers WHERE user_id = ?',
            [userId]
        );
        
        if (farmers.length === 0) {
            return res.status(404).json({ success: false, message: 'Farmer profile not found' });
        }
        
        const farmerId = farmers[0].id;
        
        const [listings] = await pool.query(
            `SELECT * FROM crop_listings WHERE farmer_id = ? ORDER BY created_at DESC`,
            [farmerId]
        );
        
        const parsedListings = listings.map(listing => ({
            ...listing,
            images: listing.images ? JSON.parse(listing.images) : []
        }));
        
        res.json({ success: true, data: parsedListings });
    } catch (error) {
        console.error('Get farmer listings error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Update listing status (available/unavailable)
app.put('/api/crop-listings/:id/status', authenticateToken, async (req, res) => {
    const listingId = req.params.id;
    const { status } = req.body;

    try {
        await pool.query(
            `UPDATE crop_listings SET status = ? WHERE id = ?`,
            [status, listingId]
        );
        
        res.json({ success: true, message: 'Listing status updated' });
    } catch (error) {
        console.error('Update listing error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// ============================================
// 3. EQUIPMENT APIs
// ============================================

// Get all available equipment
app.get('/api/equipment', async (req, res) => {
    try {
        const [equipment] = await pool.query(
            `SELECT e.*, sp.business_name as provider_name 
             FROM equipment e
             LEFT JOIN service_providers sp ON e.provider_id = sp.id
             WHERE e.is_available = true
             ORDER BY e.created_at DESC`
        );
        
        res.json({ success: true, data: equipment });
    } catch (error) {
        console.error('Get equipment error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Book equipment
app.post('/api/equipment/book', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const { equipment_id, start_date, end_date } = req.body;

    try {
        // Get farmer id
        const [farmers] = await pool.query(
            'SELECT id FROM farmers WHERE user_id = ?',
            [userId]
        );
        
        if (farmers.length === 0) {
            return res.status(404).json({ success: false, message: 'Farmer profile not found' });
        }
        
        const farmerId = farmers[0].id;
        
        // Get equipment price
        const [equipment] = await pool.query(
            'SELECT price_per_day FROM equipment WHERE id = ?',
            [equipment_id]
        );
        
        if (equipment.length === 0) {
            return res.status(404).json({ success: false, message: 'Equipment not found' });
        }
        
        // Calculate days and total price
        const start = new Date(start_date);
        const end = new Date(end_date);
        const days = Math.ceil((end - start) / (1000 * 60 * 60 * 24)) + 1;
        const totalPrice = equipment[0].price_per_day * days;
        
        const [result] = await pool.query(
            `INSERT INTO equipment_bookings 
             (equipment_id, farmer_id, start_date, end_date, total_price, status) 
             VALUES (?, ?, ?, ?, ?, 'pending')`,
            [equipment_id, farmerId, start_date, end_date, totalPrice]
        );
        
        res.json({ 
            success: true, 
            message: 'Equipment booked successfully',
            data: { id: result.insertId, total_price: totalPrice }
        });
    } catch (error) {
        console.error('Equipment booking error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Get farmer's equipment bookings
app.get('/api/equipment/bookings', authenticateToken, async (req, res) => {
    const userId = req.userId;

    try {
        const [farmers] = await pool.query(
            'SELECT id FROM farmers WHERE user_id = ?',
            [userId]
        );
        
        if (farmers.length === 0) {
            return res.status(404).json({ success: false, message: 'Farmer profile not found' });
        }
        
        const farmerId = farmers[0].id;
        
        const [bookings] = await pool.query(
            `SELECT eb.*, e.name as equipment_name, e.price_per_day, sp.business_name as provider_name
             FROM equipment_bookings eb
             JOIN equipment e ON eb.equipment_id = e.id
             LEFT JOIN service_providers sp ON e.provider_id = sp.id
             WHERE eb.farmer_id = ?
             ORDER BY eb.created_at DESC`,
            [farmerId]
        );
        
        res.json({ success: true, data: bookings });
    } catch (error) {
        console.error('Get bookings error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// ============================================
// 4. USER QUESTIONS APIs
// ============================================

// Submit a question
app.post('/api/questions', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const { crop_type, question } = req.body;

    try {
        const [result] = await pool.query(
            `INSERT INTO user_questions (user_id, crop_type, question, status) 
             VALUES (?, ?, ?, 'pending')`,
            [userId, crop_type, question]
        );
        
        res.json({ 
            success: true, 
            message: 'Question submitted successfully',
            data: { id: result.insertId }
        });
    } catch (error) {
        console.error('Submit question error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Get user's questions
app.get('/api/questions', authenticateToken, async (req, res) => {
    const userId = req.userId;

    try {
        const [questions] = await pool.query(
            `SELECT * FROM user_questions WHERE user_id = ? ORDER BY created_at DESC`,
            [userId]
        );
        
        res.json({ success: true, data: questions });
    } catch (error) {
        console.error('Get questions error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// ============================================
// 5. WALLET APIs
// ============================================

// Get wallet balance
app.get('/api/wallet', authenticateToken, async (req, res) => {
    const userId = req.userId;

    try {
        // Check if wallet exists
        let [wallets] = await pool.query(
            'SELECT * FROM wallets WHERE user_id = ?',
            [userId]
        );
        
        // Create wallet if not exists
        if (wallets.length === 0) {
            await pool.query(
                'INSERT INTO wallets (user_id, balance) VALUES (?, 0)',
                [userId]
            );
            wallets = [{ balance: 0 }];
        }
        
        // Get recent transactions
        const [transactions] = await pool.query(
            `SELECT * FROM transactions WHERE wallet_id = 
             (SELECT id FROM wallets WHERE user_id = ?) 
             ORDER BY created_at DESC LIMIT 20`,
            [userId]
        );
        
        res.json({ 
            success: true, 
            data: {
                balance: wallets[0].balance,
                transactions: transactions
            }
        });
    } catch (error) {
        console.error('Get wallet error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// Add transaction (for sales, withdrawals, etc.)
app.post('/api/wallet/transaction', authenticateToken, async (req, res) => {
    const userId = req.userId;
    const { amount, type, description } = req.body;

    try {
        // Get wallet
        const [wallets] = await pool.query(
            'SELECT id, balance FROM wallets WHERE user_id = ?',
            [userId]
        );
        
        let walletId;
        let currentBalance = 0;
        
        if (wallets.length === 0) {
            const [result] = await pool.query(
                'INSERT INTO wallets (user_id, balance) VALUES (?, 0)',
                [userId]
            );
            walletId = result.insertId;
        } else {
            walletId = wallets[0].id;
            currentBalance = wallets[0].balance;
        }
        
        // Calculate new balance
        let newBalance = currentBalance;
        if (type === 'credit') {
            newBalance = currentBalance + amount;
        } else if (type === 'debit') {
            if (currentBalance < amount) {
                return res.status(400).json({ success: false, message: 'Insufficient balance' });
            }
            newBalance = currentBalance - amount;
        }
        
        // Update wallet balance
        await pool.query(
            'UPDATE wallets SET balance = ?, updated_at = NOW() WHERE id = ?',
            [newBalance, walletId]
        );
        
        // Add transaction record
        await pool.query(
            `INSERT INTO transactions (wallet_id, amount, type, description, status) 
             VALUES (?, ?, ?, ?, 'completed')`,
            [walletId, amount, type, description]
        );
        
        res.json({ 
            success: true, 
            message: 'Transaction completed',
            data: { new_balance: newBalance }
        });
    } catch (error) {
        console.error('Transaction error:', error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});
// ============================================
// START SERVER
// ============================================

const PORT = process.env.PORT || 5000;
if (require.main === module) {
    app.listen(PORT, '0.0.0.0', () => {
        console.log(`🚀 Backend server running on http://localhost:${PORT}`);
        console.log(`📝 Test API: http://localhost:${PORT}/api/test`);
        console.log(`📝 Profile API: http://localhost:${PORT}/api/profile`);
    });
}

module.exports = app;
