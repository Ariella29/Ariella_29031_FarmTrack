# FarmTrack – Data Normalization

**Student:** IRIZA NTAGANDA Ariella  
**Student ID:** 29031  
**Course:** INSY 8311  
**Dataset:** Agriculture Household Survey (AHS) 2024  
**Data Source:** National Institute of Statistics of Rwanda (NISR)  
**Domain:** Farming  
**Project:** FarmTrack – Farming System Database  
**Phase:** Phase II – Database Design and Normalization

## 1. Introduction

FarmTrack is a relational database project designed to organize agricultural household, plot, crop production and selected agricultural input information obtained from the Agriculture Household Survey (AHS) 2024.

The inspected original dataset contains:

| Dataset characteristic | Value |
|---|---|
| Number of records | 32,616 |
| Number of columns | 331 |
| Original file format | Stata (.dta) |
| Survey year | 2024 |
| Data source | NISR |
| Application domain | Agriculture |

The original dataset contains repeated groups of crop production and agricultural input variables. Database normalization is therefore necessary to organize the selected information into related tables.

The objectives of normalization are to:

- Eliminate unnecessary data redundancy.
- Remove repeating groups.
- Eliminate partial and transitive dependencies.
- Improve data consistency and integrity.
- Establish primary and foreign key relationships.
- Prevent insertion, update and deletion anomalies.
- Support efficient agricultural data analysis.

The normalization process follows four stages:

1. Unnormalized Form (UNF).
2. First Normal Form (1NF).
3. Second Normal Form (2NF).
4. Third Normal Form (3NF).

The original dataset is preserved unchanged in the `data/raw/` directory.

## 2. Scope of Normalization

The current FarmTrack logical database design focuses on five entities:

- HOUSEHOLD
- PLOT
- CROP
- CROP_PRODUCTION
- PLOT_FERTILIZER

These entities represent the selected household identification, plot characteristics, crop production and basic fertilizer-use information.

The normalization examples use actual inspected crop and plot values from the AHS 2024 dataset. Household identifiers are anonymized to protect respondent confidentiality.

Additional agricultural variables outside the selected scope are preserved in the original dataset for future extensions.

## 3. Unnormalized Form (UNF)

### 3.1 Description

Unnormalized Form represents the original dataset structure before repeated groups are reorganized into relational tables.

The AHS 2024 dataset stores multiple crop entries in numbered columns within a single survey record.

Examples of repeated variables include:

| Source variable | Description |
|---|---|
| hhid | Household identifier |
| Season | Agricultural season |
| s2q1 | Plot number |
| s2q2 | Plot area |
| s3_q3 | Number of crops |
| s3_q4_1 | First crop code |
| s3_q4_2 | Second crop code |
| s3_q4_3 | Third crop code |
| s3_q20_1 | First crop harvest quantity |
| s3_q20_2 | Second crop harvest quantity |
| s3_q20_3 | Third crop harvest quantity |
| s4_q4 | Fertilizer-use response |
| s4_q5 | Main fertilizer source |
| s4_q5_o | Other fertilizer source |

The numbered crop-entry fields extend from slot 1 to slot 7.

### 3.2 Sample UNF records

The following table presents five inspected records using selected columns from the original dataset.

| HouseholdID | Season | PlotNumber | PlotArea (m²) | CropCode1 | CropCode2 | Harvest1 (kg) |
|---|---:|---:|---:|---:|---:|---:|
| HH001 | 2 | 2 | 1051.596 | 106 | 123 | 30 |
| HH001 | 1 | 2 | 584.955 | 101 | 106 | 50 |
| HH001 | 2 | 3 | 451.363 | 106 | 101 | 20 |
| HH001 | 2 | 4 | 1296.432 | 101 | 106 | 2 |
| HH001 | 3 | 5 | 413.818 | 106 | 123 | 30 |

**Note:** HH001 represents an anonymized household identifier. Plot areas are rounded to three decimal places for presentation. Only selected source columns are displayed.

### 3.3 Problems identified in UNF

The original structure presents the following problems:

