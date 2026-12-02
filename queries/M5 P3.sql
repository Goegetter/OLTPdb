SET STATISTICS IO ON
/* logical reads 19022
SELECT TOP (20) Id, DeviceSerial, StationId, StartedAt
FROM dbo.BigTestRun
WHERE Result = 'RUNNING'
ORDER BY StartedAt, Id;
*/

--logical reads 8
CREATE INDEX idx_stationid_running on dbo.BigTestRun (Result, StationId, DeviceSerial)
INCLUDE (StartedAt) WHERE Result = 'RUNNING'

SELECT TOP (20) Id, DeviceSerial, StationId, StartedAt
FROM dbo.BigTestRun
WHERE Result = 'RUNNING'
ORDER BY StartedAt, Id;

