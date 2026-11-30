# AgriNet System Architecture

## Overview

AgriNet is a two-tier web and mobile marketplace connecting farmers and agricultural buyers:

```
┌───────────────────────────┐   HTTPS / REST (JSON)   ┌───────────────────────────────┐
│   Flutter Client          │ ◄─────────────────────► │   Node.js / Express API       │
│   (Web / Android / iOS)   │                         │   (backend/server.js)         │
│                           │                         │                               │
│ • Provider (AuthProvider) │                         │ • JWT Auth (HS256)            │
│ • ApiService (http)       │                         │ • RBAC & Ownership Checks     │
│ • Responsive Material 3   │                         │ • Rate Limiter & Headers      │
└───────────────────────────┘                         └──────────────┬────────────────┘
                                                                     │ mysql2/promise
                                                      ┌──────────────▼────────────────┐
                                                      │   MySQL 8 Database            │
                                                      │                               │
                                                      │ • users, farmers, buyers      │
                                                      │ • crop_listings, soil_tests   │
                                                      │ • equipment, bookings         │
                                                      │ • wallets, transactions       │
                                                      └───────────────────────────────┘
```

## Authentication & Authorization

- **Registration & Login:** Passwords are salted and hashed with `bcrypt` (cost 10). JWT tokens are signed with `HS256` (`expiresIn: '7d'`). Production startup refuses missing or weak `JWT_SECRET` values.
- **Role-Based Access Control:** `requireRole('farmer')`, `requireRole('buyer')`, and `requireRole('admin')` enforce route-level permissions.
- **IDOR Prevention:** `PUT /api/crop-listings/:id/status` and `DELETE /api/crop-listings/:id` join `crop_listings` with `farmers` on `f.user_id = req.userId`.

## Wallet & Ledger Design

- Balances are stored as `DECIMAL(15,2)` in `wallets` and calculated in integer paise (`Math.round(amount * 100)`) in Node.js to avoid floating-point drift.
- `POST /api/wallet/transaction` wraps `SELECT ... FOR UPDATE`, balance update, and `transactions` insert in a MySQL transaction with automatic rollback on failure.
- `transactions.idempotency_key` (`UNIQUE`) prevents duplicate replay execution when `Idempotency-Key` is supplied.
- Real-money `credit` is disabled until a verified payment gateway is integrated; demo credits require `type: 'sandbox_credit'` and `ALLOW_SANDBOX_WALLET=true`.

## Database Migrations

- Base schema: [`backend/schema.sql`](backend/schema.sql)
- Additive hardening migration: [`backend/migrations/001_security_hardening.sql`](backend/migrations/001_security_hardening.sql) (includes rollback SQL comments).

## Known Prototype / Heuristic Components

- **Crop Quality Check** ([`lib/screens/quality_check_screen.dart`](lib/screens/quality_check_screen.dart)): Uses client-side heuristic rules for grade and price estimation. No trained ML model is deployed yet.
- **Cart & Order Checkout:** `BuyerDashboard` supports live marketplace browsing, search, category/sort filtering, and a local cart preview; full server-side order placement and payment settlement are not yet implemented.