- Multiple crop entries are stored in repeated numbered columns.
- Queries involving all crops must examine multiple source columns.
- Crop production information cannot be managed conveniently as individual records.
- Plot and crop-level information are combined in the same survey record.
- Agricultural input variables contain additional repeated groups.
- Missing survey responses require appropriate interpretation.

These limitations justify transforming the selected data into a normalized relational structure.

## 4. First Normal Form (1NF)

### 4.1 Definition

A relation satisfies First Normal Form when:

- Each attribute contains an atomic value.
- Repeating groups are removed.
- Each record can be uniquely identified.
- Each column represents a consistent attribute.

### 4.2 Transformation into 1NF

The numbered crop-entry columns are converted into individual rows.

For each crop slot containing a valid crop code, the transformation creates a separate crop-entry record.

The following common attributes are introduced:

- CropEntryNumber
- CropCode
- CropName
- SowingPeriodCode
- TotalHarvestQuantity

CropEntryNumber identifies the original numbered crop slot.

CropName is obtained from the original Stata crop-code value labels.

### 4.3 Sample 1NF records

The following records demonstrate the transformation of the first two inspected plots into five individual crop entries.

| HouseholdID | Season | PlotNumber | CropEntryNumber | PlotArea (m²) | CropCode | CropName | Harvest (kg) |
|---|---:|---:|---:|---:|---:|---|---:|
| HH001 | 2 | 2 | 1 | 1051.596 | 106 | Bush bean | 30 |
| HH001 | 2 | 2 | 2 | 1051.596 | 123 | Groundnut | 1 |
| HH001 | 2 | 2 | 3 | 1051.596 | 305 | Cassava | 500 |
| HH001 | 1 | 2 | 1 | 584.955 | 101 | Maize | 50 |
| HH001 | 1 | 2 | 2 | 584.955 | 106 | Bush bean | 80 |

The sample displays selected attributes to demonstrate the normalization process.

### 4.4 Candidate key

The natural composite candidate key of the intermediate crop-entry relation is:

`(HouseholdID, Season, PlotNumber, CropEntryNumber)`

This combination identifies an individual crop entry within a household's plot during a particular agricultural season.

### 4.5 Functional dependencies

The following functional dependencies are identified:

`(HouseholdID, Season, PlotNumber, CropEntryNumber) → CropCode, SowingPeriodCode, TotalHarvestQuantity`

`(HouseholdID, Season, PlotNumber) → PlotArea`

`CropCode → CropName`

The first dependency represents crop-entry information.

The second dependency shows that PlotArea depends only on the plot identifier, which is a subset of the crop-entry candidate key.

The third dependency shows that CropName depends on CropCode.

### 4.6 Remaining problems

Although repeating groups have been removed, the intermediate relation still contains redundancy.

For example, the area of plot 2 in Season 2 is repeated for every crop recorded on that plot.

Crop names are also repeated whenever the same crop appears in different production records.

These dependencies are addressed in Second and Third Normal Forms.

## 5. Second Normal Form (2NF)

### 5.1 Definition

A relation satisfies Second Normal Form when:

- It satisfies First Normal Form.
- Every non-key attribute depends on the entire candidate key.
- Partial dependencies are eliminated.

### 5.2 Identification and validation of the plot key

The following source variables identify a plot-season record:

- `hhid`
- `Season`
- `s2q1`

A Python inspection of the original dataset produced the following results:

| Validation criterion | Result |
|---|---:|
| Records inspected | 32,616 |
| Duplicate composite key combinations | 0 |
| Missing household identifiers | 0 |
| Missing season values | 0 |
| Missing plot numbers | 0 |

The proposed composite primary key for the PLOT table is therefore:

`(HouseholdID, Season, PlotNumber)`

The key identifies plot-season records within the inspected survey dataset.

### 5.3 Removal of partial dependencies

In the 1NF relation, PlotArea depends on:

`(HouseholdID, Season, PlotNumber)`

It does not depend on CropEntryNumber.

PlotArea must therefore be separated from the crop-entry relation.

The household identifier is also maintained in a separate parent entity to establish household ownership relationships.

### 5.4 HOUSEHOLD table

