-- ============================================================
-- Student Name : IRIZA NTAGANDA Ariella
-- Student ID   : 29031
-- Group        : B
-- Course       : INSY 8311
-- Project      : FarmTrack - Farming System Database
-- Phase        : IV
-- File         : 09_cascade_tests.sql
-- Purpose      : Demonstrate referential integrity rules
-- ============================================================

SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100
SET FEEDBACK ON
SET AUTOCOMMIT OFF
SET NULL '[NULL]'

WHENEVER SQLERROR CONTINUE NONE

SHOW USER
SHOW CON_NAME

PROMPT FARMTRACK - REFERENTIAL INTEGRITY TESTS

SAVEPOINT before_cascade_tests;

-- Prepare temporary test records

INSERT INTO household (HouseholdID)
VALUES ('TEST_RI_001');

INSERT INTO crop (CropCode, CropName)
VALUES (999, 'TEST_CROP');

INSERT INTO fertilizer_source (SourceCode, SourceName)
VALUES (1, 'TEST_SOURCE');

INSERT INTO plot
(HouseholdID, Season, PlotNumber, PlotArea)
VALUES
('TEST_RI_001', 1, 1, 2.5);

INSERT INTO crop_production
(HouseholdID, Season, PlotNumber,
CropEntryNumber, CropCode,
SowingPeriodCode, TotalHarvestQuantity)
VALUES
('TEST_RI_001', 1, 1, 1, 999, 1, 100);

INSERT INTO plot_fertilizer
(HouseholdID, Season, PlotNumber,
Used, MainSource, OtherSource)
VALUES
('TEST_RI_001', 1, 1, 1, 1, NULL);

-- TEST 1: NO ACTION - HOUSEHOLD

PROMPT =========================================
PROMPT TEST 1 - NO ACTION: HOUSEHOLD
PROMPT Expected error: ORA-02292
PROMPT =========================================

DELETE FROM household
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS household_remaining
FROM household
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS plot_remaining
FROM plot
WHERE HouseholdID = 'TEST_RI_001';

-- TEST 2: NO ACTION - CROP

PROMPT =========================================
PROMPT TEST 2 - NO ACTION: CROP
PROMPT Expected error: ORA-02292
PROMPT =========================================

DELETE FROM crop
WHERE CropCode = 999;

SELECT COUNT(*) AS crop_remaining
FROM crop
WHERE CropCode = 999;

SELECT COUNT(*) AS production_remaining
FROM crop_production
WHERE HouseholdID = 'TEST_RI_001';

-- TEST 3: SET NULL

PROMPT =========================================
PROMPT TEST 3 - ON DELETE SET NULL
PROMPT =========================================

PROMPT Before deleting fertilizer source

SELECT HouseholdID, Used, MainSource
FROM plot_fertilizer
WHERE HouseholdID = 'TEST_RI_001';

DELETE FROM fertilizer_source
WHERE SourceCode = 1;

PROMPT After deleting fertilizer source

SELECT HouseholdID, Used, MainSource
FROM plot_fertilizer
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS source_remaining
FROM fertilizer_source
WHERE SourceCode = 1;

SELECT COUNT(*) AS child_with_null_source
FROM plot_fertilizer
WHERE HouseholdID = 'TEST_RI_001'
AND MainSource IS NULL;

-- TEST 4: CASCADE

PROMPT =========================================
PROMPT TEST 4 - ON DELETE CASCADE
PROMPT =========================================

PROMPT Before deleting parent plot

SELECT COUNT(*) AS production_before
FROM crop_production
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS fertilizer_before
FROM plot_fertilizer
WHERE HouseholdID = 'TEST_RI_001';

DELETE FROM plot
WHERE HouseholdID = 'TEST_RI_001'
AND Season = 1
AND PlotNumber = 1;

PROMPT After deleting parent plot

SELECT COUNT(*) AS plot_after
FROM plot
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS production_after
FROM crop_production
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS fertilizer_after
FROM plot_fertilizer
WHERE HouseholdID = 'TEST_RI_001';

-- TEST 5: DELETE WITHOUT DEPENDENT CHILDREN

PROMPT =========================================
PROMPT TEST 5 - DELETE HOUSEHOLD WITHOUT CHILDREN
PROMPT =========================================

DELETE FROM household
WHERE HouseholdID = 'TEST_RI_001';

SELECT COUNT(*) AS household_after
FROM household
WHERE HouseholdID = 'TEST_RI_001';

-- Rollback all temporary test data

PROMPT =========================================
PROMPT FINAL VALIDATION AND CLEANUP
PROMPT =========================================

ROLLBACK TO before_cascade_tests;

SELECT 'HOUSEHOLD' AS table_name, COUNT() AS total_rows
FROM household
UNION ALL
SELECT 'CROP', COUNT() FROM crop
UNION ALL
SELECT 'FERTILIZER_SOURCE', COUNT() FROM fertilizer_source
UNION ALL
SELECT 'PLOT', COUNT() FROM plot
UNION ALL
SELECT 'CROP_PRODUCTION', COUNT() FROM crop_production
UNION ALL
SELECT 'PLOT_FERTILIZER', COUNT() FROM plot_fertilizer;

COLUMN TABLE_NAME FORMAT A20
COLUMN CONSTRAINT_NAME FORMAT A40
COLUMN DELETE_RULE FORMAT A15

SELECT table_name,
constraint_name,
delete_rule,
status,
validated
FROM user_constraints
WHERE constraint_type = 'R'
ORDER BY table_name, constraint_name;

SHOW CON_NAME

PROMPT END OF REFERENTIAL INTEGRITY TESTS

SET NULL ''
SET ECHO OFF
