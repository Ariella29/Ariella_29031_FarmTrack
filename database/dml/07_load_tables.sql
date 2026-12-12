-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Course: INSY 8311
-- Project: FarmTrack
-- Phase IV - Permanent data loading
SET DEFINE OFF
SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SHOW USER
SHOW CON_NAME

DECLARE
    v_count NUMBER;
BEGIN
    SELECT
        (SELECT COUNT(1) FROM household) +
        (SELECT COUNT(1) FROM crop) +
        (SELECT COUNT(1) FROM fertilizer_source) +
        (SELECT COUNT(1) FROM plot) +
        (SELECT COUNT(1) FROM crop_production) +
        (SELECT COUNT(1) FROM plot_fertilizer)
    INTO v_count FROM dual;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001, 'Target tables are not empty'
        );
    END IF;
END;
/

PROMPT STEP 1 - LOAD HOUSEHOLDS

INSERT INTO household (HouseholdID)
SELECT DISTINCT HouseholdID
FROM stg_plot_clean;

PROMPT STEP 2 - LOAD CROP LOOKUP

INSERT INTO crop (CropCode, CropName) VALUES (101, 'Maize');
INSERT INTO crop (CropCode, CropName) VALUES (102, 'Paddy rice');
INSERT INTO crop (CropCode, CropName) VALUES (103, 'Sorghum');
INSERT INTO crop (CropCode, CropName) VALUES (104, 'Wheat');
INSERT INTO crop (CropCode, CropName) VALUES (105, 'Other cereal(specify)');
INSERT INTO crop (CropCode, CropName) VALUES (106, 'Bush bean');
INSERT INTO crop (CropCode, CropName) VALUES (107, 'Climbing bean');
INSERT INTO crop (CropCode, CropName) VALUES (108, 'Pea');
INSERT INTO crop (CropCode, CropName) VALUES (109, 'Other pulse(specify)');
INSERT INTO crop (CropCode, CropName) VALUES (110, 'Irish potato');
INSERT INTO crop (CropCode, CropName) VALUES (111, 'Sweet potato');
INSERT INTO crop (CropCode, CropName) VALUES (112, 'Taro');
INSERT INTO crop (CropCode, CropName) VALUES (113, 'Yams');
INSERT INTO crop (CropCode, CropName) VALUES (115, 'Tomato');
INSERT INTO crop (CropCode, CropName) VALUES (116, 'Cabbage');
INSERT INTO crop (CropCode, CropName) VALUES (117, 'Cauliflower');
INSERT INTO crop (CropCode, CropName) VALUES (118, 'Onion');
INSERT INTO crop (CropCode, CropName) VALUES (119, 'Carrot');
INSERT INTO crop (CropCode, CropName) VALUES (120, 'Eggplant');
INSERT INTO crop (CropCode, CropName) VALUES (121, 'Other seasonal vegetables(specify)');
INSERT INTO crop (CropCode, CropName) VALUES (122, 'Soybean');
INSERT INTO crop (CropCode, CropName) VALUES (123, 'Groundnut');
INSERT INTO crop (CropCode, CropName) VALUES (124, 'Sun flower');
INSERT INTO crop (CropCode, CropName) VALUES (125, 'Black eggplant');
INSERT INTO crop (CropCode, CropName) VALUES (126, 'Sweet pepper');
INSERT INTO crop (CropCode, CropName) VALUES (127, 'Amaranth');
INSERT INTO crop (CropCode, CropName) VALUES (128, 'Celery');
INSERT INTO crop (CropCode, CropName) VALUES (129, 'Spinach');
INSERT INTO crop (CropCode, CropName) VALUES (130, 'Small red bean');
INSERT INTO crop (CropCode, CropName) VALUES (131, 'Beet root');
INSERT INTO crop (CropCode, CropName) VALUES (132, 'Garlic');
INSERT INTO crop (CropCode, CropName) VALUES (134, 'Leek');
INSERT INTO crop (CropCode, CropName) VALUES (135, 'French beans');
INSERT INTO crop (CropCode, CropName) VALUES (136, 'Letus');
INSERT INTO crop (CropCode, CropName) VALUES (138, 'Millet');
INSERT INTO crop (CropCode, CropName) VALUES (139, 'Cucumber');
INSERT INTO crop (CropCode, CropName) VALUES (140, 'Chia seeds');
INSERT INTO crop (CropCode, CropName) VALUES (141, 'Other seasonal crops(specify).');
INSERT INTO crop (CropCode, CropName) VALUES (144, 'Lemongrass');
INSERT INTO crop (CropCode, CropName) VALUES (145, 'Geranium');
INSERT INTO crop (CropCode, CropName) VALUES (148, 'Artemesia');
INSERT INTO crop (CropCode, CropName) VALUES (201, 'Pyrethrum');
INSERT INTO crop (CropCode, CropName) VALUES (202, 'Pepper');
INSERT INTO crop (CropCode, CropName) VALUES (203, 'Pumpkin');
INSERT INTO crop (CropCode, CropName) VALUES (204, 'Napia grass');
INSERT INTO crop (CropCode, CropName) VALUES (205, 'Sugar cane');
INSERT INTO crop (CropCode, CropName) VALUES (206, 'Tobacco');
INSERT INTO crop (CropCode, CropName) VALUES (301, 'Cooking banana');
INSERT INTO crop (CropCode, CropName) VALUES (302, 'Dessert banana');
INSERT INTO crop (CropCode, CropName) VALUES (303, 'Banana for beer');
INSERT INTO crop (CropCode, CropName) VALUES (304, 'Coffee');
INSERT INTO crop (CropCode, CropName) VALUES (305, 'Cassava');
INSERT INTO crop (CropCode, CropName) VALUES (306, 'Mulberry');
INSERT INTO crop (CropCode, CropName) VALUES (307, 'Jatropha');
INSERT INTO crop (CropCode, CropName) VALUES (309, 'Macadamia');
INSERT INTO crop (CropCode, CropName) VALUES (311, 'Other perennial crop (Specify).');
INSERT INTO crop (CropCode, CropName) VALUES (401, 'Tree tomato');
INSERT INTO crop (CropCode, CropName) VALUES (402, 'Pineapple');
INSERT INTO crop (CropCode, CropName) VALUES (403, 'Avocado');
INSERT INTO crop (CropCode, CropName) VALUES (404, 'Passion fruits');
INSERT INTO crop (CropCode, CropName) VALUES (406, 'Mango');
INSERT INTO crop (CropCode, CropName) VALUES (408, 'Papaya');
INSERT INTO crop (CropCode, CropName) VALUES (409, 'Orange');
INSERT INTO crop (CropCode, CropName) VALUES (410, 'Lemon');
INSERT INTO crop (CropCode, CropName) VALUES (411, 'Guava');
INSERT INTO crop (CropCode, CropName) VALUES (414, 'Mandoline');
INSERT INTO crop (CropCode, CropName) VALUES (416, 'Goosebery');
INSERT INTO crop (CropCode, CropName) VALUES (419, 'Other fruits (specify).');
INSERT INTO crop (CropCode, CropName) VALUES (501, 'Napia grass for fodder');
INSERT INTO crop (CropCode, CropName) VALUES (502, 'Maize for fodder');
INSERT INTO crop (CropCode, CropName) VALUES (505, 'Desmodium');
INSERT INTO crop (CropCode, CropName) VALUES (506, 'Mucuna');
INSERT INTO crop (CropCode, CropName) VALUES (507, 'Setaria');
INSERT INTO crop (CropCode, CropName) VALUES (508, 'Tripsacum');
INSERT INTO crop (CropCode, CropName) VALUES (510, 'Other fodder crop (specify).');
PROMPT STEP 3 - LOAD FERTILIZER SOURCES
INSERT INTO fertilizer_source (SourceCode, SourceName) VALUES (1, 'Government (MINAGRI/RAB/NAEB)');
INSERT INTO fertilizer_source (SourceCode, SourceName) VALUES (2, 'Agro-dealers');
INSERT INTO fertilizer_source (SourceCode, SourceName) VALUES (3, 'NGOs');
INSERT INTO fertilizer_source (SourceCode, SourceName) VALUES (4, 'Market');
INSERT INTO fertilizer_source (SourceCode, SourceName) VALUES (5, 'Agriculture cooperative');
INSERT INTO fertilizer_source (SourceCode, SourceName) VALUES (6, 'Other place');