| Attribute | Key | Description |
|---|---|---|
| HouseholdID | PK | Unique household identifier |

Sample record:

| HouseholdID |
|---|
| HH001 |

Only one household appears in the selected sample records. Additional household identifiers are not invented to increase the number of examples.

### 5.5 PLOT table

| Attribute | Key | Description |
|---|---|---|
| HouseholdID | PK, FK | Household identifier |
| Season | PK | Agricultural season |
| PlotNumber | PK | Plot number |
| PlotArea | Non-key | Plot area in square metres |

Sample records:

| HouseholdID | Season | PlotNumber | PlotArea (m²) |
|---|---:|---:|---:|
| HH001 | 2 | 2 | 1051.596 |
| HH001 | 1 | 2 | 584.955 |
| HH001 | 2 | 3 | 451.363 |
| HH001 | 2 | 4 | 1296.432 |
| HH001 | 3 | 5 | 413.818 |

Functional dependency:

`(HouseholdID, Season, PlotNumber) → PlotArea`

### 5.6 Intermediate CROP_PRODUCTION table

At the 2NF stage, crop production information is separated from plot information.

CropName remains temporarily in this intermediate relation to demonstrate the transitive dependency removed during 3NF.

| Attribute | Key |
|---|---|
| HouseholdID | Composite candidate key, FK |
| Season | Composite candidate key, FK |
| PlotNumber | Composite candidate key, FK |
| CropEntryNumber | Composite candidate key |
| CropCode | Non-key |
| CropName | Non-key |
| SowingPeriodCode | Non-key |
| TotalHarvestQuantity | Non-key |

Sample records:

| HouseholdID | Season | PlotNumber | CropEntryNumber | CropCode | CropName | Harvest (kg) |
|---|---:|---:|---:|---:|---|---:|
| HH001 | 2 | 2 | 1 | 106 | Bush bean | 30 |
| HH001 | 2 | 2 | 2 | 123 | Groundnut | 1 |
| HH001 | 2 | 2 | 3 | 305 | Cassava | 500 |
| HH001 | 1 | 2 | 1 | 101 | Maize | 50 |
| HH001 | 1 | 2 | 2 | 106 | Bush bean | 80 |

### 5.7 Result of 2NF

The decomposition removes the partial dependency involving PlotArea.

Plot information is stored once for each plot-season record, while crop-production information is stored separately.

However, CropName still depends on CropCode rather than directly on the crop-entry candidate key.

This transitive dependency is removed in Third Normal Form.

## 6. Third Normal Form (3NF)

### 6.1 Definition

A relation satisfies Third Normal Form when it satisfies Second Normal Form and eliminates inappropriate transitive dependencies between non-key attributes.

### 6.2 Identification of transitive dependency

The intermediate crop-production relation contains the following dependencies:

`Crop-entry candidate key → CropCode`

`CropCode → CropName`

Therefore:

`Crop-entry candidate key → CropCode → CropName`

CropName depends on CropCode rather than directly on the crop-entry candidate key.

To remove this dependency, CropCode and CropName are placed in a separate CROP reference table.

### 6.3 Final HOUSEHOLD table

| Attribute | Key | Description |
|---|---|---|
| HouseholdID | PK | Unique household identifier |

The HOUSEHOLD table stores one record per household.

### 6.4 Final PLOT table

| Attribute | Key | Description |
|---|---|---|
| HouseholdID | PK, FK | References HOUSEHOLD |
| Season | PK | Agricultural season |
| PlotNumber | PK | Plot number |
| PlotArea | Non-key | Plot area in square metres |

Composite primary key:

`(HouseholdID, Season, PlotNumber)`

The PLOT table stores plot-level information without repeating crop-production details.

### 6.5 Final CROP table

| Attribute | Key | Description |
|---|---|---|
| CropCode | PK | Official crop classification code |
| CropName | Non-key | Official crop name |

Sample records obtained from the original Stata value labels:

| CropCode | CropName |
|---:|---|
| 101 | Maize |
| 106 | Bush bean |
| 123 | Groundnut |
| 301 | Cooking banana |
| 305 | Cassava |

