
-- Student Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project Name: FarmTrack

SET LINESIZE 150
SET PAGESIZE 100

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

COLUMN name FORMAT A35
COLUMN open_mode FORMAT A15
COLUMN log_mode FORMAT A15

SELECT name, open_mode, log_mode
FROM v$database;

SELECT con_id, name, open_mode, restricted
FROM v$pdbs
WHERE name = 'B_29031_ARIELLA_FARMTRACK_DB';

COLUMN con_name FORMAT A35
COLUMN state FORMAT A15

SELECT con_name, state
FROM dba_pdb_saved_states
WHERE con_name = 'B_29031_ARIELLA_FARMTRACK_DB';

ALTER SESSION SET CONTAINER = b_29031_ariella_farmtrack_db;

SHOW CON_NAME;

COLUMN username FORMAT A20
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A25
COLUMN account_status FORMAT A15

SELECT username,
       default_tablespace,
       temporary_tablespace,
       account_status
FROM dba_users
WHERE username = 'ARIELLA_ADMIN';

COLUMN grantee FORMAT A20
COLUMN granted_role FORMAT A20

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'ARIELLA_ADMIN'
AND granted_role = 'DBA';

COLUMN tablespace_name FORMAT A20
COLUMN size_mb FORMAT 999999
COLUMN autoextensible FORMAT A15
COLUMN next_mb FORMAT 999999
COLUMN max_size_mb FORMAT 999999

SELECT d.tablespace_name,
       d.bytes/1024/1024 AS size_mb,
       d.autoextensible,
       d.increment_by*t.block_size/1024/1024 AS next_mb,
       d.maxbytes/1024/1024 AS max_size_mb
FROM dba_data_files d
JOIN dba_tablespaces t
ON d.tablespace_name = t.tablespace_name
WHERE d.tablespace_name IN ('FARMTRACK_DATA', 'FARMTRACK_IDX')
UNION ALL
SELECT f.tablespace_name,
       f.bytes/1024/1024,
       f.autoextensible,
       f.increment_by*t.block_size/1024/1024,
       f.maxbytes/1024/1024
FROM dba_temp_files f
JOIN dba_tablespaces t
ON f.tablespace_name = t.tablespace_name
WHERE f.tablespace_name = 'FARMTRACK_TEMP'
ORDER BY 1;

COLUMN quota FORMAT A15

SELECT username,
       tablespace_name,
       CASE
           WHEN max_bytes = -1 THEN 'UNLIMITED'
           ELSE TO_CHAR(max_bytes/1024/1024) || ' MB'
       END AS quota
FROM dba_ts_quotas
WHERE username = 'ARIELLA_ADMIN'
AND tablespace_name IN ('FARMTRACK_DATA', 'FARMTRACK_IDX')
ORDER BY tablespace_name;

SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS https_port
FROM dual;

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')
AS verification_time
FROM dual;
