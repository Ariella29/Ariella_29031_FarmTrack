# FarmTrack – Farming System Database (`Ariella_29031_FarmTrack`)

* **Student Name:** IRIZA NTAGANDA Ariella
* **Student ID:** 29031
* **Course:** INSY 8311 – Database Development with PL/SQL
* **Institution:** Adventist University of Central Africa (AUCA)
* **Instructor:** Eric Maniraguha
* **Domain:** Farming / Agriculture
* **Project Type:** Individual Capstone Project

## Project Overview & Problem Statement
Many farmers struggle to manage farm records, track crop growth, monitor resources, and control expenses, leading to errors, resource wastage, and financial losses. Manual record-keeping makes it difficult to monitor crop production, track harvests, and organize farm operations efficiently.

FarmTrack is a Farming System Database developed using Oracle Database and PL/SQL to improve farm management and agricultural operations. It provides a centralized system to manage farm information, crops, harvests, inventory, clients, client orders, sustainability metrics, and staff or volunteers while reducing post-harvest food waste and supporting better decision-making.

## Objectives
* **Main Objective:** To develop a centralized Farming System Database using Oracle PL/SQL to improve farm management, crop tracking, inventory control, and decision-making.
* **Specific Objectives:**
  1. Manage farm information and staff/volunteer records.
  2. Record crops and monitor harvest production.
  3. Manage farm inventory and available resources.
  4. Maintain client information and manage client orders.
  5. Monitor sustainability indicators related to farming.
  6. Track harvested crops and identify produce approaching expiry to prevent food waste.
  7. Generate useful reports to support farm management and decision-making.

## Data Source
* **Proposed Data Source:** Rwanda National Institute of Statistics (NISR) Microdata Portal (`https://www.microdatabk.statistics.gov.rw/catalog/123`)
* **Details & Verification:** Intended to provide agricultural data for Rwanda to support crop production and harvest-related records. Exact variables, record count, and educational-use licence are subject to verification, and no personally identifiable information of real people is used. Where operational data (such as client orders, staff records, or inventory transactions) is not present in the dataset, clearly identified sample records may be used for testing.

## Phase I – Business Process Documentation
* [Business Process Diagram (BPMN 2.0 PDF)](docs/business_process/business_process_diagram.pdf)
* [Business Process Explanation (PDF)](docs/business_process/business_process_explanation.pdf)

## Innovation: Smart Harvest Preservation and Waste Prevention System
* **Innovation & Tools:** Smart Harvest Preservation and Waste Prevention System built with **Oracle PL/SQL** and **Oracle APEX**.
* **How It Works:**
  1. **Harvest Recording:** Stores harvested crop quantities, harvest dates, and estimated expiry dates in `HARVESTS`.
  2. **Expiry Monitoring:** Uses PL/SQL procedures and date calculations to track the expiry status of harvested crops.
  3. **Automated Alerts:** Uses PL/SQL triggers or `DBMS_SCHEDULER` to detect produce approaching expiry.
  4. **Alert Management:** Stores generated notifications in `HARVEST_ALERTS` (an innovation support table separate from the eight main tables).
  5. **Dashboard:** Uses Oracle APEX to display harvested crops, quantities, expiry dates, and alerts so farm managers can prioritize sales and distribution and reduce post-harvest waste.

## Planned Tables and PL/SQL Features
* **Main Database Tables (8):**
  * `FARMS` – Stores farm details and information.
  * `CROPS` – Stores crop names, types, and related information.
  * `HARVESTS` – Records harvested crops, quantities, and harvest dates.
  * `INVENTORY` – Tracks available farm resources and stock.
  * `CLIENTS` – Stores client information.
  * `CLIENT_ORDER` – Records client orders and purchases.
  * `SUSTAINABILITY_METRICS` – Tracks sustainability indicators related to farming.
  * `STAFF_VOLUNTEERS` – Stores farm staff and volunteer information.
  * *(Plus `HARVEST_ALERTS` to support automated harvest expiry alerts.)*
* **Planned PL/SQL Features:**
  * **Procedures:** Register farms, add crops, record harvests, manage orders, and update inventory.
  * **Functions:** Calculate total harvest quantities, available inventory, and production statistics.
  * **Cursors:** Retrieve and process crop production, harvest, inventory, and client order records.
  * **Triggers:** Automatically detect low inventory and generate harvest expiry alerts.
  * **Packages:** Group related procedures and functions into organized modules.
  * **Exception Handling:** Handle invalid records, missing information, and duplicate entries.
  * **`DBMS_SCHEDULER`:** Schedule automatic checks for harvested crops approaching expiry.

