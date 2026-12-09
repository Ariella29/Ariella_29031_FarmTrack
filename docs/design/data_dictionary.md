# FarmTrack – Data Dictionary

**Student:** IRIZA NTAGANDA Ariella  
**Student ID:** 29031  
**Course:** INSY 8311  
**Dataset:** Agriculture Household Survey (AHS) 2024  
**Source:** National Institute of Statistics of Rwanda (NISR)  
**Project:** FarmTrack – Farming System Database  
**Phase:** Phase II – Logical Database Design

## 1. Introduction

This data dictionary defines the entities, attributes, source variables, logical data types, primary keys, foreign keys, uniqueness constraints and validation rules used in the FarmTrack database.

The original AHS 2024 dataset contains 32,616 records and 331 columns.

The current logical database design consists of five core entities:

1. HOUSEHOLD
2. PLOT
3. CROP
4. CROP_PRODUCTION
5. PLOT_FERTILIZER

Additional agricultural entities are documented as proposed extensions.

## 2. Data Dictionary Conventions

| Term | Meaning |
|---|---|
| PK | Primary key |
| FK | Foreign key |
| UQ | Unique constraint |
| Composite PK | Primary key consisting of multiple attributes |
| Composite FK | Foreign key consisting of multiple attributes |
| NOT NULL | A value is required |
| NULL | A missing or optional value is permitted |
| Generated | Value introduced during transformation |
| Integer | Whole numeric value |
| Decimal | Numeric value allowing fractional values |
| Text | Character-based value |
| Categorical code | Numeric code representing a survey response category |

Logical data types are defined in this document. Final Oracle data types, lengths, precision and scale will be confirmed during physical database design.

## 3. HOUSEHOLD

### 3.1 Description

Stores the unique identification of each agricultural household represented in the selected survey data.

### 3.2 Attributes

| Attribute | Logical type | Key | Nullable | Source |
|---|---|---|---|---|
| HouseholdID | Text | PK | No | hhid |

### 3.3 Attribute descriptions

| Attribute | Description |
|---|---|
| HouseholdID | Unique identifier assigned to a household in the original agricultural survey |

### 3.4 Constraints

- HouseholdID must be unique.
- HouseholdID must not be NULL.
- Original identifier formatting must be preserved.
- Duplicate household identifiers are consolidated into a single household record.

### 3.5 Relationship

One HOUSEHOLD can have multiple PLOT records.

Each PLOT record references exactly one HOUSEHOLD.

## 4. PLOT

### 4.1 Description

Stores agricultural plot information associated with a household during a particular survey season.

### 4.2 Attributes

| Attribute | Logical type | Key | Nullable | Source |
|---|---|---|---|---|
| HouseholdID | Text | Composite PK, FK | No | hhid |
| Season | Integer | Composite PK | No | Season |
| PlotNumber | Integer | Composite PK | No | s2q1 |
| PlotArea | Decimal | Non-key | Yes | s2q2 |

### 4.3 Attribute descriptions

| Attribute | Description |
|---|---|
| HouseholdID | Identifies the household associated with the plot |
| Season | Identifies the agricultural survey season |
| PlotNumber | Identifies the plot within a household and season |
| PlotArea | Records the plot area in square metres |

### 4.4 Primary key

`(HouseholdID, Season, PlotNumber)`

### 4.5 Foreign key

`HouseholdID REFERENCES HOUSEHOLD(HouseholdID)`

### 4.6 Season reference codes

| Code | Description |
|---:|---|
| 1 | Season A |
| 2 | Season B |
| 3 | Season C |

### 4.7 Validation rules

- HouseholdID must reference an existing household.
- Season must contain a valid survey season code.
- PlotNumber must contain a valid survey plot identifier.
- PlotArea must be non-negative when recorded.
- The composite primary key must be unique.
- No component of the primary key may contain NULL.

### 4.8 Source key verification

| Validation criterion | Result |
|---|---:|
| Source records inspected | 32,616 |
| Duplicate composite key combinations | 0 |
| Missing composite key values | 0 |

The inspected combination of `hhid`, `Season` and `s2q1` is suitable as the proposed primary key for plot-season records.

### 4.9 Number of crops

The original variable `s3_q3` records the reported number of crops.

It is retained in the source dataset for validation and comparison with the number of normalized crop-production entries.

NumberOfCrops is not included as a stored attribute in the current core PLOT table.

Differences between the reported number and the number of extracted crop entries must be investigated rather than automatically corrected.

## 5. CROP

### 5.1 Description

Stores crop classification codes and their corresponding names obtained from the original Stata value labels.

### 5.2 Attributes

| Attribute | Logical type | Key | Nullable | Source |
|---|---|---|---|---|
| CropCode | Integer | PK | No | s3_q4_1 through s3_q4_7 |
| CropName | Text | Non-key | No | Original Stata value labels |

