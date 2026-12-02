SET STATISTICS IO ON;

--logical reads 3
CREATE INDEX IX_BigTestRun_DeviceSerial_StartedAt
ON dbo.BigTestRun (DeviceSerial, StartedAt DESC)
INCLUDE (Id, Result, DurationSec);

SELECT TOP (3) Id, StartedAt, Result, DurationSec
FROM dbo.BigTestRun
WHERE DeviceSerial = 'SN-012345'
ORDER BY StartedAt DESC;
