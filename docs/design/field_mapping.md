# FarmTrack – Raw Data Field Mapping

**Student:** IRIZA NTAGANDA Ariella  
**Student ID:** 29031  
**Dataset:** Agriculture Household Survey (AHS) 2024  
**Domain:** Farming  
**Course:** INSY 8311  
**Phase:** Phase II – Logical Database Design

## 1. Purpose

This document maps the original variables in the AHS 2024 dataset to the proposed FarmTrack relational tables. It identifies the destination of each field, the meaning of the field, and the transformations that may be required during Phase IV.

The original dataset contains 331 variables. The raw dataset will remain unchanged.

**Scope:** The current implementation proposes five core tables: HOUSEHOLD, PLOT, CROP, CROP_PRODUCTION and PLOT_FERTILIZER. All other mappings are retained as proposed extensions, not confirmed implementation destinations. This grouped mapping has not yet been reconciled individually against all 331 source columns.

## Core implementation mapping

| Source | Destination | Transformation |
|---|---|---|
| `hhid` | HOUSEHOLD.HouseholdID | Preserve identifier; deduplicate households |
| `hhid`, `Season`, `s2q1` | PLOT.HouseholdID, Season, PlotNumber | Preserve composite key |
| `s2q2` | PLOT.PlotArea | Numeric square metres; preserve missing values |
| `s3_q4_1` through `s3_q4_7` | CROP.CropCode | Distinct valid codes and reference labels |
| Stata crop value labels | CROP.CropName | Match original numeric code to label |
| Generated | CROP_PRODUCTION.ProductionID | Unique generated identifier |
| `hhid`, `Season`, `s2q1` | CROP_PRODUCTION.HouseholdID, Season, PlotNumber | Composite foreign key |
| Crop slot 1–7 | CROP_PRODUCTION.CropEntryNumber | Preserve original slot number |
| `s3_q4_1` through `s3_q4_7` | CROP_PRODUCTION.CropCode | Valid code from corresponding slot |
| `s3_q7_1` through `s3_q7_7` | CROP_PRODUCTION.SowingPeriodCode | Preserve numeric category |
| `s3_q20_1` through `s3_q20_7` | CROP_PRODUCTION.TotalHarvestQuantity | Numeric kilograms; preserve NULL |
| `hhid`, `Season`, `s2q1` | PLOT_FERTILIZER.HouseholdID, Season, PlotNumber | Composite PK and FK |
| `s4_q4` | PLOT_FERTILIZER.Used | Preserve 1=Yes, 2=No, missing=NULL |
| `s4_q5` | PLOT_FERTILIZER.MainSource | Preserve source code |
| `s4_q5_o` | PLOT_FERTILIZER.OtherSource | Preserve optional text |

The fertilizer mapping is provisional pending questionnaire and response-pattern validation. The following sections preserve the broader source inventory. Rows marked **Deferred** are outside the five-table implementation.

## 2. Household and plot information

| Raw field | Meaning | Proposed destination |
|---|---|---|
| `hhid` | Household identification | HOUSEHOLD.HouseholdID |
| `clust` | Cluster identifier | SURVEY_LOCATION.ClusterCode — **Deferred** |
| `Cluster_ID` | Cluster number | SURVEY_LOCATION.ClusterNumber — **Deferred** |
| `province` | Province | SURVEY_LOCATION.Province — **Deferred** |
| `district` | District | SURVEY_LOCATION.District — **Deferred** |
| `Season` | Agricultural season | PLOT.Season |
| `s2q1` | Plot number | PLOT.PlotNumber |
| `s2q2` | Plot area in square metres | PLOT.PlotArea |
| `s3_q3` | Number of crops surveyed on the plot | Retained for validation (not stored) |
| `weight` | Final Season A survey weight | Retained for statistical analysis (placement pending) |

## 3. Crop and production information

The dataset stores crop information in seven repeated crop-entry groups. These groups will be converted into separate crop-production records.

Each suffix represents a crop-entry position from 1 to 7.

