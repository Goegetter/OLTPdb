CREATE OR ALTER PROCEDURE dbo.TransferRunningTest

@TestRunId bigint, 
@TargetStationId int, 
@NewTestRunId bigint OUTPUT

AS
BEGIN

SET NOCOUNT ON 
SET XACT_ABORT ON
SET @NewTestRunId = NULL

BEGIN TRY
	BEGIN TRAN
		
		IF NOT EXISTS (SELECT 1 FROM Station WHERE StationId = @TargetStationId)
			THROW 50031, N'Stanowisko nie istnieje', 1;

		DECLARE @CurrentResult varchar(20)
		SELECT @CurrentResult = Result
		FROM dbo.TestRun
		where TestRunId = @TestRunId

		IF @CurrentResult IS NULL OR @CurrentResult <> 'RUNNING'
			THROW 50030, N'Test do przeniesinia nie jest Running', 1;

		UPDATE dbo.TestRun
		SET Result = 'ABORTED', EndedAt = SYSDATETIME()
		WHERE TestRunId = @TestRunId AND Result = 'RUNNING'

		IF @@ROWCOUNT = 0
			THROW 50030, N'Test mo¿na przenieœæ tylko gdy jest w toku', 1;

		INSERT INTO dbo.TestRun (DeviceId, StationId, StartedAt, Result, SoftwareVersion)
		SELECT DeviceId, @TargetStationId, SYSDATETIME(), 'RUNNING', SoftwareVersion
		FROM dbo.TestRun
		WHERE TestRunId = @TestRunId

		SET @NewTestRunId = SCOPE_IDENTITY()

	COMMIT
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0
	ROLLBACK;
	THROW;
END CATCH

END;
GO

BEGIN TRAN;
    DECLARE @New bigint;
    EXEC dbo.TransferRunningTest @TestRunId = 10, @TargetStationId = 1, @NewTestRunId = @New OUTPUT;     -- ma siê udaæ
    SELECT TestRunId, DeviceId, StationId, EndedAt, Result, SoftwareVersion
    FROM dbo.TestRun WHERE TestRunId IN (10, @New);
IF @@TRANCOUNT > 0 ROLLBACK;
GO
BEGIN TRAN;
    DECLARE @New bigint;
    EXEC dbo.TransferRunningTest @TestRunId = 10001, @TargetStationId = 2, @NewTestRunId = @New OUTPUT;  -- ma siê udaæ
    SELECT TestRunId, DeviceId, StationId, EndedAt, Result, SoftwareVersion
    FROM dbo.TestRun WHERE TestRunId IN (10001, @New);
IF @@TRANCOUNT > 0 ROLLBACK;
GO
BEGIN TRAN;
    DECLARE @New bigint;
    EXEC dbo.TransferRunningTest @TestRunId = 2, @TargetStationId = 1, @NewTestRunId = @New OUTPUT;      -- b³¹d 50030
IF @@TRANCOUNT > 0 ROLLBACK;
GO
BEGIN TRAN;
    DECLARE @New bigint;
    EXEC dbo.TransferRunningTest @TestRunId = 8, @TargetStationId = 999, @NewTestRunId = @New OUTPUT;    -- b³¹d 50031
IF @@TRANCOUNT > 0 ROLLBACK;
GO
SELECT @@TRANCOUNT AS OpenTran;                                                                          -- 0