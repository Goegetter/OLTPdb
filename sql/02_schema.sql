/*
    02_schema.sql

    (Re)creates the five core tables of InterviewLab:
    DeviceModel -> Device -> TestRun -> Measurement, and Station -> TestRun.

    WARNING: the tables are dropped first, so all data in them is lost.
    Run 03_seed_data.sql afterwards to load the starting data.
*/
USE InterviewLab;
GO
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'CourseLab')
BEGIN
    RAISERROR(N'The current database is not an InterviewLab database (CourseLab marker missing). Aborting.', 16, 1);
    SET NOEXEC ON;
END;
GO
SET XACT_ABORT ON;
GO
DROP TABLE IF EXISTS dbo.Measurement, dbo.TestRun, dbo.Station, dbo.Device, dbo.DeviceModel;
GO
CREATE TABLE dbo.DeviceModel
(
    ModelId    int         NOT NULL CONSTRAINT PK_DeviceModel PRIMARY KEY,
    ModelCode  varchar(30) NOT NULL CONSTRAINT UQ_DeviceModel_Code UNIQUE,
    PortCount  int         NOT NULL CONSTRAINT CK_DeviceModel_Ports CHECK (PortCount > 0)
);

CREATE TABLE dbo.Device
(
    DeviceId   int          NOT NULL CONSTRAINT PK_Device PRIMARY KEY,
    SerialNo   varchar(30)  NOT NULL CONSTRAINT UQ_Device_SerialNo UNIQUE,
    ModelId    int          NOT NULL CONSTRAINT FK_Device_Model REFERENCES dbo.DeviceModel (ModelId),
    ProducedAt datetime2(0) NOT NULL
);

CREATE TABLE dbo.Station
(
    StationId   int         NOT NULL CONSTRAINT PK_Station PRIMARY KEY,
    SiteCode    varchar(10) NOT NULL,
    StationCode varchar(10) NOT NULL,
    CONSTRAINT UQ_Station UNIQUE (SiteCode, StationCode)
);

CREATE TABLE dbo.TestRun
(
    TestRunId       bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_TestRun PRIMARY KEY,
    DeviceId        int          NOT NULL CONSTRAINT FK_TestRun_Device  REFERENCES dbo.Device (DeviceId),
    StationId       int          NOT NULL CONSTRAINT FK_TestRun_Station REFERENCES dbo.Station (StationId),
    StartedAt       datetime2(3) NOT NULL,
    EndedAt         datetime2(3) NULL,
    Result          varchar(10)  NOT NULL,
    SoftwareVersion varchar(20)  NOT NULL,
    CONSTRAINT CK_TestRun_Result CHECK (Result IN ('PASS', 'FAIL', 'RUNNING', 'ABORTED')),
    CONSTRAINT CK_TestRun_Time   CHECK (EndedAt IS NULL OR EndedAt >= StartedAt)
);

CREATE TABLE dbo.Measurement
(
    TestRunId   bigint       NOT NULL CONSTRAINT FK_Measurement_TestRun REFERENCES dbo.TestRun (TestRunId),
    MetricCode  varchar(30)  NOT NULL,
    MetricValue decimal(9,3) NULL,
    UnitCode    varchar(10)  NOT NULL,
    LowerLimit  decimal(9,3) NULL,
    UpperLimit  decimal(9,3) NULL,
    CONSTRAINT PK_Measurement PRIMARY KEY (TestRunId, MetricCode),
    CONSTRAINT CK_Measurement_Value CHECK (MetricValue >= 0)
);
GO
SET NOEXEC OFF;
GO
