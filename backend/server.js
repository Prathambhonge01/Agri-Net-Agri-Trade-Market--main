const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const mysql = require('mysql2/promise');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const fs = require('fs');
const path = require('path');
const {
    logInfo,
    logError,
    securityHeaders,
    createRateLimiter,
    toValidPaise,
    paiseToRupees,
} = require('./middleware/security');

dotenv.config();

const WEAK_SECRETS = new Set([
    'your_jwt_secret_key_here',
    'secret',
    'changeme',
    'jwt_secret',
    '123456',
]);

function getJwtSecret() {
    const secret = process.env.JWT_SECRET;
    if (process.env.NODE_ENV === 'production') {
        if (!secret || secret.length < 32 || WEAK_SECRETS.has(secret)) {
            throw new Error('FATAL: A strong JWT_SECRET (>= 32 chars) is required in production.');
        }
    }
    if (!secret) {
        throw new Error('FATAL: JWT_SECRET environment variable is not set.');
    }
    return secret;
}

function buildCorsOptions() {
    const raw = (process.env.CORS_ORIGIN || '').trim();
    const isProd = process.env.NODE_ENV === 'production';

    if (!raw) {
        if (isProd) {
            return {
                origin: ['https://agrinet-web.vercel.app'],
                methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
                allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key'],
            };
        }
        return {
            origin: '*',
            methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
            allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key'],
        };
    }

    if (raw === '*') {
        return {
            origin: '*',
            methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
            allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key'],
        };
    }

    const allowlist = raw.split(',').map((s) => s.trim()).filter(Boolean);
    return {
        origin(origin, callback) {
            if (!origin || allowlist.includes(origin)) {
                return callback(null, true);
            }
            return callback(new Error('Origin not allowed by CORS'));
        },
        methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
        allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key'],
    };
}

function safeParseImages(raw) {
    if (!raw) return [];
    if (Array.isArray(raw)) return raw;
    try {
        const parsed = JSON.parse(raw);
        return Array.isArray(parsed) ? parsed : [];
    } catch {
        return [];
    }
}

function createPoolFromEnv() {
    return mysql.createPool({
        host: process.env.DB_HOST || process.env.MYSQLHOST,
        port: Number(process.env.DB_PORT || process.env.MYSQLPORT) || 3306,
        user: process.env.DB_USER || process.env.MYSQLUSER,
        password: process.env.DB_PASSWORD || process.env.MYSQLPASSWORD,
        database: process.env.DB_NAME || process.env.MYSQLDATABASE,
        ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: true } : undefined,
        allowPublicKeyRetrieval: process.env.DB_SSL !== 'true',
        waitForConnections: true,
        connectionLimit: 10,
        queueLimit: 0,
    });
}

async function initializeDatabase(pool) {
    try {
        const connection = await pool.getConnection();
        logInfo('db_connected');
        const schemaPath = path.join(__dirname, 'schema.sql');
        if (fs.existsSync(schemaPath)) {
            const rawSql = fs.readFileSync(schemaPath, 'utf8')
                .replace(/CREATE DATABASE IF NOT EXISTS.*?;/gi, '')
                .replace(/USE\s+\w+\s*;/gi, '');
            const statements = rawSql.split(';').map((s) => s.trim()).filter(Boolean);
            for (const stmt of statements) {
                await connection.query(stmt);
            }
            logInfo('db_schema_verified');
        }
        connection.release();
    } catch (error) {
        logError('db_connection_failed', error);
    }
}

