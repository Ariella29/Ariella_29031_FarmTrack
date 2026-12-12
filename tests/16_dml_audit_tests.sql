-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: DML enforcement and audit testing

SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

DECLARE
    v_pass NUMBER := 0;
    v_fail NUMBER := 0;
    v_count NUMBER;
    v_start NUMBER;

    PROCEDURE check_result(
        p_test VARCHAR2,
        p_success BOOLEAN
    )
    IS
    BEGIN
        IF p_success THEN
            v_pass := v_pass + 1;
            DBMS_OUTPUT.PUT_LINE(p_test || ': PASS');
        ELSE
            v_fail := v_fail + 1;
            DBMS_OUTPUT.PUT_LINE(p_test || ': FAIL');
        END IF;
    END;

    PROCEDURE expect_denied(
        p_test VARCHAR2,
        p_sql VARCHAR2
    )
    IS
    BEGIN
        SAVEPOINT before_test;

        EXECUTE IMMEDIATE p_sql;

        ROLLBACK TO before_test;
        check_result(p_test, FALSE);

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(SQLERRM);
            check_result(p_test, SQLCODE = -20060);
            ROLLBACK TO before_test;
    END;

BEGIN
    SELECT NVL(MAX(AuditID), 0)
    INTO v_start
    FROM farmtrack_audit_log;

    SELECT COUNT(1)
    INTO v_count
    FROM household
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20070,
            'Test household already exists.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('=== WEEKDAY TESTS ===');

    pkg_ft_test_clock.set_test_date(
        DATE '2026-12-14'
    );

    expect_denied(
        'D01 Weekday INSERT',
        'INSERT INTO household VALUES (''FT_TEST_29031_AUD'')'
    );

    expect_denied(
        'D02 Weekday UPDATE',
        'UPDATE household SET HouseholdID = HouseholdID
         WHERE HouseholdID = ''FT_TEST_29031_AUD'''
    );

    expect_denied(
        'D03 Weekday DELETE',
        'DELETE FROM household
         WHERE HouseholdID = ''FT_TEST_29031_AUD'''
    );

    DBMS_OUTPUT.PUT_LINE('=== WEEKEND TESTS ===');

    pkg_ft_test_clock.set_test_date(
        DATE '2026-12-13'
    );

    INSERT INTO household
    VALUES ('FT_TEST_29031_AUD');

    SELECT COUNT(1)
    INTO v_count
    FROM household
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    check_result('D04 Weekend INSERT', v_count = 1);

    UPDATE household
    SET HouseholdID = HouseholdID
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    check_result('D05 Weekend UPDATE', SQL%ROWCOUNT = 1);

    INSERT INTO plot (
        HouseholdID, Season, PlotNumber, PlotArea
    )
    VALUES (
        'FT_TEST_29031_AUD', 1, 1, 100
    );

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
        'FT_TEST_29031_AUD',
        1, 1, 1, 101, 1, 50
    );

    check_result(
        'D06 Compound trigger weekend INSERT',
        SQL%ROWCOUNT = 1
    );

    DELETE FROM crop_production
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    check_result(
        'D07 Compound trigger weekend DELETE',
        SQL%ROWCOUNT = 1
    );

    DELETE FROM plot
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    DELETE FROM household
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    check_result('D08 Weekend DELETE', SQL%ROWCOUNT = 1);

    DBMS_OUTPUT.PUT_LINE('=== HOLIDAY TESTS ===');

    pkg_ft_test_clock.set_test_date(
        DATE '2027-01-02'
    );

    expect_denied(
        'D09 Saturday holiday INSERT',
        'INSERT INTO household VALUES (''FT_TEST_29031_AUD'')'
    );

    expect_denied(
        'D10 Compound trigger holiday UPDATE',
        'UPDATE crop_production
         SET TotalHarvestQuantity = TotalHarvestQuantity
         WHERE HouseholdID = ''FT_TEST_29031_AUD'''
    );

    ROLLBACK;

    DBMS_OUTPUT.PUT_LINE('=== AUDIT PERSISTENCE TESTS ===');

    SELECT COUNT(1)
    INTO v_count
    FROM farmtrack_audit_log
    WHERE AuditID > v_start
    AND Result = 'DENIED';

    DBMS_OUTPUT.PUT_LINE(
        'Denied audit records: ' || v_count
    );

    check_result(
        'D11 Denied audit survives rollback',
        v_count = 5
    );

    SELECT COUNT(1)
    INTO v_count
    FROM farmtrack_audit_log
    WHERE AuditID > v_start
    AND Result = 'ALLOWED';

    DBMS_OUTPUT.PUT_LINE(
        'Allowed audit records: ' || v_count
    );

    check_result(
        'D12 Allowed audit survives rollback',
        v_count >= 7
    );

    SELECT COUNT(1)
    INTO v_count
    FROM household
    WHERE HouseholdID = 'FT_TEST_29031_AUD';

    check_result(
        'D13 No test household remains',
        v_count = 0
    );

    pkg_ft_test_clock.reset_test_date;

    DBMS_OUTPUT.PUT_LINE('=== FINAL TEST SUMMARY ===');
    DBMS_OUTPUT.PUT_LINE('Passed: ' || v_pass);
    DBMS_OUTPUT.PUT_LINE('Failed: ' || v_fail);
    DBMS_OUTPUT.PUT_LINE('Total: ' || (v_pass + v_fail));

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        pkg_ft_test_clock.reset_test_date;
        RAISE;
END;
/

PROMPT === DML TESTS FINISHED ===
