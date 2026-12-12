-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Analysis 09 - Crop popularity ranking
-- Business question: Which crops are most recorded in each season?
-- Decision: Prioritize agricultural training and seed support.

SET LINESIZE 160
SET PAGESIZE 100

SHOW USER
SHOW CON_NAME

PROMPT ===== TOP FIVE CROP RANKS PER SEASON =====

COLUMN crop_name FORMAT A30
COLUMN season_name FORMAT A10

WITH crop_counts AS (
    SELECT cp.Season,
           c.CropCode,
           c.CropName,
           COUNT(1) AS production_records
    FROM crop_production cp
    JOIN crop c
      ON c.CropCode = cp.CropCode
    GROUP BY cp.Season, c.CropCode, c.CropName
),
ranked_crops AS (
    SELECT Season,
           CropCode,
           CropName,
           production_records,
           DENSE_RANK() OVER (
               PARTITION BY Season
               ORDER BY production_records DESC
           ) AS crop_rank
    FROM crop_counts
)
SELECT CASE Season
           WHEN 1 THEN 'Season A'
           WHEN 2 THEN 'Season B'
           WHEN 3 THEN 'Season C'
       END AS season_name,
       CropCode AS crop_code,
       CropName AS crop_name,
       production_records,
       crop_rank
FROM ranked_crops
WHERE crop_rank <= 5
ORDER BY Season, crop_rank, CropCode;

-- DENSE_RANK assigns equal ranks to tied record counts.
-- Production record counts are not total harvest quantities.
