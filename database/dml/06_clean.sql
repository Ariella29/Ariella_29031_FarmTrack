-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Course: INSY 8311
-- Project: FarmTrack
-- Phase IV - Data cleaning and profiling

SET DEFINE OFF
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SHOW USER
SHOW CON_NAME

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

PROMPT RAW STAGING RECORD COUNT

SELECT COUNT(1) AS raw_records
FROM stg_farmtrack_raw;

PROMPT STEP 1 - IDENTIFY WHITESPACE

SELECT COUNT(1) AS household_whitespace
FROM stg_farmtrack_raw
WHERE hhid <> TRIM(hhid);

SELECT COUNT(1) AS other_source_whitespace
FROM stg_farmtrack_raw
WHERE s4_q5_o <> TRIM(s4_q5_o)
OR (s4_q5_o IS NOT NULL AND TRIM(s4_q5_o) IS NULL);

PROMPT STEP 2 - CREATE CLEAN PLOT DATA

CREATE TABLE stg_plot_clean
TABLESPACE FARMTRACK_DATA AS
SELECT DISTINCT
    TRIM(hhid) AS HouseholdID,
    TO_NUMBER(TRIM(Season)) AS Season,
    TO_NUMBER(TRIM(s2q1)) AS PlotNumber,
    TO_NUMBER(TRIM(s2q2)) AS PlotArea,
    TO_NUMBER(TRIM(s3_q3)) AS CropCount,
    TO_NUMBER(TRIM(s4_q4)) AS Used,
    TO_NUMBER(TRIM(s4_q5)) AS MainSource,
    TRIM(s4_q5_o) AS OtherSource
FROM stg_farmtrack_raw;

PROMPT STEP 3 - CLEAN PLOT COUNTS

SELECT COUNT(1) AS clean_plot_records
FROM stg_plot_clean;

SELECT COUNT(DISTINCT HouseholdID) AS unique_households
FROM stg_plot_clean;

SELECT COUNT(1) AS duplicate_plot_keys
FROM (
    SELECT HouseholdID, Season, PlotNumber
    FROM stg_plot_clean
    GROUP BY HouseholdID, Season, PlotNumber
    HAVING COUNT(1) > 1
);

PROMPT STEP 4 - VALIDATE PLOT VALUES

SELECT COUNT(1) AS invalid_plots
FROM stg_plot_clean
WHERE HouseholdID IS NULL
OR LENGTH(HouseholdID) > 20
OR Season IS NULL
OR Season NOT IN (1,2,3)
OR PlotNumber IS NULL
OR PlotNumber <= 0
OR PlotNumber > 99999
OR PlotNumber <> TRUNC(PlotNumber)
OR PlotArea IS NULL
OR PlotArea < 0;

PROMPT STEP 5 - VALIDATE FERTILIZER VALUES

SELECT COUNT(1) AS invalid_fertilizer
FROM stg_plot_clean
WHERE Used IS NULL
OR Used NOT IN (1,2)
OR MainSource NOT IN (1,2,3,4,5,6)
OR (Used = 1 AND MainSource IS NULL)
OR (Used = 2 AND MainSource IS NOT NULL)
OR LENGTH(OtherSource) > 100;

PROMPT STEP 6 - NORMALIZE CROP ENTRIES

CREATE TABLE stg_crop_clean
TABLESPACE FARMTRACK_DATA AS
SELECT
    TRIM(hhid) AS HouseholdID,
    TO_NUMBER(TRIM(Season)) AS Season,
    TO_NUMBER(TRIM(s2q1)) AS PlotNumber,
    TO_NUMBER(entry_no) AS CropEntryNumber,
    TO_NUMBER(TRIM(crop_code)) AS CropCode,
    TO_NUMBER(TRIM(sowing_code)) AS SowingPeriodCode,
    TO_NUMBER(TRIM(harvest_qty)) AS TotalHarvestQuantity,
    TO_NUMBER(TRIM(harvest_unit)) AS HarvestUnit
FROM stg_farmtrack_raw
UNPIVOT INCLUDE NULLS (
    (crop_code, sowing_code, harvest_qty, harvest_unit)
    FOR entry_no IN (
        (s3_q4_1,s3_q7_1,s3_q20_1,s3_q17_1) AS '1',
        (s3_q4_2,s3_q7_2,s3_q20_2,s3_q17_2) AS '2',
        (s3_q4_3,s3_q7_3,s3_q20_3,s3_q17_3) AS '3',
        (s3_q4_4,s3_q7_4,s3_q20_4,s3_q17_4) AS '4',
        (s3_q4_5,s3_q7_5,s3_q20_5,s3_q17_5) AS '5',
        (s3_q4_6,s3_q7_6,s3_q20_6,s3_q17_6) AS '6',
        (s3_q4_7,s3_q7_7,s3_q20_7,s3_q17_7) AS '7'
    )
)
WHERE TRIM(crop_code) IS NOT NULL;

PROMPT STEP 7 - VALIDATE CROP RECORDS

SELECT COUNT(1) AS clean_crop_records
FROM stg_crop_clean;

SELECT COUNT(DISTINCT CropCode) AS unique_crop_codes
FROM stg_crop_clean;

SELECT COUNT(1) AS invalid_crop_records
FROM stg_crop_clean
WHERE CropCode NOT BETWEEN 1 AND 999
OR CropCode <> TRUNC(CropCode)
OR SowingPeriodCode NOT BETWEEN 1 AND 26
OR SowingPeriodCode <> TRUNC(SowingPeriodCode)
OR TotalHarvestQuantity < 0;

PROMPT STEP 8 - HARVEST UNIT DISTRIBUTION

SELECT HarvestUnit, COUNT(1) AS records
FROM stg_crop_clean
GROUP BY HarvestUnit
ORDER BY HarvestUnit;

PROMPT STEP 9 - CROP COUNT RECONCILIATION

SELECT SUM(CropCount) AS declared_crop_entries
FROM stg_plot_clean;

SELECT COUNT(1) AS extracted_crop_entries
FROM stg_crop_clean;

PROMPT STEP 10 - FERTILIZER DISTRIBUTION

SELECT Used, COUNT(1) AS records
FROM stg_plot_clean
GROUP BY Used
ORDER BY Used;

SHOW CON_NAME

PROMPT DATA CLEANING AND PROFILING COMPLETED

SET ECHO OFF
