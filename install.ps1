#Requires -Version 5.1
<#
.SYNOPSIS
    Creates or resets the InterviewLab practice database on a SQL Server instance.

.DESCRIPTION
    Runs the scripts from the sql folder in order with sqlcmd and Windows authentication.
    Stops at the first error.

.PARAMETER Server
    SQL Server instance, for example "localhost" or "localhost\SQLEXPRESS". Default: localhost.

.PARAMETER SkipBigTable
    Skip sql\04_big_test_run.sql (the 1,000,000-row table, which needs SQL Server 2022).

.PARAMETER Recreate
    Drop an existing InterviewLab database first. Only a database carrying the CourseLab
    marker is dropped. All data in it is lost.

.EXAMPLE
    .\install.ps1 -Server "localhost\SQLEXPRESS"

.EXAMPLE
    .\install.ps1 -Recreate -SkipBigTable
#>
[CmdletBinding()]
param(
    [string]$Server = 'localhost',
    [switch]$SkipBigTable,
    [switch]$Recreate
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd was not found. Install the SQL Server command line utilities, or run the scripts from the sql folder in SSMS.'
}

$scripts = @()
if ($Recreate) { $scripts += '90_drop_database.sql' }
$scripts += '01_create_database.sql', '02_schema.sql', '03_seed_data.sql'
if (-not $SkipBigTable) { $scripts += '04_big_test_run.sql' }

foreach ($name in $scripts) {
    $path = Join-Path $PSScriptRoot (Join-Path 'sql' $name)
    Write-Host "==> $name"
    & sqlcmd -S $Server -E -C -b -I -f 65001 -i $path
    if ($LASTEXITCODE -ne 0) {
        throw "$name failed (sqlcmd exit code $LASTEXITCODE)."
    }
}

Write-Host 'InterviewLab is ready.'
