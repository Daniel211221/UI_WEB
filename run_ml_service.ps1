# Technomous Python ML Service Starter (PowerShell)
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "Khoi dong Technomous Python ML Service tren cong 8000..." -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

if (-not (Test-Path "$ScriptDir\.venv\Scripts\python.exe")) {
    Write-Host "[LOI] Khong tim thay moi truong ao .venv!" -ForegroundColor Red
    Write-Host "Vui long tao .venv bang lenh: python -m venv .venv; pip install -r ml_service/requirements.txt" -ForegroundColor Yellow
    exit 1
}

$env:PYTHONIOENCODING = "utf-8"
$env:PYTHONPATH = Join-Path $ScriptDir "ml_service"

& "$ScriptDir\.venv\Scripts\Activate.ps1"
python -m uvicorn ml_service.app.main:app --host 0.0.0.0 --port 8000 --reload
