# Security Policy

## Supported Versions

| Version | Supported |
| --- | --- |
| `main` / `security/agrinet-hardening` | Yes |

## Reporting a Vulnerability

If you discover a security vulnerability in AgriNet, please do **not** open a public GitHub issue.
Instead, contact the maintainer directly via GitHub Security Advisories or email (`prathambhonge3@gmail.com`) with:
- A clear description of the vulnerability and potential impact
- Steps to reproduce or a minimal proof of concept
- Affected endpoints or files

## Implemented Security Controls

- **Authentication:** Passwords hashed with `bcrypt`; JWTs signed and verified using `HS256` with explicit expiration (`7d`) and mandatory strong `JWT_SECRET` (`>= 32` chars) in production.
- **Authorization & IDOR Prevention:** Role-based middleware (`farmer`, `buyer`, `admin`) and ownership joins on crop listing updates/deletions. Privileged soil-test result updates are restricted to `admin`.
- **Wallet Integrity:** Integer minor-unit (paise) arithmetic, MySQL row-level locking (`SELECT ... FOR UPDATE`), `Idempotency-Key` replay protection, strict amount validation, and sandbox-only demo credits (`ALLOW_SANDBOX_WALLET=true`).
- **Transport & API Hardening:** Security headers (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `HSTS` in production), `100kb` JSON body limit, in-memory rate limiting, and sanitized JSON logging that redacts credentials and PII.

## Historical Log Investigation & Credential Rotation

Earlier versions logged `req.body` on `/api/register` and `/api/login`. If the backend ran in a hosted environment (such as Railway) prior to this hardening:
1. Review historical deployment logs through the authorized Railway dashboard (`Logs` → filter for `Register API Called` / `Login API Called`) to determine whether any real user accounts registered or logged in during that window.
2. Rotate `JWT_SECRET`, `MYSQLPASSWORD`, and any affected user passwords immediately.
3. Never delete or alter production logs outside your organization's incident-response policy.

