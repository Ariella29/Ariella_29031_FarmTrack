-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Procedure 04 - Register agricultural plot

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PROCEDURE pr_register_plot (
    p_household_id IN plot.HouseholdID%TYPE,
    p_season       IN plot.Season%TYPE,
    p_plot_number  IN plot.PlotNumber%TYPE,
    p_plot_area    IN plot.PlotArea%TYPE,
    p_status       OUT VARCHAR2
)
IS
    v_household_id household.HouseholdID%TYPE;

    e_invalid_season EXCEPTION;
    e_invalid_plot EXCEPTION;
    e_invalid_area EXCEPTION;
    e_missing_parent EXCEPTION;

    PRAGMA EXCEPTION_INIT(e_missing_parent, -2291);
BEGIN
    IF fn_valid_season(p_season) = 0 THEN
        RAISE e_invalid_season;
    END IF;

    IF TRIM(p_household_id) IS NULL OR
       p_plot_number IS NULL OR
       p_plot_number <= 0 OR
       p_plot_number <> TRUNC(p_plot_number)
    THEN
        RAISE e_invalid_plot;
    END IF;

    IF p_plot_area IS NULL OR p_plot_area < 0 THEN
        RAISE e_invalid_area;
    END IF;

    SELECT HouseholdID
    INTO v_household_id
    FROM household
    WHERE HouseholdID = p_household_id;

    INSERT INTO plot (
        HouseholdID,
        Season,
        PlotNumber,
        PlotArea
    )
    VALUES (
        v_household_id,
        p_season,
        p_plot_number,
        p_plot_area
    );

    p_status := 'Plot registered successfully.';

    -- Transaction control belongs to the caller.

EXCEPTION
    WHEN e_invalid_season THEN
        RAISE_APPLICATION_ERROR(
            -20020, 'Season must be 1, 2 or 3.'
        );
    WHEN e_invalid_plot THEN
        RAISE_APPLICATION_ERROR(
            -20021, 'Enter a valid household and positive integer plot number.'
        );
    WHEN e_invalid_area THEN
        RAISE_APPLICATION_ERROR(
            -20022, 'Plot area must be nonnegative and not NULL.'
        );
    WHEN NO_DATA_FOUND OR e_missing_parent THEN
        RAISE_APPLICATION_ERROR(
            -20023, 'The specified agricultural household does not exist.'
        );
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20024, 'The agricultural plot already exists.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20025, 'Plot registration failed: ' || SQLERRM
        );
END pr_register_plot;
/

SHOW ERRORS PROCEDURE pr_register_plot