### 5.3 Attribute descriptions

| Attribute | Description |
|---|---|
| CropCode | Official survey code identifying a crop |
| CropName | Crop description corresponding to the original survey code |

### 5.4 Verified crop reference examples

| CropCode | CropName |
|---:|---|
| 101 | Maize |
| 106 | Bush bean |
| 123 | Groundnut |
| 301 | Cooking banana |
| 303 | Banana for beer |
| 305 | Cassava |
| 402 | Pineapple |
| 406 | Mango |

These examples were obtained from the inspected Stata crop value labels.

The complete crop reference table will be populated using the original value-label mapping.

### 5.5 Validation rules

- CropCode must be unique.
- CropCode must not be NULL.
- CropName must not be NULL.
- CropName must correspond to the original survey classification.
- Distinct crop codes must not be merged solely because their descriptions are similar.

### 5.6 Relationship

One CROP may appear in zero or many CROP_PRODUCTION records.

Each CROP_PRODUCTION record references exactly one CROP.

## 6. CROP_PRODUCTION

### 6.1 Description

Stores individual crop-production entries associated with agricultural plots.

The original dataset contains up to seven numbered crop-entry groups. These groups are transformed into individual relational records.

### 6.2 Attributes

| Attribute | Logical type | Key | Nullable | Source |
|---|---|---|---|---|
| ProductionID | Integer | PK | No | Generated |
| HouseholdID | Text | Composite FK | No | hhid |
| Season | Integer | Composite FK | No | Season |
| PlotNumber | Integer | Composite FK | No | s2q1 |
| CropEntryNumber | Integer | Composite UQ component | No | Generated from crop slot |
| CropCode | Integer | FK | No | s3_q4_1 through s3_q4_7 |
| SowingPeriodCode | Integer | Non-key | Yes | s3_q7_1 through s3_q7_7 |
| TotalHarvestQuantity | Decimal | Non-key | Yes | s3_q20_1 through s3_q20_7 |

### 6.3 Attribute descriptions

| Attribute | Description |
|---|---|
| ProductionID | Generated unique identifier for a crop-production record |
| HouseholdID | Identifies the household associated with the plot |
| Season | Identifies the agricultural survey season |
| PlotNumber | Identifies the associated agricultural plot |
| CropEntryNumber | Identifies the original crop-entry position from 1 to 7 |
| CropCode | Identifies the recorded crop |
| SowingPeriodCode | Represents the original survey sowing-period category |
| TotalHarvestQuantity | Records the total harvest quantity in kilograms |

### 6.4 Primary key

`ProductionID`

ProductionID is generated during data transformation and does not exist in the original survey dataset.

### 6.5 Composite foreign key

`(HouseholdID, Season, PlotNumber)`

References:

`PLOT(HouseholdID, Season, PlotNumber)`

### 6.6 Crop foreign key

`CropCode REFERENCES CROP(CropCode)`

### 6.7 Unique constraint

`UNIQUE(HouseholdID, Season, PlotNumber, CropEntryNumber)`

This constraint prevents duplicate crop-entry slots within the same plot-season record.

### 6.8 Transformation rules

For each original survey record:

1. Examine crop-entry slots 1 through 7.
2. Identify slots containing a valid crop code.
3. Create one production record for each valid crop entry.
4. Preserve the original crop-entry position.
5. Extract the corresponding sowing-period code.
6. Extract the corresponding harvest quantity.
7. Associate the production record with its original plot-season key.
8. Generate a unique ProductionID.

All numbered attributes must be extracted from the same crop-entry slot.

### 6.9 Validation rules

- ProductionID must be unique and non-null.
- CropEntryNumber must be between 1 and 7.
- CropCode must reference an existing crop.
- The composite plot foreign key must reference an existing PLOT record.
- TotalHarvestQuantity must be non-negative when recorded.
- SowingPeriodCode must preserve the original survey category.
- Missing harvest quantities must not automatically be converted to zero.
- Empty crop-entry slots must not generate production records.

### 6.10 Sowing-period classification

SowingPeriodCode represents a categorical survey response rather than an exact calendar date.

The original Stata value labels contain some repeated descriptions associated with distinct numeric codes.

The original numeric codes must therefore be preserved during extraction and transformation.

## 7. PLOT_FERTILIZER

### 7.1 Description

Stores selected inorganic fertilizer-use information associated with agricultural plot-season records.

This table represents basic fertilizer-use responses rather than detailed fertilizer products, quantities or prices.

### 7.2 Attributes

| Attribute | Logical type | Key | Nullable | Source |
|---|---|---|---|---|
| HouseholdID | Text | Composite PK, FK | No | hhid |
| Season | Integer | Composite PK, FK | No | Season |
| PlotNumber | Integer | Composite PK, FK | No | s2q1 |
| Used | Integer | Non-key | Yes | s4_q4 |
| MainSource | Integer | Non-key | Yes | s4_q5 |
| OtherSource | Text | Non-key | Yes | s4_q5_o |

