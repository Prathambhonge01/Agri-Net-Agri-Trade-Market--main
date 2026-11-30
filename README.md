# AgriNet — Digital Agricultural Marketplace

AgriNet is a full-stack digital marketplace connecting farmers directly with agricultural buyers. Built with **Flutter** (Web and Mobile) and a **Node.js / Express** REST API backed by **MySQL**, it supports crop listings, marketplace search/filtering, soil test booking, equipment rental booking, user Q&A advisory, and a transactional wallet ledger.

## Problem Statement

Smallholder farmers often rely on fragmented intermediaries with limited price transparency, while buyers struggle to source graded produce directly from verified farms. AgriNet provides a unified platform for direct discovery, quality-graded listings, farm service bookings, and transparent transaction tracking.

## Implemented Features

### Farmers
- **Farmer Dashboard:** Displays live wallet balance, active listing count, and order count with pull-to-refresh.
- **Crop Listings:** Create, view, update status (`active`, `sold`, `inactive`), and delete crop listings with ownership verification.
- **Soil Testing:** Book soil tests and view test history (`GET/POST /api/soil-tests`).
- **Equipment Rental:** Browse available equipment and book date ranges with server-side duration and pricing validation.
- **Quality Check (Prototype):** Client-side heuristic crop grade and price estimator with explicit prototype disclaimer.

### Buyers
- **Marketplace:** Live API-backed crop discovery with keyword search, category filtering, price sorting, and product detail modals.
- **Cart Preview:** Local cart selection counter (server-side checkout/order settlement is planned).

### Common
- **Authentication:** Phone + password registration and login with `bcrypt` password hashing and `HS256` JWT tokens.
- **Profile Management:** Role-specific farmer/buyer profile fields with server-side field allowlisting.
- **Wallet Ledger:** Atomic MySQL transactions with `FOR UPDATE` row locking, integer paise arithmetic, `Idempotency-Key` replay protection, and sandbox-only demo credits (`ALLOW_SANDBOX_WALLET=true`).

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for the full system diagram, security model, and database migration guide.

```text
Flutter App (Web / Mobile)  ──HTTPS/REST──▶  Express API (backend/server.js)  ──mysql2──▶  MySQL 8
```

## Technology Stack

| Layer | Technology |
| --- | --- |
| Frontend | Flutter 3.x (Dart >= 3.0), Provider, `http`, `shared_preferences`, `image_picker` |
| Backend | Node.js, Express.js, `bcrypt`, `jsonwebtoken`, `cors`, `dotenv` |
| Database | MySQL 8 (`mysql2/promise`) |
| Hosting | Vercel (Flutter Web), Railway (Express API + MySQL) |

## Local Installation

### Prerequisites
- Flutter SDK >= 3.0
- Node.js >= 20
- MySQL >= 8.0

### 1. Database Setup
1. Start MySQL and run [`backend/schema.sql`](backend/schema.sql).
2. For existing databases, apply [`backend/migrations/001_security_hardening.sql`](backend/migrations/001_security_hardening.sql).

### 2. Backend Setup
```bash
cd backend
cp .env.example .env
# Edit .env with your MySQL credentials and a strong >= 32-char JWT_SECRET
npm install
npm start
```

### 3. Frontend Setup
```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5000/api
```

## Environment Variables (`backend/.env`)

| Variable | Description | Example |
| --- | --- | --- |
| `PORT` | HTTP server port | `5000` |
| `DB_HOST` / `MYSQLHOST` | MySQL host | `127.0.0.1` |
| `DB_PORT` / `MYSQLPORT` | MySQL port | `3306` |
| `DB_USER` / `MYSQLUSER` | MySQL user | `root` |
| `DB_PASSWORD` / `MYSQLPASSWORD` | MySQL password | — |
| `DB_NAME` / `MYSQLDATABASE` | MySQL database name | `agrinet_db` |
| `DB_SSL` | Enable TLS (`true` / `false`) | `false` |
| `JWT_SECRET` | Strong secret (`>= 32` chars in production) | — |
| `CORS_ORIGIN` | Comma-separated allowed origins | `https://agrinet-web.vercel.app` |
| `ALLOW_SANDBOX_WALLET` | Enable `sandbox_credit` demo top-ups | `false` |

## API Reference

- `GET /api/test` — Health check
- `POST /api/register` — Register `farmer` or `buyer`
- `POST /api/login` — Authenticate and receive JWT
- `GET /api/profile`, `PUT /api/profile` — Fetch or update allowlisted profile fields
- `GET /api/marketplace` — Public crop listings (`category`, `search`, `min_price`, `max_price`, `quality`, `sort`, `limit`, `offset`)
- `POST /api/crop-listings`, `GET /api/farmer/listings`, `PUT /api/crop-listings/:id/status`, `DELETE /api/crop-listings/:id` — Farmer listing CRUD (owner-verified)
- `GET/POST /api/soil-tests`, `PUT /api/soil-tests/:id` (`admin` only)
- `GET /api/equipment`, `POST /api/equipment/book`, `GET /api/equipment/bookings`
- `GET/POST /api/questions`
- `GET /api/wallet`, `POST /api/wallet/transaction` (`debit`, or `sandbox_credit` when enabled)

## Testing

```bash
# Backend security, RBAC, IDOR, and wallet tests
cd backend && npm test

# Flutter static analysis and widget tests
flutter analyze
flutter test
```

## Deployment

- **Frontend (Vercel):** Configured in [`vercel.json`](vercel.json) to build Flutter Web with `API_BASE_URL` pointing to the backend.
- **Backend (Railway):** Configured with [`Dockerfile`](Dockerfile) and [`backend/schema.sql`](backend/schema.sql) auto-initialization.

## Known Limitations

- **Quality Check:** Uses client-side heuristic rules rather than a trained ML model.
- **Order Checkout:** Cart UI is a local preview; end-to-end order placement and real-money payment gateway settlement are not yet implemented.
- **Admin Portal:** Administrative endpoints (such as `PUT /api/soil-tests/:id`) are locked to the `admin` role until an admin interface is built.

## License

MIT License — see [LICENSE](LICENSE).
