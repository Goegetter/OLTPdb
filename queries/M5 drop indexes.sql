DROP INDEX IF EXISTS IX_Big_Serial  ON dbo.BigTestRun;
DROP INDEX IF EXISTS IX_Big_Started ON dbo.BigTestRun;
DROP INDEX IF EXISTS IX_Big_Batch   ON dbo.BigTestRun;
DROP INDEX IF EXISTS IX_Big_Running ON dbo.BigTestRun;
DROP INDEX IF EXISTS idx_stationid ON dbo.BigTestRun;
DROP INDEX IF EXISTS idx_startedat         ON dbo.BigTestRun;
DROP INDEX IF EXISTS idx_BatchNo           ON dbo.BigTestRun;
DROP INDEX IF EXISTS idx_stationid_running ON dbo.BigTestRun;
SET STATISTICS IO ON;