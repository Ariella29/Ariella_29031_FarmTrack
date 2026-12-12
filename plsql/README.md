# Phase V – PL/SQL Development

## Student Information

| Information | Details |
|---|---|
| Student Name | IRIZA NTAGANDA Ariella |
| Student ID | 29031 |
| Group | B |
| Course | INSY 8311 – Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| Project | FarmTrack – Farming System Database |
| Institution | Adventist University of Central Africa |
| Oracle PDB | B_29031_ARIELLA_FARMTRACK_DB |
| Database Administrator | ARIELLA_ADMIN |

## 1. Phase Overview

Phase V focuses on implementing the business logic of the FarmTrack Farming System Database using Oracle PL/SQL.

The implementation builds upon the six permanent relational tables created and populated during Phase IV.

| Existing Table | Records |
|---|---:|
| HOUSEHOLD | 3,717 |
| CROP | 75 |
| FERTILIZER_SOURCE | 6 |
| PLOT | 32,616 |
| CROP_PRODUCTION | 74,549 |
| PLOT_FERTILIZER | 32,616 |
| **Total** | **143,579** |

The database contains 32 enabled and validated constraints, 13 valid indexes and three valid reporting views.

Phase V introduces stored procedures, functions, packages, explicit cursors, bulk processing, window functions, exception handling and transaction management.

The existing agricultural data will be preserved throughout implementation and testing.

## 2. Objectives

- Implement reusable agricultural business operations using stored procedures.

- Develop calculation, validation and lookup functions.

- Organize related reporting operations into a PL/SQL package.

- Demonstrate explicit cursors and bulk processing.

- Analyze agricultural records using SQL window functions.

- Implement meaningful exception handling.

- Maintain transaction consistency.

- Test normal, boundary and invalid inputs.

- Verify successful compilation of all PL/SQL objects.

---

## 3. Design Questions and Answers

### Question 1: Which business problem does each of your procedures and functions solve, and why should that logic live in the database rather than in the application?

FarmTrack requires reliable agricultural record management and reusable business logic.

The following procedures and functions will be implemented.

#### Stored Procedures

| Procedure | Business Problem | Parameter Modes |
|---|---|---|
| PR_REGISTER_PLOT | Registers a new agricultural plot for an existing household while validating season, plot number and area. | IN, OUT |
| PR_ADD_CROP_PRODUCTION | Records a crop production entry for an existing plot and returns its generated production identifier. | IN, OUT |
| PR_UPDATE_PLOT_AREA | Updates the recorded area of an existing agricultural plot and returns its previous area through an IN OUT parameter. | IN, IN OUT |

#### Stored Functions

| Function | Function Type | Business Problem |
|---|---|---|
| FN_PLOT_CROP_COUNT | Calculation | Calculates the number of crop production entries associated with a particular agricultural plot. |
| FN_VALID_SEASON | Validation | Determines whether an agricultural season code is valid. |
| FN_CROP_NAME | Lookup | Retrieves the official crop name associated with a crop classification code. |

The calculation function will be used in agricultural plot reports.

The validation function will be called by procedures and can also be used in SQL queries.

The lookup function will support agricultural reporting and crop classification verification.

#### Why Implement Business Logic in the Database?

Implementing business logic inside Oracle provides centralized validation and consistent processing regardless of the application accessing the database.

It also reduces duplication of business rules across applications, improves maintainability and allows database constraints and transaction management to work together with PL/SQL operations.

For example, an agricultural plot must satisfy the same validation rules whether it is registered through SQL*Plus or a future Oracle APEX application.

### Question 2: How will your code keep working if the data type or size of a column changes later?

The implementation will use Oracle PL/SQL anchored data types, particularly the %TYPE and %ROWTYPE attributes.

The %TYPE attribute allows parameters and variables to inherit the data type of an existing database column.

Examples include:

- PLOT.HouseholdID%TYPE

- PLOT.Season%TYPE

- PLOT.PlotNumber%TYPE

- PLOT.PlotArea%TYPE

- CROP.CropCode%TYPE

- CROP.CropName%TYPE

- CROP_PRODUCTION.ProductionID%TYPE

The %ROWTYPE attribute will be used for records that represent complete database rows or cursor results.

For example, a variable declared using PLOT%ROWTYPE can store the attributes of an agricultural plot.

These attributes reduce unnecessary hardcoded data type declarations and improve compatibility when database column definitions change.

