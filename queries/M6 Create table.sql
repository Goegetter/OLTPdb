USE mierniki
GO

CREATE TABLE dbo.typy_miernikow 
	(IdTypu int IDENTITY(1,1) PRIMARY KEY,
     Nazwa nvarchar(100) NOT NULL UNIQUE
	 )

CREATE TABLE dbo. mierniki
	(IdMiernika int PRIMARY KEY,
	 NrSer varchar(20) UNIQUE NOT NULL,
	 IdTypu int NOT NULL REFERENCES dbo.typy_miernikow (IdTypu)
	 )

CREATE TABLE dbo.kalibracje
	(IdKalibracji int PRIMARY KEY,
	 IdMiernika int NOT NULL REFERENCES dbo.mierniki (IdMiernika),
	 CzasStartu datetime2 NOT NULL,
	 WaznaDo datetime2 NULL,
	 Kto nvarchar(100) NOT NULL,
	 StatusTestu varchar(20) NOT NULL CONSTRAINT CK_status CHECK(StatusTestu IN ('IN_PROGRESS', 'OK', 'NOK')),
	 
	 CONSTRAINT CK_wazna CHECK(WaznaDo IS NULL  OR WaznaDo > CzasStartu)
	 )

CREATE UNIQUE INDEX idx_OneRun on dbo.kalibracje (IdMiernika) WHERE StatusTestu = 'IN_PROGRESS'

CREATE TABLE dbo.wielkosci (
    IdWielkosci int IDENTITY(1,1) PRIMARY KEY,
    Kod varchar(50) NOT NULL UNIQUE,
    Jednostka nvarchar(20) NOT NULL 
)

CREATE TABLE dbo.odchylki_biezace (
    IdTypu int NOT NULL REFERENCES dbo.typy_miernikow (IdTypu),
    IdWielkosci int NOT NULL REFERENCES dbo.wielkosci (IdWielkosci),
    Odchylka decimal(19,6) NOT NULL,
)

CREATE TABLE dbo.punkty_kalibracji (
    IdKalibracji int NOT NULL REFERENCES dbo.kalibracje (IdKalibracji),
    IdWielkosci int NOT NULL REFERENCES dbo.wielkosci (IdWielkosci),
    WartoscWzorcowa decimal(19,6) NOT NULL,
    WartoscZmierzona decimal(19,6) NOT NULL,
    OdchylkaUzyta decimal(19,6) NOT NULL,

	CONSTRAINT PK_punkty_kalibracji PRIMARY KEY (IdKalibracji, IdWielkosci),
	CONSTRAINT CK_punkty_odchylka CHECK (OdchylkaUzyta >= 0)
);