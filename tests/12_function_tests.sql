-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Test 12 - Functional and exception testing

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET LINESIZE 160

SHOW USER
SHOW CON_NAME

DECLARE
    v_pass NUMBER := 0;
    v_fail NUMBER := 0;
    v_result NUMBER;
    v_name crop.CropName%TYPE;
    v_expected_name crop.CropName%TYPE;
    v_crop_code crop.CropCode%TYPE;
    v_missing_code NUMBER;

    c_household CONSTANT VARCHAR2(20) := 'FT_TEST_29031_FN';

    PROCEDURE pr_check (
        p_test IN VARCHAR2,
        p_expected IN VARCHAR2,
        p_actual IN VARCHAR2
    )
    IS
    BEGIN
        IF p_expected = p_actual THEN
            v_pass := v_pass + 1;
            DBMS_OUTPUT.PUT_LINE(
                'PASS | ' || p_test ||
                ' | Expected: ' || p_expected ||
                ' | Actual: ' || p_actual
            );
        ELSE
            v_fail := v_fail + 1;
            DBMS_OUTPUT.PUT_LINE(
                'FAIL | ' || p_test ||
                ' | Expected: ' || p_expected ||
                ' | Actual: ' || NVL(p_actual, 'NULL')
            );
        END IF;
    END;

BEGIN
    SAVEPOINT function_tests;

    DBMS_OUTPUT.PUT_LINE('===== SEASON VALIDATION TESTS =====');

    pr_check('F01 Normal season',
             '1', TO_CHAR(fn_valid_season(2)));

    pr_check('F02 Lower boundary',
             '1', TO_CHAR(fn_valid_season(1)));

    pr_check('F03 Upper boundary',
             '1', TO_CHAR(fn_valid_season(3)));

    pr_check('F04 Invalid season',
             '0', TO_CHAR(fn_valid_season(4)));

    pr_check('F05 NULL season',
             '0', TO_CHAR(fn_valid_season(NULL)));

    pr_check('F06 Fractional season',
             '0', TO_CHAR(fn_valid_season(1.5)));

    DBMS_OUTPUT.PUT_LINE('===== CROP LOOKUP TESTS =====');

    pr_check('F07 Maize lookup',
             'Maize', fn_crop_name(101));

    SELECT MIN(CropCode)
    INTO v_crop_code
    FROM crop;

    SELECT CropName
    INTO v_expected_name
    FROM crop
    WHERE CropCode = v_crop_code;

    pr_check('F08 Lowest existing crop code',
             v_expected_name,
             fn_crop_name(v_crop_code));

    BEGIN
        v_name := fn_crop_name(NULL);
        pr_check('F09 NULL crop code',
                 '-20012', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('F09 NULL crop code',
                     '-20012', TO_CHAR(SQLCODE));
    END;

    SELECT MAX(CropCode) + 1
    INTO v_missing_code
    FROM crop;

    BEGIN
        v_name := fn_crop_name(v_missing_code);
        pr_check('F10 Missing crop code',
                 '-20013', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('F10 Missing crop code',
                     '-20013', TO_CHAR(SQLCODE));
    END;

    DBMS_OUTPUT.PUT_LINE('===== PLOT CROP COUNT TESTS =====');

    INSERT INTO household (HouseholdID)
    VALUES (c_household);

    INSERT INTO plot (
        HouseholdID, Season, PlotNumber, PlotArea
    )
    VALUES (c_household, 1, 1, 100);

    pr_check('F11 Empty plot boundary',
             '0',
             TO_CHAR(fn_plot_crop_count(
                 c_household, 1, 1
             )));

    INSERT INTO crop_production (
        HouseholdID, Season, PlotNumber,
        CropEntryNumber, CropCode,
        SowingPeriodCode, TotalHarvestQuantity
    )
    VALUES (c_household, 1, 1, 1, 101, 1, 50);

    pr_check('F12 Normal crop count',
             '1',
             TO_CHAR(fn_plot_crop_count(
                 c_household, 1, 1
             )));

    BEGIN
        v_result := fn_plot_crop_count(
            c_household, 1, 99999
        );

        pr_check('F13 Missing plot',
                 '-20017', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('F13 Missing plot',
                     '-20017', TO_CHAR(SQLCODE));
    END;

    BEGIN
        v_result := fn_plot_crop_count(
            c_household, 4, 1
        );

        pr_check('F14 Invalid plot season',
                 '-20016', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('F14 Invalid plot season',
                     '-20016', TO_CHAR(SQLCODE));
    END;

    ROLLBACK TO function_tests;

    SELECT COUNT(1)
    INTO v_result
    FROM household
    WHERE HouseholdID = c_household;

    pr_check('F15 Test data rollback',
             '0', TO_CHAR(v_result));

    DBMS_OUTPUT.PUT_LINE('==============================');
    DBMS_OUTPUT.PUT_LINE('FUNCTION TEST SUMMARY');
    DBMS_OUTPUT.PUT_LINE('Passed: ' || v_pass);
    DBMS_OUTPUT.PUT_LINE('Failed: ' || v_fail);
    DBMS_OUTPUT.PUT_LINE('Total:  ' || (v_pass + v_fail));
    DBMS_OUTPUT.PUT_LINE('==============================');

    IF v_fail > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20990, 'One or more function tests failed.'
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO function_tests;
        RAISE;
END;
/

SHOW CON_NAME