Dependent PL/SQL objects may require recompilation after schema changes. Anchored declarations help them adapt to compatible changes without manually rewriting every declaration.

### Question 3: Which values in your code might change in the future, and how will you avoid writing them directly into the code?

Several agricultural business values may change as FarmTrack develops.

| Potentially Changing Value | Management Strategy |
|---|---|
| Crop classification codes and names | Retrieve values from the CROP reference table. |
| Fertilizer source codes and descriptions | Retrieve values from the FERTILIZER_SOURCE reference table. |
| Agricultural household identifiers | Retrieve and validate values using HOUSEHOLD. |
| Plot identifiers | Receive values through procedure parameters. |
| Agricultural plot areas | Receive values through procedure parameters. |
| Agricultural season codes | Centralize validation using FN_VALID_SEASON and named constants. |
| Crop entry boundaries | Use named constants consistent with existing database constraints. |
| Report filtering values | Receive values through parameters. |
| Bulk processing batch size | Use a named package constant. |

Crop names and household identifiers will not be hardcoded into production business logic.

The existing database permits season codes 1, 2 and 3, representing Seasons A, B and C.

Crop entry numbers must remain between 1 and 7, according to the current Phase IV database constraints.

Named constants will represent fixed business-rule boundaries. If these rules change, the database constraints and corresponding PL/SQL validation rules must be updated consistently.

Test scripts may use explicitly identified temporary test values to demonstrate expected behavior.

### Question 4: Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

FarmTrack will use predefined Oracle exceptions, named exceptions associated with Oracle error codes and user-defined business exceptions.

#### Procedure Exception Handling

| Procedure | Possible Error | User-Friendly Message |
|---|---|---|
| PR_REGISTER_PLOT | DUP_VAL_ON_INDEX | The agricultural plot already exists. |
| PR_REGISTER_PLOT | Missing parent household | The specified agricultural household does not exist. |
| PR_REGISTER_PLOT | Invalid season | The agricultural season must be 1, 2 or 3. |
| PR_REGISTER_PLOT | Invalid plot number or area | Enter a positive plot number and a nonnegative plot area. |
| PR_ADD_CROP_PRODUCTION | DUP_VAL_ON_INDEX | This crop entry already exists for the selected plot. |
| PR_ADD_CROP_PRODUCTION | Missing plot or crop classification | The specified plot or crop classification does not exist. |
| PR_ADD_CROP_PRODUCTION | Invalid crop entry number | The crop entry number must be between 1 and 7. |
| PR_ADD_CROP_PRODUCTION | Invalid harvest quantity | Harvest quantity cannot be negative. |
| PR_ADD_CROP_PRODUCTION | Invalid sowing period | The sowing period must satisfy the current database rules. |
| PR_UPDATE_PLOT_AREA | NO_DATA_FOUND | The specified agricultural plot does not exist. |
| PR_UPDATE_PLOT_AREA | Invalid area | Plot area cannot be negative or NULL. |

#### Function Exception Handling

| Function | Possible Error | Handling Strategy |
|---|---|---|
| FN_PLOT_CROP_COUNT | Missing agricultural plot | Return a meaningful application error. |
| FN_PLOT_CROP_COUNT | Invalid plot identification parameters | Reject the invalid input. |
| FN_VALID_SEASON | Invalid or NULL season code | Return 0 to indicate invalid input. |
| FN_VALID_SEASON | Unexpected processing error | Propagate an understandable application error. |
| FN_CROP_NAME | NO_DATA_FOUND | Report that the specified crop classification does not exist. |
| FN_CROP_NAME | Invalid crop code | Reject the invalid input. |

The implementation will use RAISE_APPLICATION_ERROR with error numbers in the Oracle application error range of -20000 to -20999.

Unexpected errors will not be silently ignored. They will be propagated or reported with useful diagnostic information.

Database constraints will remain the final enforcement mechanism for relational integrity.

### Question 5: Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

COMMIT operations will be controlled by the calling program rather than being embedded inside the reusable business procedures.

Registering an agricultural plot and recording its crop production information may form part of a single business transaction.

If a plot is registered successfully but its crop production entry fails, the calling program must be able to roll back the complete operation.

An automatic COMMIT inside PR_REGISTER_PLOT would prevent the calling program from undoing the newly registered plot as part of the same transaction.

The following transaction mechanisms will be demonstrated:

| Transaction Mechanism | Purpose |
|---|---|
| COMMIT | Permanently saves a successful transaction. |
| ROLLBACK | Reverses uncommitted changes after a failed transaction. |
| SAVEPOINT | Creates an intermediate transaction recovery point. |
| ROLLBACK TO SAVEPOINT | Reverses changes made after a specified recovery point. |

