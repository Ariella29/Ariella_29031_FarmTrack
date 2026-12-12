-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Function 02 - Crop name lookup

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE FUNCTION fn_crop_name (
    p_crop_code IN crop.CropCode%TYPE
) RETURN VARCHAR2
IS
    v_crop_name crop.CropName%TYPE;
    e_invalid_crop_code EXCEPTION;
BEGIN
    IF p_crop_code IS NULL OR
       p_crop_code <= 0 OR
       p_crop_code <> TRUNC(p_crop_code)
    THEN
        RAISE e_invalid_crop_code;
    END IF;

    SELECT CropName
    INTO v_crop_name
    FROM crop
    WHERE CropCode = p_crop_code;

    RETURN v_crop_name;

EXCEPTION
    WHEN e_invalid_crop_code THEN
        RAISE_APPLICATION_ERROR(
            -20012, 'Enter a valid positive integer crop code.'
        );
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20013, 'The specified crop classification does not exist.'
        );
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(
            -20014, 'Multiple crop classifications were found.'
        );
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20015, 'Crop lookup failed: ' || SQLERRM
        );
END fn_crop_name;
/

SHOW ERRORS FUNCTION fn_crop_name
