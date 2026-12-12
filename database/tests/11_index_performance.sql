-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Course: INSY 8311
-- Project: FarmTrack
-- Phase IV - Index performance comparison

SET DEFINE OFF
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SHOW USER
SHOW CON_NAME

PROMPT GATHER OPTIMIZER STATISTICS

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => USER,
        tabname => 'CROP_PRODUCTION',
        cascade => TRUE
    );
END;
/

PROMPT TEST 1 - FULL TABLE SCAN WITHOUT INDEX ACCESS

EXPLAIN PLAN SET STATEMENT_ID = 'FT_FULL'
FOR
SELECT /*+ FULL(cp) */
       cp.ProductionID,
       cp.CropCode,
       cp.TotalHarvestQuantity
FROM crop_production cp
WHERE cp.CropCode = 104;

SELECT plan_table_output
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        'PLAN_TABLE',
        'FT_FULL',
        'TYPICAL'
    )
);

PROMPT TEST 2 - INDEX RANGE SCAN

EXPLAIN PLAN SET STATEMENT_ID = 'FT_INDEX'
FOR
SELECT /*+ INDEX(cp IDX_CP_CROPCODE) */
       cp.ProductionID,
       cp.CropCode,
       cp.TotalHarvestQuantity
FROM crop_production cp
WHERE cp.CropCode = 104;

SELECT plan_table_output
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        'PLAN_TABLE',
        'FT_INDEX',
        'TYPICAL'
    )
);

PROMPT TEST 3 - MATCHING CROP RECORDS

SELECT COUNT(1) AS WheatRecords
FROM crop_production
WHERE CropCode = 104;

PROMPT TEST 4 - INDEX STATUS

SELECT index_name,
       index_type,
       tablespace_name,
       status
FROM user_indexes
WHERE index_name = 'IDX_CP_CROPCODE';

SHOW CON_NAME

PROMPT INDEX PERFORMANCE COMPARISON COMPLETED

SET ECHO OFF