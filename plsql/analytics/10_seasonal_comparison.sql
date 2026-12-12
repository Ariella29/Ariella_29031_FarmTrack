-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Analysis 10 - Seasonal comparison
-- Business question: How do production record counts differ by season?
-- Decision: Support seasonal agricultural resource allocation.

SET LINESIZE 160
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

PROMPT ===== SEASONAL PRODUCTION RECORD COMPARISON =====

COLUMN season_name FORMAT A10
COLUMN production_records FORMAT 9999999
COLUMN previous_records FORMAT 9999999
COLUMN record_difference FORMAT S9999999
COLUMN change_pct FORMAT 999990.99

WITH season_counts AS (
    SELECT Season,
           COUNT(1) AS production_records
    FROM crop_production
    GROUP BY Season
),
season_comparison AS (
    SELECT Season,
           production_records,
           LAG(production_records) OVER (
               ORDER BY Season
           ) AS previous_records
    FROM season_counts
)
SELECT CASE Season
           WHEN 1 THEN 'Season A'
           WHEN 2 THEN 'Season B'
           WHEN 3 THEN 'Season C'
       END AS season_name,
       production_records,
       previous_records,
       production_records - previous_records
           AS record_difference,
       ROUND(
           100 * (production_records - previous_records)
           / NULLIF(previous_records, 0),
           2
       ) AS change_pct
FROM season_comparison
ORDER BY Season;

-- Season A has no preceding season in this analysis.
-- NULL values for its comparison are therefore expected.
-- This is a seasonal comparison, not a multi-year growth trend.
