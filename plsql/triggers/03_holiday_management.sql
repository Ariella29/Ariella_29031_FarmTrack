-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Holiday management and date validation

SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

MERGE INTO holidays h
USING (
    SELECT DATE '2027-01-01' AS HolidayDate,
           'New Year Day' AS HolidayName
    FROM dual
    UNION ALL
    SELECT DATE '2027-01-02',
           'Day after New Year'
    FROM dual
) s
ON (h.HolidayDate = s.HolidayDate)
WHEN NOT MATCHED THEN
    INSERT (HolidayDate, HolidayName)
    VALUES (s.HolidayDate, s.HolidayName);

COMMIT;

PROMPT === UPCOMING MONTH BOUNDARIES ===

SELECT
    TO_CHAR(fn_ft_effective_date(), 'YYYY-MM-DD')
        AS Current_Date_Value,
    TO_CHAR(
        ADD_MONTHS(TRUNC(fn_ft_effective_date(), 'MM'), 1),
        'YYYY-MM-DD'
    ) AS Upcoming_Month_Start,
    TO_CHAR(
        ADD_MONTHS(TRUNC(fn_ft_effective_date(), 'MM'), 2),
        'YYYY-MM-DD'
    ) AS Following_Month_Start
FROM dual;

PROMPT === UPCOMING MONTH HOLIDAYS ===

COLUMN HOLIDAY_NAME FORMAT A35
COLUMN HOLIDAY_DATE FORMAT A15
COLUMN DAY_NAME FORMAT A12

SELECT
    TO_CHAR(HolidayDate, 'YYYY-MM-DD') AS Holiday_Date,
    HolidayName AS Holiday_Name,
    TO_CHAR(
        HolidayDate,
        'FMDAY',
        'NLS_DATE_LANGUAGE=ENGLISH'
    ) AS Day_Name
FROM holidays
WHERE HolidayDate >=
    ADD_MONTHS(TRUNC(fn_ft_effective_date(), 'MM'), 1)
AND HolidayDate <
    ADD_MONTHS(TRUNC(fn_ft_effective_date(), 'MM'), 2)
ORDER BY HolidayDate;

PROMPT === HOLIDAY ACCESS TESTS ===

COLUMN TEST_CASE FORMAT A35
COLUMN EXPECTED FORMAT A10
COLUMN ACTUAL FORMAT A10
COLUMN STATUS FORMAT A10

WITH test_cases AS (
    SELECT 'New Year holiday' AS Test_Case,
           DATE '2027-01-01' AS Test_Date,
           'DENIED' AS Expected
    FROM dual
    UNION ALL
    SELECT 'Saturday holiday',
           DATE '2027-01-02', 'DENIED'
    FROM dual
    UNION ALL
    SELECT 'Ordinary Sunday',
           DATE '2027-01-10', 'ALLOWED'
    FROM dual
    UNION ALL
    SELECT 'Ordinary Monday',
           DATE '2027-01-11', 'DENIED'
    FROM dual
)
SELECT Test_Case,
       Expected,
       fn_check_dml_access(Test_Date) AS Actual,
       CASE
           WHEN fn_check_dml_access(Test_Date) = Expected
           THEN 'PASS'
           ELSE 'FAIL'
       END AS Status
FROM test_cases;

PROMPT === HOLIDAY VALIDATION FINISHED ===
