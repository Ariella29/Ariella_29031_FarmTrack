-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Course: INSY 8311
-- Project: FarmTrack
-- Phase IV - Final database validation

SET DEFINE OFF
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW USER
SHOW CON_NAME

PROMPT TEST 1 - FINAL TABLE RECORD COUNTS

SELECT 'HOUSEHOLD' AS TableName,
       COUNT(1) AS Records FROM household
UNION ALL
SELECT 'CROP', COUNT(1) FROM crop
UNION ALL
SELECT 'FERTILIZER_SOURCE',
       COUNT(1) FROM fertilizer_source
UNION ALL
SELECT 'PLOT', COUNT(1) FROM plot
UNION ALL
SELECT 'CROP_PRODUCTION',
       COUNT(1) FROM crop_production
UNION ALL
SELECT 'PLOT_FERTILIZER',
       COUNT(1) FROM plot_fertilizer;

PROMPT TEST 2 - SOURCE RECORD RECONCILIATION

SELECT
    (SELECT COUNT(1) FROM stg_farmtrack_raw)
        AS RawRecords,
    (SELECT COUNT(1) FROM stg_plot_clean)
        AS CleanPlots,
    (SELECT COUNT(1) FROM plot)
        AS LoadedPlots,
    (SELECT COUNT(1) FROM plot_fertilizer)
        AS LoadedFertilizer
FROM dual;

SELECT
    (SELECT SUM(CropCount) FROM stg_plot_clean)
        AS DeclaredEntries,
    (SELECT COUNT(1) FROM stg_crop_clean)
        AS CleanEntries,
    (SELECT COUNT(1) FROM crop_production)
        AS LoadedEntries
FROM dual;

PROMPT TEST 3 - ORPHAN RECORD VALIDATION

SELECT 'PLOT_HOUSEHOLD' AS Relationship,
       COUNT(1) AS Orphans
FROM plot p
WHERE NOT EXISTS (
    SELECT 1 FROM household h
    WHERE h.HouseholdID = p.HouseholdID
)
UNION ALL
SELECT 'PRODUCTION_PLOT', COUNT(1)
FROM crop_production cp
WHERE NOT EXISTS (
    SELECT 1 FROM plot p
    WHERE p.HouseholdID = cp.HouseholdID
    AND p.Season = cp.Season
    AND p.PlotNumber = cp.PlotNumber
)
UNION ALL
SELECT 'PRODUCTION_CROP', COUNT(1)
FROM crop_production cp
WHERE NOT EXISTS (
    SELECT 1 FROM crop c
    WHERE c.CropCode = cp.CropCode
)
UNION ALL
SELECT 'FERTILIZER_PLOT', COUNT(1)
FROM plot_fertilizer pf
WHERE NOT EXISTS (
    SELECT 1 FROM plot p
    WHERE p.HouseholdID = pf.HouseholdID
    AND p.Season = pf.Season
    AND p.PlotNumber = pf.PlotNumber
)
UNION ALL
SELECT 'FERTILIZER_SOURCE', COUNT(1)
FROM plot_fertilizer pf
WHERE pf.MainSource IS NOT NULL
AND NOT EXISTS (
    SELECT 1 FROM fertilizer_source fs
    WHERE fs.SourceCode = pf.MainSource
);

PROMPT TEST 4 - CONSTRAINT VALIDATION

SELECT constraint_type,
       status,
       validated,
       COUNT(1) AS TotalConstraints
FROM user_constraints
WHERE table_name IN (
    'HOUSEHOLD',
    'CROP',
    'FERTILIZER_SOURCE',
    'PLOT',
    'CROP_PRODUCTION',
    'PLOT_FERTILIZER'
)
GROUP BY constraint_type, status, validated
ORDER BY constraint_type;

SELECT COUNT(1) AS InvalidConstraints
FROM user_constraints
WHERE table_name IN (
    'HOUSEHOLD',
    'CROP',
    'FERTILIZER_SOURCE',
    'PLOT',
    'CROP_PRODUCTION',
    'PLOT_FERTILIZER'
)
AND (
    status <> 'ENABLED'
    OR validated <> 'VALIDATED'
);

PROMPT TEST 5 - INDEX VALIDATION

COLUMN INDEX_NAME FORMAT A35
COLUMN TABLE_NAME FORMAT A25
COLUMN TABLESPACE_NAME FORMAT A25

SELECT index_name,
       table_name,
       tablespace_name,
       status
FROM user_indexes
WHERE table_name IN (
    'HOUSEHOLD',
    'CROP',
    'FERTILIZER_SOURCE',
    'PLOT',
    'CROP_PRODUCTION',
    'PLOT_FERTILIZER'
)
ORDER BY table_name, index_name;

PROMPT TEST 6 - REPORTING VIEW

COLUMN CropName FORMAT A35
COLUMN HouseholdID FORMAT A20

SELECT HouseholdID,
       Season,
       PlotNumber,
       CropName,
       TotalHarvestQuantity
FROM vw_crop_production_report
FETCH FIRST 10 ROWS ONLY;

PROMPT TEST 7 - SUMMARY VIEW

SELECT Season,
       CropName,
       ProductionRecords,
       HouseholdCount
FROM vw_crop_season_summary
ORDER BY ProductionRecords DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT TEST 8 - PROTECTED FERTILIZER VIEW

COLUMN FertilizerUsed FORMAT A15
COLUMN SourceName FORMAT A35

SELECT HouseholdID,
       Season,
       PlotNumber,
       FertilizerUsed,
       SourceName
FROM vw_fertilizer_report
WHERE FertilizerUsed = 'Yes'
FETCH FIRST 10 ROWS ONLY;

PROMPT TEST 9 - JOIN QUERY

SELECT c.CropName,
       COUNT(1) AS ProductionRecords
FROM crop_production cp
JOIN crop c
ON c.CropCode = cp.CropCode
GROUP BY c.CropName
ORDER BY ProductionRecords DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT TEST 10 - GROUP BY QUERY

SELECT Season,
       COUNT(1) AS TotalPlots,
       ROUND(AVG(PlotArea), 4) AS AveragePlotArea
FROM plot
GROUP BY Season
ORDER BY Season;

PROMPT TEST 11 - SUBQUERY

SELECT COUNT(1) AS AboveAveragePlots
FROM plot
WHERE PlotArea > (
    SELECT AVG(PlotArea)
    FROM plot
);

PROMPT TEST 12 - FERTILIZER USAGE ANALYSIS

SELECT
    CASE Used
        WHEN 1 THEN 'Yes'
        WHEN 2 THEN 'No'
    END AS FertilizerUsed,
    COUNT(1) AS TotalPlots,
    ROUND(
        COUNT(1) * 100 /
        (SELECT COUNT(1) FROM plot_fertilizer),
        2
    ) AS Percentage
FROM plot_fertilizer
GROUP BY Used
ORDER BY Used;

PROMPT TEST 13 - VIEW STATUS

COLUMN OBJECT_NAME FORMAT A35

SELECT object_name, status
FROM user_objects
WHERE object_type = 'VIEW'
ORDER BY object_name;

SHOW CON_NAME

PROMPT FINAL DATABASE VALIDATION QUERIES COMPLETED

SET ECHO OFF