-- [Central European Intralogistics Robotics & Cold-Storage WCS Engineering]
-- Architecture Paradigm: EVENT_DRIVEN_ACTOR_ORCHESTRATOR
-- Standard: FEM-9851-ASRS-GDP-COLDCHAIN-2026 | Revision 01

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS automated_ColdCh_domain;
CREATE SCHEMA IF NOT EXISTS automated_ColdCh_rollup;

-- Entity 1: TwinMastStackerCrane (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
CREATE TABLE IF NOT EXISTS automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    jerk_limited_cycle_sec DOUBLE PRECISION NOT NULL,
    mast_sway_amplitude_mm DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_s_curve_stacker_crane_r1_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_s_curve_stacker_crane_r1_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_s_curve_stacker_crane_r1_station_ts
    ON automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_s_curve_stacker_crane_r1_breaker
    ON automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    automated_ColdCh_rollup.vw_s_curve_stacker_crane_r1_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(jerk_limited_cycle_sec) AS avg_jerk_limited_cycle_sec,
    STDDEV_POP(jerk_limited_cycle_sec) AS sd_jerk_limited_cycle_sec,
    AVG(mast_sway_amplitude_mm) AS avg_mast_sway_amplitude_mm,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    automated_ColdCh_domain.fn_guard_s_curve_stacker_crane_r1()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.jerk_limited_cycle_sec - (28.4)) / GREATEST(ABS(28.4), 1e-6);
    IF v_rel_err > 63.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_s_curve_stacker_crane_r1
    ON automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1;
CREATE TRIGGER tg_s_curve_stacker_crane_r1
    BEFORE INSERT OR UPDATE
    ON automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1
    FOR EACH ROW
    EXECUTE FUNCTION
        automated_ColdCh_domain.fn_guard_s_curve_stacker_crane_r1();

INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-001', 1763600100200, 'DYNAMIC_LOAD_STEP',
    28.627403, 6.288829, 0.227403,
    0.6497, FALSE, 'sha256:automate_s_curve__r1_001'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-002', 1763600100400, 'HARMONIC_MITIGATION',
    28.583933, 6.281807, 0.183933,
    0.5255, FALSE, 'sha256:automate_s_curve__r1_002'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-003', 1763600100600, 'REDUNDANT_VOTING',
    28.47621, 6.271342, 0.07621,
    0.2177, FALSE, 'sha256:automate_s_curve__r1_003'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-004', 1763600100800, 'BOUNDARY_GUARD',
    28.341864, 6.259086, -0.058136,
    0.1661, FALSE, 'sha256:automate_s_curve__r1_004'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-005', 1763600101000, 'STEADY_NOMINAL',
    28.227827, 6.246975, -0.172173,
    0.4919, FALSE, 'sha256:automate_s_curve__r1_005'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-006', 1763600101200, 'CALIBRATION_SWEEP',
    28.173935, 6.23692, -0.226065,
    0.6459, FALSE, 'sha256:automate_s_curve__r1_006'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-007', 1763600101400, 'DYNAMIC_LOAD_STEP',
    28.199014, 6.230508, -0.200986,
    0.5742, FALSE, 'sha256:automate_s_curve__r1_007'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-008', 1763600101600, 'HARMONIC_MITIGATION',
    28.294303, 6.228753, -0.105697,
    0.302, FALSE, 'sha256:automate_s_curve__r1_008'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-009', 1763600101800, 'REDUNDANT_VOTING',
    28.426515, 6.231931, 0.026515,
    0.0758, FALSE, 'sha256:automate_s_curve__r1_009'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-010', 1763600102000, 'BOUNDARY_GUARD',
    28.549464, 6.239541, 0.149464,
    0.427, FALSE, 'sha256:automate_s_curve__r1_010'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-011', 1763600102200, 'STEADY_NOMINAL',
    28.620202, 6.25038, 0.220202,
    0.6291, FALSE, 'sha256:automate_s_curve__r1_011'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-012', 1763600102400, 'CALIBRATION_SWEEP',
    28.614016, 6.262739, 0.214016,
    0.6115, FALSE, 'sha256:automate_s_curve__r1_012'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-013', 1763600102600, 'DYNAMIC_LOAD_STEP',
    28.533069, 6.274665, 0.133069,
    0.3802, FALSE, 'sha256:automate_s_curve__r1_013'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-014', 1763600102800, 'HARMONIC_MITIGATION',
    28.405636, 6.284275, 0.005636,
    0.0161, FALSE, 'sha256:automate_s_curve__r1_014'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-015', 1763600103000, 'REDUNDANT_VOTING',
    28.276235, 6.290053, -0.123765,
    0.3536, FALSE, 'sha256:automate_s_curve__r1_015'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-016', 1763600103200, 'BOUNDARY_GUARD',
    28.190069, 6.291087, -0.209931,
    0.5998, FALSE, 'sha256:automate_s_curve__r1_016'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-017', 1763600103400, 'STEADY_NOMINAL',
    28.177237, 6.287212, -0.222763,
    0.6365, FALSE, 'sha256:automate_s_curve__r1_017'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-018', 1763600103600, 'CALIBRATION_SWEEP',
    28.242223, 6.279041, -0.157777,
    0.4508, FALSE, 'sha256:automate_s_curve__r1_018'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-019', 1763600103800, 'DYNAMIC_LOAD_STEP',
    28.362325, 6.267864, -0.037675,
    0.1076, FALSE, 'sha256:automate_s_curve__r1_019'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-020', 1763600104000, 'HARMONIC_MITIGATION',
    28.495588, 6.255446, 0.095588,
    0.2731, FALSE, 'sha256:automate_s_curve__r1_020'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-021', 1763600104200, 'REDUNDANT_VOTING',
    28.595459, 6.243746, 0.195459,
    0.5585, FALSE, 'sha256:automate_s_curve__r1_021'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-022', 1763600104400, 'BOUNDARY_GUARD',
    28.627051, 6.234613, 0.227051,
    0.6487, FALSE, 'sha256:automate_s_curve__r1_022'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-023', 1763600104600, 'STEADY_NOMINAL',
    28.579327, 6.229487, 0.179327,
    0.5124, FALSE, 'sha256:automate_s_curve__r1_023'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-024', 1763600104800, 'CALIBRATION_SWEEP',
    28.468959, 6.229179, 0.068959,
    0.197, FALSE, 'sha256:automate_s_curve__r1_024'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-025', 1763600105000, 'DYNAMIC_LOAD_STEP',
    28.334502, 6.233737, -0.065498,
    0.1871, FALSE, 'sha256:automate_s_curve__r1_025'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-026', 1763600105200, 'HARMONIC_MITIGATION',
    28.222925, 6.242441, -0.177075,
    0.5059, FALSE, 'sha256:automate_s_curve__r1_026'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-027', 1763600105400, 'REDUNDANT_VOTING',
    28.173205, 6.253917, -0.226795,
    0.648, FALSE, 'sha256:automate_s_curve__r1_027'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-028', 1763600105600, 'BOUNDARY_GUARD',
    28.202712, 6.266354, -0.197288,
    0.5637, FALSE, 'sha256:automate_s_curve__r1_028'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-029', 1763600105800, 'STEADY_NOMINAL',
    28.301136, 6.277787, -0.098864,
    0.2825, FALSE, 'sha256:automate_s_curve__r1_029'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-030', 1763600106000, 'CALIBRATION_SWEEP',
    28.434097, 6.286413, 0.034097,
    0.0974, FALSE, 'sha256:automate_s_curve__r1_030'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-031', 1763600106200, 'DYNAMIC_LOAD_STEP',
    28.555147, 6.290868, 0.155147,
    0.4433, FALSE, 'sha256:automate_s_curve__r1_031'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-032', 1763600106400, 'HARMONIC_MITIGATION',
    28.621999, 6.29045, 0.221999,
    0.6343, FALSE, 'sha256:automate_s_curve__r1_032'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-033', 1763600106600, 'REDUNDANT_VOTING',
    28.611301, 6.285224, 0.211301,
    0.6037, FALSE, 'sha256:automate_s_curve__r1_033'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-034', 1763600106800, 'BOUNDARY_GUARD',
    28.526789, 6.276016, 0.126789,
    0.3623, FALSE, 'sha256:automate_s_curve__r1_034'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-035', 1763600107000, 'STEADY_NOMINAL',
    28.397986, 6.26428, -0.002014,
    0.0058, FALSE, 'sha256:automate_s_curve__r1_035'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-036', 1763600107200, 'CALIBRATION_SWEEP',
    28.269887, 6.251868, -0.130113,
    0.3718, FALSE, 'sha256:automate_s_curve__r1_036'
);
INSERT INTO automated_ColdCh_domain.tbl_s_curve_stacker_crane_r1 (
    station_code, captured_epoch_ms, operating_mode,
    jerk_limited_cycle_sec, mast_sway_amplitude_mm, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TWINMA-R1-037', 1763600107400, 'DYNAMIC_LOAD_STEP',
    28.18724, 6.240739, -0.21276,
    0.6079, FALSE, 'sha256:automate_s_curve__r1_037'
);

