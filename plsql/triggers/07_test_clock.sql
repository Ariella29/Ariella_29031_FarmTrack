-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Controlled date simulation

SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PACKAGE pkg_ft_test_clock
AUTHID DEFINER
AS
    PROCEDURE set_test_date(p_date IN DATE);
    PROCEDURE reset_test_date;
    FUNCTION get_effective_date RETURN DATE;
END pkg_ft_test_clock;
/

SHOW ERRORS PACKAGE pkg_ft_test_clock

CREATE OR REPLACE PACKAGE BODY pkg_ft_test_clock
AS
    g_test_date DATE;

    PROCEDURE verify_admin
    IS
    BEGIN
        IF SYS_CONTEXT('USERENV', 'SESSION_USER')
           <> 'ARIELLA_ADMIN' THEN
            RAISE_APPLICATION_ERROR(
                -20061,
                'Only the administrator may simulate dates.'
            );
        END IF;
    END verify_admin;

    PROCEDURE set_test_date(p_date IN DATE)
    IS
    BEGIN
        verify_admin;

        IF p_date IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20062,
                'Test date cannot be NULL.'
            );
        END IF;

        g_test_date := TRUNC(p_date);

        DBMS_OUTPUT.PUT_LINE(
            'Test date set to: ' ||
            TO_CHAR(g_test_date, 'YYYY-MM-DD')
        );
    END set_test_date;

    PROCEDURE reset_test_date
    IS
    BEGIN
        verify_admin;
        g_test_date := NULL;

        DBMS_OUTPUT.PUT_LINE(
            'Test date cleared. Real date restored.'
        );
    END reset_test_date;

    FUNCTION get_effective_date RETURN DATE
    IS
    BEGIN
        IF SYS_CONTEXT('USERENV', 'SESSION_USER')
           = 'ARIELLA_ADMIN'
           AND g_test_date IS NOT NULL THEN
            RETURN g_test_date;
        END IF;

        RETURN TRUNC(
            CAST(
                SYSTIMESTAMP AT TIME ZONE 'Africa/Kigali'
                AS DATE
            )
        );
    END get_effective_date;

END pkg_ft_test_clock;
/

SHOW ERRORS PACKAGE BODY pkg_ft_test_clock

CREATE OR REPLACE FUNCTION fn_ft_effective_date
RETURN DATE
AUTHID DEFINER
IS
BEGIN
    RETURN pkg_ft_test_clock.get_effective_date();
END;
/

SHOW ERRORS FUNCTION fn_ft_effective_date

PROMPT === CONTROLLED DATE SIMULATION TEST ===

EXEC pkg_ft_test_clock.set_test_date(DATE '2026-12-14');

SELECT
    TO_CHAR(fn_ft_effective_date(), 'YYYY-MM-DD')
        AS Effective_Date,
    fn_check_dml_access(fn_ft_effective_date())
        AS Access_Result
FROM dual;

EXEC pkg_ft_test_clock.set_test_date(DATE '2026-12-13');

SELECT
    TO_CHAR(fn_ft_effective_date(), 'YYYY-MM-DD')
        AS Effective_Date,
    fn_check_dml_access(fn_ft_effective_date())
        AS Access_Result
FROM dual;

EXEC pkg_ft_test_clock.set_test_date(DATE '2027-01-02');

SELECT
    TO_CHAR(fn_ft_effective_date(), 'YYYY-MM-DD')
        AS Effective_Date,
    fn_check_dml_access(fn_ft_effective_date())
        AS Access_Result
FROM dual;

EXEC pkg_ft_test_clock.reset_test_date;

PROMPT === REAL DATE RESTORED ===

SELECT
    TO_CHAR(fn_ft_effective_date(), 'YYYY-MM-DD')
        AS Effective_Date
FROM dual;

PROMPT === OBJECT VALIDATION ===

COLUMN OBJECT_NAME FORMAT A30
COLUMN OBJECT_TYPE FORMAT A20
COLUMN STATUS FORMAT A10

SELECT Object_Name, Object_Type, Status
FROM User_Objects
WHERE Object_Name IN (
    'PKG_FT_TEST_CLOCK',
    'FN_FT_EFFECTIVE_DATE',
    'PR_FT_ENFORCE_DML'
)
OR Object_Name LIKE 'TRG_FT_%'
ORDER BY Object_Name, Object_Type;

SELECT COUNT(1) AS Compilation_Errors
FROM User_Errors
WHERE Name IN (
    'PKG_FT_TEST_CLOCK',
    'FN_FT_EFFECTIVE_DATE',
    'PR_FT_ENFORCE_DML'
)
OR Name LIKE 'TRG_FT_%';

PROMPT === DATE SIMULATION INSTALLATION FINISHED ===
