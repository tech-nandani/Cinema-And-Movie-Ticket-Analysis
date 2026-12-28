$ErrorActionPreference = "Stop"

$mysqlExe   = "C:\Program Files\MySQL\MySQL Server 26.10\bin\mysql.exe"
$scriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$backupFile = Join-Path $scriptDir "CineScope_Full_Backup.sql"
$verifyFile = Join-Path $scriptDir "verify_cinescope.sql"

if (-not (Test-Path $mysqlExe)) {
    throw "mysql.exe not found at: $mysqlExe"
}
if (-not (Test-Path $backupFile)) {
    throw "Backup file not found at: $backupFile"
}

Write-Host "Checking MySQL2610 service..." -ForegroundColor Cyan
$svc = Get-Service -Name "MySQL2610" -ErrorAction SilentlyContinue
if ($null -eq $svc) {
    Write-Warning "Service MySQL2610 not found. Attempting connection to localhost:3306 anyway..."
} elseif ($svc.Status -ne "Running") {
    Write-Host "Starting MySQL2610 service..." -ForegroundColor Yellow
    Start-Service -Name "MySQL2610"
}

$secPwd = Read-Host "Enter your MySQL root@localhost password" -AsSecureString
$bstr   = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secPwd)
$plainPwd = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$env:MYSQL_PWD = $plainPwd
try {
    Write-Host "`n[1/2] Importing CineScope_Full_Backup.sql into MySQL..." -ForegroundColor Cyan
    Get-Content -Raw -Encoding UTF8 $backupFile | & $mysqlExe -u root --host=localhost --port=3306 --default-character-set=utf8mb4
    if ($LASTEXITCODE -ne 0) {
        throw "Import failed with exit code $LASTEXITCODE."
    }
    Write-Host "Import completed with 0 errors!" -ForegroundColor Green

    Write-Host "`n[2/2] Running verification queries..." -ForegroundColor Cyan
    Get-Content -Raw -Encoding UTF8 $verifyFile | & $mysqlExe -u root --host=localhost --port=3306 --table
    if ($LASTEXITCODE -ne 0) {
        throw "Verification failed with exit code $LASTEXITCODE."
    }
    Write-Host "`nDone! Expected counts: dim_sources=3, dim_calendar=365, dim_movies=20, fact_movie_budgets=34, fact_box_office_records=206, fact_daily_collections=35" -ForegroundColor Green
}
finally {
    Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue
    $plainPwd = $null
}
