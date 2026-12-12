-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Package 08 - Body, explicit cursor and bulk processing

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PACKAGE BODY pkg_farmtrack_reporting
IS
    c_batch_size CONSTANT PLS_INTEGER := 500;

    e_invalid_season EXCEPTION;

    PRAGMA EXCEPTION_INIT(e_invalid_season, -20040);

    -- Private validation procedure.
    PROCEDURE pr_validate_report_season (
        p_season IN plot.Season%TYPE
    )
    IS
        e_invalid_input EXCEPTION;
    BEGIN
        IF fn_valid_season(p_season) = 0 THEN
            RAISE e_invalid_input;
        END IF;

    EXCEPTION
        WHEN e_invalid_input THEN
            RAISE_APPLICATION_ERROR(
                -20040, 'Report season must be 1, 2 or 3.'
            );
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20041, 'Report validation failed: ' || SQLERRM
            );
    END pr_validate_report_season;


    -- Public procedure using an explicit cursor.
    PROCEDURE pr_season_crop_report (
        p_season IN plot.Season%TYPE
    )
    IS
        CURSOR cur_season_crops IS
            SELECT c.CropCode,
                   c.CropName,
                   COUNT(1) AS ProductionRecords
            FROM crop_production cp
            JOIN crop c
              ON c.CropCode = cp.CropCode
            WHERE cp.Season = p_season
            GROUP BY c.CropCode, c.CropName
            ORDER BY COUNT(1) DESC, c.CropCode;

        r_crop cur_season_crops%ROWTYPE;
        v_total_records NUMBER := 0;
        v_crop_types NUMBER := 0;
    BEGIN
        pr_validate_report_season(p_season);

        DBMS_OUTPUT.PUT_LINE(
            'CROP REPORT FOR SEASON ' || p_season
        );

        DBMS_OUTPUT.PUT_LINE(
            RPAD('CROP NAME', 35) || 'PRODUCTION RECORDS'
        );

        OPEN cur_season_crops;

        LOOP
            FETCH cur_season_crops INTO r_crop;

            EXIT WHEN cur_season_crops%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE(
                RPAD(r_crop.CropName, 35) ||
                r_crop.ProductionRecords
            );

            v_total_records :=
                v_total_records + r_crop.ProductionRecords;

            v_crop_types := v_crop_types + 1;
        END LOOP;

        CLOSE cur_season_crops;

        IF v_crop_types = 0 THEN
            DBMS_OUTPUT.PUT_LINE('No matching crop records.');
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Distinct crop types: ' || v_crop_types
        );

        DBMS_OUTPUT.PUT_LINE(
            'Total production records: ' || v_total_records
        );

    EXCEPTION
        WHEN e_invalid_season THEN
            RAISE;
        WHEN OTHERS THEN
            IF cur_season_crops%ISOPEN THEN
                CLOSE cur_season_crops;
            END IF;

            RAISE_APPLICATION_ERROR(
                -20042, 'Season crop report failed: ' || SQLERRM
            );
    END pr_season_crop_report;


    -- Public procedure using BULK COLLECT.
    PROCEDURE pr_bulk_crop_report (
        p_season IN plot.Season%TYPE,
        p_total_records OUT NUMBER
    )
    IS
        CURSOR cur_bulk_crops IS
            SELECT ProductionID, CropCode
            FROM crop_production
            WHERE Season = p_season
            ORDER BY ProductionID;

        TYPE t_crop_list IS TABLE OF
            cur_bulk_crops%ROWTYPE;

        l_crops t_crop_list;

        v_batches NUMBER := 0;
        v_total_records NUMBER := 0;
    BEGIN
        pr_validate_report_season(p_season);

        OPEN cur_bulk_crops;

        LOOP
            FETCH cur_bulk_crops
            BULK COLLECT INTO l_crops
            LIMIT c_batch_size;

            EXIT WHEN l_crops.COUNT = 0;

            v_batches := v_batches + 1;

            v_total_records :=
                v_total_records + l_crops.COUNT;
        END LOOP;

        CLOSE cur_bulk_crops;

        p_total_records := v_total_records;

        DBMS_OUTPUT.PUT_LINE(
            'BULK CROP REPORT FOR SEASON ' || p_season
        );

        DBMS_OUTPUT.PUT_LINE(
            'Maximum batch size: ' || c_batch_size
        );

        DBMS_OUTPUT.PUT_LINE(
            'Batches processed: ' || v_batches
        );

        DBMS_OUTPUT.PUT_LINE(
            'Total records processed: ' || p_total_records
        );

        IF p_total_records = 0 THEN
            DBMS_OUTPUT.PUT_LINE('No matching crop records.');
        END IF;

    EXCEPTION
        WHEN e_invalid_season THEN
            RAISE;
        WHEN OTHERS THEN
            IF cur_bulk_crops%ISOPEN THEN
                CLOSE cur_bulk_crops;
            END IF;

            RAISE_APPLICATION_ERROR(
                -20043, 'Bulk crop report failed: ' || SQLERRM
            );
    END pr_bulk_crop_report;

END pkg_farmtrack_reporting;
/

SHOW ERRORS PACKAGE BODY pkg_farmtrack_reporting
