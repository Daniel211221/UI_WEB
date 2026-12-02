[CmdletBinding()]
param(
    [string]$SqlServer = 'localhost',
    [int]$Port = 1433,
    [string]$DatabaseName = 'Technomous_DB_R3_FINAL'
)

$ErrorActionPreference = 'Stop'

if ($DatabaseName -ne 'Technomous_DB_R3_FINAL') {
    throw "Safety stop: expected database Technomous_DB_R3_FINAL; received '$DatabaseName'. Edit the script only after reviewing the connection target."
}

if ([string]::IsNullOrWhiteSpace($env:JAVA_HOME) -or !(Test-Path -LiteralPath (Join-Path $env:JAVA_HOME 'bin\java.exe'))) {
    throw 'Set JAVA_HOME to a JDK 21 folder in this PowerShell session before configuring Tomcat.'
}

$javaVersion = (& (Join-Path $env:JAVA_HOME 'bin\java.exe') -version 2>&1 | Select-Object -First 1)
if ($javaVersion -notmatch 'version "21\.') {
    throw "JDK 21 is required. Detected: $javaVersion"
}

$env:DB_URL = "jdbc:sqlserver://$SqlServer`:$Port;databaseName=$DatabaseName;encrypt=false;trustServerCertificate=true;"
$env:DB_USER = Read-Host 'SQL Server application login (not the website demo username)'
if ([string]::IsNullOrWhiteSpace($env:DB_USER)) { throw 'DB_USER cannot be blank.' }

$securePassword = Read-Host 'SQL Server application password (hidden input)' -AsSecureString
if ($securePassword.Length -eq 0) { throw 'DB_PASSWORD cannot be blank.' }
$pointer = [IntPtr]::Zero
try {
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    $env:DB_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
}
finally {
    if ($pointer -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    }
    $securePassword.Dispose()
}

$env:ML_SERVICE_MODE = 'PRIMARY'
$env:ML_SERVICE_BASE_URL = 'http://127.0.0.1:8000'
$env:ML_SERVICE_TIMEOUT_MS = '800'

Write-Host "DB_URL: $env:DB_URL"
Write-Host "DB_USER: $env:DB_USER"
Write-Host 'DB_PASSWORD: [set; value hidden]'
Write-Host "ML_SERVICE_MODE: $env:ML_SERVICE_MODE"
Write-Host "ML_SERVICE_BASE_URL: $env:ML_SERVICE_BASE_URL"
Write-Host 'Environment variables are scoped to this PowerShell process. Start Tomcat from this same session.'
