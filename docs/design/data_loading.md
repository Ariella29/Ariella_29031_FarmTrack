\# FarmTrack – Data Cleaning, Loading and Validation



\*\*Student:\*\* IRIZA NTAGANDA Ariella  

\*\*Student ID:\*\* 29031  

\*\*Group:\*\* B  

\*\*Project:\*\* FarmTrack  

\*\*Course:\*\* INSY 8311  

\*\*Phase:\*\* IV



\## 1. Data Source



The project uses the 2024 Agricultural Household Survey dataset, covering crops grown, seeds, production, agricultural inputs and practices.



The original Stata dataset contains 32,616 records and 331 variables. Python was used to extract 36 relevant variables into CSV format.



\## 2. Staging



Oracle SQL\*Loader imported the CSV data into STG\_FARMTRACK\_RAW. All staging columns were defined as text before conversion.



\- Successfully loaded: 32,616 records.

\- Rejected: 0.

\- Discarded: 0.



\## 3. Data Cleaning



| Cleaning operation | Result |

|---|---|

| Household identifier whitespace check | 0 affected records |

| Other fertilizer source whitespace check | 0 affected records |

| Numeric type conversion | Completed successfully |

| Duplicate plot key removal | 0 duplicates found |

| Invalid plot records | 0 |

| Invalid fertilizer records | 0 |

| Invalid crop production records | 0 |

| Crop label standardization | Official survey labels used and whitespace normalized |

| Repeating crop groups | Converted into 74,549 individual crop production records |



Distinct survey crop codes were preserved rather than merging different agricultural categories. The number of crop labels changed by whitespace normalization was not separately measured.



\## 4. Parent-to-Child Loading



Data was inserted in dependency order to maintain referential integrity.



| Table | Loaded records |

|---|---:|

| HOUSEHOLD | 3,717 |

| CROP | 75 |

| FERTILIZER\_SOURCE | 6 |

| PLOT | 32,616 |

| CROP\_PRODUCTION | 74,549 |

| PLOT\_FERTILIZER | 32,616 |

| Total | 143,579 |



All expected record counts matched before the transaction was committed.



\## 5. Final Validation



\- Raw staging records: 32,616.

\- Cleaned plots: 32,616.

\- Declared crop entries: 74,549.

\- Loaded crop entries: 74,549.

\- Orphan records: 0.

\- Enabled and validated constraints: 32.

\- Valid indexes: 13.

\- Valid views: 3.



JOIN, GROUP BY, subquery and view queries were executed successfully.



\## 6. Views



\- VW\_CROP\_PRODUCTION\_REPORT: combines plot, crop and production information.

\- VW\_CROP\_SEASON\_SUMMARY: summarizes crop production record counts and household participation by season.

\- VW\_FERTILIZER\_REPORT: provides fertilizer usage and source information. WITH READ ONLY protects the reporting view from direct data modification.



\## 7. Data Limitations



Harvest quantities use different measurement units. The permanent schema does not retain the harvest unit column, although it remains available in the cleaned staging table. Therefore, reporting uses production record counts rather than combining incompatible harvest quantities.



\## 8. Evidence



SQL scripts and execution logs are retained in the database, queries and screenshots directories.



Oracle PDB: B\_29031\_ARIELLA\_FARMTRACK\_DB.