| Raw field pattern | Meaning | Proposed destination |
|---|---|---|
| `s3_q4_1` to `s3_q4_7` | Crop code/name | CROP_PRODUCTION.CropCode |
| `s3q4_o1` to `s3q4_o7` | Other crop name | CROP_PRODUCTION.OtherCropName — **Deferred** |
| `s3_q4_1a` to `s3_q4_7a` | Crop proportion | CROP_PRODUCTION.CropProportion — **Deferred** |
| `s3_q4_1b` to `s3_q4_7b` | Crop density | CROP_PRODUCTION.CropDensity — **Deferred** |
| `s3_q5_1` to `s3_q5_7` | Number of plants in the plot | CROP_PRODUCTION.NumberOfPlants — **Deferred** |
| `s3_q6_1` to `s3_q6_7` | Number of plants to be harvested | CROP_PRODUCTION.PlantsToHarvest — **Deferred** |
| `s3_q7_1` to `s3_q7_7` | Sowing date/period response | CROP_PRODUCTION.SowingPeriodCode |
| `s3_q7_1a` to `s3_q7_7a` | Whether crop was planted this season | CROP_PRODUCTION.PlantedThisSeason — **Deferred** |
| `s3_q7_1b` to `s3_q7_7b` | Whether crop will be harvested this season | CROP_PRODUCTION.HarvestExpected — **Deferred** |
| `s3_q8_1` to `s3_q8_7` | Expected harvest period | CROP_PRODUCTION.ExpectedHarvestPeriod — **Deferred** |
| `s3_q9_1` to `s3_q9_7` | Type of seeds sown | CROP_PRODUCTION.SeedType — **Deferred** |
| `s3q10_1` to `s3q10_7` | Source of improved seeds | CROP_PRODUCTION.ImprovedSeedSource — **Deferred** |
| `s3q10_o1` to `s3q10_o7` | Other improved seed source | CROP_PRODUCTION.OtherSeedSource — **Deferred** |
| `s3_q11_1` to `s3_q11_7` | Traditional seed measurement unit | CROP_PRODUCTION.TraditionalSeedUnit — **Deferred** |
| `s3_q11b_1` to `s3_q11b_7` | Traditional seed quantity | CROP_PRODUCTION.TraditionalSeedQuantity — **Deferred** |
| `s3_q12_1` to `s3_q12_7` | Traditional seeds purchased and sown | CROP_PRODUCTION.TraditionalSeedPurchased — **Deferred** |
| `s3_q13_1` to `s3_q13_7` | Traditional seed purchase cost | CROP_PRODUCTION.TraditionalSeedCost — **Deferred** |
| `s3_q14_1` to `s3_q14_7` | Improved seed measurement unit | CROP_PRODUCTION.ImprovedSeedUnit — **Deferred** |
| `s3_q14b_1` to `s3_q14b_7` | Improved seed quantity | CROP_PRODUCTION.ImprovedSeedQuantity — **Deferred** |
| `s3_q15_1` to `s3_q15_7` | Improved seeds purchased and sown | CROP_PRODUCTION.ImprovedSeedPurchased — **Deferred** |
| `s3_q16_1` to `s3_q16_7` | Improved seed purchase cost | CROP_PRODUCTION.ImprovedSeedCost — **Deferred** |
| `s3_q17_1`, `s3_q17_2`, `s3_q17_3`, `s3_q17_4`, `s3_q17_5`, `s3_q17_6`, `s3_q17_7` | Local measurement unit | CROP_PRODUCTION.LocalMeasurementUnit — **Deferred** |
| `s3_q17_o_1` to `s3_q17_o_7` | Other local measurement unit | CROP_PRODUCTION.OtherMeasurementUnit — **Deferred** |
| `s3_q18_1` to `s3_q18_7` | Quantity already harvested | CROP_PRODUCTION.QuantityAlreadyHarvested — **Deferred** |
| `s3q18_3_1` to `s3q18_3_7` | Estimate of quantity harvested | CROP_PRODUCTION.HarvestEstimate — **Deferred** |
| `s3_q19_1` to `s3_q19_7` | Remaining quantity to harvest | CROP_PRODUCTION.RemainingHarvestQuantity — **Deferred** |
| `s3q19_3_1` to `s3q19_3_7` | Estimate of remaining harvest | CROP_PRODUCTION.RemainingHarvestEstimate — **Deferred** |
| `s3_q20_1` to `s3_q20_7` | Total harvest quantity in kilograms | CROP_PRODUCTION.TotalHarvestQuantity |
| `s2q23_1` to `s2q23_7` | Production comparison with previous season | CROP_PRODUCTION.ProductionComparison — **Deferred** |
| `s3_q21_1_1`, `ss3_q21_1_2`, `s3_q21_1_3` to `s3_q21_1_7` | Explanation of crop production status | CROP_PRODUCTION.ProductionExplanation — **Deferred** |
| `s3_q21_1_o1` to `s3_q21_1_o7` | Other production explanation | CROP_PRODUCTION.OtherProductionExplanation — **Deferred** |

