\# FarmTrack – Index Strategy and Performance Evaluation



\*\*Student:\*\* IRIZA NTAGANDA Ariella  

\*\*Student ID:\*\* 29031  

\*\*Group:\*\* B  

\*\*Course:\*\* INSY 8311  

\*\*Phase:\*\* IV – Tables and Data Loading



\## 1. Index Strategy



All 13 indexes are valid and stored in the FARMTRACK\_IDX tablespace. Eight indexes support primary and unique constraints, while five additional indexes support foreign keys and frequently executed queries.



| Additional index | Justification |

|---|---|

| IDX\_CP\_CROPCODE | Supports crop-based filtering, joins and foreign-key operations. |

| IDX\_PF\_MAINSOURCE | Supports fertilizer source joins and foreign-key operations. |

| IDX\_CP\_SEASON\_CROP | Supports composite filtering by agricultural season and crop. |

| IDX\_PLOT\_SEASON | Supports seasonal plot analysis and filtering. |

| IDX\_CROP\_UPPER\_NAME | Supports case-insensitive crop name searches. |



All five foreign-key relationships are covered by existing or additional indexes.



\## 2. Execution Plan Comparison



The performance evaluation used the CROP\_PRODUCTION table containing 74,549 records. The query retrieved wheat production records using CropCode 104.



Oracle optimizer statistics were collected before the comparison.



| Metric | Full table scan | Indexed access |

|---|---:|---:|

| Estimated optimizer cost | 172 | 41 |

| Estimated matching records | 355 | 355 |

| Estimated execution time | 1 second | 1 second |

| Plan hash value | 1114938790 | 2340849080 |



Actual matching records: 355.



\## 3. Performance Improvement



Estimated cost reduction = (172 − 41) / 172 × 100 = 76.16%.



The indexed execution plan uses an INDEX RANGE SCAN followed by TABLE ACCESS BY INDEX ROWID BATCHED, reducing the estimated optimizer cost.



\## 4. Methodology and Limitations



Oracle FULL and INDEX optimizer hints were used to compare access methods without removing existing indexes. This is a controlled comparison rather than a historical execution plan recorded before index creation.



The improvement represents estimated optimizer cost, not measured execution time.



\## 5. Conclusion



The indexing strategy supports referential integrity operations and efficient agricultural reporting. All 13 indexes are valid and stored in the designated index tablespace.



Evidence: database/tests/11\_index\_performance.sql and screenshots/11\_index\_performance\_output.txt.