### 7.3 Attribute descriptions

| Attribute | Description |
|---|---|
| HouseholdID | Identifies the household associated with the plot |
| Season | Identifies the agricultural survey season |
| PlotNumber | Identifies the associated agricultural plot |
| Used | Indicates whether inorganic fertilizer was used |
| MainSource | Identifies the main reported inorganic fertilizer source |
| OtherSource | Stores another fertilizer source when specified |

### 7.4 Composite primary key

`(HouseholdID, Season, PlotNumber)`

### 7.5 Composite foreign key

`(HouseholdID, Season, PlotNumber)`

References:

`PLOT(HouseholdID, Season, PlotNumber)`

### 7.6 Fertilizer-use reference codes

| Code | Description |
|---:|---|
| 1 | Yes |
| 2 | No |

### 7.7 Fertilizer-source reference codes

| Code | Description |
|---:|---|
| 1 | Government (MINAGRI/RAB/NAEB) |
| 2 | Agro-dealers |
| 3 | NGOs |
| 4 | Market |
| 5 | Agriculture cooperative |
| 6 | Other place |

### 7.8 Validation rules

- The composite primary key must be unique.
- All primary key components must be non-null.
- Each fertilizer record must reference an existing PLOT record.
- Used must contain a valid survey response code when recorded.
- MainSource must contain a valid fertilizer-source code when applicable.
- OtherSource preserves the original reported text.
- Missing responses must not automatically be interpreted as No.
- Conditional responses must be interpreted according to the survey questionnaire.

### 7.9 Relationship

The proposed relationship between PLOT and PLOT_FERTILIZER is one-to-zero-or-one.

Each fertilizer record references exactly one plot-season record.

A plot-season record may have no corresponding fertilizer summary record.

The source response patterns and questionnaire must be validated before this relationship and its conditional rules are finalized.

## 8. Summary of Core Database Entities

| Entity | Primary key | Number of attributes |
|---|---|---:|
| HOUSEHOLD | HouseholdID | 1 |
| PLOT | HouseholdID, Season, PlotNumber | 4 |
| CROP | CropCode | 2 |
| CROP_PRODUCTION | ProductionID | 8 |
| PLOT_FERTILIZER | HouseholdID, Season, PlotNumber | 6 |
| Total | Five entities | 21 |

## 9. Relationship Summary

| Parent entity | Child entity | Cardinality |
|---|---|---|
| HOUSEHOLD | PLOT | One-to-many |
| PLOT | CROP_PRODUCTION | One-to-zero-or-many |
| CROP | CROP_PRODUCTION | One-to-zero-or-many |
| PLOT | PLOT_FERTILIZER | One-to-zero-or-one (proposed) |

All child records must reference valid parent records.

Composite foreign keys must be implemented as a single multi-column constraint rather than as unrelated individual foreign keys.

## 10. Primary Key Constraints

| Entity | Primary key |
|---|---|
| HOUSEHOLD | HouseholdID |
| PLOT | HouseholdID, Season, PlotNumber |
| CROP | CropCode |
| CROP_PRODUCTION | ProductionID |
| PLOT_FERTILIZER | HouseholdID, Season, PlotNumber |

Primary key values must be unique and non-null.

## 11. Foreign Key Constraints

| Child entity | Foreign key | Referenced entity |
|---|---|---|
| PLOT | HouseholdID | HOUSEHOLD |
| CROP_PRODUCTION | HouseholdID, Season, PlotNumber | PLOT |
| CROP_PRODUCTION | CropCode | CROP |
| PLOT_FERTILIZER | HouseholdID, Season, PlotNumber | PLOT |

Foreign key constraints prevent orphan records and maintain referential integrity.

## 12. Unique Constraints

The following uniqueness rules apply:

- HOUSEHOLD.HouseholdID
- PLOT(HouseholdID, Season, PlotNumber)
- CROP.CropCode
- CROP_PRODUCTION.ProductionID
- CROP_PRODUCTION(HouseholdID, Season, PlotNumber, CropEntryNumber)
- PLOT_FERTILIZER(HouseholdID, Season, PlotNumber)

Individual components of a composite key are not required to be independently unique.

## 13. Functional Dependencies

| Relation | Determinant | Dependent attributes |
|---|---|---|
| HOUSEHOLD | HouseholdID | No additional non-key attributes |
| PLOT | HouseholdID, Season, PlotNumber | PlotArea |
| CROP | CropCode | CropName |
| CROP_PRODUCTION | ProductionID | All remaining attributes |
| CROP_PRODUCTION | HouseholdID, Season, PlotNumber, CropEntryNumber | ProductionID, CropCode, SowingPeriodCode, TotalHarvestQuantity |
| PLOT_FERTILIZER | HouseholdID, Season, PlotNumber | Used, MainSource, OtherSource (proposed) |

