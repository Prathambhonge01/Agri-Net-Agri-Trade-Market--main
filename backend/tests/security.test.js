process.env.NODE_ENV = 'test';
process.env.JWT_SECRET = 'test_secret_key_for_agrinet_unit_tests_32chars';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcrypt');

const { createApp, getJwtSecret } = require('../server');
const { sanitizeLogMeta, toValidPaise, paiseToRupees } = require('../middleware/security');

function createMockPool() {
    const state = {
        users: [],
        farmers: [],
        buyers: [],
        listings: [
            {
                id: 10,
                farmer_id: 1,
                crop_type: 'Wheat',
                variety: 'Sharbati',
                quantity: 100,
                unit: 'kg',
                price: 25,
                quality_grade: 'A',
                images: '[]',
                status: 'active',
                expiry_date: new Date(Date.now() + 86400000),
            },
        ],
        wallets: new Map([[1, { id: 100, user_id: 1, balance: 500.00 }]]),
        transactions: [],
        nextId: 200,
        failNextTxInsert: false,
        lock: Promise.resolve(),
    };

    async function runQuery(sql, params = []) {
        const q = sql.replace(/\s+/g, ' ').trim();

        if (q.startsWith('SELECT id FROM users WHERE phone = ?')) {
            return [state.users.filter((u) => u.phone === params[0])];
        }
        if (q.startsWith('SELECT id, full_name, phone, email, password_hash, role FROM users WHERE phone = ?')) {
            return [state.users.filter((u) => u.phone === params[0])];
        }
        if (q.startsWith('INSERT INTO users')) {
            const id = ++state.nextId;
            state.users.push({
                id,
                full_name: params[0],
                phone: params[1],
                email: params[2],
                password_hash: params[3],
                role: params[4],
            });
            return [{ insertId: id }];
        }
        if (q.startsWith('INSERT INTO farmers')) {
            const id = ++state.nextId;
            state.farmers.push({ id, user_id: params[0] });
            return [{ insertId: id }];
        }
        if (q.startsWith('INSERT INTO buyers')) {
            const id = ++state.nextId;
            state.buyers.push({ id, user_id: params[0] });
            return [{ insertId: id }];
        }
        if (q.startsWith('UPDATE users SET last_login')) {
            return [{ affectedRows: 1 }];
        }
        if (q.startsWith('SELECT * FROM farmers WHERE user_id = ?')) {
            return [state.farmers.filter((f) => f.user_id === params[0])];
        }
        if (q.startsWith('SELECT * FROM buyers WHERE user_id = ?')) {
            return [state.buyers.filter((b) => b.user_id === params[0])];
        }
        if (q.startsWith('SELECT id FROM farmers WHERE user_id = ?')) {
            return [state.farmers.filter((f) => f.user_id === params[0])];
        }
        if (q.startsWith('UPDATE soil_tests')) {
            return [{ affectedRows: 1 }];
        }
        if (q.startsWith('UPDATE crop_listings cl JOIN farmers f')) {
            const [status, listingId, userId] = params;
            const farmer = state.farmers.find((f) => f.user_id === userId);
            const listing = state.listings.find((l) => l.id === listingId);
            if (!farmer || !listing || listing.farmer_id !== farmer.id) {
                return [{ affectedRows: 0 }];
            }
            listing.status = status;
            return [{ affectedRows: 1 }];
        }
        if (q.startsWith('DELETE cl FROM crop_listings cl JOIN farmers f')) {
            const [listingId, userId] = params;
            const farmer = state.farmers.find((f) => f.user_id === userId);
            const idx = state.listings.findIndex((l) => l.id === listingId && farmer && l.farmer_id === farmer.id);
            if (idx === -1) return [{ affectedRows: 0 }];
            state.listings.splice(idx, 1);
            return [{ affectedRows: 1 }];
        }
        if (q.startsWith('SELECT cl.*, u.full_name as farmer_name')) {
            return [state.listings.map((l) => ({ ...l, farmer_name: 'Ram Singh', city: 'Pune', state: 'MH', rating: 4.8 }))];
        }
        if (q.startsWith('SELECT price_per_day, is_available FROM equipment')) {
            return [[{ price_per_day: 1200, is_available: 1 }]];
        }
        if (q.startsWith('SELECT id, balance FROM wallets WHERE user_id = ?')) {
            const w = state.wallets.get(params[0]);
            return [w ? [{ ...w }] : []];
        }
        if (q.startsWith('INSERT INTO wallets')) {
            const id = ++state.nextId;
            state.wallets.set(params[0], { id, user_id: params[0], balance: 0 });
            return [{ insertId: id }];
        }
        if (q.startsWith('SELECT * FROM transactions WHERE wallet_id = ?')) {
            return [state.transactions.filter((t) => t.wallet_id === params[0])];
        }
        if (q.startsWith('SELECT id, amount, type, status FROM transactions WHERE idempotency_key = ?')) {
            return [state.transactions.filter((t) => t.idempotency_key === params[0] && t.wallet_id === params[1])];
        }
        if (q.startsWith('UPDATE wallets SET balance = ?')) {
            const [newBalance, walletId] = params;
            for (const w of state.wallets.values()) {
                if (w.id === walletId) w.balance = newBalance;
            }
            return [{ affectedRows: 1 }];
        }
        if (q.startsWith('INSERT INTO transactions')) {
            if (state.failNextTxInsert) {
                state.failNextTxInsert = false;
                throw new Error('Simulated DB failure');
            }
            state.transactions.push({
                id: ++state.nextId,
                wallet_id: params[0],
                amount: params[1],
                type: params[2],
                description: params[3],
                idempotency_key: params[4],
                status: 'completed',
            });
            return [{ insertId: state.nextId }];
        }
        return [[]];
    }

    return {
        state,
        query: runQuery,
        async getConnection() {
            let snapshot = null;
            let releaseLock = null;
            return {
                async beginTransaction() {
                    const prev = state.lock;
                    let unlock;
                    state.lock = new Promise((r) => { unlock = r; });
                    await prev;
                    releaseLock = unlock;
                    snapshot = new Map(
                        Array.from(state.wallets.entries()).map(([k, v]) => [k, { ...v }])
                    );
                },
                query: runQuery,
                async commit() {
                    snapshot = null;
                    if (releaseLock) { releaseLock(); releaseLock = null; }
                },
                async rollback() {
                    if (snapshot) {
                        state.wallets = snapshot;
                        snapshot = null;
                    }
                    if (releaseLock) { releaseLock(); releaseLock = null; }
                },
                release() {
                    if (releaseLock) { releaseLock(); releaseLock = null; }
                },
            };
        },
    };
}

