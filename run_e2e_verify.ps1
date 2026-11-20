# Technomous E2E Verification & Benchmark (PowerShell)
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "Chay kiem thu dau cuoi va do dac thuc te (E2E Benchmark)..." -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

if (-not (Test-Path "$ScriptDir\.venv\Scripts\python.exe")) {
    Write-Host "[LOI] Khong tim thay moi truong ao .venv!" -ForegroundColor Red
    exit 1
}

$env:PYTHONIOENCODING = "utf-8"
& "$ScriptDir\.venv\Scripts\Activate.ps1"
python ml_service\tests\verify_e2e_integration.py
