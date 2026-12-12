-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack
-- Course: INSY 8311
-- Phase IV - Views

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW USER
SHOW CON_NAME

PROMPT VIEW 1 - CROP PRODUCTION REPORT

CREATE OR REPLACE VIEW vw_crop_production_report AS
SELECT cp.ProductionID,
       cp.HouseholdID,
       cp.Season,
       cp.PlotNumber,
       p.PlotArea,
       cp.CropEntryNumber,
       c.CropCode,
       c.CropName,
       cp.SowingPeriodCode,
       cp.TotalHarvestQuantity,
       cp.CreatedAt
FROM crop_production cp
JOIN crop c ON cp.CropCode = c.CropCode
JOIN plot p ON cp.HouseholdID = p.HouseholdID
AND cp.Season = p.Season
AND cp.PlotNumber = p.PlotNumber;

PROMPT VIEW 2 - CROP SEASON SUMMARY

CREATE OR REPLACE VIEW vw_crop_season_summary AS
SELECT cp.Season,
       c.CropCode,
       c.CropName,
       COUNT(1) AS ProductionRecords,
       COUNT(DISTINCT cp.HouseholdID) AS HouseholdCount
FROM crop_production cp
JOIN crop c ON cp.CropCode = c.CropCode
GROUP BY cp.Season, c.CropCode, c.CropName;

PROMPT VIEW 3 - PROTECTED FERTILIZER REPORT

CREATE OR REPLACE VIEW vw_fertilizer_report AS
SELECT pf.HouseholdID,
       pf.Season,
       pf.PlotNumber,
       p.PlotArea,
       CASE pf.Used
           WHEN 1 THEN 'Yes'
           WHEN 2 THEN 'No'
       END AS FertilizerUsed,
       fs.SourceName,
       pf.OtherSource
FROM plot_fertilizer pf
JOIN plot p ON pf.HouseholdID = p.HouseholdID
AND pf.Season = p.Season
AND pf.PlotNumber = p.PlotNumber
LEFT JOIN fertilizer_source fs
ON pf.MainSource = fs.SourceCode
WITH READ ONLY;

PROMPT FINAL VIEW VALIDATION

COLUMN OBJECT_NAME FORMAT A35
COLUMN OBJECT_TYPE FORMAT A15
COLUMN STATUS FORMAT A10

SELECT object_name, object_type, status
FROM user_objects
WHERE object_type = 'VIEW'
ORDER BY object_name;

COLUMN VIEW_NAME FORMAT A35

SELECT view_name, read_only
FROM user_views
ORDER BY view_name;

PROMPT TEST VIEW 1

SELECT * FROM vw_crop_production_report
FETCH FIRST 10 ROWS ONLY;

PROMPT TEST VIEW 2

SELECT * FROM vw_crop_season_summary
FETCH FIRST 10 ROWS ONLY;

PROMPT TEST VIEW 3

SELECT * FROM vw_fertilizer_report
FETCH FIRST 10 ROWS ONLY;

SHOW CON_NAME

PROMPT VIEW CREATION COMPLETED

SET ECHO OFF
