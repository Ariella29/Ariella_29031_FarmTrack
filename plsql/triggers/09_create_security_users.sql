WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Security and access control
SET VERIFY OFF
SET ECHO OFF
SET DEFINE ON

SHOW USER
SHOW CON_NAME

CREATE ROLE ft_employee_role;
CREATE ROLE ft_viewer_role;

ACCEPT emp_password CHAR PROMPT 'Enter employee password: ' HIDE
ACCEPT viewer_password CHAR PROMPT 'Enter viewer password: ' HIDE

CREATE USER ft_employee
IDENTIFIED BY "&emp_password"
DEFAULT TABLESPACE FARMTRACK_DATA
TEMPORARY TABLESPACE TEMP;

CREATE USER ft_viewer
IDENTIFIED BY "&viewer_password"
DEFAULT TABLESPACE FARMTRACK_DATA
TEMPORARY TABLESPACE TEMP;

UNDEFINE emp_password
UNDEFINE viewer_password

SET DEFINE OFF

GRANT CREATE SESSION TO ft_employee;
GRANT CREATE SESSION TO ft_viewer;

GRANT ft_employee_role TO ft_employee;
GRANT ft_viewer_role TO ft_viewer;

PROMPT === USERS AND ROLES CREATED ===

