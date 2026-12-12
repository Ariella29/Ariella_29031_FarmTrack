# FarmTrack - Farming System Database

## Student Information

| Information | Details |
|---|---|
| Student Name | IRIZA NTAGANDA Ariella |
| Student ID | 29031 |
| Group | B |
| Course | INSY 8311 - Database Development with PL/SQL |
| Institution | Adventist University of Central Africa (AUCA) |
| Instructor | Eric Maniraguha |
| Domain | Farming / Agriculture |
| Project Type | Individual Capstone Project |
| Database Platform | Oracle Database 21c Express Edition |

## Project Overview and Problem Statement

Many farmers struggle to manage farm records, track crop growth, monitor resources and control expenses, leading to errors, resource wastage and financial losses. Manual record-keeping makes it difficult to monitor crop production, track harvests and organize farm operations efficiently.

FarmTrack is a Farming System Database developed using Oracle Database and PL/SQL to improve farm management and agricultural operations.

The project aims to provide a centralized system for managing agricultural information, crop production, harvests, inventory, clients, sustainability indicators and farm resources while supporting better decision-making and reducing post-harvest food waste.

The current implementation uses real agricultural survey data to establish a reliable relational database for household, plot, crop production and fertilizer information.

## Objectives

### Main Objective

To develop a centralized Farming System Database using Oracle Database and PL/SQL to improve farm management, crop tracking, resource management and agricultural decision-making.

### Specific Objectives

1. Manage farm and agricultural household information.
2. Record crops and monitor agricultural production.
3. Manage agricultural resources and input information.
4. Support future client and order management.
5. Monitor agricultural sustainability indicators.
6. Support future harvest preservation and waste prevention mechanisms.
7. Generate useful reports to support agricultural management and decision-making.
8. Ensure data accuracy through database constraints and referential integrity.

## Data Source

The project uses agricultural data from the National Institute of Statistics of Rwanda (NISR).

| Information | Details |
|---|---|
| Dataset | Agriculture Household Survey 2024 |
| Organization | National Institute of Statistics of Rwanda |
| Survey Year | 2024 |
| Country | Rwanda |
| Original Format | Stata (.dta) |
| Original Records | 32,616 |
| Original Variables | 331 |
| Selected Domain | Crop production and agricultural inputs |

**Dataset source:** https://microdatabk.statistics.gov.rw/catalog/123

The selected dataset contains agricultural household identifiers, plot information, crop classifications, crop production information and fertilizer usage.

The original dataset is preserved without modification. Data transformations are performed on extracted and staging copies.

The original raw dataset is not uploaded to this repository because of its file size. Users should obtain the dataset from its official source subject to the applicable access and usage conditions.

[Dataset Card](data/dataset_card.md)

## Project Navigation

