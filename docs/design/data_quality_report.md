# FarmTrack – Data Quality Report

**Student:** IRIZA NTAGANDA Ariella  
**Student ID:** 29031  
**Course:** INSY 8311  
**Project:** FarmTrack – Farming System Database  
**Dataset:** Agriculture Household Survey 2024 (AHS 2024)  
**Source:** National Institute of Statistics of Rwanda (NISR)  
**Phase:** Phase II – Logical Database Design

**Source file:** `AHS2024_Section3_4_CROP GROWN, SEEDS AND PRODUCTION & AGRICULTURAL INPUTS AND PRACTICES.dta`

## 1. Purpose

This report documents the quality assessment of the original agricultural survey dataset before database implementation.

The assessment identifies missing values, duplicate records, candidate primary keys, repeated attributes, categorical codes and potential transformation issues.

The findings support the normalization process, logical database design and subsequent data cleaning.

## 2. Dataset Overview

The original dataset was inspected using Python and pandas before any data cleaning or transformation.

| Item | Result |
|---|---:|
| Total records | 32,616 |
| Total columns | 331 |
| Duplicate full rows | 0 |
| File size in bytes | 129,363,683 |
| File format | Stata (.dta) |
| Maximum crop-entry slots per record | 7 |
| Original dataset modified | No |

The original dataset uses a wide survey structure containing household identifiers, plot information, crop-production information and agricultural input and practice responses.

## 3. Missing Values

The inspection identified missing values in several source variables.

| Column | Missing values | Missing percentage |
|---|---:|---:|
| hhid | 0 | 0.00% |
| Season | 0 | 0.00% |
| s2q1 | 0 | 0.00% |
| weight | 0 | 0.00% |
| s3_q5_1 | 28,359 | 86.95% |
| s3_q4_2 | 11,947 | 36.63% |
| s3_q4_3 | 21,043 | 64.52% |
| s4_q3 | 30,583 | 93.77% |
| s4_q5 | 23,206 | 71.15% |
| s4_q13 | 27,632 | 84.72% |
| s4_q20 | 5,406 | 16.57% |

Missing percentages are calculated using the total of 32,616 source records.

### 3.1 Interpretation

Not all missing values represent data-quality errors.

The survey contains conditional questions, questionnaire skip patterns and repeated crop-entry groups.

For example:

- A plot containing fewer than seven crops may have empty crop-entry slots.
- Fertilizer-source information may be absent when fertilizer was not used.
- Pesticide details may be absent when pesticide use was not reported.
- Some agricultural questions may apply only to particular crops or activities.

The questionnaire and original variable labels must be consulted before classifying missing responses as errors.

### 3.2 Missing-value handling

The following rules will be applied during data transformation:

- Primary key fields must not contain NULL.
- Mandatory foreign key fields must not contain NULL.
- Missing optional numeric values will be represented as SQL NULL.
- Missing harvest quantities must not automatically be replaced with zero.
- Missing Yes/No responses must not automatically be interpreted as No.
- Empty crop-entry slots must not generate crop-production records.
- Missing source values must not be replaced with invented information.

## 4. Duplicate Records

The inspection found no completely identical source records.

| Validation | Result |
|---|---:|
| Total source records | 32,616 |
| Duplicate full rows | 0 |

However, repeated household identifiers are expected because a household may have multiple plots or records from different agricultural seasons.

Repeated household identifiers are not automatically considered duplicate survey records.

## 5. Candidate Primary Key Verification

The following source variables were evaluated as a composite identifier:

- `hhid`: Household identifier.
- `Season`: Agricultural survey season.
- `s2q1`: Plot number.

### 5.1 Verification results

| Validation | Result |
|---|---:|
| Records inspected | 32,616 |
| Missing household identifiers | 0 |
| Missing season values | 0 |
| Missing plot numbers | 0 |
| Duplicate composite key combinations | 0 |
| Unique composite key combinations | 32,616 |

### 5.2 Logical design decision

The verified combination supports the following composite primary key for the PLOT table:

`(HouseholdID, Season, PlotNumber)`

The season attribute is necessary to distinguish plot records associated with different agricultural survey seasons.

