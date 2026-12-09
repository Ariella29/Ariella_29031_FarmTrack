# FarmTrack Dataset Card

## 1. Dataset Information

- **Project:** FarmTrack – Farming System Database
- **Student:** IRIZA NTAGANDA Ariella
- **Student ID:** 29031
- **Course:** INSY 8311
- **Domain:** Farming
- **Dataset:** Agriculture Household Survey 2024 (AHS 2024)
- **Source:** National Institute of Statistics of Rwanda (NISR)
- **Source link:** https://www.microdatabk.statistics.gov.rw/catalog/123
- **File format:** Stata (.dta)
- **File size:** 126,332 KB
- **Date collected:** Not yet verified from the source documentation.
- **Licence:** Not yet verified from the source documentation.

## 2. Selected Data File

`AHS2024_Section3_4_CROP GROWN, SEEDS AND PRODUCTION & AGRICULTURAL INPUTS AND PRACTICES.dta`

## 3. Dataset Description

The selected dataset contains agricultural household survey information relating to crops grown, seeds, crop production, agricultural inputs and farming practices. It is used for the FarmTrack database design and normalization process.

## 4. Record Description

The inspected dataset contains 32,616 records and 331 columns. Based on the observed structure, each row represents a household's plot information for a particular survey season. The fields `hhid`, `Season`, and `s2q1` identify the household, season and plot number respectively.

This interpretation is based on the dataset inspection and should be checked against the original survey documentation.

## 5. Data Quality Summary

Initial inspection produced the following results:

- Total records: 32,616.
- Total columns: 331.
- Duplicate full rows: 0.
- Missing values: Present in several columns.
- Key fields `hhid`, `Season`, and `s2q1`: No missing values in the inspected records.
- Candidate plot key `(hhid, Season, s2q1)`: Zero duplicate combinations.
- Repeated crop-entry fields: Crop entries are represented in slots numbered 1 to 7.

Some missing values may result from survey skip patterns or questions that do not apply to every household. They should not automatically be treated as errors.

Further checks, including spelling inconsistencies, invalid values and inappropriate data formats, will be documented separately where performed.

## 6. Data Preservation

The original downloaded dataset is preserved unchanged in `data/raw/`. Inspection and future transformations will be performed using separate scripts or working copies. The raw source file will not be modified.