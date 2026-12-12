-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Enforce security and audit rules

CREATE OR REPLACE TRIGGER trg_ft_harvest
BEFORE INSERT OR UPDATE OR DELETE ON harvest
BEGIN
    IF INSERTING THEN
        pr_ft_enforce_dml('HARVEST', 'INSERT');

    ELSIF UPDATING THEN
        pr_ft_enforce_dml('HARVEST', 'UPDATE');

    ELSIF DELETING THEN
        pr_ft_enforce_dml('HARVEST', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_ft_harvest


CREATE OR REPLACE TRIGGER trg_ft_harvest_alert
BEFORE INSERT OR UPDATE OR DELETE ON harvest_alert
BEGIN
    IF INSERTING THEN
        pr_ft_enforce_dml('HARVEST_ALERT', 'INSERT');

    ELSIF UPDATING THEN
        pr_ft_enforce_dml('HARVEST_ALERT', 'UPDATE');

    ELSIF DELETING THEN
        pr_ft_enforce_dml('HARVEST_ALERT', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_ft_harvest_alert


SELECT trigger_name, table_name, status
FROM user_triggers
WHERE trigger_name IN (
    'TRG_FT_HARVEST',
    'TRG_FT_HARVEST_ALERT'
);