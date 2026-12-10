
-- Student Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project Name: FarmTrack

SET LINESIZE 150
SET PAGESIZE 50

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = b_29031_ariella_farmtrack_db;

GRANT DBA TO ariella_admin;

SHOW CON_NAME;

COLUMN username FORMAT A25
COLUMN account_status FORMAT A20

SELECT username, account_status
FROM dba_users
WHERE username = 'ARIELLA_ADMIN';

COLUMN grantee FORMAT A25
COLUMN granted_role FORMAT A25

SELECT grantee, granted_role, admin_option
FROM dba_role_privs
WHERE grantee = 'ARIELLA_ADMIN';

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')
AS verification_time
FROM dual;
