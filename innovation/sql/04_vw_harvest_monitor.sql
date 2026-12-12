-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Monitor harvest preservation status

CREATE OR REPLACE VIEW vw_harvest_monitor AS
SELECT
    h.HarvestID,
    h.CropCode,
    c.CropName,
    h.HarvestDate,
    h.QuantityKg,
    h.StorageMethod,
    h.ShelfLifeDays,

    h.HarvestDate + h.ShelfLifeDays
        AS EstimatedExpiryDate,

    h.HarvestDate + h.ShelfLifeDays -
        TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE
        'Africa/Kigali' AS DATE))
        AS DaysRemaining,

    CASE
        WHEN h.HarvestDate + h.ShelfLifeDays <
            TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE
            'Africa/Kigali' AS DATE))
        THEN 'EXPIRED'

        WHEN h.HarvestDate + h.ShelfLifeDays <=
            TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE
            'Africa/Kigali' AS DATE)) + 1
        THEN 'CRITICAL'

        WHEN h.HarvestDate + h.ShelfLifeDays <=
            TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE
            'Africa/Kigali' AS DATE)) + 3
        THEN 'WARNING'

        ELSE 'FRESH'
    END AS HarvestStatus,

    h.CreatedAt

FROM harvest h
JOIN crop c
    ON h.CropCode = c.CropCode

WITH READ ONLY;