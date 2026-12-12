-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Procedure 06 - Update plot area

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PROCEDURE pr_update_plot_area (
    p_household_id IN plot.HouseholdID%TYPE,
    p_season       IN plot.Season%TYPE,
    p_plot_number  IN plot.PlotNumber%TYPE,
    p_plot_area    IN OUT plot.PlotArea%TYPE
)
IS
    v_old_area plot.PlotArea%TYPE;
    v_new_area plot.PlotArea%TYPE;

    e_invalid_area EXCEPTION;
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

    IF p_plot_area IS NULL OR p_plot_area < 0 THEN
        RAISE e_invalid_area;
    END IF;

    v_new_area := p_plot_area;

    SELECT PlotArea
    INTO v_old_area
    FROM plot
    WHERE HouseholdID = p_household_id
      AND Season = p_season
      AND PlotNumber = p_plot_number
    FOR UPDATE;

    UPDATE plot
    SET PlotArea = v_new_area
    WHERE HouseholdID = p_household_id
      AND Season = p_season
      AND PlotNumber = p_plot_number;

    -- Return the previous area through the IN OUT parameter.
    p_plot_area := v_old_area;

    -- Transaction control belongs to the caller.

EXCEPTION
    WHEN e_invalid_plot THEN
        RAISE_APPLICATION_ERROR(
            -20034, 'Invalid agricultural plot identification.'
        );
    WHEN e_invalid_area THEN
        RAISE_APPLICATION_ERROR(
            -20035, 'Plot area cannot be negative or NULL.'
        );
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20036, 'The specified agricultural plot does not exist.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20037, 'Plot area update failed: ' || SQLERRM
        );
END pr_update_plot_area;
/

SHOW ERRORS PROCEDURE pr_update_plot_area
