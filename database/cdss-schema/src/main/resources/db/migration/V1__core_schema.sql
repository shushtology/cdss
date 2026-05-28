-- V1__core_schema.sql
-- CDSS Core Database Schema
-- PostgreSQL + Flyway migrations

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- ENUMS
-- ============================================================

CREATE TYPE user_status AS ENUM ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING');
CREATE TYPE alert_severity AS ENUM ('CRITICAL', 'WARNING', 'INFO');
CREATE TYPE alert_status AS ENUM ('TRIGGERED', 'ACKNOWLEDGED', 'SNOOZED', 'DISMISSED', 'RESOLVED');
CREATE TYPE rule_status AS ENUM ('DRAFT', 'REVIEW', 'ACTIVE', 'ARCHIVED');
CREATE TYPE rule_severity AS ENUM ('CRITICAL', 'WARNING', 'INFO');
CREATE TYPE encounter_type AS ENUM ('INPATIENT', 'OUTPATIENT', 'EMERGENCY', 'TELEMEDICINE');
CREATE TYPE encounter_status AS ENUM ('IN_PROGRESS', 'COMPLETED', 'CANCELLED');
CREATE TYPE drug_interaction_severity AS ENUM ('CONTRAINDICATED', 'SEVERE', 'MODERATE', 'MINOR');

-- ============================================================
-- USERS & AUTH
-- ============================================================

CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username        VARCHAR(50)  NOT NULL UNIQUE,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    first_name      VARCHAR(100),
    last_name       VARCHAR(100),
    status          user_status  NOT NULL DEFAULT 'PENDING',
    last_login_at   TIMESTAMPTZ,
    failed_logins   INTEGER      NOT NULL DEFAULT 0,
    locked_until    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    created_by      UUID REFERENCES users(id),
    CONSTRAINT users_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT users_locked CHECK (
        locked_until IS NULL OR locked_until > NOW() OR failed_logins = 0
    )
);

