-- V2__fix_missing_triggers_and_constraints.sql
-- Fixes from schema review:
--  1. Add missing updated_at triggers (rule_versions, alerts, ai_generated_rules,
--     integration_sync_logs, audit_logs, encounters)
--  2. Bump users.password_hash to VARCHAR(500) for Argon2id safety margin
--  3. Add version column to alerts for optimistic locking (snooze race condition)
--  4. Rename audit_logs partition comment to a proper NOTE (partition deferred to V3)

-- ============================================================
-- 1. Add missing updated_at columns where absent
-- ============================================================

-- encounters already has updated_at — just needs the trigger
ALTER TABLE encounters ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

-- alerts needs updated_at column
ALTER TABLE alerts ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

-- integration_sync_logs needs updated_at column
ALTER TABLE integration_sync_logs ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

-- audit_logs needs updated_at column
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

-- ============================================================
-- 2. Bump password_hash column width for Argon2id compatibility
-- ============================================================

ALTER TABLE users ALTER COLUMN password_hash TYPE VARCHAR(500);

-- ============================================================
-- 3. Add version column to alerts for optimistic locking
--    Prevents race condition when two users snooze the same alert concurrently
-- ============================================================

ALTER TABLE alerts ADD COLUMN IF NOT EXISTS version INTEGER NOT NULL DEFAULT 0;

-- ============================================================
-- 4. Add missing updated_at triggers
-- ============================================================

-- Note: update_updated_at() function already created in V1

CREATE TRIGGER trg_encounters_updated_at
    BEFORE UPDATE ON encounters
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_rule_versions_updated_at
    BEFORE UPDATE ON rule_versions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_alerts_updated_at
    BEFORE UPDATE ON alerts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_ai_generated_rules_updated_at
    BEFORE UPDATE ON ai_generated_rules
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_integration_sync_logs_updated_at
    BEFORE UPDATE ON integration_sync_logs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_audit_logs_updated_at
    BEFORE UPDATE ON audit_logs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();