## References (APA)
* Basir, M. S., Buckmaster, D., Raturi, A., & Zhang, Y. (2024). From pen and paper to digital precision: A comprehensive review of on-farm recordkeeping. *Precision Agriculture*, *25*, 2643–2682. https://doi.org/10.1007/s11119-024-10172-7
* Farmbrite. (n.d.). *Farm management software for your whole farm*. https://www.farmbrite.com/
* Food and Agriculture Organization of the United Nations. (2025, September 29). *On the International Day of Awareness of Food Loss and Waste, learn how FAO is leveraging data to save food and advance the 2030 Agenda*. https://www.fao.org/statistics/highlights-archive/highlights-detail/on-the-international-day-of-awareness-of-food-loss-and-waste--learn-how-fao-is-leveraging-data-to-save-food-and-advance-the-2030-agenda
* National Institute of Statistics of Rwanda. (2025). *Agriculture Household Survey 2024* [Data set]. NISR Microdata Catalog. https://microdatabk.statistics.gov.rw/catalog/123
* Oracle. (2026). *Oracle Database PL/SQL language reference (19c)*. https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/
* Tummers, J., Kassahun, A., & Tekinerdogan, B. (2019). Obstacles and features of Farm Management Information Systems: A systematic literature review. *Computers and Electronics in Agriculture*, *157*, 189–204. https://doi.org/10.1016/j.compag.2018.12.044

## Phase II – Logical Database Design and Normalization

### 1. Phase Overview

This phase focuses on transforming the Agriculture Household Survey (AHS) 2024 dataset into a structured relational database for FarmTrack.

The objective is to reduce data redundancy, improve data integrity, establish relationships between entities and prepare the database for physical implementation.

### 2. Dataset Analysis

The original dataset was inspected using Python and pandas.

| Dataset characteristic | Result |
|---|---|
| Data source | National Institute of Statistics of Rwanda (NISR) |
| Survey year | 2024 |
| Total records | 32,616 |
| Total variables | 331 |
| Duplicate full records | 0 |
| Duplicate composite plot keys | 0 |
| Missing primary key values | 0 |
| Original format | Stata (.dta) |

The original dataset remains unchanged.

### 3. Entity Identification

Five core entities were identified for the FarmTrack relational database.

| Entity | Description |
|---|---|
| HOUSEHOLD | Stores unique agricultural household identifiers. |
| PLOT | Stores agricultural plot and season information. |
| CROP | Stores crop classification codes and names. |
| CROP_PRODUCTION | Stores individual crop-production records. |
| PLOT_FERTILIZER | Stores selected inorganic fertilizer-use information. |

### 4. Database Normalization

The selected agricultural data was organized through the following normalization stages:

- **Unnormalized Form (UNF):** Identified repeating crop-entry groups in the original dataset.
- **First Normal Form (1NF):** Converted repeated crop columns into individual crop-entry records.
- **Second Normal Form (2NF):** Removed partial dependencies by separating plot information from crop-production information.
- **Third Normal Form (3NF):** Removed transitive dependencies by separating crop names and codes into an independent CROP reference table.

Actual dataset values were used to demonstrate the normalization process, with household identifiers anonymized to protect respondent confidentiality.

### 5. Entity Relationship Diagram (ERD)

The logical ERD illustrates the five core entities, their attributes, primary keys, foreign keys and relationships.

![FarmTrack Logical ERD (3NF)](docs/design/ERD.drawio.png)

#### Entity Relationships

| Parent entity | Child entity | Cardinality |
|---|---|---|
| HOUSEHOLD | PLOT | One-to-many |
| PLOT | CROP_PRODUCTION | One-to-zero-or-many |
| CROP | CROP_PRODUCTION | One-to-zero-or-many |
| PLOT | PLOT_FERTILIZER | One-to-zero-or-one (proposed) |

### 6. Database Integrity

The logical database design incorporates:

- Primary key constraints.
- Foreign key constraints.
- Composite primary keys.
- Unique constraints.
- Entity integrity.
- Referential integrity.
- Domain validation rules.
- Missing-value handling rules.

