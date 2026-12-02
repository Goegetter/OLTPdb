WITH CTE AS
(
SELECT
A.SerialNo,
B.TestRunId,
B.StartedAt,
B.Result,
MinutesSincePrev = DATEDIFF(minute, LAG(B.StartedAt) OVER (PARTITION BY A.SerialNo ORDER BY B.StartedAt, B.TestRunId), B.StartedAt),
FailsSoFar = SUM(CASE WHEN B.result = 'FAIL' THEN 1 ELSE 0 END) OVER (PARTITION BY A.SerialNo ORDER BY B.StartedAt, B.TestRunId ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
PrevFail = LAG(B.Result) OVER (PARTITION BY A.SerialNo ORDER BY B.StartedAt, B.TestRunId)

FROM Device AS A
LEFT JOIN TestRun AS B 
ON A.DeviceId = B.DeviceId and b.StartedAt < '2026-11-27'
)

SELECT
SerialNo,
TestRunId,
StartedAt,
MinutesSincePrev,
FailsSoFar

FROM CTE
WHERE Result = 'PASS' AND PrevFail = 'FAIL'
