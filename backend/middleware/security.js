/**
 * Security middleware, sanitized logging, and currency arithmetic helpers.
 */

const REDACTED_KEYS = new Set([
    'password',
    'password_hash',
    'token',
    'authorization',
    'jwt_secret',
    'db_password',
    'mysqlpassword',
    'phone',
    'email',
    'address',
    'bank_account_number',
    'bank_ifsc',
    'upi_id',
    'gst_number',
]);

/**
 * Redacts sensitive fields from metadata objects before logging.
 */
function sanitizeLogMeta(meta) {
    if (!meta || typeof meta !== 'object') return meta;
    if (Array.isArray(meta)) return meta.map(sanitizeLogMeta);
    const out = {};
    for (const [key, value] of Object.entries(meta)) {
        if (REDACTED_KEYS.has(key.toLowerCase())) {
            out[key] = '[REDACTED]';
        } else if (value && typeof value === 'object') {
            out[key] = sanitizeLogMeta(value);
        } else {
            out[key] = value;
        }
    }
    return out;
}

function logInfo(event, meta = {}) {
    console.log(JSON.stringify({
        level: 'info',
        timestamp: new Date().toISOString(),
        event,
        ...sanitizeLogMeta(meta),
    }));
}

function logError(event, error, meta = {}) {
    console.error(JSON.stringify({
        level: 'error',
        timestamp: new Date().toISOString(),
        event,
        errorCode: error?.code || undefined,
        message: error?.message || String(error),
        ...sanitizeLogMeta(meta),
    }));
}

/**
 * Sets standard HTTP security headers without external dependencies.
 */
function securityHeaders(req, res, next) {
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('X-Frame-Options', 'DENY');
    res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
    res.setHeader('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
    res.setHeader('X-XSS-Protection', '0');
    if (process.env.NODE_ENV === 'production') {
        res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
    }
    next();
}

/**
 * Lightweight sliding-window in-memory rate limiter.
 */
function createRateLimiter({ windowMs, maxRequests, message }) {
    const hits = new Map();

    const timer = setInterval(() => {
        const now = Date.now();
        for (const [key, entry] of hits.entries()) {
            if (entry.resetAt <= now) {
                hits.delete(key);
            }
        }
    }, Math.max(windowMs, 60000));
    if (typeof timer.unref === 'function') timer.unref();

    return (req, res, next) => {
        if (process.env.NODE_ENV === 'test') return next();
        const key = req.ip || req.headers['x-forwarded-for'] || 'unknown';
        const now = Date.now();
        let entry = hits.get(key);
        if (!entry || entry.resetAt <= now) {
            entry = { count: 0, resetAt: now + windowMs };
            hits.set(key, entry);
        }
        entry.count += 1;
        res.setHeader('X-RateLimit-Limit', String(maxRequests));
        res.setHeader('X-RateLimit-Remaining', String(Math.max(0, maxRequests - entry.count)));
        if (entry.count > maxRequests) {
            return res.status(429).json({
                success: false,
                message: message || 'Too many requests, please try again later',
            });
        }
        return next();
    };
}

/**
 * Converts a decimal currency amount to integer paise (minor units).
 * Returns null if invalid, <= 0, non-finite, > maxAmount, or > 2 decimal places.
 */
function toValidPaise(amount, maxAmount = 100000) {
    const num = typeof amount === 'string' ? Number(amount.trim()) : amount;
    if (typeof num !== 'number' || !Number.isFinite(num) || num <= 0 || num > maxAmount) {
        return null;
    }
    const paise = Math.round(num * 100);
    if (Math.abs(num * 100 - paise) > 1e-6) {
        return null;
    }
    return paise > 0 ? paise : null;
}

function paiseToRupees(paise) {
    return Number((paise / 100).toFixed(2));
}

module.exports = {
    sanitizeLogMeta,
    logInfo,
    logError,
    securityHeaders,
    createRateLimiter,
    toValidPaise,
    paiseToRupees,
};

