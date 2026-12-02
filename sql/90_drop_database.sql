/*
    90_drop_database.sql

    Drops the InterviewLab database, but only if it carries the CourseLab = 1 marker that
    01_create_database.sql puts on it. Any other database with that name is left alone.

    WARNING: all data and every object you created in InterviewLab is lost. Open connections
    are closed.
*/
USE master;
GO
DECLARE @isLab int = 0;
IF DB_ID(N'InterviewLab') IS NOT NULL
    EXEC InterviewLab.sys.sp_executesql
         N'SELECT @r = COUNT(*) FROM sys.extended_properties WHERE class = 0 AND name = N''CourseLab''',
         N'@r int OUTPUT', @r = @isLab OUTPUT;

IF @isLab = 1
BEGIN
    ALTER DATABASE InterviewLab SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE InterviewLab;
    PRINT N'InterviewLab dropped.';
END
ELSE IF DB_ID(N'InterviewLab') IS NULL
    PRINT N'InterviewLab does not exist. Nothing to drop.';
ELSE
    RAISERROR(N'A database named InterviewLab exists but has no CourseLab marker. Not dropped.', 16, 1);
GO
