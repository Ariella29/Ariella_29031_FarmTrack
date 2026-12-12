# Student: IRIZA NTAGANDA Ariella
# Student ID: 29031
# Group: B
# Project: FarmTrack
# Phase IV - Oracle staging preparation

from pathlib import Path
import csv

root = Path.cwd()
dml = root / "database/dml"
dml.mkdir(parents=True, exist_ok=True)

with open(
    root / "data/staging/raw_farmtrack.csv",
    encoding="utf-8",
    newline=""
) as f:
    columns = next(csv.reader(f))

header = """-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Course: INSY 8311
-- Project: FarmTrack
-- Phase IV - Raw staging table
"""

definitions = ",\n".join(
    f"    {c} VARCHAR2(4000)" for c in columns
)

sql = header + """
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW USER
SHOW CON_NAME

CREATE TABLE stg_farmtrack_raw (
""" + definitions + """
) TABLESPACE FARMTRACK_DATA;

DESC stg_farmtrack_raw

PROMPT STAGING TABLE CREATED SUCCESSFULLY

SET ECHO OFF
"""

(dml / "05_staging_load.sql").write_text(
    sql, encoding="ascii"
)

fields = ",\n".join(
    f"    {c} CHAR(16000)" for c in columns
)

control = """-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack

OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/staging/raw_farmtrack.csv'
BADFILE 'data/staging/raw_farmtrack.bad'
INTO TABLE stg_farmtrack_raw
INSERT
FIELDS CSV WITH EMBEDDED
TRAILING NULLCOLS
(
""" + fields + """
)
"""

(dml / "farmtrack_raw.ctl").write_text(
    control, encoding="ascii"
)

print("Staging columns:", len(columns))
print("Created database/dml/05_staging_load.sql")
print("Created database/dml/farmtrack_raw.ctl")
print("STAGING PREPARATION COMPLETED")
