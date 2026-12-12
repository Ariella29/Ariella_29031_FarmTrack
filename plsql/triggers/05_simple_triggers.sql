-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Trigger enforcement and auditing

CREATE OR REPLACE TRIGGER TRG_FT_HOUSEHOLD
BEFORE INSERT OR UPDATE OR DELETE ON HOUSEHOLD
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_ft_enforce_dml(
        'HOUSEHOLD',
        v_operation
    );
END;
/

SHOW ERRORS TRIGGER TRG_FT_HOUSEHOLD

CREATE OR REPLACE TRIGGER TRG_FT_CROP
BEFORE INSERT OR UPDATE OR DELETE ON CROP
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_ft_enforce_dml(
        'CROP',
        v_operation
    );
END;
/

SHOW ERRORS TRIGGER TRG_FT_CROP

CREATE OR REPLACE TRIGGER TRG_FT_FERT_SOURCE
BEFORE INSERT OR UPDATE OR DELETE ON FERTILIZER_SOURCE
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_ft_enforce_dml(
        'FERTILIZER_SOURCE',
        v_operation
    );
END;
/

SHOW ERRORS TRIGGER TRG_FT_FERT_SOURCE

CREATE OR REPLACE TRIGGER TRG_FT_PLOT
BEFORE INSERT OR UPDATE OR DELETE ON PLOT
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_ft_enforce_dml(
        'PLOT',
        v_operation
    );
END;
/

SHOW ERRORS TRIGGER TRG_FT_PLOT

CREATE OR REPLACE TRIGGER TRG_FT_PLOT_FERT
BEFORE INSERT OR UPDATE OR DELETE ON PLOT_FERTILIZER
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_ft_enforce_dml(
        'PLOT_FERTILIZER',
        v_operation
    );
END;
/

SHOW ERRORS TRIGGER TRG_FT_PLOT_FERT

