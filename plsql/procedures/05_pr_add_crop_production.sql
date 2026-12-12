-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Procedure 05 - Add crop production

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PROCEDURE pr_add_crop_production (
    p_household_id IN crop_production.HouseholdID%TYPE,
    p_season       IN crop_production.Season%TYPE,
    p_plot_number  IN crop_production.PlotNumber%TYPE,
    p_crop_entry   IN crop_production.CropEntryNumber%TYPE,
    p_crop_code    IN crop_production.CropCode%TYPE,
    p_sowing_code  IN crop_production.SowingPeriodCode%TYPE,
    p_harvest_qty  IN crop_production.TotalHarvestQuantity%TYPE,
    p_production_id OUT crop_production.ProductionID%TYPE
)
IS
    c_min_entry CONSTANT NUMBER := 1;
    c_max_entry CONSTANT NUMBER := 7;
    c_min_sowing CONSTANT NUMBER := 1;
    c_max_sowing CONSTANT NUMBER := 26;

    v_plot_number plot.PlotNumber%TYPE;
    v_crop_code crop.CropCode%TYPE;

    e_invalid_plot EXCEPTION;
    e_invalid_entry EXCEPTION;
    e_invalid_harvest EXCEPTION;
    e_invalid_sowing EXCEPTION;
    e_invalid_crop EXCEPTION;
    e_missing_parent EXCEPTION;

    PRAGMA EXCEPTION_INIT(e_missing_parent, -2291);
BEGIN
    IF TRIM(p_household_id) IS NULL OR
       fn_valid_season(p_season) = 0 OR
       p_plot_number IS NULL OR
       p_plot_number <= 0 OR
       p_plot_number <> TRUNC(p_plot_number)
    THEN
        RAISE e_invalid_plot;
    END IF;

    IF p_crop_entry IS NULL OR
       p_crop_entry NOT BETWEEN c_min_entry AND c_max_entry OR
       p_crop_entry <> TRUNC(p_crop_entry)
    THEN
        RAISE e_invalid_entry;
    END IF;

    IF p_harvest_qty < 0 THEN
        RAISE e_invalid_harvest;
    END IF;

    IF p_sowing_code IS NOT NULL AND
       (p_sowing_code NOT BETWEEN c_min_sowing AND c_max_sowing OR
        p_sowing_code <> TRUNC(p_sowing_code))
    THEN
        RAISE e_invalid_sowing;
    END IF;

    IF p_crop_code IS NULL OR
       p_crop_code <= 0 OR
       p_crop_code <> TRUNC(p_crop_code)
    THEN
        RAISE e_invalid_crop;
    END IF;

    SELECT PlotNumber
    INTO v_plot_number
    FROM plot
    WHERE HouseholdID = p_household_id
      AND Season = p_season
      AND PlotNumber = p_plot_number;

    SELECT CropCode
    INTO v_crop_code
    FROM crop
    WHERE CropCode = p_crop_code;

    INSERT INTO crop_production (
        HouseholdID,
        Season,
        PlotNumber,
        CropEntryNumber,
        CropCode,
        SowingPeriodCode,
        TotalHarvestQuantity
    )
    VALUES (
        p_household_id,
        p_season,
        v_plot_number,
        p_crop_entry,
        v_crop_code,
        p_sowing_code,
        p_harvest_qty
    )
    RETURNING ProductionID INTO p_production_id;

    -- Transaction control belongs to the caller.

EXCEPTION
    WHEN e_invalid_plot THEN
        RAISE_APPLICATION_ERROR(
            -20026, 'Invalid agricultural plot identification.'
        );
    WHEN e_invalid_entry THEN
        RAISE_APPLICATION_ERROR(
            -20027, 'Crop entry number must be an integer from 1 to 7.'
        );
    WHEN e_invalid_harvest THEN
        RAISE_APPLICATION_ERROR(
            -20028, 'Harvest quantity cannot be negative.'
        );
    WHEN e_invalid_sowing THEN
        RAISE_APPLICATION_ERROR(
            -20029, 'Sowing period must be NULL or an integer from 1 to 26.'
        );
    WHEN e_invalid_crop THEN
        RAISE_APPLICATION_ERROR(
            -20030, 'Enter a valid positive integer crop code.'
        );
    WHEN NO_DATA_FOUND OR e_missing_parent THEN
        RAISE_APPLICATION_ERROR(
            -20031, 'The specified plot or crop classification does not exist.'
        );
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20032, 'This crop entry already exists for the selected plot.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20033, 'Crop production registration failed: ' || SQLERRM
        );
END pr_add_crop_production;
/

SHOW ERRORS PROCEDURE pr_add_crop_production
