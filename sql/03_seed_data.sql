/*
    03_seed_data.sql

    Loads the starting data (fictional) into the empty core tables created by 02_schema.sql:
    3 device models, 6 devices, 4 stations, 14 test runs and 22 measurements.

    The data contains deliberate edge cases for practice: a device with no tests, two RUNNING
    tests, an ABORTED test, a test that crosses midnight, a NULL measurement value, and two
    tests with the same start time on different stations.
*/
USE InterviewLab;
GO
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'CourseLab')
BEGIN
    RAISERROR(N'The current database is not an InterviewLab database (CourseLab marker missing). Aborting.', 16, 1);
    SET NOEXEC ON;
END;
GO
IF OBJECT_ID(N'dbo.TestRun', N'U') IS NULL OR OBJECT_ID(N'dbo.Measurement', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Device', N'U') IS NULL OR OBJECT_ID(N'dbo.DeviceModel', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Station', N'U') IS NULL
BEGIN
    RAISERROR(N'The core tables do not exist. Run 02_schema.sql first. Aborting.', 16, 1);
    SET NOEXEC ON;
END;
GO
IF EXISTS (SELECT 1 FROM dbo.DeviceModel) OR EXISTS (SELECT 1 FROM dbo.Device)
   OR EXISTS (SELECT 1 FROM dbo.Station) OR EXISTS (SELECT 1 FROM dbo.TestRun)
   OR EXISTS (SELECT 1 FROM dbo.Measurement)
BEGIN
    RAISERROR(N'The core tables are not empty. Run 02_schema.sql first (it recreates them empty). Aborting.', 16, 1);
    SET NOEXEC ON;
END;
GO
SET XACT_ABORT ON;
GO
BEGIN TRANSACTION;

INSERT INTO dbo.DeviceModel (ModelId, ModelCode, PortCount) VALUES
    (1, 'SW-48', 48), (2, 'SW-96', 96), (3, 'SW-192', 192);

INSERT INTO dbo.Device (DeviceId, SerialNo, ModelId, ProducedAt) VALUES
    (1, 'OPT-0001', 1, '2026-11-20T08:00:00'),
    (2, 'OPT-0002', 1, '2026-11-20T09:00:00'),
    (3, 'OPT-0003', 2, '2026-11-20T10:00:00'),
    (4, 'OPT-0004', 2, '2026-11-21T08:00:00'),
    (5, 'OPT-0005', 3, '2026-11-21T09:00:00'),
    (6, 'OPT-0006', 1, '2026-11-21T10:00:00');

INSERT INTO dbo.Station (StationId, SiteCode, StationCode) VALUES
    (1, 'PL', 'T01'), (2, 'PL', 'T02'), (3, 'UK', 'T01'), (4, 'PL', 'T03');

SET IDENTITY_INSERT dbo.TestRun ON;
INSERT INTO dbo.TestRun
    (TestRunId, DeviceId, StationId, StartedAt, EndedAt, Result, SoftwareVersion) VALUES
    ( 1, 1, 1, '2026-11-23T08:00:00',     '2026-11-23T08:06:00', 'FAIL',    '2.0'),
    ( 2, 1, 1, '2026-11-23T09:00:00',     '2026-11-23T09:05:00', 'PASS',    '2.0'),
    ( 3, 2, 2, '2026-11-23T10:00:00',     '2026-11-23T10:05:00', 'FAIL',    '2.0'),
    ( 4, 2, 2, '2026-11-24T08:30:00',     '2026-11-24T08:36:00', 'FAIL',    '2.0'),
    ( 5, 2, 3, '2026-11-24T08:30:00',     '2026-11-24T08:35:00', 'PASS',    '2.0'),
    ( 6, 3, 2, '2026-11-24T09:00:00',     '2026-11-24T09:04:00', 'FAIL',    '2.1'),
    ( 7, 3, 2, '2026-11-24T11:00:00',     '2026-11-24T11:07:00', 'FAIL',    '2.1'),
    ( 8, 3, 1, '2026-11-25T14:00:00',     NULL,                  'RUNNING', '2.1'),
    ( 9, 4, 1, '2026-11-25T07:00:00',     '2026-11-25T07:01:00', 'ABORTED', '2.1'),
    (10, 4, 3, '2026-11-25T15:00:00',     NULL,                  'RUNNING', '2.1'),
    (11, 6, 3, '2026-11-23T12:00:00',     '2026-11-23T12:05:00', 'PASS',    '2.0'),
    (12, 6, 2, '2026-11-24T13:00:00',     '2026-11-24T13:06:00', 'PASS',    '2.1'),
    (13, 6, 1, '2026-11-25T23:59:59.500', '2026-11-26T00:04:00', 'FAIL',    '2.1'),
    (14, 1, 3, '2026-11-23T07:00:00',     '2026-11-23T07:05:00', 'FAIL',    '1.9');
