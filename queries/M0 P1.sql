with cte as
(
SELECT
A.SerialNo,
COUNT(TestRunId) AS TotalCnt,
SUM(CASE WHEN B.Result = 'PASS' THEN 1 ELSE 0 END) AS PassCnt,
SUM(CASE WHEN B.Result = 'FAIL' THEN 1 ELSE 0 END) AS FailCnt

FROM Device AS A
LEFT JOIN TestRun AS B ON A.DeviceId = B.DeviceId

GROUP BY A.SerialNo
)

select
*,
CAST(100.00 * PassCnt / NULLIF((PassCnt+FailCnt),0) AS decimal(5,2)) as PassPct

from cte
order by SerialNo