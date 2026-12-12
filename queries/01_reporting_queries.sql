-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack
-- Phase IV - Reporting queries

SET LINESIZE 200
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

-- Query 1: JOIN

SELECT c.CropName, COUNT(1) AS ProductionRecords
FROM crop_production cp
JOIN crop c ON cp.CropCode = c.CropCode
GROUP BY c.CropName
ORDER BY ProductionRecords DESC
FETCH FIRST 10 ROWS ONLY;

-- Query 2: GROUP BY

SELECT Season,
       COUNT(1) AS TotalPlots,
       ROUND(AVG(PlotArea), 4) AS AveragePlotArea
FROM plot
GROUP BY Season
ORDER BY Season;

-- Query 3: Subquery

SELECT COUNT(1) AS AboveAveragePlots
FROM plot
WHERE PlotArea > (
    SELECT AVG(PlotArea) FROM plot
);

-- Query 4: Reporting view

SELECT *
FROM vw_crop_production_report
FETCH FIRST 10 ROWS ONLY;

-- Query 5: Summary view

SELECT *
FROM vw_crop_season_summary
ORDER BY ProductionRecords DESC
FETCH FIRST 10 ROWS ONLY;

-- Query 6: Protected view

SELECT *
FROM vw_fertilizer_report
WHERE FertilizerUsed = 'Yes'
FETCH FIRST 10 ROWS ONLY;