The crop dictionary will be stored separately:

| Source information | Proposed destination |
|---|---|
| Crop codes and their corresponding value-label descriptions | CROP.CropCode and CROP.CropName |

## 4. Fertilizer information

| Raw fields | Meaning | Proposed destination |
|---|---|---|
| `s4_q1` | Organic fertilizer used? | ORGANIC_FERTILIZER_USE.Used — **Deferred** |
| `s4_q2`, `s4_q2_1`, `s4_q2_2`, `s4_q2_3` | Sources of organic fertilizer | ORGANIC_FERTILIZER_SOURCE.Source — **Deferred** |
| `s4_q2_o` | Other organic fertilizer source | ORGANIC_FERTILIZER_SOURCE.OtherSource — **Deferred** |
| `s4_q3` | Cost of purchased organic fertilizer | ORGANIC_FERTILIZER_USE.TotalCost — **Deferred** |
| `s4_q4` | Inorganic fertilizer used? | PLOT_FERTILIZER.Used |
| `s4_q5` | Main fertilizer source | PLOT_FERTILIZER.MainSource |
| `s4_q5_o` | Other fertilizer source | PLOT_FERTILIZER.OtherSource |
| `s4_q6`, `s4_q6_2`, `s4_q6_3`, `s4_q6_4` | Fertilizer type | FERTILIZER_DETAIL.FertilizerType — **Deferred** |
| `s4_q6_o`, `s4_q6_o2`, `s4_q6_o3`, `s4_q6_o4` | Other fertilizer type | FERTILIZER_DETAIL.OtherFertilizerType — **Deferred** |
| `s4_q7`, `s4_q7_2`, `s4_q7_3`, `s4_q7_4` | Measurement unit | FERTILIZER_DETAIL.MeasurementUnit — **Deferred** |
| `s4_q8`, `s4_q8_2`, `s4_q8_3`, `s4_q8_4` | Total quantity used | FERTILIZER_DETAIL.TotalQuantity — **Deferred** |
| `s4_q9`, `s4_q9_2`, `s4_q9_3`, `s4_q9_4` | Quantity purchased and used | FERTILIZER_DETAIL.PurchasedQuantity — **Deferred** |
| `s4_q10`, `s4_q10_2`, `s4_q10_3`, `s4_q10_4` | Unit price | FERTILIZER_DETAIL.UnitPrice — **Deferred** |
| `s4_q11`, `s4_q11_2`, `s4_q11_3`, `s4_q11_4` | Main crops to be fertilized | FERTILIZER_DETAIL.TargetCropCode — **Deferred** |
| `s4_q11_o`, `s4_q11_o2`, `s4_q11_o3`, `s4_q11_o4` | Other crops to be fertilized | FERTILIZER_DETAIL.OtherTargetCrop — **Deferred** |

## 5. Pesticide and fungicide information

