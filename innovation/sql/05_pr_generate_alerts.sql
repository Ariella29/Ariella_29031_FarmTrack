-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Generate harvest preservation alerts

CREATE OR REPLACE PROCEDURE pr_generate_harvest_alerts (
    p_alert_count OUT NUMBER
)
AUTHID DEFINER
IS
    v_today DATE;
BEGIN
    v_today := TRUNC(CAST(SYSTIMESTAMP
        AT TIME ZONE 'Africa/Kigali' AS DATE));

    INSERT INTO harvest_alert (
        HarvestID,
        AlertLevel,
        AlertDate
    )
    SELECT
        m.HarvestID,
        m.HarvestStatus,
        v_today
    FROM vw_harvest_monitor m
    WHERE m.HarvestStatus IN (
        'WARNING', 'CRITICAL', 'EXPIRED'
    )
    AND NOT EXISTS (
        SELECT 1
        FROM harvest_alert a
        WHERE a.HarvestID = m.HarvestID
          AND a.AlertLevel = m.HarvestStatus
          AND a.AlertDate = v_today
    );

    p_alert_count := SQL%ROWCOUNT;

END;
/

SHOW ERRORS PROCEDURE pr_generate_harvest_alerts