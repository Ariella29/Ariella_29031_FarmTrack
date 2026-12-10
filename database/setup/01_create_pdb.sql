
-- Student Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project Name: FarmTrack

SET ECHO OFF
SET VERIFY OFF
SET LINESIZE 200
SET PAGESIZE 50

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

SHOW CON_NAME;

ACCEPT admin_password CHAR PROMPT 'Enter PDB admin password: ' HIDE

CREATE PLUGGABLE DATABASE b_29031_ariella_farmtrack_db
    ADMIN USER ariella_admin
    IDENTIFIED BY "&admin_password"
    FILE_NAME_CONVERT = (
        'C:\APP\USER\PRODUCT\21C\ORADATA\XE\PDBSEED\',
        'C:\APP\USER\PRODUCT\21C\ORADATA\XE\FARMTRACK\'
    );

UNDEFINE admin_password

ALTER PLUGGABLE DATABASE b_29031_ariella_farmtrack_db
    OPEN READ WRITE;

ALTER PLUGGABLE DATABASE b_29031_ariella_farmtrack_db
    SAVE STATE;

COLUMN name FORMAT A35

SELECT con_id, name, open_mode, restricted
FROM v$pdbs
WHERE name = UPPER('b_29031_ariella_farmtrack_db');

COLUMN con_name FORMAT A35

SELECT con_name, state
FROM dba_pdb_saved_states
WHERE con_name = UPPER('b_29031_ariella_farmtrack_db');

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')
    AS verification_time
FROM dual;