Functional dependency:

`CropCode → CropName`

Crop descriptions are stored independently of crop-production records.

### 6.6 Final CROP_PRODUCTION table

| Attribute | Key | Description |
|---|---|---|
| ProductionID | PK | Generated production identifier |
| HouseholdID | Composite FK | Household identifier |
| Season | Composite FK | Agricultural season |
| PlotNumber | Composite FK | Plot number |
| CropEntryNumber | Unique key component | Original crop-entry slot |
| CropCode | FK | References CROP |
| SowingPeriodCode | Non-key | Survey sowing-period code |
| TotalHarvestQuantity | Non-key | Recorded harvest quantity in kilograms |

Primary key:

`ProductionID`

Composite foreign key:

`(HouseholdID, Season, PlotNumber)`

References:

`PLOT(HouseholdID, Season, PlotNumber)`

Crop foreign key:

`CropCode → CROP(CropCode)`

Additional unique constraint:

`UNIQUE(HouseholdID, Season, PlotNumber, CropEntryNumber)`

Sample records:

| ProductionID | HouseholdID | Season | PlotNumber | CropEntryNumber | CropCode | Harvest (kg) |
|---:|---|---:|---:|---:|---:|---:|
| 1 | HH001 | 2 | 2 | 1 | 106 | 30 |
| 2 | HH001 | 2 | 2 | 2 | 123 | 1 |
| 3 | HH001 | 2 | 2 | 3 | 305 | 500 |
| 4 | HH001 | 1 | 2 | 1 | 101 | 50 |
| 5 | HH001 | 1 | 2 | 2 | 106 | 80 |

ProductionID values are generated example identifiers introduced by the relational design. They are not original survey identifiers.

The other displayed values are derived from the inspected survey records.

SowingPeriodCode is included in the logical schema but omitted from this sample projection because corresponding row-level values have not yet been verified for these examples.

### 6.7 Final PLOT_FERTILIZER table

The selected fertilizer-use variables are organized into a separate plot-level relation.

| Attribute | Key | Description |
|---|---|---|
| HouseholdID | PK, FK | Household identifier |
| Season | PK, FK | Agricultural season |
| PlotNumber | PK, FK | Plot number |
| Used | Non-key | Fertilizer-use response |
| MainSource | Non-key | Main fertilizer source code |
| OtherSource | Non-key | Other fertilizer source description |

Composite primary key:

`(HouseholdID, Season, PlotNumber)`

Composite foreign key:

`(HouseholdID, Season, PlotNumber)`

References:

`PLOT(HouseholdID, Season, PlotNumber)`

Source field mapping:

| Database attribute | Source variable |
|---|---|
| HouseholdID | hhid |
| Season | Season |
| PlotNumber | s2q1 |
| Used | s4_q4 |
| MainSource | s4_q5 |
| OtherSource | s4_q5_o |

Verified fertilizer-use codes:

| Code | Meaning |
|---:|---|
| 1 | Yes |
| 2 | No |

Verified fertilizer-source codes:

| Code | Meaning |
|---:|---|
| 1 | Government (MINAGRI/RAB/NAEB) |
| 2 | Agro-dealers |
| 3 | NGOs |
| 4 | Market |
| 5 | Agriculture cooperative |
| 6 | Other place |

Functional dependency proposed for the selected plot-level fertilizer responses:

`(HouseholdID, Season, PlotNumber) → Used, MainSource, OtherSource`

The composite primary key permits a maximum of one fertilizer summary record per plot-season record.

The source questionnaire and response patterns must be validated before this relationship is finalized.

The tables above show verified response classifications rather than individual fertilizer-use records.

## 7. Final Relational Schema

The proposed normalized relational schema is:

**HOUSEHOLD**

`HOUSEHOLD(HouseholdID)`

**PLOT**

`PLOT(HouseholdID, Season, PlotNumber, PlotArea)`

**CROP**

`CROP(CropCode, CropName)`

**CROP_PRODUCTION**

