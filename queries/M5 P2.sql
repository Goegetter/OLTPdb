SET STATISTICS IO ON

/* logical reads 19022
DECLARE @Batch int = 4321;

SELECT COUNT(*) AS Testy,
       SUM(CASE WHEN Result = 'FAIL' THEN 1 ELSE 0 END) AS Bledy
FROM dbo.BigTestRun
WHERE BatchNo = @Batch;
*/

--logical reads 4
CREATE INDEX idx_BatchNo ON dbo.BigTestRun (BatchNo, Result)
DECLARE @Batch varchar(10) = '4321';

SELECT COUNT(*) AS Testy,
       SUM(CASE WHEN Result = 'FAIL' THEN 1 ELSE 0 END) AS Bledy
FROM dbo.BigTestRun
WHERE BatchNo = @Batch;