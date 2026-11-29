-- [Central European Intralogistics Robotics & Cold-Storage WCS Engineering]
-- Architecture Paradigm: EVENT_DRIVEN_ACTOR_ORCHESTRATOR
-- Standard: FEM-9851-ASRS-GDP-COLDCHAIN-2026 | Revision 02

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS automated_ColdCh_domain;
CREATE SCHEMA IF NOT EXISTS automated_ColdCh_rollup;

-- Entity 1: BiologicsColdPallet (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
CREATE TABLE IF NOT EXISTS automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    remaining_shelf_life_hrs DOUBLE PRECISION NOT NULL,
    mean_kinetic_temp_c DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_arrhenius_fefo_pallet_r2_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_arrhenius_fefo_pallet_r2_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_arrhenius_fefo_pallet_r2_station_ts
    ON automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_arrhenius_fefo_pallet_r2_breaker
    ON automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;