-- Entity 2: TimeExpandedVertexGraph (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
CREATE TABLE IF NOT EXISTS automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    conflict_tree_expansions DOUBLE PRECISION NOT NULL,
    makespan_optimality_gap DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_cbs_mapf_agv_grid_r1_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_cbs_mapf_agv_grid_r1_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_cbs_mapf_agv_grid_r1_station_ts
    ON automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_cbs_mapf_agv_grid_r1_breaker
    ON automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    automated_ColdCh_rollup.vw_cbs_mapf_agv_grid_r1_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(conflict_tree_expansions) AS avg_conflict_tree_expansions,
    STDDEV_POP(conflict_tree_expansions) AS sd_conflict_tree_expansions,
    AVG(makespan_optimality_gap) AS avg_makespan_optimality_gap,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    automated_ColdCh_domain.fn_guard_cbs_mapf_agv_grid_r1()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.conflict_tree_expansions - (1.04)) / GREATEST(ABS(1.04), 1e-6);
    IF v_rel_err > 1.800000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_cbs_mapf_agv_grid_r1
    ON automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1;
CREATE TRIGGER tg_cbs_mapf_agv_grid_r1
    BEFORE INSERT OR UPDATE
    ON automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1
    FOR EACH ROW
    EXECUTE FUNCTION
        automated_ColdCh_domain.fn_guard_cbs_mapf_agv_grid_r1();

INSERT INTO automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    station_code, captured_epoch_ms, operating_mode,
    conflict_tree_expansions, makespan_optimality_gap, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TIMEEX-R1-001', 1763600100200, 'DYNAMIC_LOAD_STEP',
    1.046497, 2.165929, 0.006497,
    0.6497, FALSE, 'sha256:automate_cbs_mapf_r1_001'
);
INSERT INTO automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    station_code, captured_epoch_ms, operating_mode,
    conflict_tree_expansions, makespan_optimality_gap, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TIMEEX-R1-002', 1763600100400, 'HARMONIC_MITIGATION',
    1.045255, 2.16351, 0.005255,
    0.5255, FALSE, 'sha256:automate_cbs_mapf_r1_002'
);
INSERT INTO automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    station_code, captured_epoch_ms, operating_mode,
    conflict_tree_expansions, makespan_optimality_gap, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TIMEEX-R1-003', 1763600100600, 'REDUNDANT_VOTING',
    1.042177, 2.159906, 0.002177,
    0.2177, FALSE, 'sha256:automate_cbs_mapf_r1_003'
);
INSERT INTO automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    station_code, captured_epoch_ms, operating_mode,
    conflict_tree_expansions, makespan_optimality_gap, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TIMEEX-R1-004', 1763600100800, 'BOUNDARY_GUARD',
    1.038339, 2.155685, -0.001661,
    0.1661, FALSE, 'sha256:automate_cbs_mapf_r1_004'
);
INSERT INTO automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    station_code, captured_epoch_ms, operating_mode,
    conflict_tree_expansions, makespan_optimality_gap, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TIMEEX-R1-005', 1763600101000, 'STEADY_NOMINAL',
    1.035081, 2.151514, -0.004919,
    0.4919, FALSE, 'sha256:automate_cbs_mapf_r1_005'
);
INSERT INTO automated_ColdCh_domain.tbl_cbs_mapf_agv_grid_r1 (
    station_code, captured_epoch_ms, operating_mode,
    conflict_tree_expansions, makespan_optimality_gap, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TIMEEX-R1-006', 1763600101200, 'CALIBRATION_SWEEP',
    1.033541, 2.148051, -0.006459,
    0.6459, FALSE, 'sha256:automate_cbs_mapf_r1_006'
);
