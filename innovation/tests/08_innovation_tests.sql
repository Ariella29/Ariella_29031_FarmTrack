-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Test innovation business logic and security

SET SERVEROUTPUT ON
SET LINESIZE 180
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_crop_code NUMBER;
    v_days NUMBER;
    v_id NUMBER;
    v_today DATE := TRUNC(CAST(SYSTIMESTAMP
        AT TIME ZONE 'Africa/Kigali' AS DATE));

    PROCEDURE assert_test (
        p_test VARCHAR2,
        p_pass BOOLEAN
    )
    IS
    BEGIN
        IF p_pass THEN
            DBMS_OUTPUT.PUT_LINE(p_test || ': PASS');
        ELSE
            RAISE_APPLICATION_ERROR(
                -20089, p_test || ': FAIL'
            );
        END IF;
    END;

BEGIN
    SELECT CropCode
    INTO v_crop_code
    FROM crop
    WHERE UPPER(TRIM(CropName)) = 'MAIZE';

    v_days := fn_harvest_shelf_life(
        v_crop_code, 'DRIED'
    );

    assert_test(
        'T01 - Maize shelf life',
        v_days = 90
    );

    BEGIN
        v_days := fn_harvest_shelf_life(
            v_crop_code, 'INVALID'
        );

        assert_test('T02 - Invalid storage', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20071 THEN
                assert_test('T02 - Invalid storage', TRUE);
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        pr_register_harvest(
            v_crop_code, v_today, -10,
            'DRIED', v_id
        );

        assert_test('T03 - Negative quantity', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20075 THEN
                assert_test('T03 - Negative quantity', TRUE);
            ELSE
                RAISE;
            END IF;
    END;

    pkg_ft_test_clock.set_test_date(
        DATE '2026-12-14'
    );

    BEGIN
        pr_register_harvest(
            v_crop_code, v_today, 10,
            'DRIED', v_id
        );

        assert_test('T04 - Weekday restriction', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20060 THEN
                assert_test(
                    'T04 - Weekday restriction', TRUE
                );
            ELSE
                RAISE;
            END IF;
    END;

    pkg_ft_test_clock.set_test_date(
        DATE '2027-01-02'
    );

    BEGIN
        pr_register_harvest(
            v_crop_code, v_today, 10,
            'DRIED', v_id
        );

        assert_test('T05 - Holiday restriction', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20060 THEN
                assert_test(
                    'T05 - Holiday restriction', TRUE
                );
            ELSE
                RAISE;
            END IF;
    END;

    ROLLBACK;
    pkg_ft_test_clock.reset_test_date;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        pkg_ft_test_clock.reset_test_date;
        RAISE;
END;
/

SELECT HarvestStatus,
       COUNT(1) AS TotalHarvests,
       SUM(QuantityKg) AS TotalKg
FROM vw_harvest_monitor
GROUP BY HarvestStatus;

SELECT AuditID,
       DatabaseUser,
       EffectiveDate,
       TableName,
       Operation,
       Result
FROM farmtrack_audit_log
WHERE TableName IN ('HARVEST', 'HARVEST_ALERT')
ORDER BY AuditID DESC;

SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID';