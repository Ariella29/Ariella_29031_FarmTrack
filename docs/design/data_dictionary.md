
# FarmTrack – Physical Database Data Dictionary

**Student:** IRIZA NTAGANDA Ariella  
**Student ID:** 29031  
**Group:** B  
**Course:** INSY 8311  
**Lecturer:** Eric Maniraguha  
**Project:** FarmTrack – Farming System Database  
**Phase:** IV – Tables, Data Loading and Validation  
**Dataset:** Agriculture Household Survey (AHS) 2024  
**Source:** National Institute of Statistics of Rwanda (NISR)  
**DBMS:** Oracle Database 21c XE  
**PDB:** b_29031_ariella_farmtrack_db  
**Schema:** ARIELLA_ADMIN  
**Data Tablespace:** FARMTRACK_DATA  
**Index Tablespace:** FARMTRACK_IDX  

## 1. Introduction

This document extends the Phase II logical data dictionary into a physical Oracle database design.

The original dataset contains 32,616 records and 331 columns.

The physical database consists of six normalized tables:

1. HOUSEHOLD
2. PLOT
3. CROP
4. CROP_PRODUCTION
5. FERTILIZER_SOURCE
6. PLOT_FERTILIZER

The original survey data is preserved. Data cleaning, transformation, relational loading and validation are performed in Oracle.

## 2. Data Dictionary Conventions

| Abbreviation | Meaning |
|---|---|
| PK | Primary Key |
| FK | Foreign Key |
| UQ | Unique Constraint |
| NN | NOT NULL |
| CK | CHECK Constraint |
| NULL | Optional or missing value |
| Natural Key | Identifier derived from source data |
| Surrogate Key | System-generated identifier |
| Composite Key | Key containing multiple columns |
| DEFAULT | Value assigned when a column is omitted |

## 3. Source Data Inspection

| Validation | Result |
|---|---:|
| Original records | 32,616 |
| Original columns | 331 |
| Unique households | 3,717 |
| Duplicate plot keys | 0 |
| Missing plot keys | 0 |
| Crop-production entries | 74,549 |
| Crop count mismatches | 0 |
| Plots without crops | 0 |
| Negative plot areas | 0 |
| Negative harvest quantities | 0 |
| Fertilizer users | 9,410 |
| Non-users of fertilizer | 23,206 |
| Other fertilizer-source responses | 86 |

These results provide the basis for physical data types, constraints and expected relational record counts.

## 4. HOUSEHOLD

### 4.1 Purpose

Stores the unique identifiers of agricultural households.

### 4.2 Normalization

HOUSEHOLD is in Third Normal Form (3NF). Separating household identifiers prevents repeated household records from being stored as independent household entities for every plot.

### 4.3 Column Definitions

| Column | Oracle Data Type | Nullable | Constraint | Source | Reason |
|---|---|---|---|---|---|
| HouseholdID | VARCHAR2(20 CHAR) | No | PK | hhid | Preserves the household identifier as text |

### 4.4 Keys and Constraints

- Primary key: HouseholdID
- Constraint name: pk_household
- Key type: Natural key

The primary key guarantees unique, non-null household identifiers.

## 5. PLOT

### 5.1 Purpose

Stores agricultural plot information for each household and survey season.

### 5.2 Normalization

PLOT is in 3NF. PlotArea depends on the complete composite key rather than HouseholdID, Season or PlotNumber individually.

Separating plots from households prevents partial dependencies and repeated household-level information.

### 5.3 Column Definitions

| Column | Oracle Data Type | Nullable | Constraint | Source | Reason |
|---|---|---|---|---|---|
| HouseholdID | VARCHAR2(20 CHAR) | No | PK, FK | hhid | Identifies the owning household |
| Season | NUMBER(1) | No | PK, CK | Season | Preserves the survey season code |
| PlotNumber | NUMBER(5) | No | PK, CK | s2q1 | Identifies a plot within a household and season |
| PlotArea | NUMBER | No | NN, CK | s2q2 | Preserves fractional plot area measurements in square metres |

### 5.4 Keys and Constraints

| Constraint Name | Type | Definition |
|---|---|---|
| pk_plot | PK | HouseholdID, Season, PlotNumber |
| fk_plot_household | FK | HouseholdID references HOUSEHOLD |
| ck_plot_season | CK | Season IN (1,2,3) |
| ck_plot_plotnumber | CK | PlotNumber > 0 |
| nn_plot_plotarea | NN | PlotArea IS NOT NULL |
| ck_plot_plotarea | CK | PlotArea >= 0 |

Key type: Composite natural key.

### 5.5 Season Codes

| Code | Description |
|---|---|
| 1 | Season A |
| 2 | Season B |
| 3 | Season C |

### 5.6 Design Justification

The source combination of HouseholdID, Season and PlotNumber contains no duplicates or missing values.

PlotArea uses Oracle NUMBER without a fixed scale to avoid unnecessary rounding.

## 6. CROP

### 6.1 Purpose

Stores official survey crop classification codes and descriptions.

### 6.2 Normalization

CROP is in 3NF. CropName depends directly on CropCode.

Separating crop descriptions from production records eliminates the transitive dependency between production identifiers, crop codes and crop names.

### 6.3 Column Definitions

| Column | Oracle Data Type | Nullable | Constraint | Source | Reason |
|---|---|---|---|---|---|
| CropCode | NUMBER(3) | No | PK | Stata crop codes | Identifies an official crop classification |
| CropName | VARCHAR2(100 CHAR) | No | NN | Stata value labels | Stores the official crop description |

### 6.4 Keys and Constraints

| Constraint Name | Type | Definition |
|---|---|---|
| pk_crop | PK | CropCode |
| nn_crop_cropname | NN | CropName IS NOT NULL |

Key type: Natural key.

Crop names are preserved from the original survey labels. Distinct crop codes must not be merged merely because their descriptions are similar.

### 6.5 Reference Examples

| CropCode | CropName |
|---|---|
| 101 | Maize |
| 106 | Bush bean |
| 123 | Groundnut |
| 301 | Cooking banana |
| 303 | Banana for beer |
| 305 | Cassava |
| 402 | Pineapple |
| 406 | Mango |

The complete reference mapping will be loaded from the original Stata metadata.

## 7. CROP_PRODUCTION

### 7.1 Purpose

Stores individual crop-production entries, sowing-period codes and harvest quantities for agricultural plots.

### 7.2 Normalization

CROP_PRODUCTION is in 3NF.

The original dataset contains seven repeating crop-entry groups. These groups are converted into individual rows to satisfy First Normal Form.

The table resolves the many-to-many relationship between PLOT and CROP.

Crop descriptions and plot measurements remain in their respective parent tables, eliminating partial and transitive dependencies.

### 7.3 Column Definitions

| Column | Oracle Data Type | Nullable | Constraint | Source | Reason |
|---|---|---|---|---|---|
| ProductionID | NUMBER(12) | No | PK, Identity | Generated | Provides a unique surrogate identifier |
| HouseholdID | VARCHAR2(20 CHAR) | No | FK, UQ, NN | hhid | Identifies the associated household |
| Season | NUMBER(1) | No | FK, UQ, NN | Season | Identifies the survey season |
| PlotNumber | NUMBER(5) | No | FK, UQ, NN | s2q1 | Identifies the associated plot |
| CropEntryNumber | NUMBER(1) | No | UQ, NN, CK | Crop slot 1–7 | Preserves the original crop-entry position |
| CropCode | NUMBER(3) | No | FK, NN | s3_q4_1 to s3_q4_7 | Identifies the recorded crop |
| SowingPeriodCode | NUMBER(2) | Yes | CK | s3_q7_1 to s3_q7_7 | Preserves the original sowing category |
| TotalHarvestQuantity | NUMBER | Yes | CK | s3_q20_1 to s3_q20_7 | Preserves harvest quantities in kilograms |
| CreatedAt | TIMESTAMP | No | NN, DEFAULT | Oracle generated | Records when the database row was created |

### 7.4 Keys and Constraints

| Constraint Name | Type | Definition |
|---|---|---|
| pk_crop_production | PK | ProductionID |
| fk_crop_production_plot | FK | HouseholdID, Season, PlotNumber references PLOT |
| fk_crop_production_crop | FK | CropCode references CROP |
| uq_crop_production_entry | UQ | HouseholdID, Season, PlotNumber, CropEntryNumber |
| nn_crop_production_householdid | NN | HouseholdID IS NOT NULL |
| nn_crop_production_season | NN | Season IS NOT NULL |
| nn_crop_production_plotnumber | NN | PlotNumber IS NOT NULL |
| nn_crop_production_cropentrynumber | NN | CropEntryNumber IS NOT NULL |
| nn_crop_production_cropcode | NN | CropCode IS NOT NULL |
| nn_crop_production_createdat | NN | CreatedAt IS NOT NULL |
| ck_crop_production_cropentrynumber | CK | CropEntryNumber BETWEEN 1 AND 7 |
| ck_crop_production_sowingperiodcode | CK | SowingPeriodCode BETWEEN 1 AND 26 |
| ck_crop_production_totalharvestquantity | CK | TotalHarvestQuantity >= 0 |

### 7.5 Key Types

- Primary key: Surrogate key generated using Oracle identity.
- Alternate key: Composite natural key consisting of HouseholdID, Season, PlotNumber and CropEntryNumber.

The alternate key prevents duplicate production entries within the same plot and season.

### 7.6 Default Value

CreatedAt uses DEFAULT SYSTIMESTAMP.

This automatically records the database insertion time when the column is omitted.

It does not represent the original agricultural activity date.

### 7.7 Transformation Rules

1. Examine the seven original crop-entry groups.
2. Generate a production record for each valid crop code.
3. Preserve the original crop-entry position.
4. Extract sowing-period and harvest values from the same slot.
5. Associate the entry with its original plot key.
6. Generate ProductionID using Oracle identity.

Empty crop slots do not generate production records.

Missing harvest quantities remain NULL and are not replaced with zero.

### 7.8 Sowing-Period Codes

SowingPeriodCode is a categorical survey response rather than a calendar date.

The original numeric codes must be preserved.

The inspected data contains code 26, although the displayed value-label mapping ends at 25. Code 26 is retained without inventing a description.

Repeated descriptions associated with distinct numeric codes are not merged.

## 8. FERTILIZER_SOURCE

### 8.1 Purpose

Stores the official inorganic fertilizer-source classifications.

### 8.2 Normalization

FERTILIZER_SOURCE is in 3NF.

SourceName depends directly on SourceCode.

Separating source descriptions from fertilizer-use records prevents repeated descriptions and potential update anomalies.

### 8.3 Column Definitions

| Column | Oracle Data Type | Nullable | Constraint | Source | Reason |
|---|---|---|---|---|---|
| SourceCode | NUMBER(1) | No | PK, CK | s4_q5 | Identifies the official source classification |
| SourceName | VARCHAR2(100 CHAR) | No | NN, UQ | Stata value labels | Stores a unique source description |

### 8.4 Keys and Constraints

| Constraint Name | Type | Definition |
|---|---|---|
| pk_fertilizer_source | PK | SourceCode |
| ck_fertilizer_source_sourcecode | CK | SourceCode BETWEEN 1 AND 6 |
| nn_fertilizer_source_sourcename | NN | SourceName IS NOT NULL |
| uq_fertilizer_source_sourcename | UQ | SourceName |

Key type: Natural key.

### 8.5 Reference Codes

| SourceCode | SourceName |
|---|---|
| 1 | Government (MINAGRI/RAB/NAEB) |
| 2 | Agro-dealers |
| 3 | NGOs |
| 4 | Market |
| 5 | Agriculture cooperative |
| 6 | Other place |

## 9. PLOT_FERTILIZER

### 9.1 Purpose

Stores inorganic fertilizer-use responses for individual agricultural plot-season records.

### 9.2 Normalization

PLOT_FERTILIZER is in 3NF.

Fertilizer-use attributes depend on the complete plot-season key.

Source descriptions are stored separately in FERTILIZER_SOURCE, preventing transitive dependencies.

The shared primary key prevents multiple fertilizer summary records for the same plot-season.

### 9.3 Column Definitions

| Column | Oracle Data Type | Nullable | Constraint | Source | Reason |
|---|---|---|---|---|---|
| HouseholdID | VARCHAR2(20 CHAR) | No | PK, FK | hhid | Identifies the associated household |
| Season | NUMBER(1) | No | PK, FK | Season | Identifies the survey season |
| PlotNumber | NUMBER(5) | No | PK, FK | s2q1 | Identifies the associated plot |
| Used | NUMBER(1) | No | NN, CK | s4_q4 | Records whether fertilizer was used |
| MainSource | NUMBER(1) | Yes | FK | s4_q5 | Identifies the reported fertilizer source |
| OtherSource | VARCHAR2(100 CHAR) | Yes | None | s4_q5_o | Preserves additional source descriptions |

### 9.4 Keys and Constraints

| Constraint Name | Type | Definition |
|---|---|---|
| pk_plot_fertilizer | PK | HouseholdID, Season, PlotNumber |
| fk_plot_fertilizer_plot | FK | HouseholdID, Season, PlotNumber references PLOT |
| fk_plot_fertilizer_fertilizer_source | FK | MainSource references FERTILIZER_SOURCE |
| nn_plot_fertilizer_used | NN | Used IS NOT NULL |
| ck_plot_fertilizer_used | CK | Used IN (1,2) |

Key type: Composite natural key.

### 9.5 Fertilizer Usage Codes

| Code | Description |
|---|---|
| 1 | Yes |
| 2 | No |

### 9.6 Source Response Validation

| Validation | Count |
|---|---:|
| Used fertilizer | 9,410 |
| Did not use fertilizer | 23,206 |
| Fertilizer users without source | 0 |
| Non-users with source | 0 |
| OtherSource responses with code 6 | 86 |
| OtherSource responses without code 6 | 0 |

The source data contains complete fertilizer-use responses for all 32,616 plots.

MainSource remains nullable to support non-users and the ON DELETE SET NULL referential action.

OtherSource text is preserved even if a referenced fertilizer-source classification is subsequently deleted.

## 10. Relationship Cardinalities

| Parent | Child | Parent per Child | Children per Parent |
|---|---|---|---|
| HOUSEHOLD | PLOT | Exactly one | Zero or many |
| PLOT | CROP_PRODUCTION | Exactly one | Zero or many |
| CROP | CROP_PRODUCTION | Exactly one | Zero or many |
| PLOT | PLOT_FERTILIZER | Exactly one | Zero or one |
| FERTILIZER_SOURCE | PLOT_FERTILIZER | Zero or one | Zero or many |

These cardinalities describe the permitted database structure rather than only the observed survey records.

## 11. Referential Action Rules

| Rule | What Happens | When and Why |
|---|---|---|
| ON DELETE CASCADE | Related child records are automatically deleted when the parent is deleted | Used when child records cannot exist meaningfully without their parent |
| ON DELETE SET NULL | Referencing foreign-key values become NULL when the parent is deleted | Used when the child remains meaningful without its optional parent reference |
| NO ACTION / RESTRICT | Parent deletion is rejected while dependent child records exist | Used to protect important referenced records and prevent accidental data loss |
| ON UPDATE CASCADE | Automatically propagates parent-key updates in database systems supporting this rule | Oracle does not support this declarative referential action |

Oracle implements the default restrictive delete behavior by omitting the ON DELETE clause.

ON DELETE SET NULL requires nullable referencing columns.

## 12. Foreign Key Decision Table

| Foreign Key | Parent | Child | Delete Rule | Justification |
|---|---|---|---|---|
| fk_plot_household | HOUSEHOLD | PLOT | NO ACTION | Protects households that still own plot records |
| fk_crop_production_plot | PLOT | CROP_PRODUCTION | CASCADE | Production entries cannot exist without their associated plot |
| fk_crop_production_crop | CROP | CROP_PRODUCTION | NO ACTION | Protects crop classifications referenced by production history |
| fk_plot_fertilizer_plot | PLOT | PLOT_FERTILIZER | CASCADE | Fertilizer summaries depend on their associated plot |
| fk_plot_fertilizer_fertilizer_source | FERTILIZER_SOURCE | PLOT_FERTILIZER | SET NULL | Preserves fertilizer-use records when a source classification is removed |

All referential actions will be demonstrated using isolated test records in Oracle.

Test changes will be rolled back.

## 13. Handling Primary Key Updates

Oracle does not support declarative ON UPDATE CASCADE.

Primary keys are treated as stable identifiers and should not normally be modified.

If a referenced key must change, an authorized transaction creates the replacement parent record, updates all dependent foreign keys and removes the old parent after validation.

All related operations must succeed before COMMIT; otherwise, the transaction must be rolled back.

## 14. Functional Dependencies

| Relation | Determinant | Dependent Attributes |
|---|---|---|
| HOUSEHOLD | HouseholdID | No non-key attributes |
| PLOT | HouseholdID, Season, PlotNumber | PlotArea |
| CROP | CropCode | CropName |
| CROP_PRODUCTION | ProductionID | All remaining attributes |
| CROP_PRODUCTION | HouseholdID, Season, PlotNumber, CropEntryNumber | ProductionID, CropCode, SowingPeriodCode, TotalHarvestQuantity, CreatedAt |
| FERTILIZER_SOURCE | SourceCode | SourceName |
| FERTILIZER_SOURCE | SourceName | SourceCode |
| PLOT_FERTILIZER | HouseholdID, Season, PlotNumber | Used, MainSource, OtherSource |

## 15. Third Normal Form Justification

### First Normal Form

- Each column contains an atomic value.
- Repeating crop-entry groups are transformed into individual production rows.
- Every table has a primary key.

### Second Normal Form

- Non-key attributes depend on their complete candidate keys.
- Household, plot and production information are separated.
- Plot and fertilizer attributes depend on the complete composite plot key.

### Third Normal Form

- Crop descriptions are stored in CROP.
- Fertilizer-source descriptions are stored in FERTILIZER_SOURCE.
- Non-key attributes do not depend transitively on other non-key attributes within the intended relational design.

The six-table design reduces redundancy and insertion, deletion and update anomalies.

## 16. CHECK and DEFAULT Justification

| Rule | Reason |
|---|---|
| Season IN (1,2,3) | Restricts seasons to official survey categories |
| PlotNumber > 0 | Prevents invalid plot identifiers |
| PlotArea >= 0 | Prevents negative land measurements |
| CropEntryNumber BETWEEN 1 AND 7 | Preserves the seven original crop slots |
| SowingPeriodCode BETWEEN 1 AND 26 | Preserves the observed survey code range |
| TotalHarvestQuantity >= 0 | Prevents negative harvest measurements |
| Used IN (1,2) | Restricts fertilizer usage to official response codes |
| SourceCode BETWEEN 1 AND 6 | Restricts fertilizer-source classifications |
| CreatedAt DEFAULT SYSTIMESTAMP | Automatically records database insertion time |

No default is assigned to agricultural measurements or fertilizer-use responses because doing so could misrepresent missing survey information.

## 17. Planned Index Design

All indexes will be stored in FARMTRACK_IDX.

| Index or Supporting Constraint | Columns | Justification |
|---|---|---|
| pk_household | HouseholdID | Supports unique household identification |
| pk_plot | HouseholdID, Season, PlotNumber | Supports plot identification and the household foreign key |
| pk_crop | CropCode | Supports crop identification |
| pk_crop_production | ProductionID | Supports unique production identification |
| uq_crop_production_entry | HouseholdID, Season, PlotNumber, CropEntryNumber | Prevents duplicate entries and supports the composite plot foreign key |
| pk_fertilizer_source | SourceCode | Supports source identification |
| uq_fertilizer_source_sourcename | SourceName | Prevents duplicate source descriptions |
| pk_plot_fertilizer | HouseholdID, Season, PlotNumber | Supports the composite plot foreign key |
| idx_crop_production_cropcode | CropCode | Supports crop joins and foreign-key operations |
| idx_plot_fertilizer_mainsource | MainSource | Supports fertilizer-source joins and foreign-key operations |
| idx_plot_season | Season | Supports seasonal agricultural reporting |
| idx_crop_name_upper | UPPER(CropName) | Supports case-insensitive crop searches |

Existing primary-key and unique-constraint indexes are reused where their leading columns cover foreign keys.

Redundant indexes are avoided.

Execution plans will be compared before and after the relevant secondary index is created.

## 18. Planned Database Views

| View | Type | Purpose |
|---|---|---|
| vw_crop_production_report | Multi-table reporting | Combines plot, household, crop and production information |
| vw_seasonal_crop_summary | Aggregation | Summarizes crop production by season and crop |
| vw_fertilizer_usage | Protected read-only | Presents fertilizer-use information without allowing modification through the view |

The protected view will use WITH READ ONLY to prevent unauthorized modification through that view.

## 19. Staging and Data Cleaning

The original Stata dataset will be converted into an importable CSV format without changing the agricultural values.

Oracle SQL*Loader will load the raw data into a staging table containing text columns.

Oracle SQL will perform the following operations:

1. Trim unnecessary whitespace.
2. Convert valid numeric text to Oracle numeric values.
3. Preserve original household identifier formatting.
4. Identify invalid and missing values.
5. Investigate spelling variants without merging distinct survey codes.
6. Detect and remove confirmed duplicate records.
7. Transform repeated crop slots into relational production entries.
8. Record the number of rows affected by each cleaning operation.

Missing optional values remain NULL.

Cleaning results will be documented using actual Oracle execution results.

## 20. Expected Final Record Counts

| Table | Expected Records |
|---|---:|
| HOUSEHOLD | 3,717 |
| PLOT | 32,616 |
| CROP | Complete official crop reference mapping |
| CROP_PRODUCTION | 74,549 |
| FERTILIZER_SOURCE | 6 |
| PLOT_FERTILIZER | 32,616 |

These are expected counts based on source inspection, not confirmed Oracle loading results.

The CROP and FERTILIZER_SOURCE tables are reference tables. Their record counts depend on the official classifications rather than an arbitrary minimum.

The difference between staging and production counts results from normalization of repeated crop-entry groups.

## 21. Data Quality and Validation Rules

- Primary keys must be unique and non-null.
- Mandatory foreign keys must reference existing parent records.
- Optional foreign keys may contain NULL.
- All applicable constraints must be ENABLED and VALIDATED.
- Missing harvest quantities must not be replaced with zero.
- Missing fertilizer responses must not be interpreted automatically as No.
- Distinct survey classification codes must be preserved.
- Empty crop slots must not generate production records.
- Invalid source values must be investigated and documented.
- Original survey data must remain unchanged.
- Final table counts must be reconciled against staging records.
- Orphan records must not exist.
- Join, aggregation, subquery and view tests must be executed in Oracle.

## 22. Additional Source Variables and Future Extensions

The original dataset contains additional agricultural information outside the current six-table implementation scope.

Potential extensions include:

- Organic fertilizer use and sources
- Detailed fertilizer products and costs
- Pesticide use
- Soil degradation
- Erosion control
- Irrigation practices
- Agricultural equipment
- Agricultural activity costs
- Agroforestry practices

The survey weight variable is retained in the raw data. It must not be summed across repeated production records without appropriate statistical justification.

## 23. Supporting Deliverables

| File | Purpose |
|---|---|
| erd.drawio | Editable physical database ERD |
| erd.png | Exported physical database ERD |
| data_dictionary.md | Physical data dictionary |
| 01_create_tables.sql | Oracle table creation |
| 02_constraints.sql | Named integrity constraints |
| 03_indexes.sql | Index creation and execution plans |
| 04_views.sql | Reporting and protected views |
| 05_staging_load.sql | Staging table preparation and loading documentation |
| 06_clean.sql | Oracle data cleaning |
| 07_load_tables.sql | Relational data loading |
| 08_constraint_tests.sql | Constraint rejection and default tests |
| 09_cascade_tests.sql | Referential-action tests |
| 10_validation.sql | Final database validation |

## 24. Conclusion

The FarmTrack physical database design extends the Phase II logical model into six normalized Oracle tables.

The design defines physical data types, named integrity constraints, natural and surrogate keys, referential actions, indexes, views and data validation rules.

The final implementation will be verified against the physical ERD and this data dictionary using actual Oracle database results.


# FarmTrack - Referential Integrity Design

Student: IRIZA NTAGANDA Ariella
Student ID: 29031
Group: B
Phase: IV

## Oracle Referential Integrity Rules

| Rule | Description |
|---|---|
| NO ACTION | Prevents deletion of a parent with dependent child records. |
| CASCADE | Automatically deletes dependent child records. |
| SET NULL | Preserves child records but sets their foreign key to NULL. |
| RESTRICT | Not supported as an explicit Oracle foreign key clause. |
| ON UPDATE CASCADE | Not supported by Oracle foreign key syntax. |

## Foreign Key Design Decisions

| Child table | Parent table | Delete rule | Justification |
|---|---|---|---|
| PLOT | HOUSEHOLD | NO ACTION | Prevents accidental loss of household farming records. |
| CROP_PRODUCTION | CROP | NO ACTION | Preserves historical crop production references. |
| CROP_PRODUCTION | PLOT | CASCADE | Production records depend on their parent plot. |
| PLOT_FERTILIZER | PLOT | CASCADE | Fertilizer records depend on their parent plot. |
| PLOT_FERTILIZER | FERTILIZER_SOURCE | SET NULL | Preserves fertilizer usage history when a source is removed. |

## Primary Key Updates

Oracle does not support ON UPDATE CASCADE.
FarmTrack treats primary key values as stable identifiers.
Referenced parent keys cannot be changed while dependent records exist.
Necessary key corrections must be performed through controlled transactions.

## Test Results

- NO ACTION household: Passed, ORA-02292.
- NO ACTION crop: Passed, ORA-02292.
- SET NULL: Passed, child record preserved.
- CASCADE: Passed, dependent records removed.
- Household without children: Successfully deleted.
- Transaction rollback: Successful.
- All five foreign keys: ENABLED and VALIDATED.

## Evidence

Screenshots 11 through 16.
Test script: database/tests/09_cascade_tests.sql
