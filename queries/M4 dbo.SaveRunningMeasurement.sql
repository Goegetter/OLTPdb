CREATE OR ALTER PROCEDURE dbo.SaveRunningMeasurement
@TestRunId bigint, 
@MetricCode varchar(30), 
@MetricValue decimal(9,3), 
@UnitCode varchar(10)

AS
BEGIN
SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN TRY
	BEGIN TRAN
		
		DECLARE @CurrentResult varchar(20)
		SELECT @CurrentResult = Result
		FROM dbo.TestRun WITH (UPDLOCK, SERIALIZABLE)
		WHERE TestRunId = @TestRunId

		IF @CurrentResult IS NULL OR @CurrentResult <> 'RUNNING'
			THROW 50040, N'TEST MOZNA ZAPISAC TYLKO DLA RUNNING', 1;

		UPDATE dbo.Measurement WITH (UPDLOCK, SERIALIZABLE) 
		SET 
			MetricValue = @MetricValue,
			UnitCode = @UnitCode
		WHERE 
			TestRunId = @TestRunId AND
			MetricCode = @MetricCode

		IF @@ROWCOUNT = 0
			INSERT INTO dbo.Measurement(TestRunId, MetricCode, MetricValue, UnitCode)
			VALUES (@TestRunId, @MetricCode, @MetricValue, @UnitCode)
		
	COMMIT
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0
	ROLLBACK;
	THROW;
END CATCH

END
GO

BEGIN TRAN;
    EXEC dbo.SaveRunningMeasurement @TestRunId = 8, @MetricCode = 'SWITCH_TIME', @MetricValue = 17, @UnitCode = 'ms';
    EXEC dbo.SaveRunningMeasurement @TestRunId = 8, @MetricCode = 'SWITCH_TIME', @MetricValue = 18, @UnitCode = 'ms';
    SELECT MetricCode, MetricValue, UnitCode FROM dbo.Measurement WHERE TestRunId = 8;
ROLLBACK;
GO
BEGIN TRAN;
    EXEC dbo.SaveRunningMeasurement @TestRunId = 1, @MetricCode = 'SWITCH_TIME', @MetricValue = 17, @UnitCode = 'ms';   -- test zakoñczony
IF @@TRANCOUNT > 0 ROLLBACK;
GO
SELECT @@TRANCOUNT AS OpenTran;