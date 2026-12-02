/*Dla ka¿dego urz¹dzenia poka¿ ostatni zakoñczony test (PASS lub FAIL): SerialNo, TestRunId, StartedAt, Result, SiteCode, StationCode. 
„Ostatni” to najpóŸniejszy StartedAt, a przy remisie wy¿szy TestRunId. Urz¹dzenia bez takiego testu maj¹ NULL.
*/

WITH CTE AS
(
SELECT
A.SerialNo, 
B.TestRunId, 
B.StartedAt, 
B.Result, 
C.SiteCode, 
C.StationCode,
RN = ROW_NUMBER() OVER (PARTITION BY A.SerialNo Order by B.StartedAt DESC, TestRunId DESC)

FROM Device AS A
LEFT JOIN TestRun AS B ON A.DeviceId = B.DeviceId AND B.Result IN ('PASS', 'FAIL')
LEFT JOIN Station AS C ON B.StationId = C.StationId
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