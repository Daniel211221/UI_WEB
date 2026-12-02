$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

$Python = Join-Path $ProjectRoot '.venv\Scripts\python.exe'
if (-not (Test-Path $Python)) {
    Write-Host 'Chua co .venv. Tao moi truong ao va cai dat dependencies truoc:' -ForegroundColor Yellow
    Write-Host '  py -3.11 -m venv .venv' -ForegroundColor Cyan
    Write-Host '  .\.venv\Scripts\python.exe -m pip install -r ml_service\requirements-api.txt' -ForegroundColor Cyan
    exit 1
}

$env:PYTHONIOENCODING = 'utf-8'
$env:PYTHONPATH = $ProjectRoot
Write-Host 'Starting Sentiment V2 Python API at http://127.0.0.1:8000' -ForegroundColor Cyan
& $Python -m uvicorn ml_service.app.main:app --host 127.0.0.1 --port 8000