`CROP_PRODUCTION(ProductionID, HouseholdID, Season, PlotNumber, CropEntryNumber, CropCode, SowingPeriodCode, TotalHarvestQuantity)`

**PLOT_FERTILIZER**

`PLOT_FERTILIZER(HouseholdID, Season, PlotNumber, Used, MainSource, OtherSource)`

## 8. Entity Relationships and Cardinalities

| Parent entity | Child entity | Cardinality |
|---|---|---|
| HOUSEHOLD | PLOT | One-to-many |
| PLOT | CROP_PRODUCTION | One-to-many |
| CROP | CROP_PRODUCTION | One-to-many |
| PLOT | PLOT_FERTILIZER | One-to-zero-or-one (proposed) |

### 8.1 HOUSEHOLD and PLOT

A household may have multiple plot-season records.

Each plot-season record belongs to exactly one household.

### 8.2 PLOT and CROP_PRODUCTION

A plot-season record may contain multiple crop-production entries.

Each crop-production entry belongs to exactly one plot-season record.

### 8.3 CROP and CROP_PRODUCTION

A crop may appear in multiple crop-production records.

Each crop-production record references exactly one crop.

The CROP_PRODUCTION table resolves the many-to-many association between plots and crops.

### 8.4 PLOT and PLOT_FERTILIZER

A plot-season record may have zero or one selected fertilizer summary record under the proposed design.

Each fertilizer summary record references exactly one plot-season record.

This relationship remains subject to source-data and questionnaire validation.

## 9. Summary of Functional Dependencies

| Relation | Determinant | Dependent attributes |
|---|---|---|
| HOUSEHOLD | HouseholdID | No additional non-key attributes |
| PLOT | HouseholdID, Season, PlotNumber | PlotArea |
| CROP | CropCode | CropName |
| CROP_PRODUCTION | ProductionID | All non-key attributes |
| CROP_PRODUCTION | HouseholdID, Season, PlotNumber, CropEntryNumber | ProductionID, CropCode, SowingPeriodCode, TotalHarvestQuantity |
| PLOT_FERTILIZER | HouseholdID, Season, PlotNumber | Used, MainSource, OtherSource (proposed) |

The final crop-production relation contains both a generated primary key and a natural composite candidate key enforced through a unique constraint.

## 10. Database Integrity Constraints

### 10.1 Entity integrity

Every table must contain a primary key.

Primary key attributes must be unique and must not contain NULL values.

### 10.2 Referential integrity

The following foreign key relationships must be enforced:

- PLOT.HouseholdID references HOUSEHOLD.HouseholdID.
- CROP_PRODUCTION references the composite primary key of PLOT.
- CROP_PRODUCTION.CropCode references CROP.CropCode.
- PLOT_FERTILIZER references the composite primary key of PLOT.

These constraints prevent orphan records.

### 10.3 Domain integrity

The following validation rules are proposed:

| Attribute | Validation rule |
|---|---|
| HouseholdID | Required and valid household identifier |
| Season | Valid survey season code |
| PlotNumber | Required and valid survey plot identifier |
| PlotArea | Non-negative when recorded |
| CropCode | Must exist in CROP |
| CropEntryNumber | Integer between 1 and 7 |
| ProductionID | Unique generated identifier |
| SowingPeriodCode | Valid original survey code when recorded |
| TotalHarvestQuantity | Non-negative when recorded |
| Used | Valid fertilizer-use response code when recorded |
| MainSource | Valid fertilizer-source code when applicable |
| OtherSource | Text description when applicable |

The verified agricultural season codes are:

| Code | Meaning |
|---:|---|
| 1 | Season A |
| 2 | Season B |
| 3 | Season C |

### 10.4 Uniqueness constraints

The following combinations must be unique:

- HOUSEHOLD.HouseholdID
- PLOT(HouseholdID, Season, PlotNumber)
- CROP.CropCode
- CROP_PRODUCTION.ProductionID
- CROP_PRODUCTION(HouseholdID, Season, PlotNumber, CropEntryNumber)
- PLOT_FERTILIZER(HouseholdID, Season, PlotNumber), under the proposed design

## 11. Missing Values and Data Quality