| Raw fields | Meaning | Proposed destination |
|---|---|---|
| `s4_q12` | Whether pesticide/fungicide was used | PESTICIDE_USE.Used — **Deferred** |
| `s4_q13`, `s4_q13_2`, `s4_q13_3`, `s4_q13_4` | Pesticide/fungicide type | PESTICIDE_DETAIL.ProductType — **Deferred** |
| `s4_q13_o`, `s4_q13_o2`, `s4_q13_o3`, `s4_q13_o4` | Other pesticide/fungicide type | PESTICIDE_DETAIL.OtherProductType — **Deferred** |
| `s4_q14`, `s4_q14_2`, `s4_q14_3`, `s4_q14_4` | Measurement unit | PESTICIDE_DETAIL.MeasurementUnit — **Deferred** |
| `s4_q15`, `s4_q15_2`, `s4_q15_3`, `s4_q15_4` | Total quantity used | PESTICIDE_DETAIL.TotalQuantity — **Deferred** |
| `s4_q16`, `s4_q16_2`, `s4_q16_3`, `s4_q16_4` | Quantity purchased and used | PESTICIDE_DETAIL.PurchasedQuantity — **Deferred** |
| `s4_q17`, `s4_q17_2`, `s4_q17_3`, `s4_q17_4` | Amount spent | PESTICIDE_DETAIL.TotalCost — **Deferred** |

## 6. Soil degradation and erosion control

| Raw fields | Meaning | Proposed destination |
|---|---|---|
| `s4_q18`, `s4_q18_1`, `s4_q18_2`, `s4_q18_3` | Soil degradation threats | SOIL_DEGRADATION_THREAT.Threat — **Deferred** |
| `s4_q18_o` | Other soil degradation threat | SOIL_DEGRADATION_THREAT.OtherThreat — **Deferred** |
| `s4_q19` | Anti-erosion activity on the plot | EROSION_CONTROL_ACTIVITY.ActivityStatus — **Deferred** |
| `s4_q19_a` | Existing anti-erosion activities | EROSION_CONTROL_ACTIVITY.Activity — **Deferred** |
| `s4_q19_a_o` | Other existing anti-erosion activity | EROSION_CONTROL_ACTIVITY.OtherActivity — **Deferred** |
| `s4_q19_a1`, `s4_q19_a2`, `s4_q19_a3` | Anti-erosion activity types 1–3 | EROSION_CONTROL_ACTIVITY.Activity — **Deferred** |
| `s4_q20` | Whether activities were done this season | EROSION_CONTROL_ACTIVITY.DoneThisSeason — **Deferred** |
| `s4_q21` | Cost of anti-erosion activities | EROSION_CONTROL_ACTIVITY.TotalCost — **Deferred** |

## 7. Irrigation information

| Raw fields | Meaning | Proposed destination |
|---|---|---|
| `s4_q22` | Whether plot was irrigated | IRRIGATION_PRACTICE.Irrigated — **Deferred** |
| `s4_q23` | Irrigation technique | IRRIGATION_PRACTICE.Technique — **Deferred** |
| `s4_q24`, `s4_q24_1`, `s4_q24_2`, `s4_q24_3` | Irrigation water sources | IRRIGATION_WATER_SOURCE.Source — **Deferred** |
| `s4_q24_o` | Other irrigation water source | IRRIGATION_WATER_SOURCE.OtherSource — **Deferred** |
| `s4_q25`, `s4_q25_1`, `s4_q25_2` | Irrigation tools | IRRIGATION_TOOL.Tool — **Deferred** |
| `s4_q25_o` | Other irrigation tool | IRRIGATION_TOOL.OtherTool — **Deferred** |
| `s4_q26` | Irrigation cost | IRRIGATION_PRACTICE.TotalCost — **Deferred** |

## 8. Mechanical equipment and other agricultural costs

| Raw fields | Meaning | Proposed destination |
|---|---|---|
| `s4_q27` | Whether mechanical equipment was used | EQUIPMENT_USE.Used — **Deferred** |
| `s4_q28` | Type of mechanical equipment | EQUIPMENT_USE.EquipmentType — **Deferred** |
| `s4_q28_o` | Other equipment type | EQUIPMENT_USE.OtherEquipmentType — **Deferred** |
| `s4_q29` | Amount paid for equipment use | EQUIPMENT_USE.AmountPaid — **Deferred** |
| `s4_q30` | Other agricultural activity costs | PLOT_ACTIVITY_COST.Amount — **Deferred** |

