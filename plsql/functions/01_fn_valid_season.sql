-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Function 01 - Season validation

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE FUNCTION fn_valid_season (
    p_season IN plot.Season%TYPE
) RETURN NUMBER
IS
    c_season_a CONSTANT NUMBER := 1;
    c_season_b CONSTANT NUMBER := 2;
    c_season_c CONSTANT NUMBER := 3;
    e_invalid_season EXCEPTION;
BEGIN
    IF p_season IS NULL OR
       p_season NOT IN (c_season_a, c_season_b, c_season_c)
    THEN
        RAISE e_invalid_season;
    END IF;

    RETURN 1;

EXCEPTION
    WHEN e_invalid_season THEN
        RETURN 0;
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20010, 'Invalid season data type.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20011, 'Season validation failed: ' || SQLERRM
        );
END fn_valid_season;
/

SHOW ERRORS FUNCTION fn_valid_season
