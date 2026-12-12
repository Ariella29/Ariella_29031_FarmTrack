-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Test 15 - Package and cursor testing

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET LINESIZE 160

SHOW USER
SHOW CON_NAME

DECLARE
    v_pass NUMBER := 0;
    v_fail NUMBER := 0;
    v_actual NUMBER;
    v_expected NUMBER;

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
    DBMS_OUTPUT.PUT_LINE('===== EXPLICIT CURSOR TESTS =====');

    BEGIN
        pkg_farmtrack_reporting.pr_season_crop_report(2);
        pr_check('K01 Normal season report', 1, 1);
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('K01 Normal season report', 1, SQLCODE);
    END;

    BEGIN
        pkg_farmtrack_reporting.pr_season_crop_report(3);
        pr_check('K02 Boundary season report', 1, 1);
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('K02 Boundary season report', 1, SQLCODE);
    END;

    BEGIN
        pkg_farmtrack_reporting.pr_season_crop_report(4);
        pr_check('K03 Invalid report season', -20040, 0);
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('K03 Invalid report season', -20040, SQLCODE);
    END;

    BEGIN
        pkg_farmtrack_reporting.pr_season_crop_report(NULL);
        pr_check('K04 NULL report season', -20040, 0);
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('K04 NULL report season', -20040, SQLCODE);
    END;

    DBMS_OUTPUT.PUT_LINE('===== BULK COLLECT TESTS =====');

    FOR i IN 1..3 LOOP

        SELECT COUNT(1)
        INTO v_expected
        FROM crop_production
        WHERE Season = i;

        pkg_farmtrack_reporting.pr_bulk_crop_report(
            i, v_actual
        );

        pr_check(
            'K0' || (i + 4) || ' Bulk count season ' || i,
            v_expected,
            v_actual
        );

    END LOOP;

    BEGIN
        pkg_farmtrack_reporting.pr_bulk_crop_report(
            4, v_actual
        );

        pr_check('K08 Invalid bulk season', -20040, 0);
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('K08 Invalid bulk season', -20040, SQLCODE);
    END;

    BEGIN
        pkg_farmtrack_reporting.pr_bulk_crop_report(
            NULL, v_actual
        );

        pr_check('K09 NULL bulk season', -20040, 0);
    EXCEPTION
        WHEN OTHERS THEN
            pr_check('K09 NULL bulk season', -20040, SQLCODE);
    END;

    DBMS_OUTPUT.PUT_LINE('==============================');
    DBMS_OUTPUT.PUT_LINE('PACKAGE TEST SUMMARY');
    DBMS_OUTPUT.PUT_LINE('Passed: ' || v_pass);
    DBMS_OUTPUT.PUT_LINE('Failed: ' || v_fail);
    DBMS_OUTPUT.PUT_LINE('Total:  ' || (v_pass + v_fail));
    DBMS_OUTPUT.PUT_LINE('==============================');

    IF v_fail > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20994, 'One or more package tests failed.'
        );
    END IF;

END;
/

SHOW CON_NAME
