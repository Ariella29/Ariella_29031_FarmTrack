
-- ============================================================
-- Student Name : IRIZA NTAGANDA Ariella
-- Student ID   : 29031
-- Group        : B
-- Course       : INSY 8311 - Database Development with PL/SQL
-- Project      : FarmTrack - Farming System Database
-- Phase        : IV - Tables and Data Loading
-- File         : 08_constraint_tests.sql
-- Purpose      : Demonstrate database constraint enforcement
-- ============================================================

SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100
SET FEEDBACK ON
SET AUTOCOMMIT OFF

WHENEVER SQLERROR CONTINUE NONE

SHOW USER
SHOW CON_NAME

PROMPT ========================================
PROMPT FARMTRACK - CONSTRAINT ENFORCEMENT TESTS
PROMPT ========================================

SAVEPOINT before_constraint_tests;

-- ============================================
-- TEST 1: PRIMARY KEY
-- Expected error: ORA-00001
-- ============================================

PROMPT TEST 1 - Duplicate primary key

INSERT INTO household (HouseholdID)
VALUES ('TEST_HH_001');

INSERT INTO household (HouseholdID)
VALUES ('TEST_HH_001');

-- ============================================
-- TEST 2: NOT NULL
-- Expected error: ORA-01400
-- ============================================

PROMPT TEST 2 - Missing mandatory crop name

INSERT INTO crop (CropCode, CropName)
VALUES (999, NULL);

-- ============================================
-- TEST 3: FOREIGN KEY
-- Expected error: ORA-02291
-- ============================================

PROMPT TEST 3 - Nonexistent parent household

INSERT INTO plot
    (HouseholdID, Season, PlotNumber, PlotArea)
VALUES
    ('NONEXISTENT_HH', 1, 1, 2.5);

-- ============================================
-- TEST 4: CHECK - Invalid season
-- Expected error: ORA-02290
-- ============================================

PROMPT TEST 4 - Invalid season

INSERT INTO plot
    (HouseholdID, Season, PlotNumber, PlotArea)
VALUES
    ('TEST_HH_001', 9, 1, 2.5);

-- ============================================
-- TEST 5: CHECK - Negative plot area
-- Expected error: ORA-02290
-- ============================================

PROMPT TEST 5 - Negative plot area

INSERT INTO plot
    (HouseholdID, Season, PlotNumber, PlotArea)
VALUES
    ('TEST_HH_001', 1, 1, -5);

-- ============================================
-- TEST 6: UNIQUE constraint
-- Expected error: ORA-00001
-- ============================================

PROMPT TEST 6 - Duplicate fertilizer source name

INSERT INTO fertilizer_source
    (SourceCode, SourceName)
VALUES
    (1, 'TEST_SOURCE');

INSERT INTO fertilizer_source
    (SourceCode, SourceName)
VALUES
    (2, 'TEST_SOURCE');

-- ============================================
-- TEST 7: CHECK - Invalid fertilizer source
-- Expected error: ORA-02290
-- ============================================

PROMPT TEST 7 - Invalid fertilizer source code

INSERT INTO fertilizer_source
    (SourceCode, SourceName)
VALUES
    (9, 'INVALID_SOURCE');

-- ============================================
-- TEST 8: DEFAULT and IDENTITY
-- Expected result: Successful insertion
-- ============================================

PROMPT TEST 8 - Automatic ID and timestamp

INSERT INTO crop (CropCode, CropName)
VALUES (999, 'TEST_CROP');

INSERT INTO plot
    (HouseholdID, Season, PlotNumber, PlotArea)
VALUES
    ('TEST_HH_001', 1, 1, 2.5);

INSERT INTO crop_production
    (HouseholdID, Season, PlotNumber,
     CropEntryNumber, CropCode,
     SowingPeriodCode, TotalHarvestQuantity)
VALUES
    ('TEST_HH_001', 1, 1, 1, 999, 1, 100);

SELECT ProductionID,
       HouseholdID,
       CropCode,
       CreatedAt
FROM crop_production
WHERE HouseholdID = 'TEST_HH_001';

-- ============================================
-- TEST 9: Composite UNIQUE constraint
-- Expected error: ORA-00001
-- ============================================

PROMPT TEST 9 - Duplicate crop entry

INSERT INTO crop_production
    (HouseholdID, Season, PlotNumber,
     CropEntryNumber, CropCode,
     SowingPeriodCode, TotalHarvestQuantity)
VALUES
    ('TEST_HH_001', 1, 1, 1, 999, 1, 200);

-- ============================================
-- TEST 10: Invalid UPDATE
-- Expected error: ORA-02290
-- ============================================

PROMPT TEST 10 - Invalid harvest quantity update

UPDATE crop_production
SET TotalHarvestQuantity = -100
WHERE HouseholdID = 'TEST_HH_001';

-- ============================================
-- CLEANUP: Remove all temporary test records
-- ============================================

PROMPT Rolling back temporary test data

ROLLBACK TO before_constraint_tests;

-- ============================================
-- FINAL CONSTRAINT VALIDATION
-- ============================================

PROMPT Constraint status summary

SELECT constraint_type,
       status,
       validated,
       COUNT(*) AS total
FROM user_constraints
GROUP BY constraint_type, status, validated
ORDER BY constraint_type;

PROMPT Checking for disabled or unvalidated constraints

SELECT COUNT(*) AS invalid_constraints
FROM user_constraints
WHERE status <> 'ENABLED'
   OR validated <> 'VALIDATED';

PROMPT Checking that test records were removed

SELECT COUNT(*) AS remaining_test_households
FROM household
WHERE HouseholdID = 'TEST_HH_001';

PROMPT ========================================
PROMPT END OF CONSTRAINT TESTS
PROMPT ========================================

SET ECHO OFF
