/*
Napisz procedurê dbo.SaveTestResult, która zapisuje jeden test w TestRun i dwa pomiary w Measurement: INSERTION_LOSS (dB) i SWITCH_TIME (ms). Limity mog¹ zostaæ NULL.

Parametry: urz¹dzenie, stanowisko, start, koniec, wynik, wersja oprogramowania, dwie wartoœci pomiarów oraz OUTPUT z nowym TestRunId.

Zapisuje siê wszystko albo nic.
Wywo³uj¹cy dostaje informacjê o b³êdzie.
Dodaj dwa wywo³ania: poprawne i nieudane (tabela nie przyjmuje ujemnych pomiarów).
*/

CREATE OR ALTER PROCEDURE dbo.SaveTestResult
	@DeviceId int,
	@StationId int,
	@StartedAt datetime2(7),
	@EndedAt datetime2(7),
	@Result varchar(10),
	@SoftwareVersion varchar(20),
	@InsertionLoss decimal(9,3),
	@SwitchTime decimal(9,3),
	@TestRunId bigint OUTPUT

AS
BEGIN

SET NOCOUNT ON
SET XACT_ABORT ON
SET @TestRunId = NULL

BEGIN TRY
	BEGIN TRANSACTION

		IF @InsertionLoss < 0 OR @SwitchTime < 0
		THROW 50001, N'tabela nie przyjmuje ujemnych pomiarów', 1;
		
		INSERT INTO dbo.TestRun(DeviceId, StationId, StartedAt, EndedAt, Result, SoftwareVersion)
		VALUES (@DeviceId, @StationId, @StartedAt, @EndedAt, @result, @SoftwareVersion)

		SET @TestRunId = SCOPE_IDENTITY()

		INSERT INTO dbo.Measurement(TestRunId, MetricCode, MetricValue, UnitCode)
		VALUES (@TestRunId, 'INSERTION_LOSS', @InsertionLoss, 'dB')

		INSERT INTO dbo.Measurement(TestRunId, MetricCode, MetricValue, UnitCode)
		VALUES (@TestRunId, 'SWITCH_TIME', @SwitchTime, 'ms')

	COMMIT
END TRY

BEGIN CATCH
	IF XACT_STATE() <> 0
	ROLLBACK;
	THROW;
END CATCH
END


DECLARE @Id bigint;

BEGIN TRY
    EXEC dbo.SaveTestResult
        @DeviceId = 1, @StationId = 1,
        @StartedAt = '2026-12-02T12:00:00', @EndedAt = '2026-12-02T12:00:01',
        @Result = 'FAIL', @SoftwareVersion = '2.0',
        @InsertionLoss = -0.2, @SwitchTime = 0.1,
        @TestRunId = @Id OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Nr, ERROR_MESSAGE() AS Komunikat;   -- 547
END CATCH;

SELECT @Id AS Id;                                                -- NULL
SELECT * FROM dbo.TestRun WHERE StartedAt = '2026-12-02T12:00:00';  -- 0 wierszy