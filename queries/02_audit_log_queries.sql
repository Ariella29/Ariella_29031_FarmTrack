-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Audit trail reporting

SET LINESIZE 180
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

COLUMN DATABASE_USER FORMAT A16
COLUMN ATTEMPT_TIME FORMAT A22
COLUMN EFFECTIVE_DATE FORMAT A14
COLUMN TABLE_NAME FORMAT A20
COLUMN OPERATION FORMAT A10
COLUMN RESULT FORMAT A10

PROMPT === FARMTRACK AUDIT TRAIL ===

SELECT
    AuditID,
    DatabaseUser AS Database_User,
    TO_CHAR(
        AttemptTime,
        'YYYY-MM-DD HH24:MI:SS'
    ) AS Attempt_Time,
    TO_CHAR(
        EffectiveDate,
        'YYYY-MM-DD'
    ) AS Effective_Date,
    TableName AS Table_Name,
    Operation,
    Result
FROM farmtrack_audit_log
ORDER BY AuditID;

PROMPT === AUDIT SUMMARY BY RESULT ===

SELECT Result, COUNT(1) AS Total_Attempts
FROM farmtrack_audit_log
GROUP BY Result
ORDER BY Result;

PROMPT === DENIED OPERATIONS AND REASONS ===

COLUMN REASON FORMAT A50

SELECT AuditID,
       DatabaseUser AS Database_User,
       TableName AS Table_Name,
       Operation,
       Reason
FROM farmtrack_audit_log
WHERE Result = 'DENIED'
ORDER BY AuditID;

PROMPT === AUDIT REPORT FINISHED ===
