
-- Student Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project Name: FarmTrack

-- Archive logging is configured at the CDB level.
-- All PDBs share the container database's redo logs.
-- Therefore, ARCHIVELOG mode cannot be enabled for one PDB independently.
-- This configuration is performed on a local Oracle database only.

SET LINESIZE 150
SET PAGESIZE 50

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

SELECT name, open_mode, log_mode
FROM v$database;

ALTER SYSTEM SET db_recovery_file_dest_size = 5G
SCOPE=BOTH;

ALTER SYSTEM SET db_recovery_file_dest =
'C:\APP\USER\PRODUCT\21C\ORADATA\XE\FRA'
SCOPE=BOTH;

ALTER SYSTEM SET log_archive_dest_1 =
'LOCATION=USE_DB_RECOVERY_FILE_DEST'
SCOPE=BOTH;

SHUTDOWN IMMEDIATE

STARTUP MOUNT

ALTER DATABASE ARCHIVELOG;

ALTER DATABASE OPEN;

ALTER SYSTEM ARCHIVE LOG CURRENT;

SHOW CON_NAME;

SELECT name, open_mode, log_mode
FROM v$database;

ARCHIVE LOG LIST

SHOW PDBS

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')
AS verification_time
FROM dual;
