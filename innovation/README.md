# Smart Harvest Preservation and Waste Prevention System

## Student Information

- Name: IRIZA NTAGANDA Ariella
- Student ID: 29031
- Group: B
- Project: FarmTrack - Farming System Database
- Course: INSY 8311 - Database Development with PL/SQL
- Instructor: Eric Maniraguha
- PDB: B_29031_ARIELLA_FARMTRACK_DB

## 1. Innovation Overview

The Smart Harvest Preservation System helps farmers
monitor harvested crops and identify produce approaching
its estimated expiry date.

The system records harvest quantities, harvest dates
and storage methods. It calculates estimated shelf life
and generates preservation alerts to support timely
distribution and reduce post-harvest waste.

## 2. Technologies Used

- Oracle Database 21c Express Edition
- SQL and PL/SQL
- Python 3.14.10
- Streamlit 1.68.0
- OracleDB 26.2.0
- Pandas 3.1.2

Oracle APEX was initially planned for the interface.
However, an ORDS account-locking problem prevented
successful access to the APEX workspace.

Streamlit was selected as an alternative because it
connects directly to Oracle and allows the existing
PL/SQL business logic to be reused.

## 3. Database Components

| Component | Purpose |
|---|---|
| HARVEST | Stores harvest information |
| HARVEST_ALERT | Stores preservation alerts |
| fn_harvest_shelf_life | Calculates estimated shelf life |
| pr_register_harvest | Validates and registers harvests |
| vw_harvest_monitor | Displays expiry dates and statuses |
| pr_generate_harvest_alerts | Generates preservation alerts |
| trg_ft_harvest | Enforces harvest DML restrictions |
| trg_ft_harvest_alert | Enforces alert DML restrictions |

## 4. Harvest Classification

| Status | Condition |
|---|---|
| FRESH | More than 3 days remaining |
| WARNING | 2 to 3 days remaining |
| CRITICAL | 0 to 1 day remaining |
| EXPIRED | Estimated expiry date has passed |

Shelf-life values are demonstration assumptions.
They are not certified food safety recommendations.

## 5. Installation Order

Complete Phases III to VI before installing the
innovation components.

Connect to the FarmTrack PDB as ARIELLA_ADMIN
and execute the following scripts in order:

1. sql/01_create_harvest_tables.sql
2. sql/02_fn_harvest_shelf_life.sql
3. sql/03_pr_register_harvest.sql
4. sql/04_vw_harvest_monitor.sql
5. sql/05_pr_generate_alerts.sql
6. sql/06_security_triggers.sql
7. sql/07_demo_harvest_data.sql

The demonstration data script should only be
executed once on a new installation.

Enable SET SQLBLANKLINES ON before running
the SQL installation scripts.

## 6. Application Connection

The application connects to Oracle using:

- Host: localhost
- Port: 1521
- Service: B_29031_ARIELLA_FARMTRACK_DB
- Application user: FT_APEX_APP

The application password is supplied through an
environment variable and is not stored in source code.

The application account requires CREATE SESSION,
SELECT access to the monitoring view and crop table,
and EXECUTE access to the two innovation procedures.

## 7. Running the Application

From the innovation directory, install dependencies:

    py -m pip install -r streamlit/requirements.txt

Set the application password in PowerShell:

    $env:FARMTRACK_PASSWORD = '<your_password>'

Start the application:

    py -m streamlit run streamlit/app.py --server.address 127.0.0.1

Open http://localhost:8501 in a browser.

Remove the password environment variable after use.

## 8. Security

The application uses a restricted Oracle account.

Business rules remain inside PL/SQL procedures
and database triggers.

INSERT, UPDATE and DELETE operations are prohibited
on weekdays and configured public holidays.

The innovation reuses the Phase VI audit mechanism.
The application account is not granted direct write
access to the harvest tables.

## 9. Final Results

The original six database tables retain all
143,579 records.

The innovation contains six demonstration harvests
with a combined quantity of 545 kg.

| Harvest Status | Records | Quantity (kg) |
|---|---:|---:|
| Fresh | 1 | 150 |
| Warning | 2 | 210 |
| Critical | 2 | 105 |
| Expired | 1 | 80 |
| Total | 6 | 545 |

Five preservation alerts were generated.

Final database verification confirmed zero invalid
objects and zero compilation errors.

## 10. Testing

Database tests verified shelf-life calculation,
invalid storage rejection, negative quantity
rejection, weekday restrictions and holiday
restrictions.

Repeated alert generation on the same date
did not create duplicate alerts.

The Streamlit dashboard successfully connected
to Oracle and displayed the harvest information.

End-to-end submission through the registration
form requires additional verification.

## 11. Screenshot Evidence

- [Harvest monitoring](screenshots/01_harvest_monitor.jpg)
- [Live dashboard](screenshots/02_streamlit_dashboard.jpg)
- [Registration form](screenshots/03_harvest_registration.jpg)
- [Final validation](screenshots/04_final_validation.jpg)

## 12. Challenges and Solutions

SQL script execution initially encountered problems
with blank lines in SQL*Plus. Enabling SQLBLANKLINES
resolved the issue.

Oracle APEX connectivity problems were addressed
by switching to Python Streamlit.

Database access was restricted through a dedicated
application account instead of using the administrator
account in the application.

## 13. Future Improvements

- Validate shelf-life estimates using agricultural research.
- Introduce scheduled alert generation.
- Add email or SMS notifications.
- Introduce user authentication.
- Expand monitoring to more crop varieties.
- Add historical preservation and waste reports.

## 14. Conclusion

The innovation extends FarmTrack beyond agricultural
survey reporting by introducing operational harvest
monitoring and preservation alerts.

It demonstrates how Oracle PL/SQL and a Python
interface can work together while maintaining
database-level security.