## 6. Repeated Crop-Entry Fields

The dataset contains seven repeated crop-entry groups.

| Source field pattern | Description |
|---|---|
| s3_q4_1 to s3_q4_7 | Crop identification codes |
| s3_q5_1 to s3_q5_7 | Number of plants |
| s3_q7_1 to s3_q7_7 | Sowing-period categories |
| s3_q20_1 to s3_q20_7 | Total harvest quantities |

These repeated columns are unsuitable for the intended normalized relational database structure.

### 6.1 Planned transformation

Each valid crop-entry slot will become a separate CROP_PRODUCTION record.

The transformation will:

1. Identify crop slots containing valid crop codes.
2. Preserve the original plot-season identifier.
3. Preserve the crop-entry position.
4. Extract the corresponding crop-production attributes.
5. Generate a unique ProductionID.
6. Establish references to PLOT and CROP.

The following combination must remain unique:

`(HouseholdID, Season, PlotNumber, CropEntryNumber)`

The final number of normalized crop-production records will be established during transformation.

## 7. Data Types

The original dataset contains different numeric, categorical and text representations.

| Data category | Example | Planned handling |
|---|---|---|
| Identifiers | hhid | Preserve identifier values |
| Integer codes | Season, s2q1 | Retain valid numeric codes |
| Decimal measurements | s2q2 | Preserve numeric precision |
| Harvest quantities | s3_q20_1 to s3_q20_7 | Preserve numeric quantities and missing values |
| Categorical responses | s4_q4 | Retain original response codes |
| Other/specify responses | s4_q5_o | Preserve original text |
| Survey weights | weight | Preserve numeric precision |

HouseholdID is represented as a logical text identifier in the target database to support consistent identifier handling.

Final Oracle data types, column lengths, precision and scale will be established during physical database design.

## 8. Stata Value Labels

The original dataset uses numeric codes associated with descriptive value labels.

These labels were inspected to support the logical design.

### 8.1 Verified crop-code examples

| Code | Crop name |
|---:|---|
| 101 | Maize |
| 106 | Bush bean |
| 123 | Groundnut |
| 301 | Cooking banana |
| 303 | Banana for beer |
| 305 | Cassava |
| 402 | Pineapple |
| 406 | Mango |

The crop-code descriptions will be used to populate the CROP reference table.

### 8.2 Verified season codes

| Code | Description |
|---:|---|
| 1 | Season A |
| 2 | Season B |
| 3 | Season C |

### 8.3 Verified fertilizer-use codes

| Code | Description |
|---:|---|
| 1 | Yes |
| 2 | No |

### 8.4 Verified fertilizer-source codes

| Code | Description |
|---:|---|
| 1 | Government (MINAGRI/RAB/NAEB) |
| 2 | Agro-dealers |
| 3 | NGOs |
| 4 | Market |
| 5 | Agriculture cooperative |
| 6 | Other place |

## 9. Duplicate Categorical Label Issue

During dataset inspection, pandas encountered an error when attempting to convert some Stata numeric codes into categorical descriptions.

The sowing-period variable `s3_q7_1` contains distinct numeric codes associated with identical descriptive labels.

For example, codes 11 and 20 share the description:

"Other season (applicable for all crops)"

This prevents automatic categorical conversion using the default pandas settings.

### 9.1 Resolution

The dataset can be inspected while preserving the original numeric codes using:

```python
df = pd.read_stata(file_path, convert_categoricals=False)
```

Value-label dictionaries can be inspected separately using the Stata reader.

Distinct numeric codes must not be merged simply because their descriptions are identical.

This approach preserves the original survey classification.

## 10. Fertilizer Data Quality

The selected core fertilizer attributes are:

| Source variable | Target attribute |
|---|---|
| s4_q4 | PLOT_FERTILIZER.Used |
| s4_q5 | PLOT_FERTILIZER.MainSource |
| s4_q5_o | PLOT_FERTILIZER.OtherSource |

The inspection identified 23,206 missing values in the fertilizer-source variable `s4_q5`.

These missing values may be associated with conditional survey responses.

### 10.1 Required validation

