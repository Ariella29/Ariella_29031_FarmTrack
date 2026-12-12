-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VII: Smart Harvest Preservation
-- Purpose: Create harvest monitoring tables

CREATE TABLE harvest (
    HarvestID NUMBER GENERATED ALWAYS AS IDENTITY,
    CropCode NUMBER(3) NOT NULL,
    HarvestDate DATE NOT NULL,
    QuantityKg NUMBER(12,2) NOT NULL,
    StorageMethod VARCHAR2(30) NOT NULL,
    ShelfLifeDays NUMBER(5) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,

    CONSTRAINT pk_harvest
        PRIMARY KEY (HarvestID)
        USING INDEX TABLESPACE FARMTRACK_IDX,

    CONSTRAINT fk_harvest_crop
        FOREIGN KEY (CropCode)
        REFERENCES crop(CropCode),

    CONSTRAINT ck_harvest_quantity
        CHECK (QuantityKg > 0),

    CONSTRAINT ck_harvest_storage
        CHECK (StorageMethod IN
        ('AMBIENT', 'REFRIGERATED', 'DRIED')),

    CONSTRAINT ck_harvest_shelf
        CHECK (ShelfLifeDays > 0)
)
TABLESPACE FARMTRACK_DATA;


CREATE TABLE harvest_alert (
    AlertID NUMBER GENERATED ALWAYS AS IDENTITY,
    HarvestID NUMBER NOT NULL,
    AlertLevel VARCHAR2(15) NOT NULL,
    AlertDate DATE NOT NULL,

    CONSTRAINT pk_harvest_alert
        PRIMARY KEY (AlertID)
        USING INDEX TABLESPACE FARMTRACK_IDX,

    CONSTRAINT fk_alert_harvest
        FOREIGN KEY (HarvestID)
        REFERENCES harvest(HarvestID),

    CONSTRAINT ck_alert_level
        CHECK (AlertLevel IN
        ('WARNING', 'CRITICAL', 'EXPIRED')),

    CONSTRAINT uq_harvest_alert
        UNIQUE (HarvestID, AlertLevel, AlertDate)
        USING INDEX TABLESPACE FARMTRACK_IDX
)
TABLESPACE FARMTRACK_DATA;


CREATE INDEX idx_harvest_crop
ON harvest(CropCode)
TABLESPACE FARMTRACK_IDX;


SELECT table_name, tablespace_name
FROM user_tables
WHERE table_name IN ('HARVEST', 'HARVEST_ALERT');