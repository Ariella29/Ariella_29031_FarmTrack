-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Trigger enforcement and auditing
CREATE OR REPLACE TRIGGER trg_ft_crop_prod
FOR INSERT OR UPDATE OR DELETE ON crop_production
COMPOUND TRIGGER

    g_operation VARCHAR2(10);
    g_rows NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            g_operation := 'INSERT';
        ELSIF UPDATING THEN
            g_operation := 'UPDATE';
        ELSE
            g_operation := 'DELETE';
        END IF;

        pr_ft_enforce_dml(
            'CROP_PRODUCTION',
            g_operation
        );
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        g_rows := g_rows + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE(
            'FarmTrack ' || g_operation ||
            ': ' || g_rows || ' row(s) affected.'
        );
    END AFTER STATEMENT;

END trg_ft_crop_prod;
/

SHOW ERRORS TRIGGER trg_ft_crop_prod

PROMPT === TRIGGER VERIFICATION ===

COLUMN TRIGGER_NAME FORMAT A30
COLUMN TABLE_NAME FORMAT A25
COLUMN STATUS FORMAT A10

SELECT Trigger_Name, Table_Name, Status
FROM User_Triggers
WHERE Trigger_Name LIKE 'TRG_FT_%'
ORDER BY Table_Name;

PROMPT === OBJECT COMPILATION STATUS ===

COLUMN OBJECT_NAME FORMAT A30
COLUMN OBJECT_TYPE FORMAT A15

SELECT Object_Name, Object_Type, Status
FROM User_Objects
WHERE Object_Name LIKE 'TRG_FT_%'
OR Object_Name = 'PR_FT_ENFORCE_DML'
ORDER BY Object_Name;

PROMPT === COMPILATION ERRORS ===

SELECT COUNT(1) AS Compilation_Errors
FROM User_Errors
WHERE Name LIKE 'TRG_FT_%'
OR Name = 'PR_FT_ENFORCE_DML';

PROMPT === TRIGGER INSTALLATION FINISHED ===
