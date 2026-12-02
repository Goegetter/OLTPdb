CREATE OR ALTER PROCEDURE dbo.RestartTest
	@TestRunId bigint,
	@NewTestRunId bigint OUTPUT

AS
BEGIN

SET NOCOUNT ON
SET XACT_ABORT ON
SET @NewTestRunId = NULL

BEGIN TRY
	BEGIN TRANSACTION
		
		DECLARE 
			@CurrentDeviceId int,
			@CurrentStationId int,
			@CurrentResult varchar(10),
			@CurrentSoftwareVersion varchar(20)
		SELECT 
			@CurrentDeviceId = DeviceId,
			@CurrentStationId = StationId,
			@CurrentResult = Result,
			@CurrentSoftwareVersion = SoftwareVersion
		FROM dbo.TestRun
		WHERE @TestRunId = TestRunId

        IF @CurrentResult IS NULL OR @CurrentResult <> 'RUNNING'
            THROW 50020, N'Mo¿na zrestartowaæ tylko test ze statusem RUNNING.', 1;

		UPDATE dbo.TestRun
		SET 
			Result = 'ABORTED',
			EndedAt = SYSDATETIME()
		WHERE TestRunId = @TestRunId AND Result = 'RUNNING'

		IF @@ROWCOUNT = 0
			THROW 50020, N'Restartowaæ mo¿na, ale test jest w toku',1;

		INSERT INTO dbo.TestRun (DeviceId, StationId, StartedAt, Result, SoftwareVersion)
		VALUES (@CurrentDeviceId, @CurrentStationId, SYSDATETIME(), 'RUNNING', @CurrentSoftwareVersion)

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

begin tran;
DECLARE @NewId bigint 
exec dbo.RestartTest @TestRunId = 10001, @NewTestRunId = @NewId OUTPUT
rollback;