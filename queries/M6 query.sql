DECLARE @Id int = 1

CREATE INDEX idx_kalibracje ON dbo.kalibracje (IdMiernika, PerformedAt) INCLUDE(WaznaDo, StatusTestu)
SELECT CzasStartu, WaznaDo, StatusTestu
FROM dbo.kalibracje
WHERE IdMiernika = @Id
ORDER BY CzasStartu DESC;