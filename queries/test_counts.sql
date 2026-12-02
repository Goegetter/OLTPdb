WITH CTE AS
(
SELECT
A.SerialNo,
COUNT(B.TestRunId) AS TotalCnt,
SUM(
CASE
WHEN B.Result = 'PASS' THEN 1
ELSE 0
END
) AS PassCnt,
SUM(
CASE
WHEN B.Result = 'FAIL' THEN 1
ELSE 0
END
) AS FailCnt

FROM [InterviewLab].[dbo].[Device] AS A
LEFT JOIN [InterviewLab].[dbo].[TestRun] AS B
ON A.DeviceId = B.DeviceId AND B.StartedAt < '2026-11-27'

GROUP BY A.SerialNo
)

SELECT 
*,
ROUND(CAST(100.00*PassCnt/(PassCnt+FailCnt) AS decimal(5,2)),2) AS PassPct
FROM CTE

ORDER BY SerialNo