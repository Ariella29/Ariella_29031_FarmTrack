-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Test 14 - Transaction management

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET LINESIZE 160

SHOW USER
SHOW CON_NAME

DECLARE
    c_household CONSTANT VARCHAR2(20) := 'FT_TEST_29031_TX';

    v_status VARCHAR2(200);
    v_id crop_production.ProductionID%TYPE;
    v_count NUMBER;
    v_before NUMBER;
    v_after NUMBER;
    v_error NUMBER := 0;
    v_pass NUMBER := 0;
    v_fail NUMBER := 0;
    v_owned BOOLEAN := FALSE;

    PROCEDURE pr_check (
        p_test IN VARCHAR2,
        p_expected IN NUMBER,
        p_actual IN NUMBER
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
                ' | Actual: ' || p_actual
            );
        END IF;
    END;

BEGIN
    SELECT COUNT(1) INTO v_count
    FROM household
    WHERE HouseholdID = c_household;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20992, 'Test household already exists. Stop testing.'
        );
    END IF;

    SELECT COUNT(1) INTO v_before
    FROM crop_production;

    INSERT INTO household (HouseholdID)
    VALUES (c_household);

    v_owned := TRUE;

    DBMS_OUTPUT.PUT_LINE('===== SAVEPOINT AND FAILED TRANSACTION =====');

    SAVEPOINT before_registration;

    pr_register_plot(c_household, 1, 1, 500, v_status);

    SELECT COUNT(1) INTO v_count
    FROM plot
    WHERE HouseholdID = c_household;

    pr_check('T01 Plot exists before rollback', 1, v_count);

    BEGIN
        pr_add_crop_production(
            c_household, 1, 1, 1, 101, 1, -50, v_id
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_error := SQLCODE;
            DBMS_OUTPUT.PUT_LINE(
                'Expected exception: ' || SQLERRM
            );
    END;

    pr_check('T02 Invalid crop operation rejected',
             -20028, v_error);

    ROLLBACK TO before_registration;

    SELECT COUNT(1) INTO v_count
    FROM plot
    WHERE HouseholdID = c_household;

    pr_check('T03 Plot removed by savepoint rollback',
             0, v_count);

    SELECT COUNT(1) INTO v_count
    FROM household
    WHERE HouseholdID = c_household;

    pr_check('T04 Earlier household retained',
             1, v_count);

    DBMS_OUTPUT.PUT_LINE('===== FULL ROLLBACK =====');

    ROLLBACK;

    SELECT COUNT(1) INTO v_count
    FROM household
    WHERE HouseholdID = c_household;

    pr_check('T05 Household removed by full rollback',
             0, v_count);

    DBMS_OUTPUT.PUT_LINE('===== SUCCESSFUL COMMIT =====');

    INSERT INTO household (HouseholdID)
    VALUES (c_household);

    pr_register_plot(c_household, 1, 1, 500, v_status);

    pr_add_crop_production(
        c_household, 1, 1, 1, 101, 1, 50, v_id
    );

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Successful transaction committed.');

    ROLLBACK;

    SELECT COUNT(1) INTO v_count
    FROM plot
    WHERE HouseholdID = c_household;

    pr_check('T06 Committed plot survives rollback',
             1, v_count);

    SELECT COUNT(1) INTO v_count
    FROM crop_production
    WHERE HouseholdID = c_household
      AND ProductionID = v_id;

    pr_check('T07 Committed production survives rollback',
             1, v_count);

    DBMS_OUTPUT.PUT_LINE('===== CLEANUP AND DATA INTEGRITY =====');

    DELETE FROM crop_production
    WHERE HouseholdID = c_household;

    DELETE FROM plot
    WHERE HouseholdID = c_household;

    DELETE FROM household
    WHERE HouseholdID = c_household;

    COMMIT;

    SELECT COUNT(1) INTO v_count
    FROM household
    WHERE HouseholdID = c_household;

    pr_check('T08 Committed test data removed',
             0, v_count);

    SELECT COUNT(1) INTO v_after
    FROM crop_production;

    pr_check('T09 Original production count preserved',
             v_before, v_after);

    DBMS_OUTPUT.PUT_LINE('Original count: ' || v_before);
    DBMS_OUTPUT.PUT_LINE('Final count:    ' || v_after);

    DBMS_OUTPUT.PUT_LINE('==============================');
    DBMS_OUTPUT.PUT_LINE('TRANSACTION TEST SUMMARY');
    DBMS_OUTPUT.PUT_LINE('Passed: ' || v_pass);
    DBMS_OUTPUT.PUT_LINE('Failed: ' || v_fail);
    DBMS_OUTPUT.PUT_LINE('Total:  ' || (v_pass + v_fail));
    DBMS_OUTPUT.PUT_LINE('==============================');

    IF v_fail > 0 THEN
        RAISE_APPLICATION_ERROR(-20993, 'Transaction tests failed.');
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;

        IF v_owned THEN
            DELETE FROM crop_production
            WHERE HouseholdID = c_household;

            DELETE FROM plot
            WHERE HouseholdID = c_household;

            DELETE FROM household
            WHERE HouseholdID = c_household;

            COMMIT;
        END IF;

        RAISE;
END;
/

SHOW CON_NAME
