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

CREATE OR REPLACE VIEW
    automated_ColdCh_rollup.vw_arrhenius_fefo_pallet_r2_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(remaining_shelf_life_hrs) AS avg_remaining_shelf_life_hrs,
    STDDEV_POP(remaining_shelf_life_hrs) AS sd_remaining_shelf_life_hrs,
    AVG(mean_kinetic_temp_c) AS avg_mean_kinetic_temp_c,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    automated_ColdCh_domain.fn_guard_arrhenius_fefo_pallet_r2()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.remaining_shelf_life_hrs - (-21.8)) / GREATEST(ABS(-21.8), 1e-6);
    IF v_rel_err > 45.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_arrhenius_fefo_pallet_r2
    ON automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2;
CREATE TRIGGER tg_arrhenius_fefo_pallet_r2
    BEFORE INSERT OR UPDATE
    ON automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2
    FOR EACH ROW
    EXECUTE FUNCTION
        automated_ColdCh_domain.fn_guard_arrhenius_fefo_pallet_r2();

INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-001', 1763600200200, 'HARMONIC_MITIGATION',
    -21.716231, 5.29427, 0.083769,
    0.3351, FALSE, 'sha256:automate_arrheniu_r2_001'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-002', 1763600200400, 'REDUNDANT_VOTING',
    -21.809486, 5.288358, -0.009486,
    0.0379, FALSE, 'sha256:automate_arrheniu_r2_002'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-003', 1763600200600, 'BOUNDARY_GUARD',
    -21.899427, 5.279548, -0.099427,
    0.3977, FALSE, 'sha256:automate_arrheniu_r2_003'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-004', 1763600200800, 'STEADY_NOMINAL',
    -21.954635, 5.269231, -0.154635,
    0.6185, FALSE, 'sha256:automate_arrheniu_r2_004'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-005', 1763600201000, 'CALIBRATION_SWEEP',
    -21.955825, 5.259035, -0.155825,
    0.6233, FALSE, 'sha256:automate_arrheniu_r2_005'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-006', 1763600201200, 'DYNAMIC_LOAD_STEP',
    -21.902581, 5.25057, -0.102581,
    0.4103, FALSE, 'sha256:automate_arrheniu_r2_006'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-007', 1763600201400, 'HARMONIC_MITIGATION',
    -21.813502, 5.245172, -0.013502,
    0.054, FALSE, 'sha256:automate_arrheniu_r2_007'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-008', 1763600201600, 'REDUNDANT_VOTING',
    -21.719707, 5.243695, 0.080293,
    0.3212, FALSE, 'sha256:automate_arrheniu_r2_008'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-009', 1763600201800, 'BOUNDARY_GUARD',
    -21.65396, 5.24637, 0.14604,
    0.5842, FALSE, 'sha256:automate_arrheniu_r2_009'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-010', 1763600202000, 'STEADY_NOMINAL',
    -21.639229, 5.252776, 0.160771,
    0.6431, FALSE, 'sha256:automate_arrheniu_r2_010'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-011', 1763600202200, 'CALIBRATION_SWEEP',
    -21.68066, 5.261902, 0.11934,
    0.4774, FALSE, 'sha256:automate_arrheniu_r2_011'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-012', 1763600202400, 'DYNAMIC_LOAD_STEP',
    -21.76378, 5.272306, 0.03622,
    0.1449, FALSE, 'sha256:automate_arrheniu_r2_012'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-013', 1763600202600, 'HARMONIC_MITIGATION',
    -21.859553, 5.282345, -0.059553,
    0.2382, FALSE, 'sha256:automate_arrheniu_r2_013'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-014', 1763600202800, 'REDUNDANT_VOTING',
    -21.934522, 5.290436, -0.134522,
    0.5381, FALSE, 'sha256:automate_arrheniu_r2_014'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-015', 1763600203000, 'BOUNDARY_GUARD',
    -21.962498, 5.2953, -0.162498,
    0.65, FALSE, 'sha256:automate_arrheniu_r2_015'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-016', 1763600203200, 'STEADY_NOMINAL',
    -21.93371, 5.29617, -0.13371,
    0.5348, FALSE, 'sha256:automate_arrheniu_r2_016'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
    remaining_shelf_life_hrs, mean_kinetic_temp_c, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-BIOLOG-R2-017', 1763600203400, 'CALIBRATION_SWEEP',
    -21.858212, 5.292909, -0.058212,
    0.2328, FALSE, 'sha256:automate_arrheniu_r2_017'
);
INSERT INTO automated_ColdCh_domain.tbl_arrhenius_fefo_pallet_r2 (
    station_code, captured_epoch_ms, operating_mode,
