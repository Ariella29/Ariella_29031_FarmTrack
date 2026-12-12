# Student: IRIZA NTAGANDA Ariella
# Student ID: 29031
# Group: B
# Course: INSY 8311
# Project: FarmTrack
# Phase IV - Permanent data loading

from pathlib import Path
import json
import pandas as pd

root = Path.cwd()

with open(root / "data/staging/value_labels.json",
          encoding="utf-8") as f:
    labels = json.load(f)

df = pd.read_csv(root / "data/staging/raw_farmtrack.csv")
df.columns = df.columns.str.lower()

crop_codes = set()

for i in range(1, 8):
    crop_codes.update(
        int(v) for v in df[f"s3_q4_{i}"].dropna()
    )

crop_labels = labels["S3_Q4_1"]

source_labels = next(
    v for k, v in labels.items()
    if k.lower() == "s4_q5"
)

def sql_text(value):
    value = " ".join(str(value).split())
    if not value or len(value) > 100:
        raise ValueError(f"Invalid label: {value}")
    return "'" + value.replace("'", "''") + "'"

sql = [
    "-- Student: IRIZA NTAGANDA Ariella",
    "-- Student ID: 29031",
    "-- Group: B",
    "-- Course: INSY 8311",
    "-- Project: FarmTrack",
    "-- Phase IV - Permanent data loading",
    "SET DEFINE OFF",
    "SET ECHO ON",
    "SET SERVEROUTPUT ON",
    "SET LINESIZE 200",
    "SET PAGESIZE 100",
    "WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK",
    "SHOW USER",
    "SHOW CON_NAME",
    """
DECLARE
    v_count NUMBER;
BEGIN
    SELECT
        (SELECT COUNT(1) FROM household) +
        (SELECT COUNT(1) FROM crop) +
        (SELECT COUNT(1) FROM fertilizer_source) +
        (SELECT COUNT(1) FROM plot) +
        (SELECT COUNT(1) FROM crop_production) +
        (SELECT COUNT(1) FROM plot_fertilizer)
    INTO v_count FROM dual;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001, 'Target tables are not empty'
        );
    END IF;
END;
/

PROMPT STEP 1 - LOAD HOUSEHOLDS

INSERT INTO household (HouseholdID)
SELECT DISTINCT HouseholdID
FROM stg_plot_clean;

PROMPT STEP 2 - LOAD CROP LOOKUP
"""
]

for code in sorted(crop_codes):
    name = sql_text(crop_labels[str(code)])
    sql.append(
        f"INSERT INTO crop (CropCode, CropName) "
        f"VALUES ({code}, {name});"
    )

sql.append("PROMPT STEP 3 - LOAD FERTILIZER SOURCES")

for code in range(1, 7):
    name = sql_text(source_labels[str(code)])
    sql.append(
        "INSERT INTO fertilizer_source "
        "(SourceCode, SourceName) "
        f"VALUES ({code}, {name});"
    )

sql.append("""
PROMPT STEP 4 - LOAD PLOTS

INSERT INTO plot (
    HouseholdID, Season, PlotNumber, PlotArea
)
SELECT HouseholdID, Season, PlotNumber, PlotArea
FROM stg_plot_clean;

PROMPT STEP 5 - LOAD CROP PRODUCTION

INSERT INTO crop_production (
    HouseholdID,
    Season,
    PlotNumber,
    CropEntryNumber,
    CropCode,
    SowingPeriodCode,
    TotalHarvestQuantity
)
SELECT
    HouseholdID,
    Season,
    PlotNumber,
    CropEntryNumber,
    CropCode,
    SowingPeriodCode,
    TotalHarvestQuantity
FROM stg_crop_clean;

PROMPT STEP 6 - LOAD PLOT FERTILIZER

INSERT INTO plot_fertilizer (
    HouseholdID,
    Season,
    PlotNumber,
    Used,
    MainSource,
    OtherSource
)
SELECT
    HouseholdID,
    Season,
    PlotNumber,
    Used,
    MainSource,
    OtherSource
FROM stg_plot_clean;

PROMPT STEP 7 - RECONCILE RECORD COUNTS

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

DECLARE
    v_h NUMBER;
    v_c NUMBER;
    v_f NUMBER;
    v_p NUMBER;
    v_cp NUMBER;
    v_pf NUMBER;
BEGIN
    SELECT COUNT(1) INTO v_h FROM household;
    SELECT COUNT(1) INTO v_c FROM crop;
    SELECT COUNT(1) INTO v_f FROM fertilizer_source;
    SELECT COUNT(1) INTO v_p FROM plot;
    SELECT COUNT(1) INTO v_cp FROM crop_production;
    SELECT COUNT(1) INTO v_pf FROM plot_fertilizer;

    IF v_h <> 3717 OR v_c <> 75
       OR v_f <> 6 OR v_p <> 32616
       OR v_cp <> 74549 OR v_pf <> 32616
    THEN
        RAISE_APPLICATION_ERROR(
            -20002, 'Record count reconciliation failed'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'ALL EXPECTED RECORD COUNTS MATCH'
    );
END;
/

COMMIT;

PROMPT ALL SIX TABLES LOADED SUCCESSFULLY

SHOW CON_NAME

SET ECHO OFF
""")

path = root / "database/dml/07_load_tables.sql"

path.write_text(
    "\n".join(sql),
    encoding="utf-8"
)

print("Unique crop codes:", len(crop_codes))
print("Fertilizer sources:", 6)
print("Created:", path)
print("LOAD SCRIPT GENERATION COMPLETED")