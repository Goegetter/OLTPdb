CREATE OR ALTER PROCEDURE dbo.SaveTestResult
    @DeviceId        int,
    @StationId       int,
    @StartedAt       datetime2(3),
    @EndedAt         datetime2(3),
    @Result          varchar(10),
    @SoftwareVersion varchar(20),
    @InsertionLoss   decimal(9,3),
    @SwitchTime      decimal(9,3),
    @TestRunId       bigint OUTPUT
AS
BEGIN

SET NOCOUNT ON
SET XACT_ABORT ON
SET @TestRunId = NULL

BEGIN TRY
	BEGIN TRAN
	
	IF EXISTS (SELECT 1 FROM dbo.TestRun 
				WHERE DeviceId  = @DeviceId AND StationId = @StationId AND StartedAt = @StartedAt)
		THROW 50001, N'Ten test zosta³ ju¿ zapisany.', 1;

	INSERT INTO dbo.TestRun
    (DeviceId, StationId, StartedAt, EndedAt, Result, SoftwareVersion)
	VALUES
    (@DeviceId, @StationId, @StartedAt, @EndedAt, @Result, @SoftwareVersion);

	DECLARE @NewId bigint = SCOPE_IDENTITY()

	INSERT INTO dbo.Measurement
    (TestRunId, MetricCode, MetricValue, UnitCode)
	VALUES
    (@NewId, 'INSERTION_LOSS', @InsertionLoss, 'dB'),
    (@NewId, 'SWITCH_TIME',    @SwitchTime,    'ms');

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
    DECLARE @Id bigint;
    EXEC dbo.SaveTestResult @DeviceId = 5, @StationId = 1,
         @StartedAt = '2026-11-28T12:00:00', @EndedAt = '2026-11-28T12:05:00',
         @Result = 'PASS', @SoftwareVersion = '2.1',
         @InsertionLoss = 1.2, @SwitchTime = 17.0, @TestRunId = @Id OUTPUT;
    EXEC dbo.SaveTestResult @DeviceId = 5, @StationId = 1,        -- to samo drugi raz
         @StartedAt = '2026-11-28T12:00:00', @EndedAt = '2026-11-28T12:05:00',
         @Result = 'PASS', @SoftwareVersion = '2.1',
         @InsertionLoss = 1.2, @SwitchTime = 17.0, @TestRunId = @Id OUTPUT;
GO
SELECT @@TRANCOUNT AS OpenTran; 