async function request(server, method, path, body = null, headers = {}) {
    const addr = server.address();
    const payload = body !== null ? JSON.stringify(body) : null;
    return new Promise((resolve, reject) => {
        const req = http.request(
            {
                hostname: '127.0.0.1',
                port: addr.port,
                path,
                method,
                headers: {
                    ...(payload ? { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(payload) } : {}),
                    ...headers,
                },
            },
            (res) => {
                let raw = '';
                res.on('data', (chunk) => { raw += chunk; });
                res.on('end', () => {
                    try {
                        resolve({ status: res.statusCode, headers: res.headers, body: JSON.parse(raw) });
                    } catch {
                        resolve({ status: res.statusCode, headers: res.headers, body: raw });
                    }
                });
            }
        );
        req.on('error', reject);
        if (payload) req.write(payload);
        req.end();
    });
}

test('Log sanitizer redacts sensitive credentials and PII', () => {
    const out = sanitizeLogMeta({
        userId: 1,
        password: 'supersecretpassword',
        token: 'jwt.token.here',
        phone: '9876543210',
        nested: { bank_account_number: '1234567890' },
    });
    assert.equal(out.userId, 1);
    assert.equal(out.password, '[REDACTED]');
    assert.equal(out.token, '[REDACTED]');
    assert.equal(out.phone, '[REDACTED]');
    assert.equal(out.nested.bank_account_number, '[REDACTED]');
});

