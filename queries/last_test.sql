WITH CTE AS
(
SELECT
A.SerialNo,
B.TestRunId,
B.StartedAt,
B.Result,
C.SiteCode,
C.StationCode,
RN = ROW_NUMBER() OVER (PARTITION BY A.DeviceId ORDER BY B.StartedAt DESC, B.TestRunId DESC)


FROM Device AS A
LEFT JOIN TestRun as B
ON A.DeviceId = B.DeviceId AND B.StartedAt < '2026-11-27' AND Result IN ('FAIL', 'PASS')
LEFT JOIN Station AS C
ON C.StationId = B.StationId
)

SELECT 
SerialNo,
TestRunId,
StartedAt,
Result,
SiteCode,
StationCode
FROM CTE
WHERE RN = 1
ORDER BY SerialNo;