Functions used for calculations, validation and lookups will not modify data or commit transactions.

The reporting package will also avoid unnecessary transaction control because its operations are read-only.

Transaction tests will use isolated temporary records. Any committed test records will be removed through a controlled cleanup transaction.

### Question 6: What does each window-function result tell you about your business, and what decision could someone make from it?

Three agricultural analyses will be implemented using Oracle SQL window functions.

#### Analysis 1 – Crop Popularity Ranking

**Window function:** DENSE_RANK()

**Business question:** Which crops have the highest number of recorded production entries within each agricultural season?

The analysis will group production records by crop and season and rank crops according to their production record counts.

**Business value:** Agricultural managers can identify commonly recorded crops and prioritize relevant agricultural training, seed distribution and production support.

#### Analysis 2 – Seasonal Production Comparison

**Window function:** LAG()

**Business question:** How does the number of recorded crop production entries differ between consecutive agricultural season codes?

The analysis will calculate production record counts for each season and compare each season with the preceding season.

**Business value:** Agricultural managers can identify differences in recorded agricultural activity between seasons and plan resource allocation accordingly.

Because the dataset represents a single survey year, the comparison will not be interpreted as a multi-year growth trend.

#### Analysis 3 – Cumulative Agricultural Production Records

**Window function:** SUM() OVER()

**Business question:** How do recorded crop production entries accumulate across agricultural seasons?

The analysis will calculate a cumulative total of crop production record counts in season order.

**Business value:** Agricultural managers can understand the contribution of each season to the overall recorded agricultural activity.

The cumulative total will be reconciled with the number of production records in the database.

#### Measurement Limitation

Harvest quantities in the source dataset use different measurement units.

The permanent CROP_PRODUCTION table does not currently retain the harvest measurement unit.

Therefore, these analyses will use production record counts instead of adding incompatible harvest quantities.

The results describe the loaded survey records rather than weighted national agricultural estimates.

### Question 7: How will you prove that every object you created compiled without errors?

Every procedure, function, package specification and package body will be checked after creation.

The following Oracle verification mechanisms will be used:

| Verification Mechanism | Purpose |
|---|---|
| SHOW ERRORS | Displays compilation errors for a PL/SQL object. |
| USER_ERRORS | Identifies stored compilation errors and their line numbers. |
| USER_OBJECTS | Verifies the compilation status of stored database objects. |
| USER_PROCEDURES | Verifies the existence of stored procedures and package subprograms. |
| SHOW USER | Confirms the connected database user. |
| SHOW CON_NAME | Confirms the active pluggable database. |

The expected compilation result is that all newly created PL/SQL objects have VALID status and no compilation errors.

Execution logs and selected screenshots will provide evidence of compilation and testing inside B_29031_ARIELLA_FARMTRACK_DB.

Compilation alone does not prove that business logic is correct. Functional tests will also be performed for every implemented subprogram.

### Question 8: What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?

FarmTrack will use consistent and descriptive naming conventions throughout its PL/SQL implementation.

| Object or Identifier | Convention | Example |
|---|---|---|
| Stored Procedure | PR_ | PR_REGISTER_PLOT |
| Stored Function | FN_ | FN_CROP_NAME |
| Package | PKG_ | PKG_FARMTRACK_REPORTING |
| Explicit Cursor | CUR_ | CUR_SEASON_CROPS |
| Exception | E_ | E_INVALID_SEASON |
| Parameter | P_ | P_HOUSEHOLD_ID |
| Local Variable | V_ | V_CROP_COUNT |
| Constant | C_ | C_BATCH_SIZE |
| Record | R_ | R_PLOT |
| Collection Type | T_ | T_CROP_LIST |
| Collection Variable | L_ | L_CROPS |

Script filenames will be numbered according to their required execution order.

Every SQL script will begin with a comment header containing the student name, student ID, group and project name.

Consistent naming conventions improve readability, simplify debugging and make it easier to distinguish database objects, parameters, variables and exceptions.

---

## 4. Planned Package Design

### Package Name

PKG_FARMTRACK_REPORTING

### Package Purpose

The package will organize related agricultural reporting operations into a reusable PL/SQL module.

### Public Subprograms

