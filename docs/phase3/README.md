# Phase III — Database (PDB) Creation

## 1. Student Information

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

## 2. Phase III Overview

This phase focuses on the creation and configuration of the Oracle Pluggable Database (PDB) for the FarmTrack project. It establishes the database environment required for implementing the relational database designed in Phase II.

The database was configured locally using Oracle Database 21c Express Edition, SQL*Plus, Visual Studio Code and Oracle Enterprise Manager Database Express.

## 3. Objectives

- Create and configure a dedicated pluggable database.
- Configure the database administrator account and privileges.
- Create data, index and temporary tablespaces.
- Configure administrator storage quotas.
- Enable archive logging at the container database level.
- Configure Oracle Enterprise Manager Express.
- Verify the complete database configuration.

## 4. Database Configuration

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

## 5. Tablespace Configuration

| Tablespace | Type | Initial Size | Autoextend | Increment | Maximum Size |
|---|---|---|---|---|---|
| farmtrack_data | Permanent | 100 MB | ON | 10 MB | 1 GB |
| farmtrack_idx | Permanent | 50 MB | ON | 10 MB | 500 MB |
| farmtrack_temp | Temporary | 50 MB | ON | 10 MB | 500 MB |

The administrator was assigned unlimited quotas on the data and index tablespaces.

## 6. Implementation Tasks

### Task 1 — Pluggable Database Creation

The FarmTrack PDB was created using the required naming convention, opened in READ WRITE mode and configured to preserve its open state after database restarts.

### Task 2 — Administrator Configuration

The administrator account, ariella_admin, was configured with the DBA role inside the FarmTrack PDB. A successful connection using the administrator account was established and verified.

### Task 3 — Tablespace Configuration

Three dedicated tablespaces were created for data storage, indexes and temporary operations. Initial sizes, automatic extension increments, maximum sizes and administrator quotas were configured according to the project requirements.

### Task 4 — Archive Logging

The Oracle container database was initially operating in NOARCHIVELOG mode. ARCHIVELOG mode was successfully enabled on the local Oracle installation.

Archive logging is configured at the CDB level because all pluggable databases share the container database's redo logs. Therefore, ARCHIVELOG mode cannot be enabled independently for an individual PDB.

A local Fast Recovery Area with a maximum size of 5 GB was configured to support archived redo log storage.

### Task 5 — Oracle Enterprise Manager Express

HTTPS port 5531 was configured using the last two digits of the student ID, 29031.

Oracle Enterprise Manager Database Express was accessed through:

https://localhost:5531/em

The FarmTrack database dashboard and tablespaces were accessed successfully.

### Task 6 — Final Verification

SQL verification queries confirmed the PDB open mode, saved state, administrator account, DBA privileges, tablespace sizes, automatic extension settings, maximum sizes, storage quotas, archive logging mode and HTTPS port.

The final verification was successfully completed on 10 December 2026 at 16:04:55.

## 7. SQL Setup Scripts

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

## 8. Screenshot Evidence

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

## 9. Final Verification Results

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

## 10. Conclusion

Phase III successfully established the Oracle database infrastructure for the FarmTrack Farming System Database. The pluggable database, administrator account, dedicated tablespaces, archive logging and management interface were configured and verified.

The database environment is ready for the subsequent implementation of the FarmTrack relational database schema.