The combination of HouseholdID, Season and PlotNumber was verified as a suitable composite primary key for the PLOT table.

### 7. Data Quality Assessment

The dataset inspection identified several issues requiring careful handling during data transformation:

- Missing values in conditional survey questions.
- Repeated crop-production columns.
- Repeated agricultural input fields.
- Different numeric and text representations.
- Duplicate categorical value-label descriptions.
- Survey-specific response codes.

Appropriate cleaning and transformation rules were documented to preserve the accuracy and integrity of the original agricultural information.

### 8. Phase II Deliverables

| Deliverable | Description |
|---|---|
| [Entity Relationship Diagram](docs/design/ERD.drawio.png) | Visual representation of the logical database design. |
| [Normalization Report](docs/design/normalization.md) | Documentation of UNF, 1NF, 2NF and 3NF. |
| [Data Dictionary](docs/design/data_dictionary.md) | Definitions of entities, attributes, keys and logical data types. |
| [Field Mapping](docs/design/field_mapping.md) | Mapping of original survey variables to database attributes. |
| [Data Quality Report](docs/design/data_quality_report.md) | Dataset inspection findings and validation requirements. |
| [Normalization Samples](docs/design/normalization_samples.txt) | Supporting normalization examples and documentation. |
| [Dataset Card](data/dataset_card.md) | Information about the original agricultural dataset. |

### 9. Tools and Technologies Used

- Python
- Pandas
- Visual Studio Code
- Draw.io (Diagrams.net)
- Markdown
- Git
- GitHub

### 10. Phase II Outcome

The core logical database design has been developed and documented. The selected household, plot and crop-production relations have been organized into Third Normal Form (3NF), providing a foundation for physical database implementation.

Additional agricultural variables remain preserved in the original dataset and documented for future extensions.

---

## Phase III — Database (PDB) Creation

### 1. Student Information

| Information | Details |
|---|---|
| Student Name | IRIZA NTAGANDA Ariella |
| Student ID | 29031 |
| Group | B |
| Course | INSY 8311 |
| Lecturer | Eric Maniraguha |
| Project Name | FarmTrack – Farming System Database |
| Database Platform | Oracle Database 21c Express Edition |
| Completion Date | 10 December 2026 |

### 2. Phase III Overview

This phase focuses on the creation and configuration of the Oracle Pluggable Database (PDB) for the FarmTrack project. It establishes the database environment required for implementing the relational database designed in Phase II.

The database was configured locally using Oracle Database 21c Express Edition, SQL*Plus, Visual Studio Code and Oracle Enterprise Manager Database Express.

### 3. Objectives

- Create and configure a dedicated pluggable database.
- Configure the database administrator account and privileges.
- Create data, index and temporary tablespaces.
- Configure administrator storage quotas.
- Enable archive logging at the container database level.
- Configure Oracle Enterprise Manager Express.
- Verify the complete database configuration.

### 4. Database Configuration

| Parameter | Configuration |
|---|---|
| Container Database | XE |
| Pluggable Database | b_29031_ariella_farmtrack_db |
| PDB Open Mode | READ WRITE |
| Saved State | OPEN |
| Administrator | ariella_admin |
| Administrator Role | DBA |
| Default Tablespace | farmtrack_data |
| Temporary Tablespace | farmtrack_temp |
| Archive Logging | ARCHIVELOG |
| HTTPS Port | 5531 |
| Enterprise Manager URL | https://localhost:5531/em |

### 5. Tablespace Configuration

| Tablespace | Type | Initial Size | Autoextend | Increment | Maximum Size |
|---|---|---|---|---|---|
| farmtrack_data | Permanent | 100 MB | ON | 10 MB | 1 GB |
| farmtrack_idx | Permanent | 50 MB | ON | 10 MB | 500 MB |
| farmtrack_temp | Temporary | 50 MB | ON | 10 MB | 500 MB |

The administrator was assigned unlimited quotas on the data and index tablespaces.

### 6. Implementation Tasks

#### Task 1 — Pluggable Database Creation

The FarmTrack PDB was created using the required naming convention, opened in READ WRITE mode and configured to preserve its open state after database restarts.

#### Task 2 — Administrator Configuration

The administrator account, ariella_admin, was configured with the DBA role inside the FarmTrack PDB. A successful connection using the administrator account was established and verified.

#### Task 3 — Tablespace Configuration