| Subprogram | Purpose |
|---|---|
| PR_SEASON_CROP_REPORT | Uses an explicit cursor to display crop production record counts for a selected agricultural season. |
| PR_BULK_CROP_REPORT | Uses BULK COLLECT to retrieve and process agricultural crop reporting records in batches. |

### Private Subprogram

| Subprogram | Purpose |
|---|---|
| PR_VALIDATE_REPORT_SEASON | Validates the season parameter before package reporting operations are executed. |

The private validation procedure will be declared inside the package body and will not be exposed through the package specification.

This approach demonstrates encapsulation and avoids duplicating validation logic across related reporting operations.

---

## 5. Explicit Cursor and Bulk Processing Strategy

FarmTrack contains 74,549 crop production records.

An explicit cursor will be used to demonstrate controlled processing of agricultural reporting rows.

The cursor will be opened, fetched and closed explicitly.

BULK COLLECT will demonstrate retrieving multiple reporting rows in a single fetch operation.

A named batch-size constant and the LIMIT clause will be used to control the amount of data retrieved per batch.

Bulk processing can reduce communication overhead between the SQL and PL/SQL engines when processing many records.

Actual execution-time improvements will not be claimed unless supported by measured performance results.

---

## 6. Testing Strategy

The testing process will address all five testing questions provided in the Phase V instructions.

### Testing Question 1: Which normal inputs should succeed, and do they?

Normal tests will use valid household identifiers, valid season codes, valid plot numbers, existing crop classifications and nonnegative agricultural quantities.

The expected result is successful execution and correct returned values.

Actual results will be recorded after the scripts have been executed.

### Testing Question 2: Which edge cases sit on the boundaries of your business rules, and how does your code behave there?

Boundary tests will include:

- Season codes 1 and 3.

- Crop entry numbers 1 and 7.

- Zero plot area, which is permitted by the existing database constraint.

- Zero harvest quantity.

- NULL harvest quantity, where permitted by the database.

- An existing plot without crop production entries.

- Reporting operations with no matching records.

The expected behavior will follow the existing database constraints and documented business rules.

### Testing Question 3: Which invalid inputs must be rejected, and what error does each one raise?

Invalid tests will include:

- Nonexistent agricultural household identifiers.

- Duplicate agricultural plot records.

- Invalid season codes.

- Negative or NULL plot areas.

- Invalid crop entry numbers.

- Nonexistent crop classification codes.

- Duplicate crop production entries.

- Negative harvest quantities.

- Nonexistent agricultural plots.

The tests will verify that invalid operations produce meaningful error messages or documented validation return values.

### Testing Question 4: How will you record each test so that a reader can compare the expected result with the actual result?

Every test will have an identifiable test number, a description, input values, an expected result, an actual result and a final PASS or FAIL status.

The general test result format will be:

| Test ID | Subprogram | Input Category | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|
| T01 | Procedure or function name | Normal, edge or invalid | Expected behavior | Recorded after execution | Pending |

SQL*Plus SPOOL will be used to preserve detailed execution output.

Screenshots will provide additional evidence of testing inside the correct Oracle pluggable database.

### Testing Question 5: How can you prove that a transaction which fails part-way leaves your data unchanged?

A controlled transaction will be created using temporary agricultural records.

The test will:

1. Record the initial database state.

2. Create a SAVEPOINT.

3. Perform a valid agricultural operation.

4. Attempt a second operation using invalid input.

5. Catch the expected exception.

6. Roll back the transaction to the SAVEPOINT.

7. Query the affected tables to verify that the temporary changes were reversed.

8. Compare the final database state with the initial state.

A separate successful transaction will demonstrate COMMIT, followed by controlled cleanup of committed test records.

The final permanent table counts will be compared with the original Phase IV record counts.

---

## 7. Planned Deliverables

| Directory or File | Purpose |
|---|---|
| plsql/README.md | Design questions and implementation documentation. |
| plsql/procedures/ | Three numbered stored procedure scripts. |
| plsql/functions/ | Three numbered stored function scripts. |
| plsql/packages/ | Package specification and package body scripts. |
| plsql/analytics/ | Three window-function analysis scripts. |
| tests/ | Compilation, functional and transaction testing scripts and recorded results. |
| screenshots/ | Database execution evidence showing the FarmTrack PDB. |

## 8. Implementation Status

This document establishes the design decisions before PL/SQL implementation.

The procedures, functions, package, analytical queries and test scripts will be implemented according to these decisions.

Compilation results, functional test outcomes, transaction verification and analytical findings will be documented after actual execution.

