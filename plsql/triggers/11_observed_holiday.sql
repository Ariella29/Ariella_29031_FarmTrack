-- Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Observed public holiday correction
-- Reference: Presidential Order 062/01 of 19/10/2022
-- Article 28

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SHOW USER
SHOW CON_NAME

MERGE INTO holidays h
USING (
    SELECT DATE '2027-01-04' AS HolidayDate,
           'Day after New Year - Observed' AS HolidayName
    FROM dual
) s
ON (h.HolidayDate = s.HolidayDate)
WHEN NOT MATCHED THEN
    INSERT (HolidayDate, HolidayName)
    VALUES (s.HolidayDate, s.HolidayName);

COMMIT;

COLUMN Holiday_Name FORMAT A40
COLUMN Holiday_Date FORMAT A15
COLUMN Access_Status FORMAT A15

SELECT TO_CHAR(HolidayDate,'YYYY-MM-DD') AS Holiday_Date,
       HolidayName AS Holiday_Name,
       fn_check_dml_access(HolidayDate) AS Access_Status
FROM holidays
WHERE HolidayDate >= DATE '2027-01-01'
AND HolidayDate < DATE '2027-02-01'
ORDER BY HolidayDate;

PROMPT Holiday calendar correction completed.