PROMPT STEP 4 - LOAD PLOTS

INSERT INTO plot (
    HouseholdID, Season, PlotNumber, PlotArea
)
SELECT HouseholdID, Season, PlotNumber, PlotArea
FROM stg_plot_clean;

PROMPT STEP 5 - LOAD CROP PRODUCTION

INSERT INTO crop_production (
    HouseholdID,
    Season,
    PlotNumber,
    CropEntryNumber,
    CropCode,
    SowingPeriodCode,
    TotalHarvestQuantity
)
SELECT
    HouseholdID,
    Season,
    PlotNumber,
    CropEntryNumber,
    CropCode,
    SowingPeriodCode,
    TotalHarvestQuantity
FROM stg_crop_clean;

PROMPT STEP 6 - LOAD PLOT FERTILIZER

INSERT INTO plot_fertilizer (
    HouseholdID,
    Season,
    PlotNumber,
    Used,
    MainSource,
    OtherSource
)
SELECT
    HouseholdID,
    Season,
    PlotNumber,
    Used,
    MainSource,
    OtherSource
FROM stg_plot_clean;

PROMPT STEP 7 - RECONCILE RECORD COUNTS

SELECT 'HOUSEHOLD' AS TableName,
       COUNT(1) AS Records FROM household
UNION ALL
SELECT 'CROP', COUNT(1) FROM crop
UNION ALL
SELECT 'FERTILIZER_SOURCE',
       COUNT(1) FROM fertilizer_source
UNION ALL
SELECT 'PLOT', COUNT(1) FROM plot
UNION ALL
SELECT 'CROP_PRODUCTION',
       COUNT(1) FROM crop_production
UNION ALL
SELECT 'PLOT_FERTILIZER',
       COUNT(1) FROM plot_fertilizer;

DECLARE
    v_h NUMBER;
    v_c NUMBER;
    v_f NUMBER;
    v_p NUMBER;
    v_cp NUMBER;
    v_pf NUMBER;
BEGIN
    SELECT COUNT(1) INTO v_h FROM household;
    SELECT COUNT(1) INTO v_c FROM crop;
    SELECT COUNT(1) INTO v_f FROM fertilizer_source;
    SELECT COUNT(1) INTO v_p FROM plot;
    SELECT COUNT(1) INTO v_cp FROM crop_production;
    SELECT COUNT(1) INTO v_pf FROM plot_fertilizer;

    IF v_h <> 3717 OR v_c <> 75
       OR v_f <> 6 OR v_p <> 32616
       OR v_cp <> 74549 OR v_pf <> 32616
    THEN
        RAISE_APPLICATION_ERROR(
            -20002, 'Record count reconciliation failed'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'ALL EXPECTED RECORD COUNTS MATCH'
    );
END;
/

COMMIT;

PROMPT ALL SIX TABLES LOADED SUCCESSFULLY

SHOW CON_NAME

SET ECHO OFF