The Phase IV database structure and original agricultural records will be preserved throughout the implementation.

---

## Final Implementation and Testing Results

Implementation and testing date: 12 December 2026.

### 1. PL/SQL Implementation Status

All eight PL/SQL database objects compiled successfully.

| Object | Type | Status |
|---|---|---|
| FN_VALID_SEASON | Function | VALID |
| FN_CROP_NAME | Function | VALID |
| FN_PLOT_CROP_COUNT | Function | VALID |
| PR_REGISTER_PLOT | Procedure | VALID |
| PR_ADD_CROP_PRODUCTION | Procedure | VALID |
| PR_UPDATE_PLOT_AREA | Procedure | VALID |
| PKG_FARMTRACK_REPORTING | Package specification | VALID |
| PKG_FARMTRACK_REPORTING | Package body | VALID |

Total compilation errors: 0.

The implementation demonstrates reusable PL/SQL functions,
stored procedures, IN, OUT and IN OUT parameters, anchored
data types, named constants, package encapsulation, explicit
cursors, BULK COLLECT and exception handling.

### 2. Functional and Exception Testing Results

| Test category | Passed | Failed | Total |
|---|---:|---:|---:|
| Function testing | 15 | 0 | 15 |
| Procedure testing | 21 | 0 | 21 |
| Transaction testing | 9 | 0 | 9 |
| Package testing | 9 | 0 | 9 |
| **Total** | **54** | **0** | **54** |

Test success rate: 100%.

Normal, boundary and invalid inputs were tested.
Expected application error codes were compared with
actual Oracle error codes.

Temporary test records were isolated from the original
agricultural survey records and removed after testing.

### 3. Explicit Cursor and Bulk Processing Results

The explicit cursor report successfully processed
crop records grouped by crop type and season.

Season B contained 68 distinct recorded crop types
and 35,249 production records.

Season C contained 32 distinct recorded crop types
and 2,046 production records.

The BULK COLLECT implementation uses a maximum
batch size of 500 records.

| Season | Expected records | Actual records | Batches |
|---|---:|---:|---:|
| A | 37,254 | 37,254 | 75 |
| B | 35,249 | 35,249 | 71 |
| C | 2,046 | 2,046 | 5 |
| **Total** | **74,549** | **74,549** | **151** |

All bulk processing counts matched independent SQL counts.

BULK COLLECT reduces repeated SQL-to-PL/SQL context
switching. The LIMIT clause controls the number of
records fetched into memory at one time.

No measured execution-time improvement is claimed.

### 4. Window Function Analysis Results

#### 4.1 Crop Ranking using DENSE_RANK

The analysis returned the five highest crop ranks
for each agricultural season, producing 15 rows.

| Season | Highest-ranked crop | Production records |
|---|---|---:|
| A | Maize | 6,582 |
| B | Cassava | 4,541 |
| C | Sweet potato | 731 |

This analysis identifies the most frequently recorded
crops within each agricultural season.

#### 4.2 Seasonal Comparison using LAG

| Season | Records | Previous records | Difference | Change |
|---|---:|---:|---:|---:|
| A | 37,254 | N/A | N/A | N/A |
| B | 35,249 | 37,254 | -2,005 | -5.38% |
| C | 2,046 | 35,249 | -33,203 | -94.20% |

The LAG function compares each season with the
previous season in the defined seasonal order.

#### 4.3 Cumulative Analysis using SUM OVER

| Season | Records | Cumulative records | Cumulative percentage |
|---|---:|---:|---:|
| A | 37,254 | 37,254 | 49.97% |
| B | 35,249 | 72,503 | 97.26% |
| C | 2,046 | 74,549 | 100.00% |

Season A and Season B account for 97.26 percent
of all crop production records.

These analyses measure production record frequency,
not physical harvest volume or agricultural yield.
Harvest quantities with incompatible measurement
units are not aggregated.

### 5. Transaction Management Results

All nine transaction tests passed.

The SAVEPOINT test demonstrated that a successful
plot registration could be reversed when a subsequent
crop production operation failed.

ROLLBACK TO SAVEPOINT removed the new plot while
retaining the household created before the savepoint.

A full ROLLBACK removed the remaining uncommitted
test household.

The successful COMMIT test demonstrated that committed
plot and crop production records survived a subsequent
ROLLBACK.

Committed test records were then deleted and the
cleanup transaction was committed.

Original crop production count: 74,549.
Final crop production count: 74,549.

