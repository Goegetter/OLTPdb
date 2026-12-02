SELECT
A.SiteCode,
A.StationCode,
X.TestRunId,
X.StartedAt,
X.Result
FROM Station AS A
OUTER APPLY(SELECT TOP(2)
			B.TestRunId,
			B.StartedAt,
			B.Result
			FROM TestRun AS B
			WHERE A.StationId = B.StationId AND B.StartedAt < '2026-11-27'
			ORDER BY B.StartedAt DESC, B.TestRunId DESC) AS X
ORDER BY A.SiteCode, A.StationCode, X.StartedAt DESC, X.TestRunId DESC