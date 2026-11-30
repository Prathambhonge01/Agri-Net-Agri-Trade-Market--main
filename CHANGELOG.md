# Changelog

All notable changes to this project are documented in this file.

## [1.1.0] - 2026-11-30

### Security
- Removed plaintext password and PII logging from `/api/register`, `/api/login`, and Flutter auth flows; added structured `sanitizeLogMeta` logger.
- Enforced strong `JWT_SECRET` validation in production and explicit `HS256` algorithm verification.
- Fixed IDOR vulnerabilities on `PUT /api/crop-listings/:id/status`, `DELETE /api/crop-listings/:id`, and restricted `PUT /api/soil-tests/:id` to `admin`.
- Hardened `/api/wallet/transaction` with MySQL transactions, `FOR UPDATE` row locking, integer paise arithmetic, `Idempotency-Key` deduplication, strict amount bounds, and sandbox-only credits.
- Added HTTP security headers, `100kb` JSON payload limit, rate limiting, and explicit CORS allowlist support.
- Updated backend dependencies via `npm audit fix` (resolving 5 of 7 advisories; `tar` via `@mapbox/node-pre-gyp` in `bcrypt` remains install-time only).

### Added
- Backend security, RBAC, IDOR, and wallet test suite (`backend/tests/security.test.js`).
- Meaningful Flutter widget tests (`test/widget_test.dart`).
- Live marketplace loading, search, category filtering, sorting, and detail view in `BuyerDashboard`.
- Live wallet balance and listing count fetching in `FarmerDashboard`.
- Prototype/heuristic assessment disclaimer in `QualityCheckScreen`.
- `ARCHITECTURE.md`, `SECURITY.md`, `CONTRIBUTING.md`, `LICENSE` (MIT), and GitHub Actions CI + Dependabot.

### Removed
- Stale `analyze.txt`, unused `lib/core/services/`, and unused `dio` dependency.

## [1.0.0] - 2026-11-30

### Added
- Initial AgriNet Flutter (Web/Mobile) and Node.js/Express + MySQL marketplace implementation.
- Vercel frontend and Railway backend + MySQL deployment configuration.

