-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Estimate crop shelf life
-- Shelf-life values are demonstration assumptions.

CREATE OR REPLACE FUNCTION fn_harvest_shelf_life (
    p_crop_code IN crop.CropCode%TYPE,
    p_storage_method IN VARCHAR2
)
RETURN NUMBER
AUTHID DEFINER
IS
    v_crop_name crop.CropName%TYPE;
    v_storage VARCHAR2(32767);
    v_days NUMBER;
BEGIN
    SELECT UPPER(TRIM(CropName))
    INTO v_crop_name
    FROM crop
    WHERE CropCode = p_crop_code;

    v_storage := UPPER(TRIM(p_storage_method));

    IF v_storage IS NULL OR v_storage NOT IN
        ('AMBIENT', 'REFRIGERATED', 'DRIED')
    THEN
        RAISE_APPLICATION_ERROR(
            -20071, 'Invalid storage method.'
        );
    END IF;

    CASE v_crop_name

        WHEN 'MAIZE' THEN
            v_days := CASE v_storage
                WHEN 'AMBIENT' THEN 7
                WHEN 'REFRIGERATED' THEN 14
                WHEN 'DRIED' THEN 90
            END;

        WHEN 'CASSAVA' THEN
            v_days := CASE v_storage
                WHEN 'AMBIENT' THEN 2
                WHEN 'REFRIGERATED' THEN 7
                WHEN 'DRIED' THEN 60
            END;

        WHEN 'SWEET POTATO' THEN
            v_days := CASE v_storage
                WHEN 'AMBIENT' THEN 7
                WHEN 'REFRIGERATED' THEN 14
                WHEN 'DRIED' THEN 60
            END;

        WHEN 'BUSH BEAN' THEN
            v_days := CASE v_storage
                WHEN 'AMBIENT' THEN 3
                WHEN 'REFRIGERATED' THEN 7
                WHEN 'DRIED' THEN 90
            END;

        WHEN 'TOMATO' THEN
            v_days := CASE v_storage
                WHEN 'AMBIENT' THEN 3
                WHEN 'REFRIGERATED' THEN 7
                WHEN 'DRIED' THEN 30
            END;

        WHEN 'COOKING BANANA' THEN
            v_days := CASE v_storage
                WHEN 'AMBIENT' THEN 5
                WHEN 'REFRIGERATED' THEN 10
                WHEN 'DRIED' THEN 30
            END;

        ELSE
            RAISE_APPLICATION_ERROR(
                -20072,
                'Shelf life not configured for this crop.'
            );

    END CASE;

    RETURN v_days;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20073, 'Crop does not exist.'
        );
END;
/

SHOW ERRORS FUNCTION fn_harvest_shelf_life