SET IDENTITY_INSERT dbo.TestRun OFF;

INSERT INTO dbo.Measurement
    (TestRunId, MetricCode, MetricValue, UnitCode, LowerLimit, UpperLimit) VALUES
    ( 1, 'INSERTION_LOSS',  2.300, 'dB', 0.000,  2.000),
    ( 1, 'SWITCH_TIME',    18.000, 'ms', 0.000, 25.000),
    ( 2, 'INSERTION_LOSS',  1.400, 'dB', 0.000,  2.000),
    ( 2, 'SWITCH_TIME',    17.500, 'ms', 0.000, 25.000),
    ( 3, 'INSERTION_LOSS',  2.100, 'dB', 0.000,  2.000),
    ( 3, 'SWITCH_TIME',    19.000, 'ms', 0.000, 25.000),
    ( 4, 'INSERTION_LOSS',  1.500, 'dB', 0.000,  2.000),
    ( 4, 'SWITCH_TIME',    31.000, 'ms', 0.000, 25.000),
    ( 5, 'INSERTION_LOSS',  1.450, 'dB', 0.000,  2.000),
    ( 5, 'SWITCH_TIME',    18.200, 'ms', 0.000, 25.000),
    ( 6, 'INSERTION_LOSS',  2.600, 'dB', 0.000,  2.000),
    ( 7, 'INSERTION_LOSS',  2.450, 'dB', 0.000,  2.000),
    ( 7, 'SWITCH_TIME',    19.000, 'ms', 0.000, 25.000),
    ( 8, 'INSERTION_LOSS',  1.200, 'dB', 0.000,  2.000),
    (11, 'INSERTION_LOSS',  1.100, 'dB', 0.000,  2.000),
    (11, 'SWITCH_TIME',    16.000, 'ms', 0.000, 25.000),
    (12, 'INSERTION_LOSS',  1.150, 'dB', 0.000,  2.000),
    (12, 'SWITCH_TIME',    16.400, 'ms', 0.000, 25.000),
    (13, 'INSERTION_LOSS',   NULL, 'dB', 0.000,  2.000),
    (13, 'SWITCH_TIME',    17.000, 'ms', 0.000, 25.000),
    (14, 'INSERTION_LOSS',  2.050, 'dB', 0.000,  2.000),
    (14, 'SWITCH_TIME',    18.000, 'ms', 0.000, 25.000);

COMMIT TRANSACTION;
GO
SELECT 'DeviceModel' AS TableName, COUNT(*) AS Cnt FROM dbo.DeviceModel
UNION ALL SELECT 'Device',      COUNT(*) FROM dbo.Device
UNION ALL SELECT 'Station',     COUNT(*) FROM dbo.Station
UNION ALL SELECT 'TestRun',     COUNT(*) FROM dbo.TestRun
UNION ALL SELECT 'Measurement', COUNT(*) FROM dbo.Measurement;
GO
SET NOEXEC OFF;
GO
