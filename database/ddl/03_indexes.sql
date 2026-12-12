-- ============================================================
-- Student Name : IRIZA NTAGANDA Ariella
-- Student ID   : 29031
-- Group        : B
-- Course       : INSY 8311
-- Project      : FarmTrack - Farming System Database
-- Phase        : IV
-- File         : 03_indexes.sql
-- Purpose      : Improve query and foreign key performance
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW USER
SHOW CON_NAME

PROMPT EXISTING INDEXES BEFORE OPTIMIZATION

SELECT index_name, table_name, uniqueness
FROM user_indexes
ORDER BY table_name, index_name;

-- Supports crop foreign key and crop-based searches.

CREATE INDEX idx_cp_cropcode
ON crop_production (CropCode)
TABLESPACE FARMTRACK_IDX;

-- Supports fertilizer source foreign key and source searches.

CREATE INDEX idx_pf_mainsource
ON plot_fertilizer (MainSource)
TABLESPACE FARMTRACK_IDX;

-- Supports seasonal crop reporting and filtering.

CREATE INDEX idx_cp_season_crop
ON crop_production (Season, CropCode)
TABLESPACE FARMTRACK_IDX;

-- Supports seasonal plot analysis.

CREATE INDEX idx_plot_season
ON plot (Season)
TABLESPACE FARMTRACK_IDX;

-- Supports case-insensitive crop name searches.

CREATE INDEX idx_crop_upper_name
ON crop (UPPER(CropName))
TABLESPACE FARMTRACK_IDX;

PROMPT FINAL INDEX VALIDATION

COLUMN INDEX_NAME FORMAT A35
COLUMN TABLE_NAME FORMAT A22
COLUMN TABLESPACE_NAME FORMAT A20
COLUMN UNIQUENESS FORMAT A12

SELECT index_name,
       table_name,
       uniqueness,
       tablespace_name,
       status
FROM user_indexes
ORDER BY table_name, index_name;

PROMPT INDEX COLUMN VALIDATION

COLUMN COLUMN_NAME FORMAT A30

SELECT index_name,
       table_name,
       column_name,
       column_position
FROM user_ind_columns
ORDER BY table_name, index_name, column_position;

SHOW CON_NAME

PROMPT INDEX CREATION COMPLETED

SET ECHO OFF