- [Phase I - Business process](#phase-i--business-process-documentation)
- [Phase II - Logical design](#phase-ii--logical-database-design-and-normalization)
- [Phase III - Database setup](#phase-iii--oracle-pluggable-database-creation)
- [Phase IV - Physical implementation](#phase-iv--tables-data-loading-and-validation)
- [Phase V - PL/SQL development](#phase-v--plsql-development)
- [Phase VI - Database security, auditing and performance](#phase-vi--database-security-auditing-and-performance)
- [Phase VII - Innovation](#phase-vii--documentation-innovation-and-final-presentation)
- [References](#references-apa)

## Project Progress

| Phase | Description | Status |
|---|---|---|
| Phase I | Business Process Documentation | Completed |
| Phase II | Logical Database Design and Normalization | Completed |
| Phase III | Oracle Pluggable Database Creation | Completed |
| Phase IV | Tables, Data Loading and Validation | Implemented and tested |
| Phase V | PL/SQL Development | Completed and tested |
| Phase VI | Database Security, Auditing and Performance | Completed and tested |
| Phase VII | Documentation, Innovation and Final Presentation | Implemented; final submission pending |

---

# Phase I - Business Process Documentation

## 1. Phase Overview

Phase I focuses on identifying agricultural business challenges, defining the project objectives and documenting the proposed farming system business processes.

FarmTrack was proposed to improve agricultural record management, crop monitoring, resource management and decision-making.

## 2. Business Process Documentation

The agricultural business process was documented using Business Process Model and Notation (BPMN 2.0).

- [Business Process Diagram (BPMN 2.0 PDF)](docs/business_process/business_process_diagram.pdf)
- [Business Process Explanation (PDF)](docs/business_process/business_process_explanation.pdf)

## 3. Proposed Innovation: Smart Harvest Preservation and Waste Prevention System

The proposed innovation aims to reduce post-harvest food waste by monitoring harvested produce and identifying crops approaching their estimated expiry dates.

### Proposed Tools

- Oracle Database.
- Oracle PL/SQL.
- Oracle APEX.
- Database triggers.
- Oracle DBMS_SCHEDULER.

### Proposed Operation

1. **Harvest Recording:** Store harvested crop quantities, harvest dates and estimated expiry dates.
2. **Expiry Monitoring:** Use PL/SQL procedures and date calculations to monitor harvested produce.
3. **Automated Alerts:** Use database triggers or scheduled jobs to identify produce approaching expiry.
4. **Alert Management:** Store generated notifications in a dedicated harvest alert table.
5. **Dashboard:** Display harvested crops, quantities, expiry dates and alerts to support timely distribution and sales.

This innovation represents the broader proposed system. Its implementation requires additional operational data, including harvest dates and expiry information, which is not part of the current Phase IV permanent schema.

## 4. Originally Proposed Database Tables

| Proposed Table | Purpose |
|---|---|
| FARMS | Stores farm information. |
| CROPS | Stores crop names, types and classifications. |
| HARVESTS | Records harvested crops and quantities. |
| INVENTORY | Tracks farm resources and available stock. |
| CLIENTS | Stores client information. |
| CLIENT_ORDER | Records client orders and purchases. |
| SUSTAINABILITY_METRICS | Tracks agricultural sustainability indicators. |
| STAFF_VOLUNTEERS | Stores staff and volunteer information. |
| HARVEST_ALERTS | Supports proposed harvest expiry notifications. |

These tables represent the original conceptual scope. Following analysis of the available real agricultural dataset, the implemented relational design was refined in Phases II and IV.

## 5. Planned PL/SQL Features

- Procedures for agricultural record management.
- Functions for agricultural calculations and validation.
- Cursors for processing agricultural records.
- Packages for organizing related database operations.
- Exception handling for invalid and duplicate records.
- Triggers for automated business rules.
- Scheduled jobs for future agricultural monitoring.

## 6. Phase I Outcome

The agricultural business problem, proposed objectives, business processes and innovation were identified and documented, providing a foundation for the subsequent database design.

---

# Phase II - Logical Database Design and Normalization

## 1. Phase Overview

Phase II focuses on transforming the Agriculture Household Survey 2024 dataset into a structured relational database for FarmTrack.

The objective is to reduce data redundancy, improve data integrity, establish relationships between entities and prepare the database for physical implementation.

## 2. Dataset Analysis

The original dataset was inspected using Python and pandas.

| Dataset Characteristic | Result |
|---|---|
| Data Source | National Institute of Statistics of Rwanda |
| Survey Year | 2024 |
| Total Records | 32,616 |
| Total Variables | 331 |
| Duplicate Full Records | 0 |
| Duplicate Composite Plot Keys | 0 |
| Missing Primary Key Values | 0 |
| Original Format | Stata (.dta) |

The original dataset remains unchanged.

## 3. Entity Identification

Five core entities were identified during the logical database design.

| Entity | Description |
|---|---|
| HOUSEHOLD | Stores unique agricultural household identifiers. |
| PLOT | Stores agricultural plot and season information. |
| CROP | Stores crop classification codes and names. |
| CROP_PRODUCTION | Stores individual crop production records. |
| PLOT_FERTILIZER | Stores selected inorganic fertilizer usage information. |

The logical design was subsequently extended in Phase IV with the FERTILIZER_SOURCE reference table.

## 4. Database Normalization

The selected agricultural data was organized through the following normalization stages.

### Unnormalized Form (UNF)

The original dataset contains repeating crop-entry groups and agricultural input variables within individual survey records.

### First Normal Form (1NF)

Repeating crop columns were transformed into individual crop-entry records to eliminate repeating groups and support atomic values.

### Second Normal Form (2NF)

Partial dependencies were removed by separating plot information from crop production information.

### Third Normal Form (3NF)

Transitive dependencies were reduced by separating crop classification codes and names into an independent CROP reference table.

Actual dataset values were used to demonstrate the normalization process, with anonymized household identifiers in the normalization examples.

[Normalization Documentation](docs/design/normalization.md)

[Normalization Samples](docs/design/normalization_samples.txt)

## 5. Logical Entity Relationship Diagram

The logical ERD illustrates the five core entities, their attributes, primary keys, foreign keys and relationships.

![FarmTrack Logical ERD](docs/design/ERD.drawio.png)

*Figure II-1: FarmTrack logical database design in Third Normal Form.*

### Entity Relationships

| Parent Entity | Child Entity | Cardinality |
|---|---|---|
| HOUSEHOLD | PLOT | One-to-many |
| PLOT | CROP_PRODUCTION | One-to-zero-or-many |
| CROP | CROP_PRODUCTION | One-to-zero-or-many |
| PLOT | PLOT_FERTILIZER | One-to-zero-or-one |

## 6. Database Integrity

The logical database design incorporates:

- Primary keys.
- Foreign keys.
- Composite primary keys.
- Unique constraints.
- Entity integrity.
- Referential integrity.
- Domain validation rules.
- Missing-value handling rules.

The combination of HouseholdID, Season and PlotNumber was verified as a suitable composite primary key for the PLOT table.

## 7. Data Quality Assessment

The dataset inspection identified several issues requiring careful handling during data transformation.

- Missing values in conditional survey questions.
- Repeated crop production columns.
- Repeated agricultural input fields.
- Different numeric and text representations.
- Duplicate categorical value-label descriptions.
- Survey-specific response codes.

Appropriate cleaning and transformation rules were documented to preserve the accuracy and integrity of the original agricultural information.

## 8. Phase II Deliverables

| Deliverable | Description |
|---|---|
| [Logical ERD](docs/design/ERD.drawio.png) | Visual representation of the logical database design. |
| [Normalization Report](docs/design/normalization.md) | Documentation of UNF, 1NF, 2NF and 3NF. |
| [Phase II Data Dictionary](docs/design/data_dictionary_phase2.md) | Original logical entity and attribute definitions. |
| [Field Mapping](docs/design/field_mapping.md) | Mapping of survey variables to database attributes. |
| [Data Quality Report](docs/design/data_quality_report.md) | Dataset inspection findings and validation requirements. |
| [Normalization Samples](docs/design/normalization_samples.txt) | Supporting normalization examples. |
| [Dataset Card](data/dataset_card.md) | Information about the original agricultural dataset. |

## 9. Tools and Technologies

- Python.
- Pandas.
- Visual Studio Code.
- Draw.io.
- Markdown.
- Git.
- GitHub.

## 10. Phase II Conclusion

The core logical database design was developed and documented. The selected household, plot and crop production relations were organized according to Third Normal Form principles, providing a foundation for physical database implementation.

Additional agricultural variables remain preserved in the original dataset for future extensions.

---

# Phase III - Oracle Pluggable Database Creation

## 1. Phase Overview

Phase III focuses on creating and configuring the Oracle Pluggable Database for FarmTrack.

The database infrastructure was established locally using Oracle Database 21c Express Edition, SQL*Plus, Visual Studio Code and Oracle Enterprise Manager Database Express.

**Completion Date:** 10 December 2026.

## 2. Objectives

- Create and configure a dedicated pluggable database.
- Configure the database administrator account and privileges.
- Create data, index and temporary tablespaces.
- Configure administrator storage quotas.
- Enable archive logging at the container database level.
- Configure Oracle Enterprise Manager Express.
- Verify the complete database configuration.

## 3. Database Configuration

| Parameter | Configuration |
|---|---|
| Container Database | XE |
| Pluggable Database | B_29031_ARIELLA_FARMTRACK_DB |
| PDB Open Mode | READ WRITE |
| Saved State | OPEN |
| Administrator | ARIELLA_ADMIN |
| Administrator Role | DBA |
| Default Tablespace | FARMTRACK_DATA |
| Temporary Tablespace | FARMTRACK_TEMP |
| Archive Logging | ARCHIVELOG |
| HTTPS Port | 5531 |
| Enterprise Manager URL | https://localhost:5531/em |

## 4. Tablespace Configuration

| Tablespace | Type | Initial Size | Autoextend | Increment | Maximum Size |
|---|---|---|---|---|---|
| FARMTRACK_DATA | Permanent | 100 MB | ON | 10 MB | 1 GB |
| FARMTRACK_IDX | Permanent | 50 MB | ON | 10 MB | 500 MB |
| FARMTRACK_TEMP | Temporary | 50 MB | ON | 10 MB | 500 MB |

The administrator was assigned unlimited quotas on the data and index tablespaces.

## 5. Implementation Tasks

### Task 1 - Pluggable Database Creation

The FarmTrack PDB was created using the required naming convention, opened in READ WRITE mode and configured to preserve its open state after database restarts.

![PDB Creation](screenshots/phase3/01_pdb_creation.jpg)

*Figure III-1: Successful creation and verification of the FarmTrack PDB.*

### Task 2 - Administrator Configuration

The ARIELLA_ADMIN account was configured with the DBA role inside the FarmTrack PDB. A successful administrator connection was established and verified.

![Administrator Privileges](screenshots/phase3/02_admin_privileges.jpg)

*Figure III-2: Successful configuration of database administrator privileges.*

### Task 3 - Tablespace Configuration

Three dedicated tablespaces were created for data storage, indexes and temporary operations.

Initial sizes, automatic extension increments, maximum sizes and administrator quotas were configured according to the project requirements.

![Tablespace Configuration](screenshots/phase3/04_tablespaces.jpg)

*Figure III-3: Creation and verification of the FarmTrack tablespaces.*

### Task 4 - Archive Logging

The Oracle container database was initially operating in NOARCHIVELOG mode.

ARCHIVELOG mode was successfully enabled on the local Oracle installation.

Archive logging is configured at the CDB level because all pluggable databases share the container database's redo logs. Therefore, ARCHIVELOG mode cannot be enabled independently for an individual PDB.

A local Fast Recovery Area with a maximum size of 5 GB was configured to support archived redo log storage.

![Archive Logging](screenshots/phase3/07_archive_after.jpg)

*Figure III-4: Successful activation of ARCHIVELOG mode.*

### Task 5 - Oracle Enterprise Manager Express

HTTPS port 5531 was configured using the last two digits of student ID 29031.

Oracle Enterprise Manager Database Express was accessed through:

https://localhost:5531/em

The FarmTrack database dashboard and tablespaces were accessed successfully.

![Enterprise Manager Dashboard](screenshots/phase3/10_em_dashboard.jpg)

*Figure III-5: Oracle Enterprise Manager dashboard for FarmTrack.*

![Enterprise Manager Tablespaces](screenshots/phase3/11_em_tablespaces.jpg)

*Figure III-6: Verification of FarmTrack tablespaces using Enterprise Manager.*

### Task 6 - Final Verification

SQL verification queries confirmed the PDB open mode, saved state, administrator account, DBA privileges, tablespace sizes, automatic extension settings, maximum sizes, storage quotas, archive logging mode and HTTPS port.

The final verification was completed on 10 December 2026 at 16:04:55.

## 6. SQL Setup Scripts

| Script | Purpose |
|---|---|
| [01_create_pdb.sql](database/setup/01_create_pdb.sql) | Creates the FarmTrack PDB and saves its open state. |
| [02_create_user.sql](database/setup/02_create_user.sql) | Grants and verifies administrator privileges. |
| [03_tablespaces.sql](database/setup/03_tablespaces.sql) | Creates tablespaces, assigns storage quotas and configures HTTPS access. |
| [04_archive_log.sql](database/setup/04_archive_log.sql) | Configures archive logging at the CDB level. |
| [05_verify.sql](database/setup/05_verify.sql) | Performs final database configuration verification. |

The scripts are intended for initial database setup and should not be rerun against an already configured database without appropriate preparation.

Local Oracle file paths may require adjustment on another installation.

## 7. Screenshot Evidence

| Figure | Evidence |
|---|---|
| 01 | [PDB Creation](screenshots/phase3/01_pdb_creation.jpg) |
| 02 | [Administrator Privileges](screenshots/phase3/02_admin_privileges.jpg) |
| 03 | [Administrator Connection](screenshots/phase3/03_admin_connection.jpg) |
| 04 | [Tablespaces](screenshots/phase3/04_tablespaces.jpg) |
| 05 | [Administrator Configuration](screenshots/phase3/05_admin_configuration.jpg) |
| 06 | [Initial Archive Mode](screenshots/phase3/06_archive_before.jpg) |
| 07 | [ARCHIVELOG Activation](screenshots/phase3/07_archive_after.jpg) |
| 08 | [HTTPS Configuration](screenshots/phase3/08_https_configuration.jpg) |
| 09 | [Enterprise Manager Login](screenshots/phase3/09_em_login.jpg) |
| 10 | [Enterprise Manager Dashboard](screenshots/phase3/10_em_dashboard.jpg) |
| 11 | [Enterprise Manager Tablespaces](screenshots/phase3/11_em_tablespaces.jpg) |
| 12 | [Final Verification Part 1](screenshots/phase3/12_final_verification_part1.jpg) |
| 13 | [Final Verification Part 2](screenshots/phase3/13_final_verification_part2.jpg) |

## 8. Final Verification Results

| Verification | Result | Status |
|---|---|---|
| PDB Creation | Successful | PASS |
| PDB Open Mode | READ WRITE | PASS |
| PDB Saved State | OPEN | PASS |
| Administrator Account | OPEN | PASS |
| DBA Role | Granted | PASS |
| Data Tablespace | 100 MB | PASS |
| Index Tablespace | 50 MB | PASS |
| Temporary Tablespace | 50 MB | PASS |
| Autoextend | Enabled | PASS |
| Extension Increment | 10 MB | PASS |
| Maximum Tablespace Sizes | Correct | PASS |
| Administrator Quotas | Unlimited | PASS |
| Archive Logging | ARCHIVELOG | PASS |
| HTTPS Port | 5531 | PASS |
| Enterprise Manager Access | Successful | PASS |

## 9. Phase III Deliverables

- [Database Setup Scripts](database/setup/)
- [All Phase III Screenshots](screenshots/phase3/)
- [Detailed Phase III Documentation](docs/phase3/README.md)

## 10. Phase III Conclusion

Phase III successfully established the Oracle database infrastructure for the FarmTrack Farming System Database.

The pluggable database, administrator account, dedicated tablespaces, archive logging and management interface were configured and verified.

The database environment was prepared for the physical implementation of the FarmTrack relational database.

---

# Phase IV - Tables, Data Loading and Validation

## 1. Phase Overview

Phase IV focuses on transforming the logical database design developed in Phase II into a functional Oracle relational database using the infrastructure established in Phase III.

The implementation includes physical database design, table creation, constraint enforcement, referential integrity, indexing, reporting views, data staging, cleaning, loading and final database validation.

Real agricultural data from the Agriculture Household Survey 2024 was used to populate the FarmTrack database.

**Completion Date:** 12 December 2026.

## 2. Objectives

- Develop the final physical Entity Relationship Diagram.
- Implement normalized relational database tables.
- Enforce entity, domain and referential integrity.
- Implement and justify foreign-key delete rules.
- Improve query performance through indexing.
- Develop reporting and protected views.
- Import and clean real agricultural survey data.
- Validate the accuracy and integrity of the loaded database.

## 3. Task 1 - Physical Entity Relationship Diagram

The physical ERD extends the Phase II logical database design by including Oracle data types, primary keys, foreign keys, unique constraints, check constraints, relationship cardinalities and referential actions.

The implemented database contains six permanent relational tables.

![FarmTrack Physical ERD](docs/design/erd.png)

*Figure IV-1: Final FarmTrack physical Entity Relationship Diagram.*

[Editable Physical ERD Source](docs/design/erd.drawio)

### Physical Entity Relationships

| Parent Entity | Child Entity | Relationship |
|---|---|---|
| HOUSEHOLD | PLOT | One-to-many |
| PLOT | CROP_PRODUCTION | One-to-zero-or-many |
| CROP | CROP_PRODUCTION | One-to-zero-or-many |
| PLOT | PLOT_FERTILIZER | One-to-zero-or-one |
| FERTILIZER_SOURCE | PLOT_FERTILIZER | One-to-zero-or-many, with an optional source reference on the child |

## 4. Task 2 - Table Design and Justification

| Table | Purpose | Primary Key |
|---|---|---|
| HOUSEHOLD | Stores unique agricultural household identifiers. | HouseholdID |
| CROP | Stores official crop classification codes and names. | CropCode |
| FERTILIZER_SOURCE | Stores fertilizer source classifications. | SourceCode |
| PLOT | Stores agricultural plot information by household and season. | HouseholdID, Season, PlotNumber |
| CROP_PRODUCTION | Stores individual crop production records. | ProductionID |
| PLOT_FERTILIZER | Stores fertilizer usage and source information. | HouseholdID, Season, PlotNumber |

### Normalization Justification

The six permanent tables are organized according to Third Normal Form principles.

- HOUSEHOLD separates household identifiers from repeating agricultural plot records.
- PLOT stores information that depends on the complete composite plot key.
- CROP separates crop descriptions from production records.
- CROP_PRODUCTION resolves repeating crop-entry groups.
- FERTILIZER_SOURCE separates fertilizer source descriptions from fertilizer usage records.
- PLOT_FERTILIZER stores plot-specific fertilizer information independently of crop production.

### Primary Key Justification

Natural keys are used for household identifiers, crop classifications and fertilizer source classifications because these values originate from the agricultural survey.

Composite keys are used for PLOT and PLOT_FERTILIZER because a plot is identified by its household, season and plot number.

A surrogate identity key is used for CROP_PRODUCTION to provide a stable unique identifier for individual production records.

An additional composite UNIQUE constraint prevents duplicate crop entries for the same plot.

[Updated Physical Data Dictionary](docs/design/data_dictionary.md)

## 5. Task 3 - Table Creation and Constraints

All six permanent tables were created inside the FARMTRACK_DATA tablespace.

The following integrity mechanisms were implemented:

- PRIMARY KEY constraints.
- FOREIGN KEY constraints.
- NOT NULL constraints.
- UNIQUE constraints.
- CHECK constraints.
- DEFAULT values.
- Automatically generated identity values.

### Constraint Validation Results

| Constraint Category | Total |
|---|---:|
| Primary Key | 6 |
| Foreign Key | 5 |
| Unique | 2 |
| Check and NOT NULL | 19 |
| **Total** | **32** |

All 32 constraints were confirmed to be ENABLED and VALIDATED.

![Table Creation](screenshots/phase4/02_table_creation.jpg)

*Figure IV-2: Successful creation of the six FarmTrack tables.*

![Constraint Definitions](screenshots/phase4/03_constraint_definitions.jpg)

*Figure IV-3: Implementation of named database integrity constraints.*

![Constraint Validation](screenshots/phase4/04_constraint_validation.jpg)

*Figure IV-4: Verification of enabled and validated constraints.*

### Constraint Violation Tests

| Test | Expected Result | Actual Result |
|---|---|---|
| Duplicate household primary key | Rejected | ORA-00001 |
| Missing mandatory crop name | Rejected | ORA-01400 |
| Nonexistent household foreign key | Rejected | ORA-02291 |
| Invalid season code | Rejected | ORA-02290 |
| Negative plot area | Rejected | ORA-02290 |
| Duplicate fertilizer source name | Rejected | ORA-00001 |
| Invalid fertilizer source code | Rejected | ORA-02290 |
| Omitted identity and timestamp values | Automatically generated | Successful |
| Duplicate composite crop entry | Rejected | ORA-00001 |
| Negative harvest quantity update | Rejected | ORA-02290 |

Temporary test records were rolled back after testing.

![Primary Key and NOT NULL Tests](screenshots/phase4/05_primary_key_not_null.jpg)

*Figure IV-5: Successful enforcement of PRIMARY KEY and NOT NULL constraints.*

![Foreign Key and CHECK Tests](screenshots/phase4/06_foreign_key_check.jpg)

*Figure IV-6: Rejection of invalid foreign keys and invalid agricultural domain values.*

![UNIQUE and CHECK Tests](screenshots/phase4/07_unique_check_constraints.jpg)

*Figure IV-7: Enforcement of UNIQUE and fertilizer source CHECK constraints.*

![Default and Identity Values](screenshots/phase4/08_default_identity.jpg)

*Figure IV-8: Automatic generation of ProductionID and default CreatedAt values.*

![Composite Unique and Update Tests](screenshots/phase4/09_composite_unique_update.jpg)

*Figure IV-9: Enforcement of composite uniqueness and rejection of invalid updates.*

![Constraint Test Validation](screenshots/phase4/10_constraint_test_validation.jpg)

*Figure IV-10: Final constraint validation and rollback of temporary test records.*

## 6. Task 4 - Referential Integrity and Delete Rules

Referential integrity ensures that relationships between parent and child tables remain consistent.

### Oracle Referential Actions

| Referential Action | Description |
|---|---|
| NO ACTION | Prevents deletion of a parent record when dependent child records exist. This is Oracle's default behavior. |
| ON DELETE CASCADE | Automatically deletes dependent child records when their parent record is deleted. |
| ON DELETE SET NULL | Preserves dependent child records while clearing their nullable foreign-key values. |
| ON UPDATE CASCADE | Not supported as a foreign-key clause in Oracle. |

### Foreign-Key Decision Table

| Parent Table | Child Table | Delete Rule | Justification |
|---|---|---|---|
| HOUSEHOLD | PLOT | NO ACTION | Protects households with existing agricultural plots. |
| PLOT | CROP_PRODUCTION | CASCADE | Removes crop production records associated with a deleted plot. |
| CROP | CROP_PRODUCTION | NO ACTION | Protects crop classifications referenced by production records. |
| PLOT | PLOT_FERTILIZER | CASCADE | Removes fertilizer records associated with a deleted plot. |
| FERTILIZER_SOURCE | PLOT_FERTILIZER | SET NULL | Preserves fertilizer usage records when a source classification is deleted. |

Oracle does not support an ON UPDATE CASCADE foreign-key clause. Changes to referenced primary keys must therefore be managed carefully.

Stable primary keys should generally remain unchanged. Where a key change is necessary, dependent records must be handled through a controlled transaction that preserves referential integrity.

### Referential Action Test Results

| Test | Expected Behavior | Result |
|---|---|---|
| Delete household with dependent plot | Rejected | PASS |
| Delete referenced crop classification | Rejected | PASS |
| Delete referenced fertilizer source | Child remains with NULL source | PASS |
| Delete plot with dependent records | Child records deleted | PASS |
| Delete household without children | Successful deletion | PASS |

![Household NO ACTION Test](screenshots/phase4/11_no_action_household.jpg)

*Figure IV-11: NO ACTION prevents deletion of a household with dependent plots.*

![Crop NO ACTION Test](screenshots/phase4/12_no_action_crop.jpg)

*Figure IV-12: NO ACTION protects referenced crop classifications.*

![SET NULL Test](screenshots/phase4/13_set_null_test.jpg)

*Figure IV-13: ON DELETE SET NULL preserves the fertilizer record.*

![CASCADE Test](screenshots/phase4/14_cascade_delete_test.jpg)

*Figure IV-14: ON DELETE CASCADE removes dependent crop production and fertilizer records.*

![Independent Household Deletion](screenshots/phase4/15_household_delete.jpg)

*Figure IV-15: Successful deletion of a household without dependent records.*

![Referential Integrity Validation](screenshots/phase4/16_referential_integrity_validation.jpg)

*Figure IV-16: Final referential integrity verification and rollback.*

[Referential Integrity Documentation](docs/design/referential_integrity.md)

[Complete Referential Action Test Output](screenshots/phase4/09_cascade_tests_output.txt)

## 7. Task 5 - Indexes and Performance Optimization

Indexes were implemented to improve agricultural searches, joins, filtering and reporting operations.

Existing primary-key and unique indexes already supported several foreign-key relationships.

Five additional indexes were created in the FARMTRACK_IDX tablespace.

### Index Justification

| Index | Indexed Columns | Justification |
|---|---|---|
| IDX_CP_CROPCODE | CropCode | Supports crop-based production searches and foreign-key operations. |
| IDX_PF_MAINSOURCE | MainSource | Supports fertilizer source searches and foreign-key operations. |
| IDX_CP_SEASON_CROP | Season, CropCode | Supports combined season and crop reporting. |
| IDX_PLOT_SEASON | Season | Supports season-based plot filtering and reporting. |
| IDX_CROP_UPPER_NAME | UPPER(CropName) | Supports case-insensitive crop name searches. |

### Index Validation

| Index Category | Total |
|---|---:|
| Existing Primary-Key and Unique Indexes | 8 |
| Additional Indexes | 5 |
| **Total Valid Indexes** | **13** |

![Existing Indexes](screenshots/phase4/17_existing_indexes.jpg)

*Figure IV-17: Verification of existing primary-key and unique indexes.*

![Additional Index Creation](screenshots/phase4/18_index_creation.jpg)

*Figure IV-18: Successful creation of five additional performance indexes.*

### Execution Plan Comparison

A crop production query filtering CropCode 104 was evaluated using a forced full table scan and a forced index access plan.

| Performance Indicator | Full Table Scan | Indexed Access |
|---|---:|---:|
| Estimated Optimizer Cost | 172 | 41 |
| Estimated Matching Records | 355 | 355 |
| Access Method | TABLE ACCESS FULL | INDEX RANGE SCAN with table access by ROWID |

### Estimated Cost Reduction

The estimated optimizer cost decreased from 172 to 41.

Cost reduction:

(172 - 41) / 172 x 100 = 76.16%

The indexed execution plan therefore demonstrated an approximately 76.16% reduction in estimated optimizer cost.

This comparison uses controlled execution plans rather than a historical measurement taken before index creation. Optimizer cost reduction does not directly represent measured execution-time improvement.

[Index Strategy Documentation](docs/design/index_strategy.md)

[Index Creation and Validation Output](screenshots/phase4/03_indexes_output.txt)

[Execution Plan Comparison Output](screenshots/phase4/11_index_performance_output.txt)

## 8. Task 6 - Database Views

Three views were created to simplify agricultural reporting and provide controlled access to database information.

| View | Type | Purpose |
|---|---|---|
| VW_CROP_PRODUCTION_REPORT | Reporting View | Combines crop, plot and production information. |
| VW_CROP_SEASON_SUMMARY | Summary View | Uses GROUP BY to summarize crop production records and household participation by season. |
| VW_FERTILIZER_REPORT | Protected View | Displays fertilizer usage and fertilizer source information. |

### Reporting View

VW_CROP_PRODUCTION_REPORT joins CROP_PRODUCTION, CROP and PLOT to provide readable agricultural production information.

### Summary View

VW_CROP_SEASON_SUMMARY groups crop production records by season and crop classification. It provides production record counts and distinct household counts.

### Protected View

VW_FERTILIZER_REPORT combines fertilizer usage, plot information and fertilizer source descriptions.

The view was created using WITH READ ONLY to prevent direct modification through the reporting interface.

All three views were successfully created, validated and queried.

[View Creation Script](database/ddl/04_views.sql)

[View Creation Output](screenshots/phase4/04_views_output.txt)

[Final View Query Results](screenshots/phase4/10_validation_output.txt)

## 9. Task 7 - Raw Data Staging

The original Agriculture Household Survey dataset was processed using Python and pandas.

Relevant agricultural variables were extracted from the original Stata dataset and exported into CSV format.

### Dataset Extraction Results

| Characteristic | Result |
|---|---|
| Original Records | 32,616 |
| Original Variables | 331 |
| Selected Staging Variables | 36 |
| Export Format | CSV |
| Duplicate Plot Keys | 0 |

### SQL*Loader Import

Oracle SQL*Loader was used to import the extracted CSV data into STG_FARMTRACK_RAW.

All 36 staging columns were initially defined as text to facilitate controlled data cleaning and conversion.

| Import Result | Records |
|---|---:|
| Successfully Loaded | 32,616 |
| Rejected | 0 |
| Discarded | 0 |

The original dataset remained unchanged throughout the extraction and import process.

[Staging Table Creation Script](database/dml/05_staging_load.sql)

[SQL*Loader Control File](database/dml/farmtrack_raw.ctl)

[SQL*Loader Execution Log](screenshots/phase4/05_sqlldr_output.log)

## 10. Task 8 - Data Cleaning and Transformation

Data cleaning was performed inside Oracle before loading the permanent relational tables.

### Cleaning Operations

| Cleaning Operation | Result |
|---|---|
| Household identifier whitespace check | 0 affected records |
| Other fertilizer source whitespace check | 0 affected records |
| Numeric type conversion | Completed successfully |
| Duplicate plot key check | 0 duplicates |
| Invalid plot records | 0 |
| Invalid fertilizer records | 0 |
| Invalid crop production records | 0 |
| Crop classification standardization | Official survey labels used |
| Repeating crop groups | Transformed into individual records |

### Cleaned Staging Tables

| Staging Table | Purpose | Records |
|---|---|---:|
| STG_FARMTRACK_RAW | Original extracted survey records | 32,616 |
| STG_PLOT_CLEAN | Cleaned plot and fertilizer information | 32,616 |
| STG_CROP_CLEAN | Individual crop production entries | 74,549 |

### Additional Cleaning Results

| Characteristic | Result |
|---|---:|
| Distinct Agricultural Households | 3,717 |
| Distinct Crop Classifications | 75 |
| Fertilizer Source Classifications | 6 |
| Declared Crop Entries | 74,549 |
| Extracted Crop Entries | 74,549 |

Official survey crop labels were used and whitespace was normalized. Different survey crop codes were preserved rather than merging distinct agricultural classifications.

The number of labels changed by whitespace normalization was not separately measured.

No invalid plot, fertilizer or crop production records were detected during the cleaning checks.

[Data Cleaning Script](database/dml/06_clean.sql)

[Data Cleaning Execution Output](screenshots/phase4/06_clean_output.txt)

[Detailed Data Cleaning Documentation](docs/design/data_loading.md)

## 11. Task 9 - Permanent Data Loading

Data was inserted into the permanent relational tables in parent-to-child dependency order to preserve referential integrity.

### Loading Order

1. HOUSEHOLD.
2. CROP.
3. FERTILIZER_SOURCE.
4. PLOT.
5. CROP_PRODUCTION.
6. PLOT_FERTILIZER.

### Final Table Record Counts

| Table | Loaded Records |
|---|---:|
| HOUSEHOLD | 3,717 |
| CROP | 75 |
| FERTILIZER_SOURCE | 6 |
| PLOT | 32,616 |
| CROP_PRODUCTION | 74,549 |
| PLOT_FERTILIZER | 32,616 |
| **Total** | **143,579** |

All expected record counts were verified before the loading transaction was committed.

The original dataset contained 32,616 plot-level records. Transforming repeating crop groups produced 74,549 crop production records, explaining the difference between raw staging and crop production counts.

[Permanent Data Loading Script](database/dml/07_load_tables.sql)

[Permanent Data Loading Output](screenshots/phase4/07_load_output.txt)

## 12. Task 10 - Final Database Validation

Final validation was performed to confirm data accuracy, record reconciliation, referential integrity and database object validity.

### Record Reconciliation

| Validation | Expected | Actual | Status |
|---|---:|---:|---|
| Raw Staging Records | 32,616 | 32,616 | PASS |
| Cleaned Plot Records | 32,616 | 32,616 | PASS |
| Permanent Plot Records | 32,616 | 32,616 | PASS |
| Permanent Fertilizer Records | 32,616 | 32,616 | PASS |
| Declared Crop Entries | 74,549 | 74,549 | PASS |
| Cleaned Crop Entries | 74,549 | 74,549 | PASS |
| Permanent Crop Production Records | 74,549 | 74,549 | PASS |

### Orphan Record Validation

| Foreign-Key Relationship | Orphan Records |
|---|---:|
| PLOT to HOUSEHOLD | 0 |
| CROP_PRODUCTION to PLOT | 0 |
| CROP_PRODUCTION to CROP | 0 |
| PLOT_FERTILIZER to PLOT | 0 |
| PLOT_FERTILIZER to FERTILIZER_SOURCE | 0 |

Nullable fertilizer source references were excluded from the orphan count.

### Final Database Integrity Results

| Validation Criterion | Result | Status |
|---|---|---|
| Permanent Relational Tables | 6 | PASS |
| Total Loaded Records | 143,579 | PASS |
| Enabled and Validated Constraints | 32 | PASS |
| Invalid Constraints | 0 | PASS |
| Orphan Records | 0 | PASS |
| Valid Indexes | 13 | PASS |
| Valid Views | 3 | PASS |
| JOIN Queries | Successful | PASS |
| GROUP BY Queries | Successful | PASS |
| Subqueries | Successful | PASS |
| Referential Action Tests | Successful | PASS |

All validation queries were executed within the dedicated Oracle pluggable database:

`B_29031_ARIELLA_FARMTRACK_DB`

[Final Database Validation Script](database/tests/10_validation.sql)

[Complete Validation Execution Output](screenshots/phase4/10_validation_output.txt)

## 13. Agricultural Business Analysis

The implemented FarmTrack database supports agricultural reporting using real survey data.

### Most Frequently Recorded Crops

| Rank | Crop | Production Records |
|---:|---|---:|
| 1 | Maize | 9,017 |
| 2 | Cassava | 8,628 |
| 3 | Sweet potato | 7,877 |
| 4 | Bush bean | 7,504 |
| 5 | Climbing bean | 6,688 |
| 6 | Cooking banana | 6,474 |
| 7 | Banana for beer | 6,415 |
| 8 | Dessert banana | 6,010 |
| 9 | Taro | 2,740 |
| 10 | Sorghum | 2,274 |

These results represent crop production record frequencies rather than total harvested quantities.

### Agricultural Plots by Season

| Agricultural Season | Number of Plots |
|---|---:|
| Season A | 15,473 |
| Season B | 15,627 |
| Season C | 1,516 |
| **Total** | **32,616** |

### Average Plot Area by Season

| Season | Average Recorded Plot Area |
|---|---:|
| Season A | 900.5477 |
| Season B | 886.1568 |
| Season C | 512.1429 |

### Fertilizer Usage Analysis

| Fertilizer Usage | Number of Plots | Percentage |
|---|---:|---:|
| Yes | 9,410 | 28.85% |
| No | 23,206 | 71.15% |
| **Total** | **32,616** | **100%** |

The results indicate that 28.85% of the recorded plots reported fertilizer usage, while 71.15% reported no fertilizer usage for the selected survey question.

### Above-Average Plot Area Analysis

A subquery was used to identify agricultural plots with recorded areas above the overall average plot area.

**Result:** 9,358 plots.

These reports demonstrate the practical use of JOIN operations, GROUP BY, aggregate functions, subqueries and database views.

The results describe the loaded survey records and are not weighted national estimates.

[Standalone Business Reporting Queries](queries/01_reporting_queries.sql)

## 14. Data Limitations and Future Improvements

Harvest quantities in the original dataset use different measurement units, including kilograms, bowls, bundles, pieces and other units.

Although harvest unit information remains available in the cleaned staging table, the current permanent schema does not retain the harvest unit column.

Consequently, the current reporting implementation uses production record counts instead of combining incompatible harvest quantities.

Future improvements may include:

- Adding harvest measurement units to the permanent schema.
- Supporting valid unit conversions where possible.
- Expanding agricultural input and sustainability information.
- Introducing additional operational data for inventory and harvest preservation.
- Implementing PL/SQL business logic and automated reporting.
- Developing an agricultural management dashboard.

## 15. Phase IV SQL Scripts

### Data Definition Language (DDL)

| Script | Purpose |
|---|---|
| [01_create_tables.sql](database/ddl/01_create_tables.sql) | Creates the six permanent relational tables. |
| [02_constraints.sql](database/ddl/02_constraints.sql) | Implements named database constraints. |
| [03_indexes.sql](database/ddl/03_indexes.sql) | Creates additional performance indexes. |
| [04_views.sql](database/ddl/04_views.sql) | Creates reporting, summary and protected views. |

### Data Manipulation and Loading (DML)

| Script | Purpose |
|---|---|
| [05_staging_load.sql](database/dml/05_staging_load.sql) | Creates the raw staging table. |
| [06_clean.sql](database/dml/06_clean.sql) | Cleans and transforms agricultural survey records. |
| [07_load_tables.sql](database/dml/07_load_tables.sql) | Loads the permanent relational tables. |
| [farmtrack_raw.ctl](database/dml/farmtrack_raw.ctl) | Configures SQL*Loader data import. |

### Database Testing

| Script | Purpose |
|---|---|
| [08_constraint_tests.sql](database/tests/08_constraint_tests.sql) | Tests database constraint enforcement. |
| [09_cascade_tests.sql](database/tests/09_cascade_tests.sql) | Tests foreign-key referential actions. |
| [10_validation.sql](database/tests/10_validation.sql) | Performs final database validation. |
| [11_index_performance.sql](database/tests/11_index_performance.sql) | Compares full-scan and indexed execution plans. |

### Reporting Queries

| Script | Purpose |
|---|---|
| [01_reporting_queries.sql](queries/01_reporting_queries.sql) | Demonstrates joins, GROUP BY, subqueries and reporting views. |

### Python Data Processing Scripts

| Script | Purpose |
|---|---|
| [01_inspect_source.py](scripts/phase4/01_inspect_source.py) | Inspects the original agricultural dataset. |
| [02_extract_staging.py](scripts/phase4/02_extract_staging.py) | Extracts relevant variables and exports staging data. |
| [03_prepare_staging.py](scripts/phase4/03_prepare_staging.py) | Generates the staging table and SQL*Loader configuration. |
| [04_generate_load.py](scripts/phase4/04_generate_load.py) | Generates permanent table loading statements using official survey labels. |

## 16. Phase IV Implementation Order

For an initial implementation, the general execution sequence is:

1. Configure the Oracle PDB using the Phase III setup scripts.
2. Create the permanent relational tables.
3. Implement database constraints.
4. Perform constraint and referential action tests using temporary records.
5. Create additional indexes.
6. Create reporting views.
7. Extract the relevant variables from the original dataset using Python.
8. Create the raw staging table.
9. Import the extracted CSV file using SQL*Loader.
10. Clean and transform the staging data.
11. Generate and execute the permanent loading script.
12. Perform final database validation.
13. Compare index execution plans.
14. Execute agricultural reporting queries.

The creation and loading scripts are intended for initial implementation and should not be rerun against an already populated database without appropriate preparation.

Local dataset paths and database connection settings may require adjustment on another installation.

## 17. Phase IV Screenshot Evidence

| Figure | Evidence | Description |
|---|---|---|
| 01 | [Physical ERD](screenshots/phase4/01_physical_erd.jpg) | Final physical database design. |
| 02 | [Table Creation](screenshots/phase4/02_table_creation.jpg) | Successful creation of permanent tables. |
| 03 | [Constraint Definitions](screenshots/phase4/03_constraint_definitions.jpg) | Named database constraints. |
| 04 | [Constraint Validation](screenshots/phase4/04_constraint_validation.jpg) | Enabled and validated constraints. |
| 05 | [Primary Key and NOT NULL Tests](screenshots/phase4/05_primary_key_not_null.jpg) | Enforcement of mandatory values and unique identifiers. |
| 06 | [Foreign Key and CHECK Tests](screenshots/phase4/06_foreign_key_check.jpg) | Rejection of invalid references and domain values. |
| 07 | [UNIQUE and CHECK Tests](screenshots/phase4/07_unique_check_constraints.jpg) | Enforcement of uniqueness and source code rules. |
| 08 | [Default and Identity Values](screenshots/phase4/08_default_identity.jpg) | Automatic generation of identity and timestamp values. |
| 09 | [Composite Unique and Update Tests](screenshots/phase4/09_composite_unique_update.jpg) | Rejection of duplicate crop entries and invalid updates. |
| 10 | [Constraint Test Validation](screenshots/phase4/10_constraint_test_validation.jpg) | Final constraint test results and rollback. |
| 11 | [Household NO ACTION Test](screenshots/phase4/11_no_action_household.jpg) | Protection of households with dependent plots. |
| 12 | [Crop NO ACTION Test](screenshots/phase4/12_no_action_crop.jpg) | Protection of referenced crop classifications. |
| 13 | [SET NULL Test](screenshots/phase4/13_set_null_test.jpg) | Preservation of fertilizer records after source deletion. |
| 14 | [CASCADE Delete Test](screenshots/phase4/14_cascade_delete_test.jpg) | Automatic removal of dependent records. |
| 15 | [Household Deletion](screenshots/phase4/15_household_delete.jpg) | Successful deletion of a household without children. |
| 16 | [Referential Integrity Validation](screenshots/phase4/16_referential_integrity_validation.jpg) | Final foreign-key verification. |
| 17 | [Existing Indexes](screenshots/phase4/17_existing_indexes.jpg) | Existing primary-key and unique indexes. |
| 18 | [Additional Index Creation](screenshots/phase4/18_index_creation.jpg) | Creation of additional performance indexes. |

## 18. Phase IV Execution Logs

Detailed SQL execution logs supplement the screenshot evidence.

| Execution Log | Description |
|---|---|
| [03_indexes_output.txt](screenshots/phase4/03_indexes_output.txt) | Index creation and validation results. |
| [04_views_output.txt](screenshots/phase4/04_views_output.txt) | View creation and validation results. |
| [05_staging_output.txt](screenshots/phase4/05_staging_output.txt) | Raw staging table creation results. |
| [05_sqlldr_output.log](screenshots/phase4/05_sqlldr_output.log) | SQL*Loader import statistics. |
| [06_clean_output.txt](screenshots/phase4/06_clean_output.txt) | Data cleaning and transformation results. |
| [07_load_output.txt](screenshots/phase4/07_load_output.txt) | Permanent table loading and reconciliation results. |
| [09_cascade_tests_output.txt](screenshots/phase4/09_cascade_tests_output.txt) | Referential action testing results. |
| [10_validation_output.txt](screenshots/phase4/10_validation_output.txt) | Final database validation and business reporting results. |
| [11_index_performance_output.txt](screenshots/phase4/11_index_performance_output.txt) | Full-scan and indexed execution-plan comparison. |

[View All Phase IV Evidence](screenshots/phase4/)

## 19. Tools and Technologies Used

- Oracle Database 21c Express Edition.
- Oracle SQL*Plus.
- Oracle SQL*Loader.
- SQL.
- PL/SQL.
- Python.
- Pandas.
- Visual Studio Code.
- Windows PowerShell.
- Draw.io.
- Markdown.
- Git.
- GitHub.

## 20. Phase IV Deliverables

| Deliverable | Repository Link |
|---|---|
| Physical ERD | [ERD Image](docs/design/erd.png) |
| Editable ERD | [Draw.io Source](docs/design/erd.drawio) |
| Physical Data Dictionary | [Data Dictionary](docs/design/data_dictionary.md) |
| Referential Integrity | [Foreign-Key Decisions](docs/design/referential_integrity.md) |
| Index Strategy | [Index Documentation](docs/design/index_strategy.md) |
| Data Cleaning and Loading | [Data Loading Documentation](docs/design/data_loading.md) |
| DDL Scripts | [Database DDL Directory](database/ddl/) |
| DML Scripts | [Database DML Directory](database/dml/) |
| Database Testing | [Database Tests Directory](database/tests/) |
| Reporting Queries | [Queries Directory](queries/) |
| Python Scripts | [Phase IV Python Scripts](scripts/phase4/) |
| Screenshots and Logs | [Phase IV Evidence](screenshots/phase4/) |

## 21. Phase IV Conclusion

Phase IV successfully implemented the FarmTrack physical relational database using real agricultural survey data.

The final database contains:

- Six permanent relational tables.
- 143,579 loaded records.
- 32 enabled and validated constraints.
- 13 valid indexes.
- Three valid reporting views.
- Zero detected orphan records.

The raw staging import successfully loaded 32,616 agricultural survey records without rejected or discarded records.

Data cleaning and transformation produced 74,549 individual crop production records, matching the number of crop entries declared in the original survey data.

Constraint violation tests, referential action tests, record reconciliation, index execution-plan comparisons and business reporting queries were successfully performed.

The implemented database provides a functional foundation for subsequent PL/SQL development, including procedures, functions, packages, cursors, exception handling, transaction management and agricultural analytics.

---

# Phase V - PL/SQL Development

**Status: Completed**

**Completion date:** 12 December 2026

Phase V extends the FarmTrack database with reusable
PL/SQL business logic, agricultural reporting,
analytical window functions, exception handling,
and transaction management.

## PL/SQL Components

| Component | Quantity | Status |
|---|---:|---|
| Stored functions | 3 | VALID |
| Stored procedures | 3 | VALID |
| Package specification | 1 | VALID |
| Package body | 1 | VALID |
| Window function analyses | 3 | Successful |
| Compilation errors | 0 | PASS |

## Stored Functions

- FN_VALID_SEASON: validates agricultural season codes.
- FN_CROP_NAME: retrieves crop names using crop codes.
- FN_PLOT_CROP_COUNT: calculates production record counts for a plot.

## Stored Procedures

- PR_REGISTER_PLOT: registers agricultural plots.
- PR_ADD_CROP_PRODUCTION: records crop production.
- PR_UPDATE_PLOT_AREA: updates plot area and returns the previous value.

The procedures demonstrate IN, OUT and IN OUT parameters.

## Package Development

PKG_FARMTRACK_REPORTING groups related agricultural
reporting operations into a reusable package.

The package demonstrates:

- Package specification and body.
- Public and private subprograms.
- Explicit cursor processing.
- BULK COLLECT with a batch limit of 500.
- Centralized season validation.
- Predefined and user-defined exception handling.

Bulk processing successfully processed 74,549 crop
production records across 151 batches.

## Analytical Window Functions

| Analysis | SQL window function |
|---|---|
| Crop ranking by season | DENSE_RANK |
| Seasonal production comparison | LAG |
| Cumulative production records | SUM OVER |

| Season | Production records | Highest-ranked crop |
|---|---:|---|
| A | 37,254 | Maize |
| B | 35,249 | Cassava |
| C | 2,046 | Sweet potato |
| **Total** | **74,549** | |

Season A and Season B account for 97.26% of all
production records.

These analyses measure production record frequency,
not physical harvest volume or yield.

## Testing Results

| Test category | Passed | Failed |
|---|---:|---:|
| Function tests | 15 | 0 |
| Procedure tests | 21 | 0 |
| Transaction tests | 9 | 0 |
| Package tests | 9 | 0 |
| **Total** | **54** | **0** |

All 54 planned tests passed, achieving a 100% success rate.

## Transaction Management

The implementation demonstrates COMMIT, ROLLBACK,
and SAVEPOINT to maintain transactional consistency.

Temporary test records were removed after testing.
The original crop production count remained 74,549.

## Final Database Validation

| Verification | Result |
|---|---:|
| Valid PL/SQL objects | 8 |
| Compilation errors | 0 |
| Original database records accounted for | 143,579 |
| Remaining temporary test records | 0 |
| Orphan records | 0 |
| Enabled and validated constraints | 32 |

All six original database table counts matched the
expected Phase IV record counts.

## Phase V Deliverables

- [Detailed PL/SQL documentation](plsql/README.md)
- [Stored functions](plsql/functions/)
- [Stored procedures](plsql/procedures/)
- [Package specification and body](plsql/packages/)
- [Analytical SQL scripts](plsql/analytics/)
- [Testing scripts](tests/)
- [Screenshots and execution logs](screenshots/phase5/)

## Phase V Evidence

| Evidence | Screenshot | Execution log |
|---|---|---|
| Package, cursor and bulk processing | [Screenshot](screenshots/phase5/01_package_cursor_bulk.jpg) | [Output](screenshots/phase5/04_cursor_bulk_output.txt) |
| Window functions | [Screenshot](screenshots/phase5/02_window_functions.jpg) | [Output](screenshots/phase5/05_window_functions_output.txt) |
| Function tests | [Screenshot](screenshots/phase5/03_function_tests.jpg) | [Output](screenshots/phase5/06_function_tests_output.txt) |
| Procedure tests | [Screenshot](screenshots/phase5/04_procedure_tests.jpg) | [Output](screenshots/phase5/07_procedure_tests_output.txt) |
| Transaction tests | [Screenshot](screenshots/phase5/05_transaction_tests.jpg) | [Output](screenshots/phase5/08_transaction_tests_output.txt) |
| Package tests | [Screenshot](screenshots/phase5/06_package_tests.jpg) | [Output](screenshots/phase5/09_package_tests_output.txt) |
| Final validation | [Screenshot](screenshots/phase5/07_final_validation.jpg) | [Output](screenshots/phase5/10_final_validation_output.txt) |

Compilation logs: [Functions](screenshots/phase5/01_functions_output.txt), [Procedures](screenshots/phase5/02_procedures_output.txt), [Package](screenshots/phase5/03_package_output.txt).

## Phase V Conclusion

Phase V successfully implements reusable business
logic and agricultural reporting within the FarmTrack
Oracle database. The implementation passed all planned
tests and final database integrity checks.

Detailed testing limitations are documented in the
Phase V README.


---

# Phase VI - Database Security, Auditing and Performance

**Status: Completed and tested**

**Completion date:** 12 December 2026

[Detailed Phase VI Documentation](docs/phase6/README.md)

## 1. Overview

Phase VI implements database security, DML restrictions,
audit logging, role-based access control, SQL injection
prevention and transaction performance analysis.

## 2. Business Rule

INSERT, UPDATE and DELETE operations are prohibited
Monday through Friday and on configured public holidays.

Weekend operations are permitted unless the date is
a public holiday.

The restrictions apply to all six FarmTrack business tables.

## 3. Holiday Management

The HOLIDAYS table stores public holiday dates and names.

The upcoming month is calculated using TRUNC and ADD_MONTHS,
including transitions between years.

The January 2027 calendar contains:

| Date | Holiday | Access |
| --- | --- | --- |
| 2027-01-01 | New Year Day | DENIED |
| 2027-01-02 | Day after New Year | DENIED |
| 2027-01-04 | Observed holiday | DENIED |

Holiday dates must be maintained and verified regularly.

## 4. Security Functions and Procedures

- FN_FT_EFFECTIVE_DATE: Determines the effective date.
- FN_CHECK_DML_ACCESS: Evaluates weekday and holiday restrictions.
- PR_FT_WRITE_AUDIT: Records DML attempts independently.
- PR_FT_ENFORCE_DML: Enforces the business rule.
- PKG_FT_TEST_CLOCK: Provides administrator-only date simulation.

## 5. Trigger Implementation

| Trigger | Table | Type |
| --- | --- | --- |
| TRG_FT_HOUSEHOLD | HOUSEHOLD | Simple |
| TRG_FT_CROP | CROP | Simple |
| TRG_FT_FERT_SOURCE | FERTILIZER_SOURCE | Simple |
| TRG_FT_PLOT | PLOT | Simple |
| TRG_FT_PLOT_FERT | PLOT_FERTILIZER | Simple |
| TRG_FT_CROP_PROD | CROP_PRODUCTION | Compound |

The simple triggers enforce statement-level security.

The compound trigger combines statement-level enforcement
with row-level counting and statement-level reporting.

All six triggers are enabled.

## 6. Audit Logging

The FARMTRACK_AUDIT_LOG table records:

- Database username
- Actual attempt timestamp
- Effective date
- Table name
- DML operation
- ALLOWED or DENIED result
- Reason for the decision

An autonomous transaction preserves audit records even
when the original transaction is rolled back.

### Final Audit Results

| Database User | Allowed | Denied |
| --- | ---: | ---: |
| ARIELLA_ADMIN | 21 | 10 |
| FT_EMPLOYEE | 1 | 0 |
| Total | 22 | 10 |

Total recorded attempts: 32.

ALLOWED indicates that the security policy permitted
the statement, not necessarily that it was committed.

Statements rejected by Oracle privileges before trigger
execution are not recorded by these custom triggers.

## 7. Role-Based Access Control

| Role | Privileges |
| --- | --- |
| FT_EMPLOYEE_ROLE | SELECT, INSERT, UPDATE, DELETE |
| FT_VIEWER_ROLE | SELECT only |

The employee role has 24 object privileges.
The viewer role has 6 object privileges.

Neither role has access to sensitive audit, holiday
or test-clock administration objects.

### Employee Security Tests

- Read access: PASS
- Weekend INSERT: PASS
- Transaction rollback: PASS
- Restricted holiday access: PASS
- Restricted audit access: PASS
- Restricted test-clock access: PASS

### Viewer Security Tests

- INSERT denied: PASS
- UPDATE denied: PASS
- DELETE denied: PASS

Oracle returned ORA-01031 for unauthorized viewer DML.

## 8. SQL Injection Prevention

Static parameterized SQL treats user input as data
rather than executable SQL syntax.

| Test | Result |
| --- | --- |
| Valid crop search | PASS |
| Malicious input rejected as a search value | PASS |
| Original crop data preserved | PASS |

The malicious search returned zero matching records.
The original crop count remained 75.

## 9. DML and Audit Testing

All 13 automated DML and audit tests passed.

The tests covered:

- Weekday INSERT, UPDATE and DELETE restrictions.
- Weekend DML operations.
- Public holiday restrictions.
- Compound trigger behavior.
- Audit persistence after rollback.
- Temporary record cleanup.

Weekday and holiday scenarios were simulated using
the administrator-only test clock.

The employee weekend test was performed using the
actual FT_EMPLOYEE database account.

## 10. SQL Trace and TKPROF

Two transactions were traced separately:

1. INSERT into HOUSEHOLD.
2. UPDATE of an existing HOUSEHOLD record.

Both transactions were rolled back after verification.

### Main DML Statement Comparison

| Metric | INSERT | UPDATE |
| --- | ---: | ---: |
| Parse calls | 1 | 1 |
| Execute calls | 1 | 1 |
| Fetch calls | 0 | 0 |
| CPU seconds | 0.00 | 0.00 |
| Elapsed seconds | 0.00 | 0.00 |
| Physical disk reads | 0 | 0 |
| Consistent reads | 1 | 2 |
| Current reads | 7 | 7 |
| Rows affected | 1 | 1 |

The UPDATE used an index unique scan on PK_HOUSEHOLD.

The displayed timing precision does not establish
which transaction was faster.

Potential improvements include eliminating redundant
holiday lookups and conducting repeated performance tests.
These improvements were recommendations, not measured
post-optimization results.

## 11. Final Database Validation

| Table | Expected | Actual | Status |
| --- | ---: | ---: | --- |
| HOUSEHOLD | 3717 | 3717 | PASS |
| CROP | 75 | 75 | PASS |
| FERTILIZER_SOURCE | 6 | 6 | PASS |
| PLOT | 32616 | 32616 | PASS |
| CROP_PRODUCTION | 74549 | 74549 | PASS |
| PLOT_FERTILIZER | 32616 | 32616 | PASS |
| Total | 143579 | 143579 | PASS |

Additional validation:

- Enabled triggers: 6
- Invalid objects: 0
- Compilation errors: 0
- Remaining test households: 0
- Remaining test plots: 0
- Remaining test production records: 0
- Unauthorized sensitive grants: 0
- Real date restored: 2026-12-12

## 12. Implementation Files

- [Security and trigger scripts](plsql/triggers/)
- [Audit queries](queries/02_audit_log_queries.sql)
- [DML and audit tests](tests/16_dml_audit_tests.sql)
- [SQL injection tests](tests/17_sql_injection_tests.sql)
- [Final validation](tests/18_phase6_final_validation.sql)

## 13. Performance Evidence

- [INSERT trace script](trace/01_trace_insert.sql)
- [UPDATE trace script](trace/02_trace_update.sql)
- [INSERT TKPROF report](trace/03_tkprof_insert.txt)
- [UPDATE TKPROF report](trace/04_tkprof_update.txt)

## 14. Screenshot Evidence

| No. | Evidence |
| --- | --- |
| 01 | [Weekday and weekend tests](screenshots/phase6/01_weekday_weekend_tests.jpg) |
| 02 | [Holiday and audit tests](screenshots/phase6/02_holiday_audit_tests.jpg) |
| 03 | [Audit trail](screenshots/phase6/03_audit_trail.jpg) |
| 04 | [Trigger verification](screenshots/phase6/04_trigger_verification.jpg) |
| 05 | [Holiday management](screenshots/phase6/05_holiday_management.jpg) |
| 06 | [Employee security](screenshots/phase6/06_employee_security.jpg) |
| 07 | [Viewer security](screenshots/phase6/07_viewer_security.jpg) |
| 08 | [SQL injection prevention](screenshots/phase6/08_sql_injection_prevention.jpg) |
| 09 | [INSERT transaction verification](screenshots/phase6/09_tkprof_insert.jpg) |
| 10 | [UPDATE TKPROF evidence](screenshots/phase6/10_tkprof_update.jpg) |
| 11 | [Final validation](screenshots/phase6/11_final_validation.jpg) |

Screenshot 09 shows the verification SELECT rather
than the main INSERT statistics. The complete TKPROF
report provides the main INSERT performance evidence.

Some screenshots do not display the PDB name.
The corresponding execution logs provide database context.

## 15. Execution Logs

- [All Phase VI execution evidence](screenshots/phase6/)
- [DML and audit test results](screenshots/phase6/09_dml_audit_tests_output.txt)
- [Employee security results](screenshots/phase6/11_employee_security_output.txt)
- [Viewer security results](screenshots/phase6/12_viewer_security_output.txt)
- [SQL injection results](screenshots/phase6/13_sql_injection_output.txt)
- [Final validation results](screenshots/phase6/16_final_validation_output.txt)
- [Holiday correction results](screenshots/phase6/17_holiday_correction_output.txt)

## 16. Final Report

[Download the complete Phase VI PDF report](docs/phase6_report.pdf)

The report includes the eight report questions,
implementation details, test results, performance
comparison, screenshots and personal feedback.

## 17. Conclusion

Phase VI implements database security, business-rule
enforcement, autonomous auditing, role-based access
control and transaction performance analysis.

All original business record counts were preserved,
with zero invalid objects and zero compilation errors.

---


---


---


# Phase VII - Documentation, Innovation and Final Presentation

## 1. Innovation Overview

The Smart Harvest Preservation and Waste Prevention
System extends FarmTrack by monitoring harvested crops,
estimated shelf life and preservation alerts.

The system helps farmers identify produce requiring
attention before its estimated expiry date.

## 2. Tools and Technologies

- Oracle Database 21c Express Edition
- SQL and PL/SQL
- Python 3.14.10
- Streamlit 1.68.0
- OracleDB 26.2.0
- Pandas 3.1.2

Oracle APEX was originally proposed. However, ORDS
account-locking problems prevented successful access.
Streamlit was selected as an alternative and connected
directly to the existing FarmTrack Oracle database.

## 3. Innovation Components

| Component | Purpose |
|---|---|
| HARVEST | Stores harvest records |
| HARVEST_ALERT | Stores preservation alerts |
| fn_harvest_shelf_life | Calculates estimated shelf life |
| pr_register_harvest | Validates and registers harvests |
| vw_harvest_monitor | Displays expiry dates and statuses |
| pr_generate_harvest_alerts | Generates alerts |
| trg_ft_harvest | Enforces DML restrictions |
| trg_ft_harvest_alert | Enforces alert DML restrictions |

## 4. Application Features

- Live Oracle database connection.
- Harvest monitoring dashboard.
- Harvest registration form.
- Estimated expiry date calculation.
- Harvest status classification.
- Preservation alert generation.
- Quantity and status summaries.

## 5. Security Integration

The innovation uses the existing Phase VI security
procedures, triggers and audit mechanism.

The restricted FT_APEX_APP account connects to the
FarmTrack PDB without direct write privileges on
the harvest tables.

Application operations use parameterized PL/SQL
procedure calls. Passwords are supplied through
an environment variable.

Weekday and public holiday restrictions remain
enforced at database level.

## 6. Final Database Verification

| Original Table | Records |
|---|---:|
| HOUSEHOLD | 3,717 |
| CROP | 75 |
| FERTILIZER_SOURCE | 6 |
| PLOT | 32,616 |
| CROP_PRODUCTION | 74,549 |
| PLOT_FERTILIZER | 32,616 |
| Total | 143,579 |

All original table counts remained unchanged.

## 7. Innovation Results

| Harvest Status | Records | Quantity (kg) |
|---|---:|---:|
| Fresh | 1 | 150 |
| Warning | 2 | 210 |
| Critical | 2 | 105 |
| Expired | 1 | 80 |
| Total | 6 | 545 |

| Verification | Result |
|---|---:|
| Preservation alerts | 5 |
| Invalid objects | 0 |
| Compilation errors | 0 |

These results were verified on 12 December 2026.

The six harvest records are demonstration data.
Shelf-life estimates are illustrative assumptions,
not certified food safety recommendations.

## 8. Testing

Database tests verified shelf-life calculations,
invalid storage rejection, negative quantity
rejection and weekday and holiday restrictions.

Repeated alert generation did not produce duplicate
alerts for the same date and status.

The Streamlit dashboard successfully displayed
live Oracle data. End-to-end registration through
the application remains to be verified.

## 9. Data Pipeline

![FarmTrack Data Pipeline](docs/pipeline/data_pipeline.png)

The pipeline summarizes the eight stages of FarmTrack, from survey data collection to final reporting. The revised draw.io diagram is an AI-assisted editable draft. The Streamlit application connects through the restricted `FT_APEX_APP` account, and the six harvest records are demonstration data rather than original survey observations.

The pipeline follows eight stages:

1. Agricultural survey data collection.
2. Data quality assessment and normalization.
3. Oracle database setup.
4. Data cleaning and loading.
5. PL/SQL business logic and analytics.
6. Security, triggers and auditing.
7. Streamlit innovation.
8. Final reports and preservation alerts.

## 10. Challenges and Solutions

| Challenge | Solution |
|---|---|
| Complex survey structure | Normalization and staging tables |
| Repeated crop information | Separate crop production records |
| Different measurement units | Avoided incompatible quantity totals |
| SQLPlus blank-line errors | Enabled SQLBLANKLINES |
| ORDS account-locking problems | Switched to Streamlit |
| Application connection errors | Restricted account and environment variable |
| Security requirements | Reused Phase VI triggers and audit procedures |

## 11. Future Improvements

- Validate shelf-life estimates through research.
- Schedule automatic preservation alerts.
- Introduce SMS and email notifications.
- Add application user authentication.
- Expand supported crop varieties.
- Introduce historical waste reports.
- Improve backup and recovery testing.

## 12. Running the Innovation

Complete the database setup, data loading,
PL/SQL development and security phases first.

Follow the installation and connection instructions
in the detailed innovation documentation.

[Innovation README](innovation/README.md)

## 13. Deliverables

- [Innovation documentation](innovation/README.md)
- [Innovation SQL scripts](innovation/sql/)
- [Streamlit source code](innovation/streamlit/)
- [Innovation screenshots](innovation/screenshots/)
- [Data pipeline](docs/pipeline/data_pipeline.png)
- [Final presentation](docs/presentation/)

## 14. Conclusion

FarmTrack combines relational database design,
agricultural survey data, PL/SQL programming,
analytics and database security.

The Smart Harvest innovation extends the system
with interactive harvest monitoring and preservation
alerts.

Final verification confirmed that all 143,579
original records were preserved, with zero invalid
objects and zero compilation errors.

---

# References (APA)

- Basir, M. S., Buckmaster, D., Raturi, A., & Zhang, Y. (2024). From pen and paper to digital precision: A comprehensive review of on-farm recordkeeping. *Precision Agriculture, 25*, 2643-2682. https://doi.org/10.1007/s11119-024-10172-7

- Farmbrite. (n.d.). *Farm management software for your whole farm*. https://www.farmbrite.com/

- Food and Agriculture Organization of the United Nations. (2025, September 29). *On the International Day of Awareness of Food Loss and Waste, learn how FAO is leveraging data to save food and advance the 2030 Agenda*. https://www.fao.org/statistics/highlights-archive/highlight-detail/on-the-international-day-of-awareness-of-food-loss-and-waste--learn-how-fao-is-leveraging-data-to-save-food-and-advance-the-2030-agenda

- National Institute of Statistics of Rwanda. (2025). *Agriculture Household Survey 2024* [Data set]. NISR Microdata Catalog. https://microdatabk.statistics.gov.rw/catalog/123

- Oracle. (2026). *Oracle Database PL/SQL language reference (19c)*. https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/

- Tummers, J., Kassahun, A., & Tekinerdogan, B. (2019). Obstacles and features of Farm Management Information Systems: A systematic literature review. *Computers and Electronics in Agriculture, 157*, 189-204. https://doi.org/10.1016/j.compag.2018.12.044

- Oracle. (n.d.). *Oracle Database 21c PL/SQL language reference*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

- Oracle. (n.d.). *Oracle Database 21c security guide*. https://docs.oracle.com/en/database/oracle/oracle-database/21/dbseg/

- Oracle. (n.d.). *Oracle Database 21c SQL tuning guide*. https://docs.oracle.com/en/database/oracle/oracle-database/21/tgsql/

- Republic of Rwanda. (2022). Presidential Order of 19 October 2022 concerning public holidays, Article 28.

- INSY 8311. (2026). Phase VI project instructions.