## 9. Agroforestry information

| Raw fields | Meaning | Proposed destination |
|---|---|---|
| `s4_q31` | Agroforestry practice on the plot | AGROFORESTRY_PRACTICE.Practice — **Deferred** |
| `s4_q32` | Agroforestry trees planted | AGROFORESTRY_TREE.TreeCode — **Deferred** |
| `s4_q32_o` | Other agroforestry tree | AGROFORESTRY_TREE.OtherTree — **Deferred** |
| `s4_q33`, `s4_q34`, `s4_q35`, `s4_q36` | Agroforestry tree types 1–4 | AGROFORESTRY_TREE.TreeCode — **Deferred** |

## 10. Fields requiring special attention

1. **Sowing period:** The fields labelled as sowing dates have categorical value labels in the dataset. They must not automatically be converted into exact calendar dates.
2. **Crop codes:** Crop names are represented by coded values. The CROP table will store the code and corresponding name.
3. **Repeated crop entries:** The seven crop-entry groups must become separate crop-production records rather than seven sets of columns.
4. **Repeated agricultural inputs:** Repeated fertilizer, pesticide, soil, irrigation and agroforestry responses may need child records.
5. **Survey weight:** The survey weight should be retained for survey analysis, even though it is not an ordinary farm transaction.
6. **Household identifiers:** Household identifiers must be anonymised where required before submission or sharing.

## 11. Type conversion and cleaning checklist for Phase IV

The following conversions must be checked during cleaning:

| Data | Required check |
|---|---|
| Household and cluster identifiers | Preserve identifier values consistently |
| Crop codes | Convert or retain as appropriate coded values |
| Plot area | Confirm numeric representation |
| Crop proportions and density | Confirm numeric percentages |
| Seed and harvest quantities | Confirm numeric values and measurement units |
| Costs and prices | Confirm numeric currency values in RWF |
| Sowing and harvest periods | Preserve categorical period codes unless actual dates are available |
| Yes/No responses | Standardize coded responses |
| Other/specify fields | Preserve text responses |
| Missing values | Distinguish valid skips from unexpected missing values |

## 12. Fields not transferred directly

No variable is permanently discarded. Fields marked Deferred are excluded from the current five-table load, but remain in the unchanged raw dataset. Their proposed destinations are not yet validated. Survey location, additional crop attributes, agricultural practices and survey weights are retained for future analysis or extensions.

Selected crop columns will be transformed into rows. Deferred repeated columns require further child-table design before loading. Value-label descriptions will be used to build reference tables where appropriate. Any decision to exclude a field must be documented with a reason during final logical design.

## 13. Validation note

The proposed table destinations are a preliminary mapping. Primary keys, foreign keys, functional dependencies, and relationships must be validated against the actual records before the logical design is finalized.

## 14. Core transformation and integrity checks

- Verify that the plot key (`hhid`, `Season`, `s2q1`) remains unique and non-null across 32,616 source rows.
- Match all crop attributes by the same slot; do not independently drop missing values from different columns.
- Create production records only for valid crop codes; investigate unknown codes before loading.
- Enforce uniqueness of (HouseholdID, Season, PlotNumber, CropEntryNumber).
- Verify every production crop and plot foreign key and every fertilizer plot foreign key.
- Preserve original sowing codes even when labels repeat.
- Do not replace missing harvest values with zero or missing fertilizer responses with No.
- Compare extracted crop counts against `s3_q3` and document discrepancies.
- Verify fertilizer response codes and skip patterns before finalizing the optional fertilizer summary.
- Confirm exact source column spellings, including unusual names such as `ss3_q21_1_2`, against the Stata metadata.
- Reconcile the complete 331-column inventory with implemented, validation-only and deferred fields before claiming complete source coverage.

The core mapping aligns with the revised five-table ERD and data dictionary. Full-dataset normalization is not claimed.
