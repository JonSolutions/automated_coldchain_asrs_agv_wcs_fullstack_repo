-- [Central European Intralogistics Robotics & Cold-Storage WCS Engineering]
-- Architecture Paradigm: EVENT_DRIVEN_ACTOR_ORCHESTRATOR
-- Standard: FEM-9851-ASRS-GDP-COLDCHAIN-2026 | Revision 05

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS automated_ColdCh_domain;
CREATE SCHEMA IF NOT EXISTS automated_ColdCh_rollup;

-- Entity 1: LaserContourGateScanner (EVENT_DRIVEN_ACTOR_ORCHESTRATOR)
