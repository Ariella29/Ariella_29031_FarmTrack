-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Analysis 11 - Cumulative production records
-- Business question: How do production records accumulate by season?
-- Decision: Understand each season's contribution to recorded activity.

SET LINESIZE 160
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

PROMPT ===== CUMULATIVE PRODUCTION RECORDS =====

COLUMN season_name FORMAT A10
COLUMN production_records FORMAT 9999999
COLUMN cumulative_records FORMAT 9999999
COLUMN season_share_pct FORMAT 990.99
COLUMN cumulative_pct FORMAT 990.99

WITH season_counts AS (
    SELECT Season,
           COUNT(1) AS production_records
    FROM crop_production
    GROUP BY Season
)
SELECT CASE Season
           WHEN 1 THEN 'Season A'
           WHEN 2 THEN 'Season B'
           WHEN 3 THEN 'Season C'
       END AS season_name,
       production_records,
       SUM(production_records) OVER (
           ORDER BY Season
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ) AS cumulative_records,
       ROUND(
           100 * production_records /
           NULLIF(SUM(production_records) OVER (), 0),
           2
       ) AS season_share_pct,
       ROUND(
           100 * SUM(production_records) OVER (
               ORDER BY Season
               ROWS BETWEEN UNBOUNDED PRECEDING
               AND CURRENT ROW
           ) /
           NULLIF(SUM(production_records) OVER (), 0),
           2
       ) AS cumulative_pct
FROM season_counts
ORDER BY Season;

PROMPT ===== INDEPENDENT TOTAL VERIFICATION =====

SELECT COUNT(1) AS total_production_records
FROM crop_production;

-- The final cumulative count should equal the independent total.
-- The final cumulative percentage should equal 100 percent.
