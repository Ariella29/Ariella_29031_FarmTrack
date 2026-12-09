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

**Phase II Status:** Core logical design completed and uploaded to GitHub.

**Remaining refinements:** Fertilizer response validation and normalization sample verification.
