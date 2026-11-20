@echo off
title Technomous ML Service (FastAPI)
echo ====================================================
echo Khoi dong Technomous Python ML Service tren cong 8000...
echo ====================================================

cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" (
    echo [LOI] Khong tim thay moi truong ao .venv!
    echo Vui long tao .venv bang lenh: python -m venv .venv ^&^& pip install -r ml_service/requirements.txt
    pause
    exit /b 1
)

set PYTHONIOENCODING=utf-8
set PYTHONPATH=%~dp0ml_service

call .venv\Scripts\activate.bat
python -m uvicorn ml_service.app.main:app --host 0.0.0.0 --port 8000 --reload
pause
