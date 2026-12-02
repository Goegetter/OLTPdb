DECLARE @Id bigint;

BEGIN TRY
    EXEC dbo.SaveTestResult
        @DeviceId = 5, @StationId = 1,
        @StartedAt = '2026-11-27T09:00:00', @EndedAt = '2026-11-27T09:05:00',
        @Result = 'FAIL', @SoftwareVersion = '2.1',
        @InsertionLoss = 1.300, @SwitchTime = -1.000,
        @TestRunId = @Id OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Nr, ERROR_MESSAGE() AS Komunikat;   -- 547
END CATCH;

-- Nie powinno byæ wiersza z 09:00
SELECT * FROM dbo.TestRun WHERE DeviceId = 5;