Three dedicated tablespaces were created for data storage, indexes and temporary operations. Initial sizes, automatic extension increments, maximum sizes and administrator quotas were configured according to the project requirements.

#### Task 4 — Archive Logging

The Oracle container database was initially operating in NOARCHIVELOG mode. ARCHIVELOG mode was successfully enabled on the local Oracle installation.

Archive logging is configured at the CDB level because all pluggable databases share the container database's redo logs. Therefore, ARCHIVELOG mode cannot be enabled independently for an individual PDB.

A local Fast Recovery Area with a maximum size of 5 GB was configured to support archived redo log storage.

#### Task 5 — Oracle Enterprise Manager Express

HTTPS port 5531 was configured using the last two digits of the student ID, 29031.

Oracle Enterprise Manager Database Express was accessed through:

https://localhost:5531/em

The FarmTrack database dashboard and tablespaces were accessed successfully.

#### Task 6 — Final Verification

SQL verification queries confirmed the PDB open mode, saved state, administrator account, DBA privileges, tablespace sizes, automatic extension settings, maximum sizes, storage quotas, archive logging mode and HTTPS port.

The final verification was successfully completed on 10 December 2026 at 16:04:55.

### 7. SQL Setup Scripts

| Script | Purpose |
|---|---|
| 01_create_pdb.sql | Creates the FarmTrack PDB and saves its open state. |
| 02_create_user.sql | Grants and verifies administrator privileges. |
| 03_tablespaces.sql | Creates tablespaces, assigns storage quotas and configures HTTPS access. |
| 04_archive_log.sql | Configures archive logging at the CDB level. |
| 05_verify.sql | Performs final verification of the database configuration. |

The scripts are located in the database/setup directory.

The creation scripts are intended for initial database setup and should not be rerun against an already configured database without appropriate preparation. Local Oracle file paths may require adjustment on another installation.

Administrator passwords are not published in the repository.

### 8. Screenshot Evidence

| Figure | Filename | Caption and Description |
|---|---|---|
| 1 | 01_pdb_creation.jpg | Successful creation and verification of the FarmTrack pluggable database. |
| 2 | 02_admin_privileges.jpg | Successful granting and verification of DBA privileges to the FarmTrack administrator. |
| 3 | 03_admin_connection.jpg | Successful connection to the FarmTrack PDB using the administrator account. |
| 4 | 04_tablespaces.jpg | Creation and verification of the data, index and temporary tablespaces. |
| 5 | 05_admin_configuration.jpg | Verification of administrator tablespace assignments and storage quotas. |
| 6 | 06_archive_before.jpg | Verification of the initial NOARCHIVELOG database mode. |
| 7 | 07_archive_after.jpg | Successful activation and verification of ARCHIVELOG mode. |
| 8 | 08_https_configuration.jpg | Verification of HTTPS port 5531 for the FarmTrack PDB. |
| 9 | 09_em_login.jpg | Evidence of access to Oracle Enterprise Manager Express. |
| 10 | 10_em_dashboard.jpg | Oracle Enterprise Manager dashboard for the FarmTrack database. |
| 11 | 11_em_tablespaces.jpg | Verification of FarmTrack tablespaces using Enterprise Manager Express. |
| 12 | 12_final_verification_part1.jpg | Final SQL verification evidence, part one. |
| 13 | 13_final_verification_part2.jpg | Final SQL verification evidence, part two. |

### 9. Final Verification Results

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

### 10. Conclusion

Phase III successfully established the Oracle database infrastructure for the FarmTrack Farming System Database. The pluggable database, administrator account, dedicated tablespaces, archive logging and management interface were configured and verified.

The database environment is ready for the subsequent implementation of the FarmTrack relational database schema.

### Phase III Deliverable Links

| Deliverable | Link |
|---|---|
| PDB Creation | [01_create_pdb.sql](database/setup/01_create_pdb.sql) |
| Administrator Configuration | [02_create_user.sql](database/setup/02_create_user.sql) |
| Tablespace Configuration | [03_tablespaces.sql](database/setup/03_tablespaces.sql) |
| Archive Logging | [04_archive_log.sql](database/setup/04_archive_log.sql) |
| Final Verification | [05_verify.sql](database/setup/05_verify.sql) |
| Screenshot Evidence | [View all 13 screenshots](screenshots/phase3/) |
| Detailed Documentation | [Phase III README](docs/phase3/README.md) |

