-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Function 03 - Plot crop count

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE FUNCTION fn_plot_crop_count (
    p_household_id IN plot.HouseholdID%TYPE,
    p_season       IN plot.Season%TYPE,
    p_plot_number  IN plot.PlotNumber%TYPE
) RETURN NUMBER
IS
    r_plot plot%ROWTYPE;
    v_crop_count NUMBER;
    e_invalid_plot EXCEPTION;
BEGIN
    IF TRIM(p_household_id) IS NULL OR
       fn_valid_season(p_season) = 0 OR
       p_plot_number IS NULL OR
       p_plot_number <= 0 OR
       p_plot_number <> TRUNC(p_plot_number)
    THEN
        RAISE e_invalid_plot;
    END IF;

    SELECT HouseholdID, Season, PlotNumber, PlotArea
    INTO r_plot
    FROM plot
    WHERE HouseholdID = p_household_id
      AND Season = p_season
      AND PlotNumber = p_plot_number;

    SELECT COUNT(1)
    INTO v_crop_count
    FROM crop_production
    WHERE HouseholdID = p_household_id
      AND Season = p_season
      AND PlotNumber = p_plot_number;

    RETURN v_crop_count;

EXCEPTION
    WHEN e_invalid_plot THEN
        RAISE_APPLICATION_ERROR(
            -20016, 'Invalid agricultural plot identification.'
        );
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20017, 'The specified agricultural plot does not exist.'
        );
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(
            -20018, 'Multiple matching agricultural plots were found.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20019, 'Crop count calculation failed: ' || SQLERRM
        );
END fn_plot_crop_count;
/

SHOW ERRORS FUNCTION fn_plot_crop_count
