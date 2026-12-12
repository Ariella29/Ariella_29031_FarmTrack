-- Name: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: SQL Injection Prevention Test

SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 120
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

DECLARE
    v_input VARCHAR2(100);
    v_matches NUMBER;
    v_before NUMBER;
    v_after NUMBER;
BEGIN
    SELECT COUNT(1) INTO v_before FROM crop;

    DBMS_OUTPUT.PUT_LINE('=== SQL INJECTION PREVENTION ===');
    DBMS_OUTPUT.PUT_LINE('Original crop count: ' || v_before);

    v_input := 'Maize';

    SELECT COUNT(1)
    INTO v_matches
    FROM crop
    WHERE CropName = v_input;

    IF v_matches = 1 THEN
        DBMS_OUTPUT.PUT_LINE('S01 PASS: Valid crop search.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('S01 FAIL: Unexpected result.');
    END IF;

    v_input := q'[' OR '1'='1]';

    SELECT COUNT(1)
    INTO v_matches
    FROM crop
    WHERE CropName = v_input;

    DBMS_OUTPUT.PUT_LINE('Malicious input: ' || v_input);
    DBMS_OUTPUT.PUT_LINE('Matching records: ' || v_matches);

    IF v_matches = 0 THEN
        DBMS_OUTPUT.PUT_LINE('S02 PASS: Injection prevented.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('S02 FAIL: Unexpected matches.');
    END IF;

    SELECT COUNT(1) INTO v_after FROM crop;

    DBMS_OUTPUT.PUT_LINE('Final crop count: ' || v_after);

    IF v_before = v_after THEN
        DBMS_OUTPUT.PUT_LINE('S03 PASS: Crop data unchanged.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('S03 FAIL: Crop count changed.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Protection: Static parameterized SQL.');
    DBMS_OUTPUT.PUT_LINE('User input is treated as data.');
END;
/
