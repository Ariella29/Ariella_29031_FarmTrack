# Phase VI - Database Security, Auditing and Performance

## Student Information

- Student: IRIZA NTAGANDA Ariella
- Student ID: 29031
- Group: B
- Course: INSY 8311 - Database Development with PL/SQL
- Lecturer: Eric Maniraguha
- Project: FarmTrack - Farming System Database
- Database: Oracle Database 21c XE
- PDB: B_29031_ARIELLA_FARMTRACK_DB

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

- [Security and trigger scripts](../../plsql/triggers/)
- [Audit queries](../../queries/02_audit_log_queries.sql)
- [DML and audit tests](../../tests/16_dml_audit_tests.sql)
- [SQL injection tests](../../tests/17_sql_injection_tests.sql)
- [Final validation](../../tests/18_phase6_final_validation.sql)

## 13. Performance Evidence

- [INSERT trace script](../../trace/01_trace_insert.sql)
- [UPDATE trace script](../../trace/02_trace_update.sql)
- [INSERT TKPROF report](../../trace/03_tkprof_insert.txt)
- [UPDATE TKPROF report](../../trace/04_tkprof_update.txt)

## 14. Screenshot Evidence

| No. | Evidence |
| --- | --- |
| 01 | [Weekday and weekend tests](../../screenshots/phase6/01_weekday_weekend_tests.jpg) |
| 02 | [Holiday and audit tests](../../screenshots/phase6/02_holiday_audit_tests.jpg) |
| 03 | [Audit trail](../../screenshots/phase6/03_audit_trail.jpg) |
| 04 | [Trigger verification](../../screenshots/phase6/04_trigger_verification.jpg) |
| 05 | [Holiday management](../../screenshots/phase6/05_holiday_management.jpg) |
| 06 | [Employee security](../../screenshots/phase6/06_employee_security.jpg) |
| 07 | [Viewer security](../../screenshots/phase6/07_viewer_security.jpg) |
| 08 | [SQL injection prevention](../../screenshots/phase6/08_sql_injection_prevention.jpg) |
| 09 | [INSERT transaction verification](../../screenshots/phase6/09_tkprof_insert.jpg) |
| 10 | [UPDATE TKPROF evidence](../../screenshots/phase6/10_tkprof_update.jpg) |
| 11 | [Final validation](../../screenshots/phase6/11_final_validation.jpg) |

Screenshot 09 shows the verification SELECT rather
than the main INSERT statistics. The complete TKPROF
report provides the main INSERT performance evidence.

Some screenshots do not display the PDB name.
The corresponding execution logs provide database context.

## 15. Execution Logs

- [All Phase VI execution evidence](../../screenshots/phase6/)
- [DML and audit test results](../../screenshots/phase6/09_dml_audit_tests_output.txt)
- [Employee security results](../../screenshots/phase6/11_employee_security_output.txt)
- [Viewer security results](../../screenshots/phase6/12_viewer_security_output.txt)
- [SQL injection results](../../screenshots/phase6/13_sql_injection_output.txt)
- [Final validation results](../../screenshots/phase6/16_final_validation_output.txt)
- [Holiday correction results](../../screenshots/phase6/17_holiday_correction_output.txt)

## 16. Final Report

[Download the complete Phase VI PDF report](../phase6_report.pdf)

The report includes the eight report questions,
implementation details, test results, performance
comparison, screenshots and personal feedback.

## 17. Conclusion

Phase VI implements database security, business-rule
enforcement, autonomous auditing, role-based access
control and transaction performance analysis.

All original business record counts were preserved,
with zero invalid objects and zero compilation errors.

## References

- Oracle Database 21c PL/SQL Language Reference.
- Oracle Database 21c Security Guide.
- Oracle Database 21c SQL Tuning Guide.
- Rwanda Presidential Order of 19 October 2022,
  Article 28, concerning public holidays.
- INSY 8311 Phase VI project instructions.
