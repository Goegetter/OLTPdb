CREATE OR ALTER PROCEDURE dbo.FinishTest
@TestRunId bigint,
@Result varchar(10)

AS 
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	IF @Result IS NULL OR @Result NOT IN ('PASS', 'FAIL')
		THROW 50003, N'Przyjmuje tylko Fail lub Pass', 1;

	DECLARE @CurrentResult varchar(10)
	SELECT @CurrentResult = Result
	FROM dbo.TestRun
	WHERE TestRunId = @TestRunId;

	IF @CurrentResult IS NULL
		THROW 50002, N'Nie ma takiego Testu', 1;
	IF @CurrentResult IN ('PASS', 'FAIL', 'ABORTED')
		THROW 50002, N'Ten test jest ju¿ zakoñczony', 1;


	UPDATE dbo.TestRun
	SET 
	Result = @Result,
	EndedAt = SYSDATETIME()
	WHERE TestRunId = @TestRunId AND Result = 'RUNNING';

	IF @@ROWCOUNT = 0
		THROW 50002, N'Brak testu w toku o tym numerze.', 1;

END;
GO

BEGIN TRAN;
    EXEC dbo.FinishTest @TestRunId = 10001, @Result = 'PASS';
    SELECT Result, EndedAt FROM dbo.TestRun WHERE TestRunId = 10001;   -- PASS i data
ROLLBACK;



/*
UPDATE dbo.TestRun
SET Result = 'RUNNING'
WHERE TestRunId = 10001
*/