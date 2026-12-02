@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Python virtual environment not found.
  echo Run these commands first:
  echo   py -3.11 -m venv .venv
  echo   .venv\Scripts\python.exe -m pip install -r ml_service\requirements-api.txt
  pause
  exit /b 1
)
set PYTHONIOENCODING=utf-8
set PYTHONPATH=%CD%
echo Starting Sentiment V2 Python API at http://127.0.0.1:8000
.venv\Scripts\python.exe -m uvicorn ml_service.app.main:app --host 127.0.0.1 --port 8000
endlocal