test('Currency paise helper prevents negative, zero, non-finite, and precision errors', () => {
    assert.equal(toValidPaise(-50), null);
    assert.equal(toValidPaise(0), null);
    assert.equal(toValidPaise(Infinity), null);
    assert.equal(toValidPaise(100001), null);
    assert.equal(toValidPaise(10.123), null);
    assert.equal(toValidPaise(0.1), 10);
    assert.equal(toValidPaise(0.2), 20);
    assert.equal(paiseToRupees(10 + 20), 0.3);
});

test('Production config refuses missing or weak JWT_SECRET', () => {
    const prevEnv = process.env.NODE_ENV;
    const prevSecret = process.env.JWT_SECRET;
    try {
        process.env.NODE_ENV = 'production';
        process.env.JWT_SECRET = 'your_jwt_secret_key_here';
        assert.throws(() => getJwtSecret(), /FATAL/);
        process.env.JWT_SECRET = 'short';
        assert.throws(() => getJwtSecret(), /FATAL/);
        process.env.JWT_SECRET = 'a'.repeat(32);
        assert.equal(getJwtSecret(), 'a'.repeat(32));
    } finally {
        process.env.NODE_ENV = prevEnv;
        process.env.JWT_SECRET = prevSecret;
    }
});

test('API security, RBAC, IDOR, and Wallet suite', async (t) => {
    const pool = createMockPool();
    pool.state.farmers.push({ id: 1, user_id: 1 });
    pool.state.farmers.push({ id: 2, user_id: 2 });
    pool.state.users.push({
        id: 1,
        full_name: 'Farmer One',
        phone: '9999999991',
        email: 'f1@example.com',
        password_hash: await bcrypt.hash('secret123', 10),
        role: 'farmer',
    });

    const app = createApp(pool);
    const server = await new Promise((resolve) => {
        const s = app.listen(0, '127.0.0.1', () => resolve(s));
    });
    t.after(() => server.close());

    const farmer1Token = jwt.sign({ id: 1, role: 'farmer' }, process.env.JWT_SECRET, { algorithm: 'HS256', expiresIn: '1h' });
    const farmer2Token = jwt.sign({ id: 2, role: 'farmer' }, process.env.JWT_SECRET, { algorithm: 'HS256', expiresIn: '1h' });
    const buyerToken = jwt.sign({ id: 3, role: 'buyer' }, process.env.JWT_SECRET, { algorithm: 'HS256', expiresIn: '1h' });
    const expiredToken = jwt.sign({ id: 1, role: 'farmer' }, process.env.JWT_SECRET, { algorithm: 'HS256', expiresIn: '-10s' });

    await t.test('Security headers and invalid/expired JWT rejection', async () => {
        const res = await request(server, 'GET', '/api/profile');
        assert.equal(res.status, 401);
        assert.equal(res.headers['x-content-type-options'], 'nosniff');
        assert.equal(res.headers['x-frame-options'], 'DENY');

        const expRes = await request(server, 'GET', '/api/profile', null, { Authorization: `Bearer ${expiredToken}` });
        assert.equal(expRes.status, 403);

        const badRes = await request(server, 'GET', '/api/profile', null, { Authorization: 'Bearer invalid.jwt.token' });
        assert.equal(badRes.status, 403);
    });

    await t.test('Registration validation and login error uniformity', async () => {
        const badRole = await request(server, 'POST', '/api/register', {
            full_name: 'Test User',
            phone: '9876543210',
            password: 'password123',
            role: 'admin',
        });
        assert.equal(badRole.status, 400);

        const badLogin = await request(server, 'POST', '/api/login', {
            phone: '9999999991',
            password: 'wrongpassword',
        });
        assert.equal(badLogin.status, 401);
    });

    await t.test('RBAC & IDOR: buyer blocked from farmer routes, non-owner blocked from listing status/delete, non-admin blocked from soil-tests PUT', async () => {
        const buyerListing = await request(server, 'POST', '/api/crop-listings', {
            crop_type: 'Wheat',
            quantity: 10,
            price: 30,
        }, { Authorization: `Bearer ${buyerToken}` });
        assert.equal(buyerListing.status, 403);

        const idorStatus = await request(server, 'PUT', '/api/crop-listings/10/status', {
            status: 'sold',
        }, { Authorization: `Bearer ${farmer2Token}` });
        assert.equal(idorStatus.status, 404);

        const idorDelete = await request(server, 'DELETE', '/api/crop-listings/10', null, {
            Authorization: `Bearer ${farmer2Token}`,
        });
        assert.equal(idorDelete.status, 404);

        const soilUpdate = await request(server, 'PUT', '/api/soil-tests/1', {
            ph_level: 6.5,
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(soilUpdate.status, 403);
    });

    await t.test('Equipment booking rejects invalid dates', async () => {
        const badDate = await request(server, 'POST', '/api/equipment/book', {
            equipment_id: 1,
            start_date: '2026-12-10',
            end_date: '2026-12-05',
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(badDate.status, 400);
    });

    await t.test('Wallet security: negative/zero/excessive/credit/insufficient/idempotency/concurrency/rollback', async () => {
        const neg = await request(server, 'POST', '/api/wallet/transaction', {
            amount: -100,
            type: 'debit',
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(neg.status, 400);

        const credit = await request(server, 'POST', '/api/wallet/transaction', {
            amount: 100,
            type: 'credit',
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(credit.status, 400);

        const excessive = await request(server, 'POST', '/api/wallet/transaction', {
            amount: 500000,
            type: 'debit',
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(excessive.status, 400);

        const over = await request(server, 'POST', '/api/wallet/transaction', {
            amount: 999,
            type: 'debit',
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(over.status, 400);

        // Idempotent debit
        const d1 = await request(server, 'POST', '/api/wallet/transaction', {
            amount: 100.10,
            type: 'debit',
            description: 'Seeds',
        }, { Authorization: `Bearer ${farmer1Token}`, 'Idempotency-Key': 'key-1' });
        assert.equal(d1.status, 200);
        assert.equal(d1.body.data.new_balance, 399.9);

        const d1Replay = await request(server, 'POST', '/api/wallet/transaction', {
            amount: 100.10,
            type: 'debit',
            description: 'Seeds',
        }, { Authorization: `Bearer ${farmer1Token}`, 'Idempotency-Key': 'key-1' });
        assert.equal(d1Replay.status, 200);
        assert.equal(d1Replay.body.idempotent, true);
        assert.equal(d1Replay.body.data.new_balance, 399.9);

        // Concurrent debits: balance is 399.90, two parallel 250 debits -> only 1 succeeds
        const [c1, c2] = await Promise.all([
            request(server, 'POST', '/api/wallet/transaction', { amount: 250, type: 'debit' }, { Authorization: `Bearer ${farmer1Token}` }),
            request(server, 'POST', '/api/wallet/transaction', { amount: 250, type: 'debit' }, { Authorization: `Bearer ${farmer1Token}` }),
        ]);
        const statuses = [c1.status, c2.status].sort();
        assert.deepEqual(statuses, [200, 400]);

        // Rollback on DB failure
        pool.state.failNextTxInsert = true;
        const failRes = await request(server, 'POST', '/api/wallet/transaction', {
            amount: 50,
            type: 'debit',
        }, { Authorization: `Bearer ${farmer1Token}` });
        assert.equal(failRes.status, 500);
        assert.equal(pool.state.wallets.get(1).balance, 149.9);
    });

    await t.test('Marketplace validates price filters and returns listings', async () => {
        const badPrice = await request(server, 'GET', '/api/marketplace?min_price=-5');
        assert.equal(badPrice.status, 400);

        const ok = await request(server, 'GET', '/api/marketplace?search=Wheat');
        assert.equal(ok.status, 200);
        assert.equal(ok.body.data.length, 1);
    });
});

