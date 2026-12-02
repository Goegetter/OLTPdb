SELECT
a.ModelCode,
COUNT(DISTINCT(B.DeviceId)) as DeviceCnt,
COUNT(C.TestRunId) as TestCnt

FROM [InterviewLab].[dbo].[DeviceModel] as a
LEFT JOIN Device AS B 
ON A.ModelId = B.ModelId
LEFT JOIN TestRun AS C
ON C.DeviceId = B.DeviceId AND C.StartedAt < '2026-11-27'

Group by a.ModelCode