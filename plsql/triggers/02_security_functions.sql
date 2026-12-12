-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Security functions and autonomous auditing

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

CREATE OR REPLACE FUNCTION fn_ft_effective_date
RETURN DATE
AUTHID DEFINER
IS
BEGIN
    RETURN TRUNC(
        CAST(SYSTIMESTAMP AT TIME ZONE 'Africa/Kigali' AS DATE)
    );
END;
/

SHOW ERRORS FUNCTION fn_ft_effective_date

CREATE OR REPLACE FUNCTION fn_check_dml_access (
    p_date IN DATE
)
RETURN VARCHAR2
AUTHID DEFINER
IS
    v_date DATE;
    v_holiday_count NUMBER;
BEGIN
    IF p_date IS NULL THEN
        RETURN 'DENIED';
    END IF;

    v_date := TRUNC(p_date);

    SELECT COUNT(1)
    INTO v_holiday_count
    FROM holidays
    WHERE HolidayDate = v_date;

    IF v_holiday_count > 0 THEN
        RETURN 'DENIED';
    END IF;

    IF v_date - TRUNC(v_date, 'IW') BETWEEN 0 AND 4 THEN
        RETURN 'DENIED';
    END IF;

    RETURN 'ALLOWED';
END;
/

SHOW ERRORS FUNCTION fn_check_dml_access

CREATE OR REPLACE PROCEDURE pr_ft_write_audit (
    p_table_name IN farmtrack_audit_log.TableName%TYPE,
    p_operation IN farmtrack_audit_log.Operation%TYPE,
    p_result IN farmtrack_audit_log.Result%TYPE,
    p_effective_date IN farmtrack_audit_log.EffectiveDate%TYPE,
    p_reason IN farmtrack_audit_log.Reason%TYPE
)
AUTHID DEFINER
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO farmtrack_audit_log (
        DatabaseUser,
        AttemptTime,
        EffectiveDate,
        TableName,
        Operation,
        Result,
        Reason
    )
    VALUES (
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
        SYSTIMESTAMP,
        TRUNC(p_effective_date),
        UPPER(p_table_name),
        UPPER(p_operation),
        UPPER(p_result),
        p_reason
    );

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SHOW ERRORS PROCEDURE pr_ft_write_audit

PROMPT === SECURITY OBJECT VERIFICATION ===

COLUMN OBJECT_NAME FORMAT A30
COLUMN OBJECT_TYPE FORMAT A15
COLUMN STATUS FORMAT A10

SELECT Object_Name, Object_Type, Status
FROM User_Objects
WHERE Object_Name IN (
    'FN_FT_EFFECTIVE_DATE',
    'FN_CHECK_DML_ACCESS',
    'PR_FT_WRITE_AUDIT'
)
ORDER BY Object_Name;

PROMPT === DATE RULE PRELIMINARY TESTS ===

COLUMN TEST_CASE FORMAT A25
COLUMN RESULT FORMAT A10

SELECT 'Monday' AS Test_Case,
       fn_check_dml_access(DATE '2026-12-14') AS Result
FROM dual
UNION ALL
SELECT 'Saturday',
       fn_check_dml_access(DATE '2026-12-12')
FROM dual
UNION ALL
SELECT 'Sunday',
       fn_check_dml_access(DATE '2026-12-13')
FROM dual
UNION ALL
SELECT 'Current date',
       fn_check_dml_access(fn_ft_effective_date())
FROM dual
UNION ALL
SELECT 'NULL date',
       fn_check_dml_access(NULL)
FROM dual;

PROMPT === COMPILATION ERRORS ===

SELECT COUNT(1) AS Compilation_Errors
FROM User_Errors
WHERE Name IN (
    'FN_FT_EFFECTIVE_DATE',
    'FN_CHECK_DML_ACCESS',
    'PR_FT_WRITE_AUDIT'
);
