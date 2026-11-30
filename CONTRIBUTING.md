# Contributing to AgriNet

Thank you for your interest in improving AgriNet.

## Development Workflow

1. Fork the repository and create a feature branch from `main` (for example: `feat/order-tracking` or `fix/listing-validation`).
2. Never commit `.env`, `backend/.env`, keystores, or personal data.
3. Follow the existing Flutter and Node.js code style.
4. Run all local checks before opening a pull request:
   - Flutter: `flutter analyze` and `flutter test`
   - Backend: `cd backend && npm test && npm audit`
5. Keep documentation (`README.md`, `ARCHITECTURE.md`, `CHANGELOG.md`) accurate—do not advertise unimplemented features.

## Pull Request Checklist

- [ ] All Flutter and Node.js tests pass
- [ ] No secrets or credentials in diffs
- [ ] Input validation and authorization checks included for any new API routes
- [ ] `CHANGELOG.md` updated for user-facing changes