CREATE TABLE roles (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name        VARCHAR(50)  NOT NULL UNIQUE,
    description TEXT,
    permissions JSONB        NOT NULL DEFAULT '[]',
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Seed 5 CDSS roles
INSERT INTO roles (name, description, permissions) VALUES
('DOCTOR',        'Clinical doctor — can view patients, order diagnostics, receive alerts',   '["patients:read","patients:write","encounters:create","diagnostics:order","alerts:read","alerts:acknowledge"]'),
('NURSE',        'Nurse — patient monitoring, vitals entry, alert acknowledgment',             '["patients:read","observations:write","alerts:read","alerts:acknowledge"]'),
('PHARMACIST',   'Pharmacist — drug interaction checks, medication review, formulary lookup', '["patients:read","drugs:read","interactions:check","formulary:read"]'),
('CLINICAL_ADMIN','Clinical administrator — rule management, all patient access',             '["patients:read","patients:write","rules:read","rules:write","rules:publish","users:read","alerts:manage"]'),
('SYSTEM_ADMIN',  'System administrator — user management, audit logs, system config',       '["users:read","users:write","audit:read","system:config","rules:read","rules:write"]');

CREATE TABLE user_roles (
    user_id  UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id  UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    assigned_by UUID REFERENCES users(id),
    PRIMARY KEY (user_id, role_id)
);

CREATE TABLE user_sessions (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash      VARCHAR(255) NOT NULL UNIQUE,
    refresh_token   VARCHAR(255) UNIQUE,
    expires_at      TIMESTAMPTZ NOT NULL,
    refresh_expires_at TIMESTAMPTZ,
    ip_address      INET,
    user_agent      TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    revoked_at      TIMESTAMPTZ
);

CREATE INDEX idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX idx_user_sessions_token_hash ON user_sessions(token_hash);

-- ============================================================
-- PATIENTS
-- ============================================================

CREATE TABLE patients (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    mrn               VARCHAR(50)  NOT NULL UNIQUE,  -- Medical Record Number
    first_name        VARCHAR(100) NOT NULL,
    last_name         VARCHAR(100) NOT NULL,
    date_of_birth     DATE         NOT NULL,
    gender            VARCHAR(20),
    blood_type        VARCHAR(10),
    phone             VARCHAR(30),
    email             VARCHAR(255),
    address_line1     VARCHAR(255),
    address_city      VARCHAR(100),
    address_state     VARCHAR(100),
    address_pincode   VARCHAR(20),
    emergency_contact_name  VARCHAR(200),
    emergency_contact_phone VARCHAR(30),
    emergency_contact_relation VARCHAR(50),
    allergies         JSONB        NOT NULL DEFAULT '[]',  -- [{ "allergen": "...", "reaction": "...", "severity": "..." }]
    comorbidities    JSONB        NOT NULL DEFAULT '[]',  -- [{ "condition": "...", "diagnosed_at": "...", "status": "..." }]
    consent_given     BOOLEAN      NOT NULL DEFAULT FALSE,
    consent_date      DATE,
    created_at        TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    created_by        UUID REFERENCES users(id)
);

CREATE INDEX idx_patients_mrn ON patients(mrn);
CREATE INDEX idx_patients_name ON patients(last_name, first_name);

-- ============================================================
-- ENCOUNTERS & OBSERVATIONS
-- ============================================================

CREATE TABLE encounters (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    patient_id      UUID         NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
    encounter_type  encounter_type NOT NULL,
    status          encounter_status NOT NULL DEFAULT 'IN_PROGRESS',
    chief_complaint TEXT,
    diagnosis       JSONB        NOT NULL DEFAULT '[]',  -- [{ "code": "ICD10", "description": "...", "primary": true }]
    notes           TEXT,
    started_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    ended_at        TIMESTAMPTZ,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    created_by      UUID REFERENCES users(id)
);

CREATE INDEX idx_encounters_patient_id ON encounters(patient_id);
CREATE INDEX idx_encounters_started_at ON encounters(started_at);

CREATE TABLE observations (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    encounter_id  UUID NOT NULL REFERENCES encounters(id) ON DELETE CASCADE,
    patient_id    UUID NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
    type          VARCHAR(50) NOT NULL,  -- 'VITAL', 'LAB', 'CLINICAL_NOTE', 'PRESCRIPTION'
    code          VARCHAR(50),           -- LOINC / local code
    label         VARCHAR(200) NOT NULL,
    value_text    TEXT,
    value_numeric DECIMAL(18,6),
    value_unit    VARCHAR(30),
    ref_range_low DECIMAL(18,6),
    ref_range_high DECIMAL(18,6),
    is_abnormal   BOOLEAN      NOT NULL DEFAULT FALSE,
    recorded_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    recorded_by   UUID REFERENCES users(id)
);

CREATE INDEX idx_observations_encounter_id ON observations(encounter_id);
CREATE INDEX idx_observations_patient_id ON observations(patient_id);
CREATE INDEX idx_observations_type ON observations(type);
CREATE INDEX idx_observations_recorded_at ON observations(recorded_at);

-- ============================================================
-- MEDICATIONS
-- ============================================================

CREATE TABLE medications (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    patient_id      UUID         NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
    encounter_id    UUID         REFERENCES encounters(id),
    rxcui           VARCHAR(20),        -- RxNorm Concept Unique Identifier
    name            VARCHAR(200) NOT NULL,
    generic_name    VARCHAR(200),
    dosage          VARCHAR(100),
    frequency       VARCHAR(100),
    route           VARCHAR(50),
    start_date      DATE         NOT NULL,
    end_date        DATE,
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    prescribed_by   UUID REFERENCES users(id),
    notes           TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_medications_patient_id ON medications(patient_id);
CREATE INDEX idx_medications_rxcui ON medications(rxcui);

-- ============================================================
-- RULES (Drools metadata + JSON definitions)
-- ============================================================

CREATE TABLE rules (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(200) NOT NULL,
    code            VARCHAR(100) NOT NULL UNIQUE,  -- e.g., "WARFARIN_ASPIRIN_BLEEDING"
    description     TEXT,
    domain          VARCHAR(50)  NOT NULL,         -- 'GENERAL', 'CARDIOLOGY', 'ONCOLOGY', 'DRUG_INTERACTION', 'DIAGNOSTICS'
    severity        rule_severity NOT NULL DEFAULT 'WARNING',
    status          rule_status  NOT NULL DEFAULT 'DRAFT',
    version         INTEGER      NOT NULL DEFAULT 1,
    definition      JSONB        NOT NULL,         -- Drools rule JSON definition
    -- condition/split fields for querying
    condition_summary  TEXT,                         -- Human-readable condition
    action_summary     TEXT,                         -- Human-readable action
    applicable_roles   JSONB        NOT NULL DEFAULT '[]',
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    published_at    TIMESTAMPTZ,
    created_by      UUID REFERENCES users(id),
    reviewed_by     UUID REFERENCES users(id),
    reviewed_at     TIMESTAMPTZ
);

CREATE INDEX idx_rules_status ON rules(status);
CREATE INDEX idx_rules_domain ON rules(domain);
CREATE INDEX idx_rules_code ON rules(code);

CREATE TABLE rule_versions (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rule_id         UUID         NOT NULL REFERENCES rules(id) ON DELETE CASCADE,
    version         INTEGER      NOT NULL,
    definition      JSONB        NOT NULL,
    changed_by      UUID REFERENCES users(id),
    changed_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    change_summary  TEXT,
    UNIQUE (rule_id, version)
);

-- ============================================================
-- ALERTS
-- ============================================================

CREATE TABLE alerts (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    patient_id      UUID         NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
    encounter_id    UUID         REFERENCES encounters(id),
    rule_id         UUID         REFERENCES rules(id),
    severity        alert_severity NOT NULL,
    status          alert_status  NOT NULL DEFAULT 'TRIGGERED',
    domain          VARCHAR(50)  NOT NULL,
    title           VARCHAR(300) NOT NULL,
    message         TEXT         NOT NULL,
    triggered_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    acknowledged_at TIMESTAMPTZ,
    acknowledged_by UUID REFERENCES users(id),
    snoozed_until   TIMESTAMPTZ,
    snoozed_by      UUID REFERENCES users(id),
    resolved_at     TIMESTAMPTZ,
    resolved_by     UUID REFERENCES users(id),
    resolved_notes  TEXT
);

CREATE INDEX idx_alerts_patient_id ON alerts(patient_id);
CREATE INDEX idx_alerts_status ON alerts(status);
CREATE INDEX idx_alerts_severity ON alerts(severity);
CREATE INDEX idx_alerts_triggered_at ON alerts(triggered_at);
CREATE INDEX idx_alerts_rule_id ON alerts(rule_id);

-- ============================================================
-- DRUGS & INTERACTIONS
-- ============================================================

CREATE TABLE drugs (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rxcui           VARCHAR(20)  NOT NULL UNIQUE,
    name            VARCHAR(300) NOT NULL,
    generic_name    VARCHAR(300),
    drug_class      VARCHAR(200),
    active_ingredients JSONB      NOT NULL DEFAULT '[]',
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_drugs_rxcui ON drugs(rxcui);
CREATE INDEX idx_drugs_name ON drugs(name);

CREATE TABLE drug_interactions (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    drug_a_rxcui    VARCHAR(20)  NOT NULL REFERENCES drugs(rxcui),
    drug_b_rxcui    VARCHAR(20)  NOT NULL REFERENCES drugs(rxcui),
    severity        drug_interaction_severity NOT NULL,
    description     TEXT         NOT NULL,
    clinical_effect TEXT,
    management      TEXT,
    source          VARCHAR(100),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (drug_a_rxcui, drug_b_rxcui)
);

CREATE INDEX idx_drug_interactions_a ON drug_interactions(drug_a_rxcui);
CREATE INDEX idx_drug_interactions_b ON drug_interactions(drug_b_rxcui);

-- ============================================================
-- GUIDELINES & AI
-- ============================================================

CREATE TABLE guidelines (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title           VARCHAR(300) NOT NULL,
    source          VARCHAR(100) NOT NULL,   -- 'NICE', 'WHO', 'ICMR', 'HOSPITAL_PROTOCOL'
    url             TEXT,
    version         VARCHAR(50),
    published_date  DATE,
    ingested_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    raw_content     TEXT,
    summary         TEXT
);

CREATE INDEX idx_guidelines_source ON guidelines(source);

CREATE TABLE ai_generated_rules (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    guideline_id    UUID         REFERENCES guidelines(id),
    prompt          TEXT         NOT NULL,
    generated_definition JSONB    NOT NULL,
    model_version   VARCHAR(50),
    confidence      DECIMAL(5,4),
    reviewed        BOOLEAN      NOT NULL DEFAULT FALSE,
    approved        BOOLEAN,
    reviewed_by     UUID REFERENCES users(id),
    reviewed_at     TIMESTAMPTZ,
    review_notes    TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- INTEGRATIONS
-- ============================================================

CREATE TABLE integration_sources (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(100) NOT NULL UNIQUE,
    type            VARCHAR(50)  NOT NULL,  -- 'HIS', 'PHARMACY', 'LAB', 'EXTERNAL_CDS'
    base_url        TEXT,
    auth_config     JSONB,                  -- Encrypted credentials
    fhir_version    VARCHAR(10)   DEFAULT 'R4',
    is_enabled      BOOLEAN      NOT NULL DEFAULT TRUE,
    last_sync_at    TIMESTAMPTZ,
    sync_status     VARCHAR(30),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE integration_sync_logs (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source_id       UUID         NOT NULL REFERENCES integration_sources(id),
    direction       VARCHAR(10)  NOT NULL,  -- 'IMPORT', 'EXPORT'
    resource_type   VARCHAR(50),
    records_synced  INTEGER,
    status          VARCHAR(30),
    error_message   TEXT,
    started_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    completed_at    TIMESTAMPTZ
);

-- ============================================================
-- AUDIT LOGS
-- ============================================================

CREATE TABLE audit_logs (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID         REFERENCES users(id),
    action          VARCHAR(100) NOT NULL,
    entity_type     VARCHAR(100) NOT NULL,
    entity_id       UUID,
    old_values      JSONB,
    new_values      JSONB,
    ip_address      INET,
    user_agent      TEXT,
    session_id      UUID REFERENCES user_sessions(id),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Partition audit_logs by month for performance (PostgreSQL 14+)
-- Note: Run partition setup after initial migration on production
-- CREATE TABLE audit_logs PARTITION BY RANGE (created_at);

CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at DESC);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);

-- ============================================================
-- UPDATED_AT TRIGGER
-- ============================================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at      BEFORE UPDATE ON users              FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_roles_updated_at      BEFORE UPDATE ON roles              FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_patients_updated_at   BEFORE UPDATE ON patients           FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_medications_updated_at BEFORE UPDATE ON medications       FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_integration_updated_at BEFORE UPDATE ON integration_sources FOR EACH ROW EXECUTE FUNCTION update_updated_at();
