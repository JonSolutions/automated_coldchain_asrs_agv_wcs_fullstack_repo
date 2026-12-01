-- [Central European Intralogistics Robotics & Cold-Storage WCS Engineering]
-- Architecture Paradigm: EVENT_DRIVEN_ACTOR_ORCHESTRATOR
-- Standard: FEM-9851-ASRS-GDP-COLDCHAIN-2026 | Revision 05

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS automated_ColdCh_domain;
CREATE SCHEMA IF NOT EXISTS automated_ColdCh_rollup;

-- Entity 1: LaserContourGateScanner (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
CREATE TABLE IF NOT EXISTS automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    overhang_deflection_mm DOUBLE PRECISION NOT NULL,
    center_of_gravity_ecc_pct DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_pallet_profilometer_r5_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_pallet_profilometer_r5_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_pallet_profilometer_r5_station_ts
    ON automated_ColdCh_domain.tbl_pallet_profilometer_r5
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_pallet_profilometer_r5_breaker
    ON automated_ColdCh_domain.tbl_pallet_profilometer_r5
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    automated_ColdCh_rollup.vw_pallet_profilometer_r5_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(overhang_deflection_mm) AS avg_overhang_deflection_mm,
    STDDEV_POP(overhang_deflection_mm) AS sd_overhang_deflection_mm,
    AVG(center_of_gravity_ecc_pct) AS avg_center_of_gravity_ecc_pct,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM automated_ColdCh_domain.tbl_pallet_profilometer_r5
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    automated_ColdCh_domain.fn_guard_pallet_profilometer_r5()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.overhang_deflection_mm - (6.5)) / GREATEST(ABS(6.5), 1e-6);
    IF v_rel_err > 21.600000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_pallet_profilometer_r5
    ON automated_ColdCh_domain.tbl_pallet_profilometer_r5;
CREATE TRIGGER tg_pallet_profilometer_r5
    BEFORE INSERT OR UPDATE
    ON automated_ColdCh_domain.tbl_pallet_profilometer_r5
    FOR EACH ROW
    EXECUTE FUNCTION
        automated_ColdCh_domain.fn_guard_pallet_profilometer_r5();

INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-001', 1763600500200, 'STEADY_NOMINAL',
    6.450761, 2.988701, -0.049239,
    0.4103, FALSE, 'sha256:automate_pallet_p_r5_001'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-002', 1763600500400, 'CALIBRATION_SWEEP',
    6.493519, 2.985364, -0.006481,
    0.054, FALSE, 'sha256:automate_pallet_p_r5_002'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-003', 1763600500600, 'DYNAMIC_LOAD_STEP',
    6.538541, 2.98039, 0.038541,
    0.3212, FALSE, 'sha256:automate_pallet_p_r5_003'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-004', 1763600500800, 'HARMONIC_MITIGATION',
    6.570099, 2.974566, 0.070099,
    0.5842, FALSE, 'sha256:automate_pallet_p_r5_004'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-005', 1763600501000, 'REDUNDANT_VOTING',
    6.57717, 2.96881, 0.07717,
    0.6431, FALSE, 'sha256:automate_pallet_p_r5_005'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-006', 1763600501200, 'BOUNDARY_GUARD',
    6.557283, 2.964031, 0.057283,
    0.4774, FALSE, 'sha256:automate_pallet_p_r5_006'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-007', 1763600501400, 'STEADY_NOMINAL',
    6.517385, 2.960984, 0.017385,
    0.1449, FALSE, 'sha256:automate_pallet_p_r5_007'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-008', 1763600501600, 'CALIBRATION_SWEEP',
    6.471415, 2.96015, -0.028585,
    0.2382, FALSE, 'sha256:automate_pallet_p_r5_008'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-009', 1763600501800, 'DYNAMIC_LOAD_STEP',
    6.43543, 2.961661, -0.06457,
    0.5381, FALSE, 'sha256:automate_pallet_p_r5_009'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-010', 1763600502000, 'HARMONIC_MITIGATION',
    6.422001, 2.965277, -0.077999,
    0.65, FALSE, 'sha256:automate_pallet_p_r5_010'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-011', 1763600502200, 'REDUNDANT_VOTING',
    6.435819, 2.970428, -0.064181,
    0.5348, FALSE, 'sha256:automate_pallet_p_r5_011'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-012', 1763600502400, 'BOUNDARY_GUARD',
    6.472058, 2.976302, -0.027942,
    0.2329, FALSE, 'sha256:automate_pallet_p_r5_012'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-013', 1763600502600, 'STEADY_NOMINAL',
    6.518058, 2.981969, 0.018058,
    0.1505, FALSE, 'sha256:automate_pallet_p_r5_013'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-014', 1763600502800, 'CALIBRATION_SWEEP',
    6.557749, 2.986537, 0.057749,
    0.4812, FALSE, 'sha256:automate_pallet_p_r5_014'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-015', 1763600503000, 'DYNAMIC_LOAD_STEP',
    6.577267, 2.989283, 0.077267,
    0.6439, FALSE, 'sha256:automate_pallet_p_r5_015'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-016', 1763600503200, 'HARMONIC_MITIGATION',
    6.569794, 2.989774, 0.069794,
    0.5816, FALSE, 'sha256:automate_pallet_p_r5_016'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-017', 1763600503400, 'REDUNDANT_VOTING',
    6.537939, 2.987932, 0.037939,
    0.3162, FALSE, 'sha256:automate_pallet_p_r5_017'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-018', 1763600503600, 'BOUNDARY_GUARD',
    6.492831, 2.984049, -0.007169,
    0.0597, FALSE, 'sha256:automate_pallet_p_r5_018'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-019', 1763600503800, 'STEADY_NOMINAL',
    6.450228, 2.978737, -0.049772,
    0.4148, FALSE, 'sha256:automate_pallet_p_r5_019'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-020', 1763600504000, 'CALIBRATION_SWEEP',
    6.425011, 2.972836, -0.074989,
    0.6249, FALSE, 'sha256:automate_pallet_p_r5_020'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-021', 1763600504200, 'DYNAMIC_LOAD_STEP',
    6.42599, 2.967276, -0.07401,
    0.6168, FALSE, 'sha256:automate_pallet_p_r5_021'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-022', 1763600504400, 'HARMONIC_MITIGATION',
    6.452823, 2.962935, -0.047177,
    0.3931, FALSE, 'sha256:automate_pallet_p_r5_022'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-023', 1763600504600, 'REDUNDANT_VOTING',
    6.496136, 2.960499, -0.003864,
    0.0322, FALSE, 'sha256:automate_pallet_p_r5_023'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-024', 1763600504800, 'BOUNDARY_GUARD',
    6.540799, 2.960353, 0.040799,
    0.34, FALSE, 'sha256:automate_pallet_p_r5_024'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-025', 1763600505000, 'STEADY_NOMINAL',
    6.57121, 2.962519, 0.07121,
    0.5934, FALSE, 'sha256:automate_pallet_p_r5_025'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-026', 1763600505200, 'CALIBRATION_SWEEP',
    6.576745, 2.966655, 0.076745,
    0.6395, FALSE, 'sha256:automate_pallet_p_r5_026'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-027', 1763600505400, 'DYNAMIC_LOAD_STEP',
    6.555471, 2.972109, 0.055471,
    0.4623, FALSE, 'sha256:automate_pallet_p_r5_027'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-028', 1763600505600, 'HARMONIC_MITIGATION',
    6.514819, 2.97802, 0.014819,
    0.1235, FALSE, 'sha256:automate_pallet_p_r5_028'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-029', 1763600505800, 'REDUNDANT_VOTING',
    6.468991, 2.983453, -0.031009,
    0.2584, FALSE, 'sha256:automate_pallet_p_r5_029'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-030', 1763600506000, 'BOUNDARY_GUARD',
    6.433995, 2.987552, -0.066005,
    0.55, FALSE, 'sha256:automate_pallet_p_r5_030'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-031', 1763600506200, 'STEADY_NOMINAL',
    6.422056, 2.98967, -0.077944,
    0.6495, FALSE, 'sha256:automate_pallet_p_r5_031'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-032', 1763600506400, 'CALIBRATION_SWEEP',
    6.437346, 2.989471, -0.062654,
    0.5221, FALSE, 'sha256:automate_pallet_p_r5_032'
);
INSERT INTO automated_ColdCh_domain.tbl_pallet_profilometer_r5 (
    station_code, captured_epoch_ms, operating_mode,
    overhang_deflection_mm, center_of_gravity_ecc_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-LASERC-R5-033', 1763600506600, 'DYNAMIC_LOAD_STEP',
    6.474522, 2.986988, -0.025478,
    0.2123, FALSE, 'sha256:automate_pallet_p_r5_033'
