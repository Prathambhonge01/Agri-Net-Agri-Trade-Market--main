-- Migration 001: Security hardening (idempotency keys & query indexes)
-- Safe, additive migration. Never run destructive migrations against production without backup.

ALTER TABLE transactions
    ADD COLUMN IF NOT EXISTS idempotency_key VARCHAR(128) NULL,
    ADD UNIQUE INDEX IF NOT EXISTS uq_transactions_idempotency_key (idempotency_key);

CREATE INDEX IF NOT EXISTS idx_crop_listings_status_expiry ON crop_listings (status, expiry_date);
CREATE INDEX IF NOT EXISTS idx_crop_listings_farmer ON crop_listings (farmer_id);
CREATE INDEX IF NOT EXISTS idx_soil_tests_farmer ON soil_tests (farmer_id);
CREATE INDEX IF NOT EXISTS idx_equipment_bookings_farmer ON equipment_bookings (farmer_id);
CREATE INDEX IF NOT EXISTS idx_user_questions_user ON user_questions (user_id);

-- Rollback instructions:
-- ALTER TABLE transactions DROP INDEX uq_transactions_idempotency_key, DROP COLUMN idempotency_key;
-- DROP INDEX idx_crop_listings_status_expiry ON crop_listings;
-- DROP INDEX idx_crop_listings_farmer ON crop_listings;
-- DROP INDEX idx_soil_tests_farmer ON soil_tests;
-- DROP INDEX idx_equipment_bookings_farmer ON equipment_bookings;
-- DROP INDEX idx_user_questions_user ON user_questions;

