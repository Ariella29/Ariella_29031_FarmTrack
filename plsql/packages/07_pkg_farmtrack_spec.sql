-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase V: Package 07 - Specification

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE PACKAGE pkg_farmtrack_reporting
IS
    PROCEDURE pr_season_crop_report (
        p_season IN plot.Season%TYPE
    );

    PROCEDURE pr_bulk_crop_report (
        p_season IN plot.Season%TYPE,
        p_total_records OUT NUMBER
    );
END pkg_farmtrack_reporting;
/

SHOW ERRORS PACKAGE pkg_farmtrack_reporting
