
-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database

SET ECHO ON
SET LINESIZE 180
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW USER
SHOW CON_NAME

ALTER TABLE HOUSEHOLD ADD CONSTRAINT pk_household
PRIMARY KEY (HouseholdID)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE CROP ADD CONSTRAINT pk_crop
PRIMARY KEY (CropCode)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE CROP MODIFY (
    CropName CONSTRAINT nn_crop_cropname NOT NULL
);

ALTER TABLE FERTILIZER_SOURCE ADD CONSTRAINT pk_fertilizer_source
PRIMARY KEY (SourceCode)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE FERTILIZER_SOURCE MODIFY (
    SourceName CONSTRAINT nn_fertilizer_source_sourcename NOT NULL
);

ALTER TABLE FERTILIZER_SOURCE ADD CONSTRAINT ck_fertilizer_source_sourcecode
CHECK (SourceCode BETWEEN 1 AND 6);

ALTER TABLE FERTILIZER_SOURCE ADD CONSTRAINT uq_fertilizer_source_sourcename
UNIQUE (SourceName)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE PLOT ADD CONSTRAINT pk_plot
PRIMARY KEY (HouseholdID, Season, PlotNumber)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE PLOT ADD CONSTRAINT fk_plot_household
FOREIGN KEY (HouseholdID)
REFERENCES HOUSEHOLD (HouseholdID);

ALTER TABLE PLOT MODIFY (
    PlotArea CONSTRAINT nn_plot_plotarea NOT NULL
);

ALTER TABLE PLOT ADD CONSTRAINT ck_plot_season
CHECK (Season IN (1, 2, 3));

ALTER TABLE PLOT ADD CONSTRAINT ck_plot_plotnumber
CHECK (PlotNumber > 0);

ALTER TABLE PLOT ADD CONSTRAINT ck_plot_plotarea
CHECK (PlotArea >= 0);

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT pk_crop_production
PRIMARY KEY (ProductionID)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE CROP_PRODUCTION MODIFY (
    HouseholdID CONSTRAINT nn_crop_production_householdid NOT NULL,
    Season CONSTRAINT nn_crop_production_season NOT NULL,
    PlotNumber CONSTRAINT nn_crop_production_plotnumber NOT NULL,
    CropEntryNumber CONSTRAINT nn_crop_production_cropentrynumber NOT NULL,
    CropCode CONSTRAINT nn_crop_production_cropcode NOT NULL,
    CreatedAt CONSTRAINT nn_crop_production_createdat NOT NULL
);

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT fk_crop_production_plot
FOREIGN KEY (HouseholdID, Season, PlotNumber)
REFERENCES PLOT (HouseholdID, Season, PlotNumber)
ON DELETE CASCADE;

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT fk_crop_production_crop
FOREIGN KEY (CropCode)
REFERENCES CROP (CropCode);

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT uq_crop_production_entry
UNIQUE (HouseholdID, Season, PlotNumber, CropEntryNumber)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT ck_crop_production_cropentrynumber
CHECK (CropEntryNumber BETWEEN 1 AND 7);

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT ck_crop_production_sowingperiodcode
CHECK (SowingPeriodCode BETWEEN 1 AND 26);

ALTER TABLE CROP_PRODUCTION ADD CONSTRAINT ck_crop_production_totalharvestquantity
CHECK (TotalHarvestQuantity >= 0);

ALTER TABLE PLOT_FERTILIZER ADD CONSTRAINT pk_plot_fertilizer
PRIMARY KEY (HouseholdID, Season, PlotNumber)
USING INDEX TABLESPACE FARMTRACK_IDX;

ALTER TABLE PLOT_FERTILIZER MODIFY (
    Used CONSTRAINT nn_plot_fertilizer_used NOT NULL
);

ALTER TABLE PLOT_FERTILIZER ADD CONSTRAINT ck_plot_fertilizer_used
CHECK (Used IN (1, 2));

ALTER TABLE PLOT_FERTILIZER ADD CONSTRAINT fk_plot_fertilizer_plot
FOREIGN KEY (HouseholdID, Season, PlotNumber)
REFERENCES PLOT (HouseholdID, Season, PlotNumber)
ON DELETE CASCADE;

ALTER TABLE PLOT_FERTILIZER ADD CONSTRAINT fk_plot_fertilizer_fertilizer_source
FOREIGN KEY (MainSource)
REFERENCES FERTILIZER_SOURCE (SourceCode)
ON DELETE SET NULL;

COLUMN table_name FORMAT A22
COLUMN constraint_name FORMAT A45
COLUMN constraint_type FORMAT A5
COLUMN status FORMAT A10
COLUMN validated FORMAT A15

SELECT table_name,
       constraint_name,
       constraint_type,
       status,
       validated
FROM user_constraints
ORDER BY table_name, constraint_type, constraint_name;

SELECT constraint_type, COUNT(*) AS total
FROM user_constraints
GROUP BY constraint_type
ORDER BY constraint_type;

SELECT COUNT(*) AS invalid_constraints
FROM user_constraints
WHERE status <> 'ENABLED'
   OR validated <> 'VALIDATED';

SHOW CON_NAME

SET ECHO OFF
