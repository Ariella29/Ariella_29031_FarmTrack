-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Advanced Programming and Auditing
-- Purpose: Create holiday and audit tables

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

PROMPT === FARMTRACK PHASE VI ===

SHOW USER
SHOW CON_NAME

CREATE TABLE holidays (
    HolidayDate DATE,
    HolidayName VARCHAR2(150 CHAR) NOT NULL,
    CONSTRAINT pk_holidays PRIMARY KEY (HolidayDate),
    CONSTRAINT ck_holidays_date
        CHECK (HolidayDate = TRUNC(HolidayDate))
) TABLESPACE FARMTRACK_DATA;

CREATE TABLE farmtrack_audit_log (
    AuditID NUMBER GENERATED ALWAYS AS IDENTITY,
    DatabaseUser VARCHAR2(128 CHAR) NOT NULL,
    AttemptTime TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,
    EffectiveDate DATE NOT NULL,
    TableName VARCHAR2(128 CHAR) NOT NULL,
    Operation VARCHAR2(10 CHAR) NOT NULL,
    Result VARCHAR2(10 CHAR) NOT NULL,
    Reason VARCHAR2(500 CHAR),
    CONSTRAINT pk_farmtrack_audit PRIMARY KEY (AuditID),
    CONSTRAINT ck_audit_operation
        CHECK (Operation IN ('INSERT', 'UPDATE', 'DELETE')),
    CONSTRAINT ck_audit_result
        CHECK (Result IN ('ALLOWED', 'DENIED'))
) TABLESPACE FARMTRACK_DATA;

CREATE INDEX idx_ft_audit_time
ON farmtrack_audit_log (AttemptTime)
TABLESPACE FARMTRACK_IDX;

CREATE INDEX idx_ft_audit_user
ON farmtrack_audit_log (DatabaseUser)
TABLESPACE FARMTRACK_IDX;

PROMPT === TABLE VERIFICATION ===

COLUMN TABLE_NAME FORMAT A30
COLUMN TABLESPACE_NAME FORMAT A25

SELECT Table_Name, Tablespace_Name
FROM User_Tables
WHERE Table_Name IN ('HOLIDAYS', 'FARMTRACK_AUDIT_LOG')
ORDER BY Table_Name;

PROMPT === HOLIDAY TABLE STRUCTURE ===

DESC holidays

PROMPT === AUDIT TABLE STRUCTURE ===

DESC farmtrack_audit_log

PROMPT === PHASE VI TABLE CREATION FINISHED ===
