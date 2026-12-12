-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Register demonstration harvest records
-- These are synthetic operational records.

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_today DATE := TRUNC(CAST(SYSTIMESTAMP
        AT TIME ZONE 'Africa/Kigali' AS DATE));

    PROCEDURE add_demo (
        p_crop_name VARCHAR2,
        p_days_ago NUMBER,
        p_quantity NUMBER,
        p_storage VARCHAR2
    )
    IS
        v_crop_code NUMBER;
        v_harvest_id NUMBER;
    BEGIN
        SELECT CropCode
        INTO v_crop_code
        FROM crop
        WHERE UPPER(TRIM(CropName)) =
              UPPER(p_crop_name);

        pr_register_harvest(
            v_crop_code,
            v_today - p_days_ago,
            p_quantity,
            p_storage,
            v_harvest_id
        );

        DBMS_OUTPUT.PUT_LINE(
            p_crop_name || ' registered. ID: ' ||
            v_harvest_id
        );
    END;

BEGIN
    add_demo('Maize', 2, 150, 'DRIED');
    add_demo('Cassava', 4, 80, 'AMBIENT');
    add_demo('Sweet potato', 4, 120, 'AMBIENT');
    add_demo('Bush bean', 2, 45, 'AMBIENT');
    add_demo('Tomato', 2, 60, 'AMBIENT');
    add_demo('Cooking banana', 3, 90, 'AMBIENT');

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SELECT HarvestID,
       CropName,
       QuantityKg,
       StorageMethod,
       DaysRemaining,
       HarvestStatus
FROM vw_harvest_monitor
ORDER BY HarvestID;