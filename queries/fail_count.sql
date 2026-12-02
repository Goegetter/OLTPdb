SELECT 
[SiteCode],
[StationCode],
COUNT(c.DeviceId) as FailCnt,
count(DISTINCT(c.DeviceId)) AS FailedDevices

FROM [InterviewLab].[dbo].[Station] AS A
LEFT JOIN [InterviewLab].[dbo].[TestRun] AS B 
ON A.StationId = B.StationId and b.StartedAt < '2026-11-27' and B.Result = 'FAIL'
LEFT JOIN [InterviewLab].[dbo].[Device] as c
ON b.DeviceId = c.DeviceId


GROUP BY 
[SiteCode], [StationCode]
HAVING COUNT(c.DeviceId) >= 2