-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Test 13 - Stored procedure testing

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET LINESIZE 160

SHOW USER
SHOW CON_NAME

DECLARE
    c_household CONSTANT VARCHAR2(20) := 'FT_TEST_29031_PR';

    v_pass NUMBER := 0;
    v_fail NUMBER := 0;
    v_status VARCHAR2(200);
    v_id crop_production.ProductionID%TYPE;
    v_area plot.PlotArea%TYPE;
    v_actual NUMBER;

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
    SAVEPOINT procedure_tests;

    INSERT INTO household (HouseholdID)
    VALUES (c_household);

    DBMS_OUTPUT.PUT_LINE('===== REGISTER PLOT TESTS =====');

    pr_register_plot(c_household, 1, 1, 100, v_status);

    pr_check('P01 Normal plot registration',
             'Plot registered successfully.', v_status);

    SELECT PlotArea INTO v_actual
    FROM plot
    WHERE HouseholdID = c_household
      AND Season = 1
      AND PlotNumber = 1;

    pr_check('P02 Stored plot area',
             '100', TO_CHAR(v_actual));

    pr_register_plot(c_household, 3, 2, 0, v_status);

    SELECT PlotArea INTO v_actual
    FROM plot
    WHERE HouseholdID = c_household
      AND Season = 3
      AND PlotNumber = 2;

    pr_check('P03 Zero area and season boundary',
             '0', TO_CHAR(v_actual));

    BEGIN
        pr_register_plot(c_household, 4, 3, 100, v_status);
        pr_check('P04 Invalid season', '-20020', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P04 Invalid season',
                     '-20020', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_register_plot(c_household, 1, 3, -10, v_status);
        pr_check('P05 Negative area', '-20022', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P05 Negative area',
                     '-20022', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_register_plot(c_household, 1, 1, 100, v_status);
        pr_check('P06 Duplicate plot', '-20024', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P06 Duplicate plot',
                     '-20024', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_register_plot('FT_MISSING_29031', 1, 1, 100, v_status);
        pr_check('P07 Missing household', '-20023', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P07 Missing household',
                     '-20023', TO_CHAR(SQLCODE));
    END;

    DBMS_OUTPUT.PUT_LINE('===== CROP PRODUCTION TESTS =====');

    pr_add_crop_production(
        c_household, 1, 1, 1, 101, 1, 50, v_id
    );

    SELECT COUNT(1) INTO v_actual
    FROM crop_production
    WHERE ProductionID = v_id
      AND HouseholdID = c_household
      AND TotalHarvestQuantity = 50;

    pr_check('P08 Normal production and generated ID',
             '1', TO_CHAR(v_actual));

    pr_add_crop_production(
        c_household, 1, 1, 7, 101, 26, 0, v_id
    );

    SELECT COUNT(1) INTO v_actual
    FROM crop_production
    WHERE ProductionID = v_id
      AND CropEntryNumber = 7
      AND SowingPeriodCode = 26
      AND TotalHarvestQuantity = 0;

    pr_check('P09 Upper boundaries and zero harvest',
             '1', TO_CHAR(v_actual));

    pr_add_crop_production(
        c_household, 1, 1, 2, 101, NULL, NULL, v_id
    );

    SELECT COUNT(1) INTO v_actual
    FROM crop_production
    WHERE ProductionID = v_id
      AND SowingPeriodCode IS NULL
      AND TotalHarvestQuantity IS NULL;

    pr_check('P10 Nullable agricultural values',
             '1', TO_CHAR(v_actual));

    BEGIN
        pr_add_crop_production(
            c_household, 1, 1, 8, 101, 1, 50, v_id
        );
        pr_check('P11 Invalid entry', '-20027', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P11 Invalid entry',
                     '-20027', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_add_crop_production(
            c_household, 1, 1, 3, 101, 1, -50, v_id
        );
        pr_check('P12 Negative harvest', '-20028', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P12 Negative harvest',
                     '-20028', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_add_crop_production(
            c_household, 1, 1, 3, 101, 27, 50, v_id
        );
        pr_check('P13 Invalid sowing period', '-20029', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P13 Invalid sowing period',
                     '-20029', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_add_crop_production(
            c_household, 1, 1, 1, 101, 1, 50, v_id
        );
        pr_check('P14 Duplicate crop entry', '-20032', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P14 Duplicate crop entry',
                     '-20032', TO_CHAR(SQLCODE));
    END;

    BEGIN
        pr_add_crop_production(
            c_household, 1, 99999, 1, 101, 1, 50, v_id
        );
        pr_check('P15 Missing plot', '-20031', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P15 Missing plot',
                     '-20031', TO_CHAR(SQLCODE));
    END;

    DBMS_OUTPUT.PUT_LINE('===== UPDATE PLOT AREA TESTS =====');

    v_area := 250;

    pr_update_plot_area(c_household, 1, 1, v_area);

    pr_check('P16 IN OUT previous area',
             '100', TO_CHAR(v_area));

    SELECT PlotArea INTO v_actual
    FROM plot
    WHERE HouseholdID = c_household
      AND Season = 1
      AND PlotNumber = 1;

    pr_check('P17 Updated stored area',
             '250', TO_CHAR(v_actual));

    v_area := 0;

    pr_update_plot_area(c_household, 1, 1, v_area);

    SELECT PlotArea INTO v_actual
    FROM plot
    WHERE HouseholdID = c_household
      AND Season = 1
      AND PlotNumber = 1;

    pr_check('P18 Zero area boundary',
             '0', TO_CHAR(v_actual));

    BEGIN
        v_area := -100;
        pr_update_plot_area(c_household, 1, 1, v_area);
        pr_check('P19 Negative area update', '-20035', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P19 Negative area update',
                     '-20035', TO_CHAR(SQLCODE));
    END;

    BEGIN
        v_area := 100;
        pr_update_plot_area(c_household, 1, 99999, v_area);
        pr_check('P20 Missing plot update', '-20036', 'NO ERROR');
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('P20 Missing plot update',
                     '-20036', TO_CHAR(SQLCODE));
    END;

    ROLLBACK TO procedure_tests;

    SELECT COUNT(1) INTO v_actual
    FROM household
    WHERE HouseholdID = c_household;

    pr_check('P21 Test data rollback',
             '0', TO_CHAR(v_actual));

    DBMS_OUTPUT.PUT_LINE('==============================');
    DBMS_OUTPUT.PUT_LINE('PROCEDURE TEST SUMMARY');
    DBMS_OUTPUT.PUT_LINE('Passed: ' || v_pass);
    DBMS_OUTPUT.PUT_LINE('Failed: ' || v_fail);
    DBMS_OUTPUT.PUT_LINE('Total:  ' || (v_pass + v_fail));
    DBMS_OUTPUT.PUT_LINE('==============================');

    IF v_fail > 0 THEN
        RAISE_APPLICATION_ERROR(-20991, 'Procedure tests failed.');
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO procedure_tests;
        RAISE;
END;
/

SHOW CON_NAME