function createApp(pool) {
    const jwtSecret = getJwtSecret();
    const app = express();

    app.disable('x-powered-by');
    app.use(securityHeaders);
    app.use(cors(buildCorsOptions()));
    app.use(express.json({ limit: '100kb' }));

    const authLimiter = createRateLimiter({
        windowMs: 15 * 60 * 1000,
        maxRequests: 25,
        message: 'Too many authentication attempts, please try again later',
    });

    const apiLimiter = createRateLimiter({
        windowMs: 60 * 1000,
        maxRequests: 120,
        message: 'Too many requests, please slow down',
    });

    app.use('/api', apiLimiter);

    // AUTHENTICATION MIDDLEWARE
    const authenticateToken = (req, res, next) => {
        const authHeader = req.headers['authorization'];
        const token = authHeader && authHeader.startsWith('Bearer ')
            ? authHeader.slice(7).trim()
            : null;

        if (!token) {
            return res.status(401).json({ success: false, message: 'Access denied' });
        }

        try {
            const decoded = jwt.verify(token, jwtSecret, { algorithms: ['HS256'] });
            if (!decoded || !decoded.id || !decoded.role) {
                return res.status(403).json({ success: false, message: 'Invalid token' });
            }
            req.userId = decoded.id;
            req.userRole = decoded.role;
            return next();
        } catch {
            return res.status(403).json({ success: false, message: 'Invalid or expired token' });
        }
    };

    const requireRole = (...roles) => (req, res, next) => {
        if (!roles.includes(req.userRole)) {
            return res.status(403).json({ success: false, message: 'Forbidden for your account role' });
        }
        return next();
    };

    // HEALTH CHECK
    app.get('/', (req, res) => {
        res.json({ success: true, message: 'AgriNet Backend API is running' });
    });

    app.get('/api/test', (req, res) => {
        res.json({ success: true, message: 'Backend is working!' });
    });

    // REGISTER API
    app.post('/api/register', authLimiter, async (req, res) => {
        const { full_name, phone, email, password, role } = req.body || {};

        if (typeof full_name !== 'string' || full_name.trim().length < 2 || full_name.trim().length > 100) {
            return res.status(400).json({ success: false, message: 'Valid full_name (2-100 chars) is required' });
        }
        const normalizedPhone = typeof phone === 'string' ? phone.trim() : '';
        if (!/^\d{10,15}$/.test(normalizedPhone)) {
            return res.status(400).json({ success: false, message: 'Valid 10-15 digit phone number is required' });
        }
        if (typeof password !== 'string' || password.length < 6 || password.length > 128) {
            return res.status(400).json({ success: false, message: 'Password must be between 6 and 128 characters' });
        }
        if (role !== 'farmer' && role !== 'buyer') {
            return res.status(400).json({ success: false, message: 'Role must be farmer or buyer' });
        }
        if (email && (typeof email !== 'string' || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim()))) {
            return res.status(400).json({ success: false, message: 'Invalid email format' });
        }

        try {
            const [existing] = await pool.query(
                'SELECT id FROM users WHERE phone = ?',
                [normalizedPhone]
            );

            if (existing.length > 0) {
                return res.status(409).json({
                    success: false,
                    message: 'Unable to complete registration with provided details',
                });
            }

            const hashedPassword = await bcrypt.hash(password, 10);
            const connection = await pool.getConnection();

            try {
                await connection.beginTransaction();

                const [userResult] = await connection.query(
                    `INSERT INTO users (full_name, phone, email, password_hash, role)
                     VALUES (?, ?, ?, ?, ?)`,
                    [
                        full_name.trim(),
                        normalizedPhone,
                        email ? email.trim() : null,
                        hashedPassword,
                        role,
                    ]
                );

                const userId = userResult.insertId;

                if (role === 'farmer') {
                    await connection.query('INSERT INTO farmers (user_id) VALUES (?)', [userId]);
                } else {
                    await connection.query('INSERT INTO buyers (user_id) VALUES (?)', [userId]);
                }

                await connection.commit();
                logInfo('user_registered', { userId, role });

                const token = jwt.sign(
                    { id: userId, role },
                    jwtSecret,
                    { algorithm: 'HS256', expiresIn: '7d' }
                );

                return res.status(201).json({
                    success: true,
                    message: 'Registration successful',
                    token,
                    user: {
                        id: userId,
                        name: full_name.trim(),
                        phone: normalizedPhone,
                        email: email ? email.trim() : null,
                        role,
                    },
                });
            } catch (error) {
                await connection.rollback();
                logError('register_transaction_failed', error);
                return res.status(500).json({ success: false, message: 'Registration failed' });
            } finally {
                connection.release();
            }
        } catch (error) {
            logError('register_error', error);
            return res.status(500).json({ success: false, message: 'Internal server error' });
        }
    });

    // LOGIN API
    app.post('/api/login', authLimiter, async (req, res) => {
        const { phone, password } = req.body || {};
        const normalizedPhone = typeof phone === 'string' ? phone.trim() : '';

        if (!/^\d{10,15}$/.test(normalizedPhone) || typeof password !== 'string' || password.length === 0) {
            return res.status(401).json({ success: false, message: 'Invalid phone number or password' });
        }

        try {
            const [users] = await pool.query(
                `SELECT id, full_name, phone, email, password_hash, role
                 FROM users WHERE phone = ?`,
                [normalizedPhone]
            );

            if (users.length === 0) {
                return res.status(401).json({ success: false, message: 'Invalid phone number or password' });
            }

            const user = users[0];
            const validPassword = await bcrypt.compare(password, user.password_hash);

            if (!validPassword) {
                logInfo('login_failed', { userId: user.id });
                return res.status(401).json({ success: false, message: 'Invalid phone number or password' });
            }

            await pool.query('UPDATE users SET last_login = NOW() WHERE id = ?', [user.id]);

            let roleData = null;
            if (user.role === 'farmer') {
                const [farmers] = await pool.query('SELECT * FROM farmers WHERE user_id = ?', [user.id]);
                roleData = farmers[0] || null;
            } else {
                const [buyers] = await pool.query('SELECT * FROM buyers WHERE user_id = ?', [user.id]);
                roleData = buyers[0] || null;
            }

            const token = jwt.sign(
                { id: user.id, role: user.role },
                jwtSecret,
                { algorithm: 'HS256', expiresIn: '7d' }
            );

            logInfo('login_success', { userId: user.id, role: user.role });

            return res.json({
                success: true,
                message: 'Login successful',
                token,
                user: {
                    id: user.id,
                    name: user.full_name,
                    phone: user.phone,
                    email: user.email,
                    role: user.role,
                    roleData,
                },
            });
        } catch (error) {
            logError('login_error', error);
            return res.status(500).json({ success: false, message: 'Internal server error' });
        }
    });

    // PROFILE APIs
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
            let profileData = {};

            if (role === 'farmer') {
                const [farmers] = await pool.query(
                    `SELECT farm_name, farm_size, city, state, address, pincode,
                            bank_account_name, bank_account_number, bank_ifsc, upi_id,
                            rating, total_sales, total_orders
                     FROM farmers WHERE user_id = ?`,
                    [userId]
                );
                if (farmers.length > 0) profileData = farmers[0];
            } else if (role === 'buyer') {
                const [buyers] = await pool.query(
                    `SELECT business_name, business_type, city, state, address, pincode, gst_number,
                            total_purchases, total_orders
                     FROM buyers WHERE user_id = ?`,
                    [userId]
                );
                if (buyers.length > 0) profileData = buyers[0];
            }

            return res.json({
                success: true,
                user: {
                    id: user.id,
                    name: user.full_name,
                    phone: user.phone,
                    email: user.email,
                    role,
                    profile_pic: user.profile_pic,
                    created_at: user.created_at,
                    ...profileData,
                },
            });
        } catch (error) {
            logError('profile_fetch_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.put('/api/profile', authenticateToken, async (req, res) => {
        const userId = req.userId;
        const role = req.userRole;
        const { field, value } = req.body || {};

        const allowedFields = {
            farmer: [
                'farm_name', 'farm_size', 'city', 'state', 'address', 'pincode',
                'bank_account_name', 'bank_account_number', 'bank_ifsc', 'upi_id',
            ],
            buyer: [
                'business_name', 'business_type', 'city', 'state', 'address', 'pincode', 'gst_number',
            ],
        };

        if (!allowedFields[role] || !allowedFields[role].includes(field)) {
            return res.status(400).json({ success: false, message: 'Invalid field' });
        }
        if (value === undefined || value === null || String(value).length > 500) {
            return res.status(400).json({ success: false, message: 'Invalid field value' });
        }

        try {
            const table = role === 'farmer' ? 'farmers' : 'buyers';
            await pool.query(
                `UPDATE ${table} SET ${field} = ?, updated_at = NOW() WHERE user_id = ?`,
                [value, userId]
            );
            return res.json({ success: true, message: 'Profile updated successfully' });
        } catch (error) {
            logError('profile_update_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    // SOIL TESTS APIs
    app.post('/api/soil-tests', authenticateToken, requireRole('farmer'), async (req, res) => {
        const userId = req.userId;
        const { crop_type, lab_name, area } = req.body || {};

        if (typeof crop_type !== 'string' || !crop_type.trim() || typeof lab_name !== 'string' || !lab_name.trim()) {
            return res.status(400).json({ success: false, message: 'crop_type and lab_name are required' });
        }

        try {
            const [farmers] = await pool.query('SELECT id FROM farmers WHERE user_id = ?', [userId]);
            if (farmers.length === 0) {
                return res.status(404).json({ success: false, message: 'Farmer profile not found' });
            }

            const [result] = await pool.query(
                `INSERT INTO soil_tests (farmer_id, crop_type, lab_name, area, status)
                 VALUES (?, ?, ?, ?, 'pending')`,
                [farmers[0].id, crop_type.trim(), lab_name.trim(), area ? String(area).trim() : null]
            );

            return res.status(201).json({
                success: true,
                message: 'Soil test booked successfully',
                data: { id: result.insertId },
            });
        } catch (error) {
            logError('soil_test_create_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.get('/api/soil-tests', authenticateToken, requireRole('farmer'), async (req, res) => {
        const userId = req.userId;
        try {
            const [farmers] = await pool.query('SELECT id FROM farmers WHERE user_id = ?', [userId]);
            if (farmers.length === 0) {
                return res.status(404).json({ success: false, message: 'Farmer profile not found' });
            }

            const [tests] = await pool.query(
                'SELECT * FROM soil_tests WHERE farmer_id = ? ORDER BY created_at DESC',
                [farmers[0].id]
            );
            return res.json({ success: true, data: tests });
        } catch (error) {
            logError('soil_test_list_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    // Disabled for non-admin users until admin workflow is implemented
    app.put('/api/soil-tests/:id', authenticateToken, requireRole('admin'), async (req, res) => {
        const testId = Number(req.params.id);
        if (!Number.isInteger(testId) || testId <= 0) {
            return res.status(400).json({ success: false, message: 'Invalid soil test id' });
        }

        const { ph_level, nitrogen, phosphorus, potassium, recommendation } = req.body || {};
        try {
            const [result] = await pool.query(
                `UPDATE soil_tests
                 SET ph_level = ?, nitrogen = ?, phosphorus = ?, potassium = ?,
                     recommendation = ?, status = 'completed', updated_at = NOW()
                 WHERE id = ?`,
                [ph_level, nitrogen, phosphorus, potassium, recommendation, testId]
            );
            if (result.affectedRows === 0) {
                return res.status(404).json({ success: false, message: 'Soil test not found' });
            }
            return res.json({ success: true, message: 'Test results updated' });
        } catch (error) {
            logError('soil_test_update_error', error);
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    // CROP LISTINGS & MARKETPLACE APIs
    app.post('/api/crop-listings', authenticateToken, requireRole('farmer'), async (req, res) => {
        const userId = req.userId;
        const { crop_type, variety, quantity, unit, price, quality_grade, images, description } = req.body || {};

        if (typeof crop_type !== 'string' || !crop_type.trim()) {
            return res.status(400).json({ success: false, message: 'crop_type is required' });
        }
        const qtyNum = Number(quantity);
        const priceNum = Number(price);
        if (!Number.isFinite(qtyNum) || qtyNum <= 0 || !Number.isFinite(priceNum) || priceNum <= 0) {
            return res.status(400).json({ success: false, message: 'Valid positive quantity and price are required' });
        }
        const allowedGrades = ['A', 'B', 'C'];
        const normalizedGrade = quality_grade ? String(quality_grade).toUpperCase() : 'A';
        if (!allowedGrades.includes(normalizedGrade)) {
            return res.status(400).json({ success: false, message: 'quality_grade must be A, B, or C' });
        }

        const safeImages = Array.isArray(images)
            ? images.filter((u) => typeof u === 'string').slice(0, 5)
            : [];

        try {
            const [farmers] = await pool.query('SELECT id FROM farmers WHERE user_id = ?', [userId]);
            if (farmers.length === 0) {
                return res.status(404).json({ success: false, message: 'Farmer profile not found' });
            }

            const expiryDate = new Date();
            expiryDate.setDate(expiryDate.getDate() + 30);

            const [result] = await pool.query(
                `INSERT INTO crop_listings
                 (farmer_id, crop_type, variety, quantity, unit, price, quality_grade, images, description, expiry_date, status)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active')`,
                [
                    farmers[0].id,
                    crop_type.trim(),
                    variety ? String(variety).trim() : null,
                    qtyNum,
                    unit ? String(unit).trim() : 'kg',
                    priceNum,
                    normalizedGrade,
                    JSON.stringify(safeImages),
                    description ? String(description).trim() : null,
                    expiryDate,
                ]
            );

            return res.status(201).json({
                success: true,
                message: 'Crop listed successfully',
                data: { id: result.insertId },
            });
        } catch (error) {
            logError('create_listing_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.get('/api/marketplace', async (req, res) => {
        const { category, min_price, max_price, quality, search, sort, limit, offset } = req.query;

        try {
            let query = `
                SELECT cl.*, u.full_name as farmer_name, f.city, f.state, f.rating
                FROM crop_listings cl
                JOIN farmers f ON cl.farmer_id = f.id
                JOIN users u ON f.user_id = u.id
                WHERE cl.status = 'active' AND cl.expiry_date > NOW()
            `;
            const params = [];

            if (category && String(category).toLowerCase() !== 'all') {
                query += ' AND cl.crop_type = ?';
                params.push(String(category).trim());
            }
            if (search && String(search).trim()) {
                const term = `%${String(search).trim()}%`;
                query += ' AND (cl.crop_type LIKE ? OR cl.variety LIKE ? OR u.full_name LIKE ?)';
                params.push(term, term, term);
            }
            if (min_price !== undefined && min_price !== '') {
                const minP = Number(min_price);
                if (!Number.isFinite(minP) || minP < 0) {
                    return res.status(400).json({ success: false, message: 'Invalid min_price' });
                }
                query += ' AND cl.price >= ?';
                params.push(minP);
            }
            if (max_price !== undefined && max_price !== '') {
                const maxP = Number(max_price);
                if (!Number.isFinite(maxP) || maxP < 0) {
                    return res.status(400).json({ success: false, message: 'Invalid max_price' });
                }
                query += ' AND cl.price <= ?';
                params.push(maxP);
            }
            if (quality && String(quality).toLowerCase() !== 'all') {
                query += ' AND cl.quality_grade = ?';
                params.push(String(quality).trim());
            }

            if (sort === 'price_asc') {
                query += ' ORDER BY cl.price ASC';
            } else if (sort === 'price_desc') {
                query += ' ORDER BY cl.price DESC';
            } else {
                query += ' ORDER BY cl.created_at DESC';
            }

            const pageLimit = Math.min(Math.max(parseInt(limit, 10) || 50, 1), 50);
            const pageOffset = Math.max(parseInt(offset, 10) || 0, 0);
            query += ' LIMIT ? OFFSET ?';
            params.push(pageLimit, pageOffset);

            const [listings] = await pool.query(query, params);
            const parsedListings = listings.map((listing) => ({
                ...listing,
                images: safeParseImages(listing.images),
            }));

            return res.json({ success: true, data: parsedListings });
        } catch (error) {
            logError('marketplace_error', error);
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.get('/api/farmer/listings', authenticateToken, requireRole('farmer'), async (req, res) => {
        const userId = req.userId;
        try {
            const [farmers] = await pool.query('SELECT id FROM farmers WHERE user_id = ?', [userId]);
            if (farmers.length === 0) {
                return res.status(404).json({ success: false, message: 'Farmer profile not found' });
            }

            const [listings] = await pool.query(
                'SELECT * FROM crop_listings WHERE farmer_id = ? ORDER BY created_at DESC',
                [farmers[0].id]
            );

            const parsedListings = listings.map((listing) => ({
                ...listing,
                images: safeParseImages(listing.images),
            }));

            return res.json({ success: true, data: parsedListings });
        } catch (error) {
            logError('farmer_listings_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.put('/api/crop-listings/:id/status', authenticateToken, requireRole('farmer'), async (req, res) => {
        const listingId = Number(req.params.id);
        const { status } = req.body || {};
        const allowedStatuses = ['active', 'sold', 'inactive'];

        if (!Number.isInteger(listingId) || listingId <= 0) {
            return res.status(400).json({ success: false, message: 'Invalid listing id' });
        }
        if (!allowedStatuses.includes(status)) {
            return res.status(400).json({ success: false, message: 'Invalid listing status' });
        }

        try {
            const [result] = await pool.query(
                `UPDATE crop_listings cl
                 JOIN farmers f ON cl.farmer_id = f.id
                 SET cl.status = ?, cl.updated_at = NOW()
                 WHERE cl.id = ? AND f.user_id = ?`,
                [status, listingId, req.userId]
            );

            if (result.affectedRows === 0) {
                return res.status(404).json({ success: false, message: 'Listing not found or unauthorized' });
            }
            return res.json({ success: true, message: 'Listing status updated' });
        } catch (error) {
            logError('update_listing_status_error', error, { userId: req.userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.delete('/api/crop-listings/:id', authenticateToken, requireRole('farmer'), async (req, res) => {
        const listingId = Number(req.params.id);
        if (!Number.isInteger(listingId) || listingId <= 0) {
            return res.status(400).json({ success: false, message: 'Invalid listing id' });
        }

        try {
            const [result] = await pool.query(
                `DELETE cl FROM crop_listings cl
                 JOIN farmers f ON cl.farmer_id = f.id
                 WHERE cl.id = ? AND f.user_id = ?`,
                [listingId, req.userId]
            );
            if (result.affectedRows === 0) {
                return res.status(404).json({ success: false, message: 'Listing not found or unauthorized' });
            }
            return res.json({ success: true, message: 'Listing deleted' });
        } catch (error) {
            logError('delete_listing_error', error, { userId: req.userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    // EQUIPMENT APIs
    app.get('/api/equipment', async (req, res) => {
        try {
            const [equipment] = await pool.query(
                `SELECT e.*, sp.business_name as provider_name
                 FROM equipment e
                 LEFT JOIN service_providers sp ON e.provider_id = sp.id
                 WHERE e.is_available = true
                 ORDER BY e.created_at DESC`
            );
            return res.json({ success: true, data: equipment });
        } catch (error) {
            logError('get_equipment_error', error);
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.post('/api/equipment/book', authenticateToken, requireRole('farmer'), async (req, res) => {
        const userId = req.userId;
        const { equipment_id, start_date, end_date } = req.body || {};

        const equipmentId = Number(equipment_id);
        if (!Number.isInteger(equipmentId) || equipmentId <= 0) {
            return res.status(400).json({ success: false, message: 'Valid equipment_id is required' });
        }

        const start = new Date(start_date);
        const end = new Date(end_date);
        if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime()) || end < start) {
            return res.status(400).json({ success: false, message: 'Valid start_date and end_date (>= start_date) are required' });
        }

        const days = Math.ceil((end - start) / (1000 * 60 * 60 * 24)) + 1;
        if (days <= 0 || days > 90) {
            return res.status(400).json({ success: false, message: 'Booking duration must be between 1 and 90 days' });
        }

        try {
            const [farmers] = await pool.query('SELECT id FROM farmers WHERE user_id = ?', [userId]);
            if (farmers.length === 0) {
                return res.status(404).json({ success: false, message: 'Farmer profile not found' });
            }

            const [equipment] = await pool.query(
                'SELECT price_per_day, is_available FROM equipment WHERE id = ?',
                [equipmentId]
            );
            if (equipment.length === 0) {
                return res.status(404).json({ success: false, message: 'Equipment not found' });
            }
            if (!equipment[0].is_available) {
                return res.status(409).json({ success: false, message: 'Equipment is currently unavailable' });
            }

            const pricePaise = toValidPaise(Number(equipment[0].price_per_day), 100000);
            if (pricePaise === null) {
                return res.status(500).json({ success: false, message: 'Invalid equipment pricing configuration' });
            }
            const totalPrice = paiseToRupees(pricePaise * days);

            const [result] = await pool.query(
                `INSERT INTO equipment_bookings
                 (equipment_id, farmer_id, start_date, end_date, total_price, status)
                 VALUES (?, ?, ?, ?, ?, 'pending')`,
                [equipmentId, farmers[0].id, start_date, end_date, totalPrice]
            );

            return res.status(201).json({
                success: true,
                message: 'Equipment booked successfully',
                data: { id: result.insertId, total_price: totalPrice },
            });
        } catch (error) {
            logError('equipment_booking_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.get('/api/equipment/bookings', authenticateToken, requireRole('farmer'), async (req, res) => {
        const userId = req.userId;
        try {
            const [farmers] = await pool.query('SELECT id FROM farmers WHERE user_id = ?', [userId]);
            if (farmers.length === 0) {
                return res.status(404).json({ success: false, message: 'Farmer profile not found' });
            }

            const [bookings] = await pool.query(
                `SELECT eb.*, e.name as equipment_name, e.price_per_day, sp.business_name as provider_name
                 FROM equipment_bookings eb
                 JOIN equipment e ON eb.equipment_id = e.id
                 LEFT JOIN service_providers sp ON e.provider_id = sp.id
                 WHERE eb.farmer_id = ?
                 ORDER BY eb.created_at DESC`,
                [farmers[0].id]
            );
            return res.json({ success: true, data: bookings });
        } catch (error) {
            logError('get_bookings_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    // USER QUESTIONS APIs
    app.post('/api/questions', authenticateToken, async (req, res) => {
        const userId = req.userId;
        const { crop_type, question } = req.body || {};

        if (typeof question !== 'string' || question.trim().length < 5 || question.trim().length > 2000) {
            return res.status(400).json({ success: false, message: 'Question must be between 5 and 2000 characters' });
        }

        try {
            const [result] = await pool.query(
                `INSERT INTO user_questions (user_id, crop_type, question, status)
                 VALUES (?, ?, ?, 'pending')`,
                [userId, crop_type ? String(crop_type).trim() : null, question.trim()]
            );

            return res.status(201).json({
                success: true,
                message: 'Question submitted successfully',
                data: { id: result.insertId },
            });
        } catch (error) {
            logError('submit_question_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.get('/api/questions', authenticateToken, async (req, res) => {
        const userId = req.userId;
        try {
            const [questions] = await pool.query(
                'SELECT * FROM user_questions WHERE user_id = ? ORDER BY created_at DESC',
                [userId]
            );
            return res.json({ success: true, data: questions });
        } catch (error) {
            logError('get_questions_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    // WALLET APIs (Hardened: atomic transactions, integer paise, idempotency, sandbox-only credits)
    app.get('/api/wallet', authenticateToken, async (req, res) => {
        const userId = req.userId;

        try {
            let [wallets] = await pool.query(
                'SELECT id, balance FROM wallets WHERE user_id = ?',
                [userId]
            );

            let walletId;
            let balance = 0;

            if (wallets.length === 0) {
                const [created] = await pool.query(
                    'INSERT INTO wallets (user_id, balance) VALUES (?, 0)',
                    [userId]
                );
                walletId = created.insertId;
            } else {
                walletId = wallets[0].id;
                balance = Number(wallets[0].balance) || 0;
            }

            const [transactions] = await pool.query(
                'SELECT * FROM transactions WHERE wallet_id = ? ORDER BY created_at DESC LIMIT 20',
                [walletId]
            );

            return res.json({
                success: true,
                data: {
                    balance,
                    transactions,
                },
            });
        } catch (error) {
            logError('get_wallet_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        }
    });

    app.post('/api/wallet/transaction', authenticateToken, async (req, res) => {
        const userId = req.userId;
        const { amount, type, description, idempotency_key: bodyKey } = req.body || {};
        const idempotencyKey = (req.headers['idempotency-key'] || bodyKey || '').toString().trim() || null;

        const allowedTypes = ['debit', 'sandbox_credit'];
        if (!allowedTypes.includes(type)) {
            return res.status(400).json({
                success: false,
                message: type === 'credit'
                    ? 'Direct credit is disabled without payment verification; use sandbox_credit in demo mode'
                    : 'Invalid transaction type',
            });
        }

        if (type === 'sandbox_credit' && process.env.ALLOW_SANDBOX_WALLET !== 'true') {
            return res.status(403).json({
                success: false,
                message: 'Sandbox wallet credits are disabled in this environment',
            });
        }

        const amountPaise = toValidPaise(amount, 100000);
        if (amountPaise === null) {
            return res.status(400).json({
                success: false,
                message: 'Amount must be a positive number up to 100000 with at most 2 decimal places',
            });
        }

        const connection = await pool.getConnection();
        try {
            await connection.beginTransaction();

            let [wallets] = await connection.query(
                'SELECT id, balance FROM wallets WHERE user_id = ? FOR UPDATE',
                [userId]
            );

            let walletId;
            let currentPaise = 0;

            if (wallets.length === 0) {
                const [result] = await connection.query(
                    'INSERT INTO wallets (user_id, balance) VALUES (?, 0)',
                    [userId]
                );
                walletId = result.insertId;
            } else {
                walletId = wallets[0].id;
                currentPaise = Math.round((Number(wallets[0].balance) || 0) * 100);
            }

            if (idempotencyKey) {
                const [existingTx] = await connection.query(
                    'SELECT id, amount, type, status FROM transactions WHERE idempotency_key = ? AND wallet_id = ?',
                    [idempotencyKey, walletId]
                );
                if (existingTx.length > 0) {
                    await connection.commit();
                    return res.json({
                        success: true,
                        idempotent: true,
                        message: 'Transaction already processed',
                        data: { new_balance: paiseToRupees(currentPaise) },
                    });
                }
            }

            let newPaise = currentPaise;
            const dbType = type === 'sandbox_credit' ? 'credit' : 'debit';

            if (dbType === 'credit') {
                newPaise = currentPaise + amountPaise;
            } else {
                if (currentPaise < amountPaise) {
                    await connection.rollback();
                    return res.status(400).json({ success: false, message: 'Insufficient balance' });
                }
                newPaise = currentPaise - amountPaise;
            }

            const newBalance = paiseToRupees(newPaise);
            const amountRupees = paiseToRupees(amountPaise);
            const safeDesc = type === 'sandbox_credit'
                ? `[SANDBOX DEMO] ${(description ? String(description).trim() : 'Demo credit')}`.slice(0, 500)
                : (description ? String(description).trim() : 'Wallet debit').slice(0, 500);

            await connection.query(
                'UPDATE wallets SET balance = ?, updated_at = NOW() WHERE id = ?',
                [newBalance, walletId]
            );

            await connection.query(
                `INSERT INTO transactions (wallet_id, amount, type, description, idempotency_key, status)
                 VALUES (?, ?, ?, ?, ?, 'completed')`,
                [walletId, amountRupees, dbType, safeDesc, idempotencyKey]
            );

            await connection.commit();
            logInfo('wallet_transaction_completed', { userId, type: dbType });

            return res.json({
                success: true,
                message: 'Transaction completed',
                data: { new_balance: newBalance },
            });
        } catch (error) {
            await connection.rollback();
            logError('wallet_transaction_error', error, { userId });
            return res.status(500).json({ success: false, message: 'Server error' });
        } finally {
            connection.release();
        }
    });

    return app;
}

let app;
if (require.main === module) {
    const pool = createPoolFromEnv();
    initializeDatabase(pool);
    app = createApp(pool);
    const PORT = process.env.PORT || 5000;
    app.listen(PORT, '0.0.0.0', () => {
        logInfo('server_started', { port: PORT });
    });
} else if (process.env.NODE_ENV !== 'test') {
    const pool = createPoolFromEnv();
    initializeDatabase(pool);
    app = createApp(pool);
}

if (app) {
    module.exports = app;
    module.exports.createApp = createApp;
    module.exports.getJwtSecret = getJwtSecret;
} else {
    module.exports = { createApp, getJwtSecret };
}
