# FarmTrack - Referential Integrity Design

Student: IRIZA NTAGANDA Ariella
Student ID: 29031
Group: B
Phase: IV

## Oracle Referential Integrity Rules

| Rule | Description |
|---|---|
| NO ACTION | Prevents deletion of a parent with dependent child records. |
| CASCADE | Automatically deletes dependent child records. |
| SET NULL | Preserves child records but sets their foreign key to NULL. |
| RESTRICT | Not supported as an explicit Oracle foreign key clause. |
| ON UPDATE CASCADE | Not supported by Oracle foreign key syntax. |

## Foreign Key Design Decisions

| Child table | Parent table | Delete rule | Justification |
|---|---|---|---|
| PLOT | HOUSEHOLD | NO ACTION | Prevents accidental loss of household farming records. |
| CROP_PRODUCTION | CROP | NO ACTION | Preserves historical crop production references. |
| CROP_PRODUCTION | PLOT | CASCADE | Production records depend on their parent plot. |
| PLOT_FERTILIZER | PLOT | CASCADE | Fertilizer records depend on their parent plot. |
| PLOT_FERTILIZER | FERTILIZER_SOURCE | SET NULL | Preserves fertilizer usage history when a source is removed. |

## Primary Key Updates

Oracle does not support ON UPDATE CASCADE.
FarmTrack treats primary key values as stable identifiers.
Referenced parent keys cannot be changed while dependent records exist.
Necessary key corrections must be performed through controlled transactions.

## Test Results

- NO ACTION household: Passed, ORA-02292.
- NO ACTION crop: Passed, ORA-02292.
- SET NULL: Passed, child record preserved.
- CASCADE: Passed, dependent records removed.
- Household without children: Successfully deleted.
- Transaction rollback: Successful.
- All five foreign keys: ENABLED and VALIDATED.

## Evidence

Screenshots 11 through 16.
Test script: database/tests/09_cascade_tests.sql
