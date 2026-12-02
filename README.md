# InterviewLab

A small, self-contained SQL Server practice database: production test results of optical
switches (devices, test stations, test runs, measurements) plus one large table for index and
query-tuning exercises. All data is fictional. A few scripts rebuild everything from scratch,
so the database can be dropped and recreated at any time.

## Requirements

- SQL Server 2022 (16.x). The Developer and Express editions are fine.
  Only `04_big_test_run.sql` strictly needs 2022 (`GENERATE_SERIES`); the other scripts use
  nothing newer than SQL Server 2016, but have been tested on 2022 only.
- Permission to create a database on the instance.
- For the installer: PowerShell 5.1 or later and `sqlcmd` on the PATH.

## Quick start

```powershell
.\install.ps1 -Server "localhost"
```

| Option | Effect |
|---|---|
| `-Server` | Instance to use, for example `localhost\SQLEXPRESS`. Default: `localhost`. |
| `-SkipBigTable` | Skip the 1,000,000-row table (`04_big_test_run.sql`). |
| `-Recreate` | Drop an existing `InterviewLab` first (only if it carries the marker described below). |

The installer uses Windows authentication, runs the scripts in order and stops at the first error.

### Manual install

Open the scripts from the `sql` folder in SSMS (or Azure Data Studio) and run them in this
order: `01`, `02`, `03` and, if you want the large table, `04`. Each script switches to the
right database itself.

## What gets created

| Script | Result |
|---|---|
| `sql/01_create_database.sql` | The `InterviewLab` database (collation `Polish_CI_AS`, recovery model `SIMPLE`), marked with the extended property `CourseLab = 1`. Does nothing if it already exists. |
| `sql/02_schema.sql` | The five core tables, with keys and constraints. Drops them first. |
| `sql/03_seed_data.sql` | Starting data for the core tables. Refuses to run on non-empty tables. |
| `sql/04_big_test_run.sql` | `dbo.BigTestRun`, 1,000,000 rows, clustered primary key only. Drops it first. |
| `sql/90_drop_database.sql` | Drops `InterviewLab` (only if marked). Used by `-Recreate`. |

### Core tables

```mermaid
erDiagram
    DeviceModel ||--o{ Device : "ModelId"
    Device      ||--o{ TestRun : "DeviceId"
    Station     ||--o{ TestRun : "StationId"
    TestRun     ||--o{ Measurement : "TestRunId"
```

| Table | Key columns and rules |
|---|---|
| `DeviceModel` | `ModelId` (PK), `ModelCode` (unique), `PortCount` (> 0) |
| `Device` | `DeviceId` (PK), `SerialNo` (unique), `ModelId` (FK), `ProducedAt` |
| `Station` | `StationId` (PK), `SiteCode`, `StationCode`; `(SiteCode, StationCode)` unique |
| `TestRun` | `TestRunId` (bigint identity, PK), `DeviceId` and `StationId` (FKs), `StartedAt`, `EndedAt` (nullable), `Result` (`PASS`, `FAIL`, `RUNNING`, `ABORTED`), `SoftwareVersion`; `EndedAt >= StartedAt` |
| `Measurement` | `(TestRunId, MetricCode)` (PK), `MetricValue` (nullable, >= 0), `UnitCode`, `LowerLimit`, `UpperLimit` |

### Starting data

3 device models, 6 devices, 4 stations, 14 test runs and 22 measurements. It contains
deliberate edge cases: a device with no tests, two `RUNNING` tests, an `ABORTED` test, a test
that crosses midnight, a `NULL` measurement value, and two tests with the same start time on
different stations.

### BigTestRun

A wide table for practising indexes and execution plans. It starts with the clustered primary
key only, so every other index is yours to add.

| Column | Content |
|---|---|
| `Id` | 1 to 1,000,000 (clustered primary key) |
| `DeviceSerial` | `SN-000000` to `SN-099999`, 100,000 distinct values |
| `BatchNo` | text `0` to `4999`, 5,000 distinct values (text on purpose: comparing it with a number forces a conversion) |
| `StationId` | 1 to 50 |
| `StartedAt` | one row per minute, from 2025-01-01 00:01 to 2026-11-26 10:40 |
| `Result` | `PASS` 955,562 rows, `FAIL` 43,435 rows, `RUNNING` 1,003 rows |
| `DurationSec` | 60 to 659 |
| `Note` | `char(100)` padding that makes rows wider |

## Resetting

- Rerun `02_schema.sql` and `03_seed_data.sql` to restore the core tables and their data.
- Rerun `04_big_test_run.sql` to recreate `BigTestRun` without extra indexes.
- Run `.\install.ps1 -Recreate` to drop the whole database and build it again.

## The `CourseLab` marker

`01_create_database.sql` adds the extended property `CourseLab = 1` to the database. Every
other script checks for it first and stops if it is missing, so the scripts cannot damage an
unrelated database that happens to be called `InterviewLab`, or whatever database was selected
by mistake.

## Repository layout

```
install.ps1                  installer (sqlcmd, Windows authentication)
sql/01_create_database.sql   database and marker
sql/02_schema.sql            core tables
sql/03_seed_data.sql         starting data
sql/04_big_test_run.sql      large table (SQL Server 2022)
sql/90_drop_database.sql     teardown
```
