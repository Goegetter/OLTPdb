/*
    01_create_database.sql

    Creates the InterviewLab practice database (fictional data) if it does not exist yet.

    The database is marked with the extended property CourseLab = 1. Every other script in
    this repository checks that marker before it changes anything, so none of them can touch
    a database that merely has the same name.

    The collation is set explicitly so that comparisons and sorting behave the same on every
    server. Safe to run more than once.
*/
USE master;
GO
IF DB_ID(N'InterviewLab') IS NULL
BEGIN
    CREATE DATABASE InterviewLab COLLATE Polish_CI_AS;
    ALTER DATABASE InterviewLab SET RECOVERY SIMPLE;
    EXEC InterviewLab.sys.sp_addextendedproperty @name = N'CourseLab', @value = N'1';
END;
GO
IF NOT EXISTS (SELECT 1 FROM InterviewLab.sys.extended_properties
               WHERE class = 0 AND name = N'CourseLab')
    RAISERROR(N'A database named InterviewLab already exists but was not created by these scripts. Aborting.', 16, 1);
GO
