SET STATISTICS IO ON;

/* logical reads 19022
SELECT Id, DeviceSerial, StartedAt, DurationSec
FROM dbo.BigTestRun
WHERE StationId = 7 AND DATEDIFF(day, StartedAt, '20260315') = 0
ORDER BY StartedAt;
*/

--logical reads 3
CREATE INDEX idx_startedat ON dbo.BigTestRun (StationId, StartedAt) INCLUDE (DeviceSerial, DurationSec);
GO
SELECT Id, DeviceSerial, StartedAt, DurationSec
FROM dbo.BigTestRun
WHERE StationId = 7 AND StartedAt >= '20260315' and StartedAt < '20260316'
ORDER BY StartedAt;