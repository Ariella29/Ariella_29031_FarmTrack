-- Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Final Database and Security Validation

SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 120
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

PROMPT === DATABASE RECORD COUNTS ===

COLUMN Table_Name FORMAT A25
COLUMN Status FORMAT A10

SELECT Table_Name, Expected_Count, Actual_Count,
       CASE WHEN Expected_Count = Actual_Count
            THEN 'PASS' ELSE 'FAIL' END AS Status
FROM (
    SELECT 'HOUSEHOLD' AS Table_Name,
           3717 AS Expected_Count,
           COUNT(1) AS Actual_Count FROM household
    UNION ALL
    SELECT 'CROP',75,COUNT(1) FROM crop
    UNION ALL
    SELECT 'FERTILIZER_SOURCE',6,COUNT(1)
    FROM fertilizer_source
    UNION ALL
    SELECT 'PLOT',32616,COUNT(1) FROM plot
    UNION ALL
    SELECT 'CROP_PRODUCTION',74549,COUNT(1)
    FROM crop_production
    UNION ALL
    SELECT 'PLOT_FERTILIZER',32616,COUNT(1)
    FROM plot_fertilizer
);

PROMPT === TRIGGER STATUS ===

COLUMN Trigger_Name FORMAT A25
COLUMN Table_Name FORMAT A22
COLUMN Trigger_Type FORMAT A22

SELECT Trigger_Name, Table_Name, Trigger_Type, Status
FROM user_triggers
ORDER BY Trigger_Name;

PROMPT === INVALID OBJECTS ===

SELECT COUNT(1) AS Invalid_Objects
FROM user_objects
WHERE Status = 'INVALID';

PROMPT === COMPILATION ERRORS ===

SELECT COUNT(1) AS Compilation_Errors
FROM user_errors
WHERE Attribute = 'ERROR';

PROMPT === REMAINING TEST RECORDS ===

SELECT COUNT(1) AS Test_Households
FROM household
WHERE HouseholdID LIKE 'FT_TEST_29031%';

SELECT COUNT(1) AS Test_Plots
FROM plot
WHERE HouseholdID LIKE 'FT_TEST_29031%';

SELECT COUNT(1) AS Test_Production
FROM crop_production
WHERE HouseholdID LIKE 'FT_TEST_29031%';

PROMPT === AUDIT SUMMARY ===

SELECT Result, COUNT(1) AS Total_Attempts
FROM farmtrack_audit_log
GROUP BY Result
ORDER BY Result;

PROMPT === AUDIT BY DATABASE USER ===

COLUMN DatabaseUser FORMAT A22

SELECT DatabaseUser, Result, COUNT(1) AS Attempts
FROM farmtrack_audit_log
GROUP BY DatabaseUser, Result
ORDER BY DatabaseUser, Result;

PROMPT === ROLE PRIVILEGES ===

COLUMN Grantee FORMAT A25

SELECT Grantee, COUNT(1) AS Privilege_Count
FROM user_tab_privs_made
WHERE Grantee IN ('FT_EMPLOYEE_ROLE','FT_VIEWER_ROLE')
GROUP BY Grantee;

PROMPT === SENSITIVE OBJECT PROTECTION ===

SELECT COUNT(1) AS Unauthorized_Grants
FROM user_tab_privs_made
WHERE Grantee IN (
    'FT_EMPLOYEE_ROLE','FT_VIEWER_ROLE',
    'FT_EMPLOYEE','FT_VIEWER','PUBLIC'
)
AND Table_Name IN (
    'HOLIDAYS',
    'FARMTRACK_AUDIT_LOG',
    'PKG_FT_TEST_CLOCK',
    'PR_FT_WRITE_AUDIT',
    'PR_FT_ENFORCE_DML'
);

PROMPT === REAL DATE VERIFICATION ===

EXEC pkg_ft_test_clock.reset_test_date;

SELECT TO_CHAR(fn_ft_effective_date(),'YYYY-MM-DD')
AS Effective_Date FROM dual;

PROMPT === FINAL VALIDATION COMPLETED ===