The identified dependencies support the intended Third Normal Form design for the selected core database scope.

## 14. Missing Values and Data Quality Rules

The original survey contains missing and conditional responses.

The following rules apply during transformation:

1. Primary key attributes must not contain NULL.
2. Mandatory foreign key attributes must not contain NULL.
3. Missing optional numeric values are represented using SQL NULL.
4. Missing harvest quantities must not automatically be replaced with zero.
5. Missing fertilizer responses must not automatically be interpreted as No.
6. Empty crop-entry slots do not generate production records.
7. Original categorical codes must be preserved.
8. Repeated value-label descriptions must not cause distinct codes to be merged.
9. Invalid values must be investigated and documented.
10. Original survey data must remain unchanged.
11. Generated identifiers must be unique.
12. Source values must not be invented to complete missing responses.

Nullable attributes may be subject to stricter constraints after source completeness and questionnaire conditions are verified.

## 15. Additional Proposed Entities

The original dataset contains agricultural information beyond the current five-table implementation scope.

The following entities have been identified for potential future normalization.

| Proposed entity | Purpose |
|---|---|
| ORGANIC_FERTILIZER_USE | Organic fertilizer use and costs |
| ORGANIC_FERTILIZER_SOURCE | Reported organic fertilizer sources |
| FERTILIZER_DETAIL | Fertilizer types, quantities, units, prices and target crops |
| PESTICIDE_USE | Pesticide and fungicide use |
| PESTICIDE_DETAIL | Individual pesticide and fungicide products |
| SOIL_DEGRADATION_THREAT | Reported soil degradation threats |
| EROSION_CONTROL_ACTIVITY | Erosion-control activities |
| IRRIGATION_PRACTICE | Irrigation practices and costs |
| IRRIGATION_WATER_SOURCE | Irrigation water sources |
| IRRIGATION_TOOL | Irrigation tools |
| EQUIPMENT_USE | Mechanical agricultural equipment |
| PLOT_ACTIVITY_COST | Other agricultural activity costs |
| AGROFORESTRY_PRACTICE | Agroforestry practices |
| AGROFORESTRY_TREE | Agroforestry tree classifications |

These entities are not included in the current core ERD.

Their detailed attribute definitions and source mappings must be retained in the field mapping documentation or supporting design records.

Their primary keys, foreign keys, cardinalities, repeated entry structures and functional dependencies require further validation before implementation.

## 16. Survey Weight and Additional Source Variables

The original survey weight variable, `weight`, is retained in the raw dataset.

Its final placement in the relational database requires confirmation of the survey weighting methodology and observation level.

Survey weights must not be summed across repeated crop-production records without appropriate statistical justification.

Other source variables outside the current implementation scope remain available for future analysis and database extensions.

## 17. Physical Database Design Considerations

The following Oracle data types are proposed for the subsequent physical database design stage.

| Logical data type | Proposed Oracle type |
|---|---|
| Text identifier | VARCHAR2 |
| Text description | VARCHAR2 |
| Integer | NUMBER with zero decimal scale |
| Decimal | NUMBER with appropriate precision and scale |
| Categorical code | NUMBER with zero decimal scale |
| Generated identifier | NUMBER with an identity or sequence mechanism |

Final column lengths, numeric precision and scale will be determined after inspecting source values.

Physical database design will also define:

- SQL table creation statements.
- Primary key constraints.
- Foreign key constraints.
- Unique constraints.
- CHECK constraints.
- Generated identifier mechanisms.
- Indexes.
- Data loading procedures.

## 18. Supporting Documentation

| File | Purpose |
|---|---|
| normalization.md | Explains the normalization process from UNF to 3NF |
| normalization_samples.txt | Contains extracted normalization examples |
| field_mapping.md | Documents source-to-destination variable mappings |
| data_quality_report.md | Documents source-data inspection and quality findings |
| erd.drawio | Editable logical Entity Relationship Diagram |
| erd.drawio.png | Exported logical Entity Relationship Diagram |

The five core entities and their attributes must remain consistent across these documents.

## 19. Conclusion

The FarmTrack data dictionary establishes the logical definitions of the five core relational database entities.

It documents attribute meanings, source variables, logical data types, primary keys, foreign keys, uniqueness rules, functional dependencies and missing-value handling.

The dictionary is aligned with the selected FarmTrack normalization scope and logical ERD.

The proposed design provides a foundation for Oracle database implementation while preserving the original agricultural survey data.

Remaining source validation, fertilizer relationship verification and physical data type decisions must be completed before the database is implemented.

Additional agricultural entities remain documented as proposed extensions rather than confirmed components of the current core database.