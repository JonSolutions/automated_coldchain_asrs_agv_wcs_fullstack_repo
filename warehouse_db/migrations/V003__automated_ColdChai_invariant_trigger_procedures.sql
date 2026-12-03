-- [Central European Intralogistics Robotics & Cold-Storage WCS Engineering]
-- Architecture Paradigm: EVENT_DRIVEN_ACTOR_ORCHESTRATOR
-- Standard: FEM-9851-ASRS-GDP-COLDCHAIN-2026 | Revision 03

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS automated_ColdCh_domain;
CREATE SCHEMA IF NOT EXISTS automated_ColdCh_rollup;

-- Entity 1: VestibuleDehumidifier (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
CREATE TABLE IF NOT EXISTS automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    infiltration_latent_kw DOUBLE PRECISION NOT NULL,
    frost_buildup_mm DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_high_speed_airlock_door_r3_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_high_speed_airlock_door_r3_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_high_speed_airlock_door_r3_station_ts
    ON automated_ColdCh_domain.tbl_high_speed_airlock_door_r3
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_high_speed_airlock_door_r3_breaker
    ON automated_ColdCh_domain.tbl_high_speed_airlock_door_r3
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    automated_ColdCh_rollup.vw_high_speed_airlock_door_r3_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(infiltration_latent_kw) AS avg_infiltration_latent_kw,
    STDDEV_POP(infiltration_latent_kw) AS sd_infiltration_latent_kw,
    AVG(frost_buildup_mm) AS avg_frost_buildup_mm,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM automated_ColdCh_domain.tbl_high_speed_airlock_door_r3
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    automated_ColdCh_domain.fn_guard_high_speed_airlock_door_r3()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.infiltration_latent_kw - (1.25)) / GREATEST(ABS(1.25), 1e-6);
    IF v_rel_err > 5.400000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_high_speed_airlock_door_r3
    ON automated_ColdCh_domain.tbl_high_speed_airlock_door_r3;
CREATE TRIGGER tg_high_speed_airlock_door_r3
    BEFORE INSERT OR UPDATE
    ON automated_ColdCh_domain.tbl_high_speed_airlock_door_r3
    FOR EACH ROW
    EXECUTE FUNCTION
        automated_ColdCh_domain.fn_guard_high_speed_airlock_door_r3();

INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-001', 1763600300200, 'REDUNDANT_VOTING',
    1.241371, 2.197574, -0.008629,
    0.2876, FALSE, 'sha256:automate_high_spe_r3_001'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-002', 1763600300400, 'BOUNDARY_GUARD',
    1.233004, 2.19512, -0.016996,
    0.5665, FALSE, 'sha256:automate_high_spe_r3_002'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-003', 1763600300600, 'STEADY_NOMINAL',
    1.230575, 2.191463, -0.019425,
    0.6475, FALSE, 'sha256:automate_high_spe_r3_003'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-004', 1763600300800, 'CALIBRATION_SWEEP',
    1.234931, 2.187181, -0.015069,
    0.5023, FALSE, 'sha256:automate_high_spe_r3_004'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-005', 1763600301000, 'DYNAMIC_LOAD_STEP',
    1.244551, 2.182948, -0.005449,
    0.1816, FALSE, 'sha256:automate_high_spe_r3_005'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-006', 1763600301200, 'HARMONIC_MITIGATION',
    1.256075, 2.179435, 0.006075,
    0.2025, FALSE, 'sha256:automate_high_spe_r3_006'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-007', 1763600301400, 'REDUNDANT_VOTING',
    1.265477, 2.177194, 0.015477,
    0.5159, FALSE, 'sha256:automate_high_spe_r3_007'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-008', 1763600301600, 'BOUNDARY_GUARD',
    1.269472, 2.176581, 0.019472,
    0.6491, FALSE, 'sha256:automate_high_spe_r3_008'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-009', 1763600301800, 'STEADY_NOMINAL',
    1.266665, 2.177692, 0.016665,
    0.5555, FALSE, 'sha256:automate_high_spe_r3_009'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-010', 1763600302000, 'CALIBRATION_SWEEP',
    1.258036, 2.180351, 0.008036,
    0.2679, FALSE, 'sha256:automate_high_spe_r3_010'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-011', 1763600302200, 'DYNAMIC_LOAD_STEP',
    1.246601, 2.184139, -0.003399,
    0.1133, FALSE, 'sha256:automate_high_spe_r3_011'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-012', 1763600302400, 'HARMONIC_MITIGATION',
    1.236352, 2.188457, -0.013648,
    0.4549, FALSE, 'sha256:automate_high_spe_r3_012'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-013', 1763600302600, 'REDUNDANT_VOTING',
    1.230872, 2.192624, -0.019128,
    0.6376, FALSE, 'sha256:automate_high_spe_r3_013'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-014', 1763600302800, 'BOUNDARY_GUARD',
    1.232073, 2.195983, -0.017927,
    0.5976, FALSE, 'sha256:automate_high_spe_r3_014'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-015', 1763600303000, 'STEADY_NOMINAL',
    1.239537, 2.198002, -0.010463,
    0.3488, FALSE, 'sha256:automate_high_spe_r3_015'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-016', 1763600303200, 'CALIBRATION_SWEEP',
    1.250656, 2.198363, 0.000656,
    0.0219, FALSE, 'sha256:automate_high_spe_r3_016'
);
INSERT INTO automated_ColdCh_domain.tbl_high_speed_airlock_door_r3 (
    station_code, captured_epoch_ms, operating_mode,
    infiltration_latent_kw, frost_buildup_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VESTIB-R3-017', 1763600303400, 'DYNAMIC_LOAD_STEP',
    1.261545, 2.197009, 0.011545,
    0.3848, FALSE, 'sha256:automate_high_spe_r3_017'
);
