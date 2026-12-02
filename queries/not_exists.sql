
SELECT C.SerialNo
FROM [InterviewLab].[dbo].[Device] AS C
WHERE NOT EXISTS (
select 
a.SerialNo
FROM [InterviewLab].[dbo].[Device] AS A
LEFT JOIN [InterviewLab].[dbo].[TestRun] AS B ON A.DeviceId = B.DeviceId and b.StartedAt < '2026-11-27'
WHERE B.Result = 'PASS' AND A.SerialNo = C.SerialNo
)