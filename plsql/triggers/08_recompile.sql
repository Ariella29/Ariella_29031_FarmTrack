-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack - Farming System Database
-- Phase VI: Security and access control
ALTER PROCEDURE pr_ft_enforce_dml COMPILE;
ALTER TRIGGER trg_ft_crop COMPILE;
ALTER TRIGGER trg_ft_crop_prod COMPILE;
ALTER TRIGGER trg_ft_fert_source COMPILE;
ALTER TRIGGER trg_ft_household COMPILE;
ALTER TRIGGER trg_ft_plot COMPILE;
ALTER TRIGGER trg_ft_plot_fert COMPILE;

SELECT Object_Name, Object_Type, Status
FROM User_Objects
WHERE Status = 'INVALID';

SELECT COUNT(1) AS Compilation_Errors
FROM User_Errors
WHERE Attribute = 'ERROR';