Transaction control is managed by the calling
transaction rather than by individual business
procedures, allowing related operations to be
treated as one logical unit of work.

### 6. Final Database Integrity Verification

| Table | Expected records | Actual records | Status |
|---|---:|---:|---|
| HOUSEHOLD | 3,717 | 3,717 | PASS |
| CROP | 75 | 75 | PASS |
| FERTILIZER_SOURCE | 6 | 6 | PASS |
| PLOT | 32,616 | 32,616 | PASS |
| CROP_PRODUCTION | 74,549 | 74,549 | PASS |
| PLOT_FERTILIZER | 32,616 | 32,616 | PASS |
| **Total** | **143,579** | **143,579** | **PASS** |

Additional verification:

- Valid PL/SQL objects: 8.
- Compilation errors: 0.
- Remaining temporary test households: 0.
- Remaining temporary test plots: 0.
- Remaining temporary crop production records: 0.
- Orphan plots: 0.
- Orphan crop production plot references: 0.
- Orphan crop code references: 0.
- Orphan fertilizer plot references: 0.
- Orphan fertilizer source references: 0.
- Enabled and validated constraints: 32.

Database user: ARIELLA_ADMIN.

Pluggable database: B_29031_ARIELLA_FARMTRACK_DB.

### 7. Testing Scripts

| Script | Purpose |
|---|---|
| [12_function_tests.sql](../tests/12_function_tests.sql) | Function and exception testing |
| [13_procedure_tests.sql](../tests/13_procedure_tests.sql) | Stored procedure testing |
| [14_transaction_tests.sql](../tests/14_transaction_tests.sql) | COMMIT, ROLLBACK and SAVEPOINT |
| [15_package_tests.sql](../tests/15_package_tests.sql) | Package, cursor and bulk testing |
| [16_final_validation.sql](../tests/16_final_validation.sql) | Final database integrity verification |

The scripts are located in the repository tests directory.

### 8. Evidence and Execution Logs

Screenshots and SQL*Plus execution logs are stored
in the screenshots/phase5 directory.

#### Screenshot evidence

- [01_package_cursor_bulk.jpg](../screenshots/phase5/01_package_cursor_bulk.jpg)
- [02_window_functions.jpg](../screenshots/phase5/02_window_functions.jpg)
- [03_function_tests.jpg](../screenshots/phase5/03_function_tests.jpg)
- [04_procedure_tests.jpg](../screenshots/phase5/04_procedure_tests.jpg)
- [05_transaction_tests.jpg](../screenshots/phase5/05_transaction_tests.jpg)
- [06_package_tests.jpg](../screenshots/phase5/06_package_tests.jpg)
- [07_final_validation.jpg](../screenshots/phase5/07_final_validation.jpg)

#### Execution logs

- [01_functions_output.txt](../screenshots/phase5/01_functions_output.txt)
- [02_procedures_output.txt](../screenshots/phase5/02_procedures_output.txt)
- [03_package_output.txt](../screenshots/phase5/03_package_output.txt)
- [04_cursor_bulk_output.txt](../screenshots/phase5/04_cursor_bulk_output.txt)
- [05_window_functions_output.txt](../screenshots/phase5/05_window_functions_output.txt)
- [06_function_tests_output.txt](../screenshots/phase5/06_function_tests_output.txt)
- [07_procedure_tests_output.txt](../screenshots/phase5/07_procedure_tests_output.txt)
- [08_transaction_tests_output.txt](../screenshots/phase5/08_transaction_tests_output.txt)
- [09_package_tests_output.txt](../screenshots/phase5/09_package_tests_output.txt)
- [10_final_validation_output.txt](../screenshots/phase5/10_final_validation_output.txt)

### 9. Testing Limitations

All three agricultural seasons contain production
records. The empty-season reporting branch was not
exercised during package testing.

The explicit cursor tests verified successful report
execution, while bulk processing totals were compared
with independent SQL counts.

Final table counts and referential integrity checks
confirm record-count preservation and structural
integrity. They do not constitute a field-by-field
comparison of every original record.

Oracle identity sequences may advance during testing
even when temporary records are rolled back or deleted.

### 10. Phase V Conclusion

Phase V successfully extends the FarmTrack relational
database with reusable PL/SQL business logic,
agricultural reporting, analytical window functions,
exception handling and transaction management.

All 54 planned functional, exception and transaction
tests passed. All eight PL/SQL objects are valid,
and all 143,579 original database records remain
accounted for in the final validation.

The database is ready for subsequent project phases.


