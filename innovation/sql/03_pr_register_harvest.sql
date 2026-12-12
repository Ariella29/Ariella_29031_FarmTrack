-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Register a new harvest

CREATE OR REPLACE PROCEDURE pr_register_harvest (
    p_crop_code IN NUMBER,
    p_harvest_date IN DATE,
    p_quantity_kg IN NUMBER,
    p_storage_method IN VARCHAR2,
    p_harvest_id OUT NUMBER
)
AUTHID DEFINER
IS
    v_shelf_life NUMBER;
    v_storage VARCHAR2(30);
BEGIN
    IF p_harvest_date IS NULL OR
       TRUNC(p_harvest_date) >
       TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE
       'Africa/Kigali' AS DATE))
    THEN
        RAISE_APPLICATION_ERROR(
            -20074, 'Invalid harvest date.'
        );
    END IF;

    IF p_quantity_kg IS NULL OR p_quantity_kg <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20075, 'Quantity must be greater than zero.'
        );
    END IF;

    v_storage := UPPER(TRIM(p_storage_method));

    v_shelf_life := fn_harvest_shelf_life(
        p_crop_code,
        v_storage
    );

    INSERT INTO harvest (
        CropCode,
        HarvestDate,
        QuantityKg,
        StorageMethod,
        ShelfLifeDays
    )
    VALUES (
        p_crop_code,
        TRUNC(p_harvest_date),
        p_quantity_kg,
        v_storage,
        v_shelf_life
    )
    RETURNING HarvestID INTO p_harvest_id;

END;
/

SHOW ERRORS PROCEDURE pr_register_harvest