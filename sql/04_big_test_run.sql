/*
    04_big_test_run.sql

    (Re)creates dbo.BigTestRun: a large table (1,000,000 rows, fictional data) for practising
    indexes, execution plans and query tuning. It has only the clustered primary key on Id.
    Add your own indexes while practising; running this script again recreates the table
    without them.

    Requires SQL Server 2022 or later (GENERATE_SERIES).
    The table is independent of the five core tables.
*/
USE InterviewLab;
GO
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'CourseLab')
BEGIN
    RAISERROR(N'The current database is not an InterviewLab database (CourseLab marker missing). Aborting.', 16, 1);
    SET NOEXEC ON;
END;
GO
DROP TABLE IF EXISTS dbo.BigTestRun;
GO
CREATE TABLE dbo.BigTestRun
(
    Id           int          NOT NULL,
    DeviceSerial varchar(20)  NOT NULL,
    BatchNo      varchar(10)  NOT NULL,   -- text on purpose: comparing it with a number causes an implicit conversion
    StationId    int          NOT NULL,
    StartedAt    datetime2(0) NOT NULL,
    Result       varchar(10)  NOT NULL,
    DurationSec  int          NOT NULL,
    Note         char(100)    NOT NULL,   -- padding that makes rows wider
    CONSTRAINT PK_BigTestRun PRIMARY KEY CLUSTERED (Id)
);
GO
INSERT INTO dbo.BigTestRun WITH (TABLOCK)
    (Id, DeviceSerial, BatchNo, StationId, StartedAt, Result, DurationSec, Note)
SELECT value,
       CONCAT('SN-', RIGHT(CONCAT('000000', value % 100000), 6)),
       CAST(value % 5000 AS varchar(10)),
       1 + value % 50,
       DATEADD(MINUTE, value, CAST('2025-01-01' AS datetime2(0))),
       CASE WHEN value % 997 = 0 THEN 'RUNNING' WHEN value % 23 = 7 THEN 'FAIL' ELSE 'PASS' END,
       60 + value % 600,
       'x'
FROM GENERATE_SERIES(1, 1000000);
GO
SELECT COUNT(*) AS Rows_,
       SUM(CASE WHEN Result = 'RUNNING' THEN 1 ELSE 0 END) AS Running,
       MIN(StartedAt) AS FirstStart,
       MAX(StartedAt) AS LastStart
FROM dbo.BigTestRun;
GO
SET NOEXEC OFF;
GO
