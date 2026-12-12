-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Trigger enforcement and auditing
SET SERVEROUTPUT ON

SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PROCEDURE pr_ft_enforce_dml (
    p_table_name IN VARCHAR2,
    p_operation IN VARCHAR2
)
AUTHID DEFINER
IS
    v_date DATE;
    v_result VARCHAR2(10);
    v_reason VARCHAR2(500);
    v_holiday_count NUMBER;
BEGIN
    v_date := fn_ft_effective_date();
    v_result := fn_check_dml_access(v_date);

    SELECT COUNT(1)
    INTO v_holiday_count
    FROM holidays
    WHERE HolidayDate = v_date;

    IF v_holiday_count > 0 THEN
        v_reason := 'DML prohibited on public holidays.';
    ELSIF v_result = 'DENIED' THEN
        v_reason := 'DML prohibited Monday through Friday.';
    ELSE
        v_reason := 'Weekend operation permitted.';
    END IF;

    pr_ft_write_audit(
        p_table_name,
        p_operation,
        v_result,
        v_date,
        v_reason
    );

    IF v_result = 'DENIED' THEN
        RAISE_APPLICATION_ERROR(
            -20060,
            'FarmTrack access denied: ' || v_reason
        );
    END IF;
END;
/

SHOW ERRORS PROCEDURE pr_ft_enforce_dml
