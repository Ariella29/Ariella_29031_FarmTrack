-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Test 16 - Final database validation

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET LINESIZE 160
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

PROMPT ===== FINAL PL/SQL OBJECT STATUS =====

COLUMN object_name FORMAT A35
COLUMN object_type FORMAT A15
COLUMN status FORMAT A10

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'FN_VALID_SEASON',
    'FN_CROP_NAME',
    'FN_PLOT_CROP_COUNT',
    'PR_REGISTER_PLOT',
    'PR_ADD_CROP_PRODUCTION',
    'PR_UPDATE_PLOT_AREA',
    'PKG_FARMTRACK_REPORTING'
)
ORDER BY object_type, object_name;

PROMPT ===== COMPILATION ERROR CHECK =====

SELECT COUNT(1) AS compilation_errors
FROM user_errors
WHERE attribute = 'ERROR'
  AND name IN (
    'FN_VALID_SEASON',
    'FN_CROP_NAME',
    'FN_PLOT_CROP_COUNT',
    'PR_REGISTER_PLOT',
    'PR_ADD_CROP_PRODUCTION',
    'PR_UPDATE_PLOT_AREA',
    'PKG_FARMTRACK_REPORTING'
);

PROMPT ===== ORIGINAL DATA PRESERVATION =====

COLUMN table_name FORMAT A25
COLUMN test_status FORMAT A12

WITH table_counts AS (
    SELECT 'HOUSEHOLD' AS table_name,
           3717 AS expected_count,
           COUNT(1) AS actual_count
    FROM household
    UNION ALL
    SELECT 'CROP', 75, COUNT(1)
    FROM crop
    UNION ALL
    SELECT 'FERTILIZER_SOURCE', 6, COUNT(1)
    FROM fertilizer_source
    UNION ALL
    SELECT 'PLOT', 32616, COUNT(1)
    FROM plot
    UNION ALL
    SELECT 'CROP_PRODUCTION', 74549, COUNT(1)
    FROM crop_production
    UNION ALL
    SELECT 'PLOT_FERTILIZER', 32616, COUNT(1)
    FROM plot_fertilizer
)
SELECT table_name,
       expected_count,
       actual_count,
       CASE
           WHEN expected_count = actual_count THEN 'PASS'
           ELSE 'FAIL'
       END AS test_status
FROM table_counts
UNION ALL
SELECT 'TOTAL',
       SUM(expected_count),
       SUM(actual_count),
       CASE
           WHEN SUM(
               CASE
                   WHEN expected_count <> actual_count THEN 1
                   ELSE 0
               END
           ) = 0 THEN 'PASS'
           ELSE 'FAIL'
       END
FROM table_counts;

PROMPT ===== TEMPORARY TEST DATA CHECK =====

SELECT COUNT(1) AS remaining_test_households
FROM household
WHERE HouseholdID IN (
    'FT_TEST_29031_FN',
    'FT_TEST_29031_PR',
    'FT_TEST_29031_TX'
);

SELECT COUNT(1) AS remaining_test_plots
FROM plot
WHERE HouseholdID IN (
    'FT_TEST_29031_FN',
    'FT_TEST_29031_PR',
    'FT_TEST_29031_TX'
);

SELECT COUNT(1) AS remaining_test_production
FROM crop_production
WHERE HouseholdID IN (
    'FT_TEST_29031_FN',
    'FT_TEST_29031_PR',
    'FT_TEST_29031_TX'
);

PROMPT ===== REFERENTIAL INTEGRITY CHECK =====

SELECT COUNT(1) AS orphan_plots
FROM plot p
WHERE NOT EXISTS (
    SELECT 1
    FROM household h
    WHERE h.HouseholdID = p.HouseholdID
);

SELECT COUNT(1) AS orphan_production_plots
FROM crop_production cp
WHERE NOT EXISTS (
    SELECT 1
    FROM plot p
    WHERE p.HouseholdID = cp.HouseholdID
      AND p.Season = cp.Season
      AND p.PlotNumber = cp.PlotNumber
);

SELECT COUNT(1) AS orphan_crop_codes
FROM crop_production cp
WHERE NOT EXISTS (
    SELECT 1
    FROM crop c
    WHERE c.CropCode = cp.CropCode
);

SELECT COUNT(1) AS orphan_fertilizer_plots
FROM plot_fertilizer pf
WHERE NOT EXISTS (
    SELECT 1
    FROM plot p
    WHERE p.HouseholdID = pf.HouseholdID
      AND p.Season = pf.Season
      AND p.PlotNumber = pf.PlotNumber
);

SELECT COUNT(1) AS orphan_fertilizer_sources
FROM plot_fertilizer pf
WHERE pf.MainSource IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM fertilizer_source fs
    WHERE fs.SourceCode = pf.MainSource
);

PROMPT ===== CONSTRAINT STATUS =====

SELECT status, validated, COUNT(1) AS constraint_count
FROM user_constraints
WHERE table_name IN (
    'HOUSEHOLD',
    'CROP',
    'FERTILIZER_SOURCE',
    'PLOT',
    'CROP_PRODUCTION',
    'PLOT_FERTILIZER'
)
GROUP BY status, validated;

PROMPT ===== FINAL OBJECT COUNT =====

SELECT COUNT(1) AS valid_plsql_objects
FROM user_objects
WHERE status = 'VALID'
  AND object_name IN (
    'FN_VALID_SEASON',
    'FN_CROP_NAME',
    'FN_PLOT_CROP_COUNT',
    'PR_REGISTER_PLOT',
    'PR_ADD_CROP_PRODUCTION',
    'PR_UPDATE_PLOT_AREA',
    'PKG_FARMTRACK_REPORTING'
);

SHOW CON_NAME

PROMPT ===== END OF PHASE V DATABASE VALIDATION =====