The original survey dataset contains missing values resulting from unanswered questions, conditional questions and survey skip patterns.

The following rules will be applied during data transformation:

1. Missing primary key values are not permitted.
2. Empty crop-entry slots do not generate crop-production records.
3. Valid crop entries with missing harvest quantities are retained where appropriate.
4. Missing harvest quantities are not automatically replaced with zero.
5. Missing optional survey responses are represented using SQL NULL.
6. Original categorical codes are preserved during transformation.
7. Duplicate value-label descriptions do not cause distinct survey codes to be merged.
8. Invalid or unexpected values are investigated and documented.
9. Original survey records are preserved without modification.
10. Transformation results are validated before database insertion.

The displayed crop-production examples contain complete values for the attributes shown. This does not imply that the entire original dataset is free from missing values.

## 12. Prevention of Database Anomalies

### 12.1 Insertion anomalies

Separating crop reference information from crop-production information allows a valid crop classification to be inserted without requiring a corresponding production record.

### 12.2 Update anomalies

Crop names are maintained in one reference table.

Updating a crop description does not require modifying every crop-production record.

Plot area is also maintained independently of crop-production records.

### 12.3 Deletion anomalies

Deleting an individual crop-production record does not automatically remove its household, plot or crop reference information.

Referential integrity constraints protect parent records from inappropriate deletion.

## 13. Summary of Normalization

| Stage | Transformation | Result |
|---|---|---|
| UNF | Identification of repeated crop-entry columns | Original repeated groups documented |
| 1NF | Conversion of numbered crop entries into individual rows | Atomic crop-entry records |
| 2NF | Separation of plot-level and crop-level information | Partial dependencies removed |
| 3NF | Separation of crop descriptions into CROP | Transitive crop-name dependency removed |

The selected household, plot and crop-production relations satisfy the intended Third Normal Form design based on the identified functional dependencies.

The selected fertilizer summary relation is included in the proposed logical schema, subject to validation of its source-level meaning and dependencies.

## 14. Benefits of the Normalized Design

The proposed FarmTrack database provides the following benefits:

- Reduced data redundancy.
- Improved data consistency.
- Clear separation of agricultural entities.
- Improved referential integrity.
- Easier database maintenance.
- More efficient agricultural queries.
- Improved crop-production reporting.
- Better organization of household and plot information.
- Support for future agricultural database extensions.

## 15. Future Extensions

The AHS 2024 dataset contains additional agricultural information relating to:

- Seed varieties and seed sources.
- Fertilizer types, quantities and prices.
- Pesticide products.
- Irrigation practices.
- Agricultural equipment.
- Soil conservation.
- Agroforestry practices.

These variables remain available in the original dataset.

Future extensions may introduce additional normalized entities to represent these agricultural activities without disrupting the existing relational design.

## 16. Supporting Project Documentation

The normalization document is supported by the following project files:

| File | Purpose |
|---|---|
| data_dictionary.md | Defines database attributes and their characteristics |
| field_mapping.md | Maps source variables to database attributes |
| data_quality_report.md | Documents dataset inspection and quality findings |
| erd.drawio.png | Represents database entities and relationships |
| normalization_samples.txt | Stores extracted normalization examples |

These documents must remain consistent with the final relational schema.

## 17. Conclusion

The normalization process transforms selected AHS 2024 agricultural survey information into a structured relational database design.

Repeated crop-entry columns are converted into individual records during First Normal Form. Partial dependencies are removed during Second Normal Form by separating plot-level information from crop-production information. Transitive dependencies involving crop descriptions are removed during Third Normal Form through the introduction of a separate CROP reference table.

The proposed FarmTrack logical design contains five related entities: HOUSEHOLD, PLOT, CROP, CROP_PRODUCTION and PLOT_FERTILIZER.

Primary keys, foreign keys, unique constraints and domain validation rules establish the foundation for database integrity.

The normalized design provides a suitable foundation for implementing the selected FarmTrack database scope. Remaining source validation and consistency checks will be completed before physical database implementation.

The original AHS 2024 dataset remains unchanged and available for future agricultural analysis and database extensions.