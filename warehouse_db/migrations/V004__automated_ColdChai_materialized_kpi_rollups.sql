-- [Central European Intralogistics Robotics & Cold-Storage WCS Engineering]
-- Architecture Paradigm: EVENT_DRIVEN_ACTOR_ORCHESTRATOR
-- Standard: FEM-9851-ASRS-GDP-COLDCHAIN-2026 | Revision 04

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS automated_ColdCh_domain;
CREATE SCHEMA IF NOT EXISTS automated_ColdCh_rollup;

-- Entity 1: GoodsToPersonStation (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
CREATE TABLE IF NOT EXISTS automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    lines_picked_per_hour DOUBLE PRECISION NOT NULL,
    ocra_ergonomic_index DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_pick_to_light_ergo_r4_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_pick_to_light_ergo_r4_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_pick_to_light_ergo_r4_station_ts
    ON automated_ColdCh_domain.tbl_pick_to_light_ergo_r4
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_pick_to_light_ergo_r4_breaker
    ON automated_ColdCh_domain.tbl_pick_to_light_ergo_r4
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    automated_ColdCh_rollup.vw_pick_to_light_ergo_r4_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(lines_picked_per_hour) AS avg_lines_picked_per_hour,
    STDDEV_POP(lines_picked_per_hour) AS sd_lines_picked_per_hour,
    AVG(ocra_ergonomic_index) AS avg_ocra_ergonomic_index,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM automated_ColdCh_domain.tbl_pick_to_light_ergo_r4
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    automated_ColdCh_domain.fn_guard_pick_to_light_ergo_r4()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.lines_picked_per_hour - (410.0)) / GREATEST(ABS(410.0), 1e-6);
    IF v_rel_err > 990.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_pick_to_light_ergo_r4
    ON automated_ColdCh_domain.tbl_pick_to_light_ergo_r4;
CREATE TRIGGER tg_pick_to_light_ergo_r4
    BEFORE INSERT OR UPDATE
    ON automated_ColdCh_domain.tbl_pick_to_light_ergo_r4
    FOR EACH ROW
    EXECUTE FUNCTION
        automated_ColdCh_domain.fn_guard_pick_to_light_ergo_r4();

INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-001', 1763600400200, 'BOUNDARY_GUARD',
    406.447555, 63.792437, -3.552445,
    0.6459, FALSE, 'sha256:automate_pick_to__r4_001'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-002', 1763600400400, 'STEADY_NOMINAL',
    406.84165, 63.721204, -3.15835,
    0.5742, FALSE, 'sha256:automate_pick_to__r4_002'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-003', 1763600400600, 'CALIBRATION_SWEEP',
    408.339047, 63.615049, -1.660953,
    0.302, FALSE, 'sha256:automate_pick_to__r4_003'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-004', 1763600400800, 'DYNAMIC_LOAD_STEP',
    410.416663, 63.490729, 0.416663,
    0.0758, FALSE, 'sha256:automate_pick_to__r4_004'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-005', 1763600401000, 'HARMONIC_MITIGATION',
    412.348727, 63.367873, 2.348727,
    0.427, FALSE, 'sha256:automate_pick_to__r4_005'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-006', 1763600401200, 'REDUNDANT_VOTING',
    413.460313, 63.265877, 3.460313,
    0.6291, FALSE, 'sha256:automate_pick_to__r4_006'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-007', 1763600401400, 'BOUNDARY_GUARD',
    413.363112, 63.200844, 3.363112,
    0.6115, FALSE, 'sha256:automate_pick_to__r4_007'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-008', 1763600401600, 'STEADY_NOMINAL',
    412.091079, 63.183041, 2.091079,
    0.3802, FALSE, 'sha256:automate_pick_to__r4_008'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-009', 1763600401800, 'CALIBRATION_SWEEP',
    410.088572, 63.215279, 0.088572,
    0.0161, FALSE, 'sha256:automate_pick_to__r4_009'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-010', 1763600402000, 'DYNAMIC_LOAD_STEP',
    408.055125, 63.292468, -1.944875,
    0.3536, FALSE, 'sha256:automate_pick_to__r4_010'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-011', 1763600402200, 'HARMONIC_MITIGATION',
    406.701078, 63.402422, -3.298922,
    0.5998, FALSE, 'sha256:automate_pick_to__r4_011'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-012', 1763600402400, 'REDUNDANT_VOTING',
    406.49944, 63.527781, -3.50056,
    0.6365, FALSE, 'sha256:automate_pick_to__r4_012'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-013', 1763600402600, 'BOUNDARY_GUARD',
    407.520648, 63.648754, -2.479352,
    0.4508, FALSE, 'sha256:automate_pick_to__r4_013'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-014', 1763600402800, 'STEADY_NOMINAL',
    409.407965, 63.746242, -0.592035,
    0.1076, FALSE, 'sha256:automate_pick_to__r4_014'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-015', 1763600403000, 'CALIBRATION_SWEEP',
    411.502097, 63.804854, 1.502097,
    0.2731, FALSE, 'sha256:automate_pick_to__r4_015'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-016', 1763600403200, 'DYNAMIC_LOAD_STEP',
    413.071503, 63.815336, 3.071503,
    0.5585, FALSE, 'sha256:automate_pick_to__r4_016'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-017', 1763600403400, 'HARMONIC_MITIGATION',
    413.567945, 63.776034, 3.567945,
    0.6487, FALSE, 'sha256:automate_pick_to__r4_017'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-018', 1763600403600, 'REDUNDANT_VOTING',
    412.818001, 63.693152, 2.818001,
    0.5124, FALSE, 'sha256:automate_pick_to__r4_018'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-019', 1763600403800, 'BOUNDARY_GUARD',
    411.083648, 63.579775, 1.083648,
    0.197, FALSE, 'sha256:automate_pick_to__r4_019'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-020', 1763600404000, 'STEADY_NOMINAL',
    408.970746, 63.453804, -1.029254,
    0.1871, FALSE, 'sha256:automate_pick_to__r4_020'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-021', 1763600404200, 'CALIBRATION_SWEEP',
    407.217391, 63.335126, -2.782609,
    0.5059, FALSE, 'sha256:automate_pick_to__r4_021'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-022', 1763600404400, 'DYNAMIC_LOAD_STEP',
    406.436082, 63.242478, -3.563918,
    0.648, FALSE, 'sha256:automate_pick_to__r4_022'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-GOODST-R4-023', 1763600404600, 'HARMONIC_MITIGATION',
    406.899752, 63.190487, -3.100248,
    0.5637, FALSE, 'sha256:automate_pick_to__r4_023'
);
INSERT INTO automated_ColdCh_domain.tbl_pick_to_light_ergo_r4 (
    station_code, captured_epoch_ms, operating_mode,
    lines_picked_per_hour, ocra_ergonomic_index, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