Before implementation, the following checks must be completed:

- Count valid fertilizer-use responses.
- Identify missing fertilizer-use responses.
- Examine fertilizer-source responses according to fertilizer-use status.
- Verify valid fertilizer-source codes.
- Examine OtherSource responses.
- Confirm questionnaire skip patterns.
- Determine when a PLOT_FERTILIZER record should be generated.

The proposed relationship between PLOT and PLOT_FERTILIZER is one-to-zero-or-one.

The relationship remains subject to source-response and questionnaire validation.

## 11. Survey Weight

The original variable `weight` contains no missing values according to the initial inspection.

Survey weights are important for statistical analysis and must be preserved.

The final relational placement of the survey weight requires confirmation of the original survey weighting methodology.

Survey weights must not be automatically summed across normalized crop-production records.

The original weight variable remains available in the unchanged source dataset.

## 12. Data Quality Issues and Planned Actions

| Identified issue | Planned action | Status |
|---|---|---|
| Missing identification fields | Verify primary key completeness | Verified |
| Duplicate full rows | Perform duplicate inspection | Verified |
| Duplicate plot-season identifiers | Validate composite key | Verified |
| Missing survey responses | Review questionnaire conditions | Pending |
| Repeated crop-entry columns | Transform into separate production records | Designed |
| Repeated agricultural input fields | Design additional related tables | Proposed |
| Duplicate categorical descriptions | Preserve original numeric codes | Resolution identified |
| Crop reference descriptions | Extract original Stata value labels | Examples verified |
| Missing harvest quantities | Preserve NULL values | Rule defined |
| Fertilizer response consistency | Inspect conditional responses | Pending |
| Survey weight placement | Confirm weighting methodology | Pending |
| Numeric ranges and precision | Inspect minimum and maximum values | Pending |
| Foreign key integrity | Validate normalized records | Pending transformation |

## 13. Core Database Quality Requirements

The current FarmTrack logical design contains five core entities.

| Entity | Quality requirement |
|---|---|
| HOUSEHOLD | Unique and non-null household identifiers |
| PLOT | Unique and non-null composite plot-season identifiers |
| CROP | Unique crop codes with verified descriptions |
| CROP_PRODUCTION | Valid plot and crop references and unique crop-entry positions |
| PLOT_FERTILIZER | Valid plot references and unique composite identifiers |

The transformed data must satisfy all primary key, foreign key, uniqueness and applicable domain constraints.

## 14. Planned Transformation Validation

After normalization and data transformation, the following checks will be performed:

1. Compare source and target record counts.
2. Verify unique household identifiers.
3. Verify unique plot-season identifiers.
4. Compare populated crop slots with generated crop-production records.
5. Compare reported crop counts with extracted crop-entry counts.
6. Verify crop-code references.
7. Detect orphan foreign key records.
8. Verify generated identifier uniqueness.
9. Check negative or otherwise invalid numeric values.
10. Verify fertilizer response consistency.
11. Confirm preservation of missing optional values.
12. Document rejected or excluded records.

The results will be recorded during the subsequent data transformation and implementation phases.

## 15. Scope and Limitations

The current logical design focuses on five core entities representing households, plots, crops, crop production and selected inorganic fertilizer information.

The original dataset contains 331 variables, including additional information concerning seeds, organic fertilizers, pesticides, irrigation, soil degradation, erosion control, equipment and agroforestry.

These additional variables remain preserved in the original dataset and are documented in the field mapping as proposed extensions or retained source variables.

The current inspection does not establish that every source variable has been fully validated or normalized.

Further validation is required before implementing the complete agricultural survey model.

## 16. Conclusion

The initial data-quality assessment identified 32,616 records and 331 columns, with no duplicate full rows.

The household identifier, agricultural season and plot number combination was verified as a suitable candidate composite primary key.

The inspection also identified conditional missing values, repeated crop-entry groups and duplicate categorical descriptions that require careful transformation.

The findings support the proposed FarmTrack logical database design and provide documented rules for subsequent database implementation.

The original dataset remains unchanged.

Data cleaning, transformation, referential integrity testing and remaining validation will be completed in the subsequent project stages.