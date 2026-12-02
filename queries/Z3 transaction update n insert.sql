CREATE OR ALTER PROCEDURE dbo.FinishTestWithMeasurement 
	@TestRunId bigint, 
	@Result varchar(10), 
	@MetricCode varchar(30), 
	@MetricValue decimal(9,3), 
	@UnitCode varchar(10)

AS
BEGIN

SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN TRY
	BEGIN TRAN

		IF @Result IS NULL OR @Result NOT IN ('PASS', 'FAIL')
			THROW 50003, N'Przyjmuje tylko Fail lub Pass', 1;
		
		DECLARE @CurrentResult varchar(10),
				@CurrentMetricCode varchar(30)
		SELECT @CurrentResult = Result
		FROM dbo.TestRun
		WHERE TestRunId = @TestRunId

		IF @CurrentResult IS NULL 
			THROW 50001, N'Nie ma takiego testu', 1;
		IF @CurrentResult IN ('PASS', 'ABORTED', 'FAIL') 
			THROW 50002, N'Ten test jest zakoñczony', 1;
		IF EXISTS (SELECT 1 FROM dbo.Measurement WHERE TestRunId = @TestRunId AND MetricCode = @MetricCode)
			THROW 50003, N'Ten test ju¿ ma rekord z tym metric code', 1;

		UPDATE dbo.TestRun
		SET Result = @Result
		WHERE TestRunId = @TestRunId

		--lub po prostu: EXEC dbo.FinishTest @TestRunId = @TestRunId, @Result = @Result;

		INSERT INTO dbo.Measurement (TestRunId, MetricCode, MetricValue, UnitCode, LowerLimit, UpperLimit)
		VALUES (@TestRunId, @MetricCode, @MetricValue, @UnitCode, NULL, NULL)

	COMMIT
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0
	ROLLBACK;
	THROW;
END CATCH

END;
GO


-- kontrola Z3
EXEC dbo.FinishTestWithMeasurement @TestRunId = 8, @Result = 'PASS',
     @MetricCode = 'INSERTION_LOSS', @MetricValue = 1.1, @UnitCode = 'dB';   -- b³¹d: taki pomiar ju¿ jest
GO
SELECT Result FROM dbo.TestRun WHERE TestRunId = 8;                          -- nadal RUNNING
GO
BEGIN TRAN;
    EXEC dbo.FinishTestWithMeasurement @TestRunId = 8, @Result = 'PASS',
         @MetricCode = 'SWITCH_TIME', @MetricValue = 17, @UnitCode = 'ms';
    SELECT Result FROM dbo.TestRun WHERE TestRunId = 8;                      -- PASS
ROLLBACK;