@echo off
title Technomous E2E Verification & Benchmark
echo ====================================================
echo Chay kiem thu dau cuoi va do dac thuc te (E2E Benchmark)...
echo ====================================================

cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" (
    echo [LOI] Khong tim thay moi truong ao .venv!
    echo Vui long tao .venv bang lenh: python -m venv .venv
    pause
    exit /b 1
)

set PYTHONIOENCODING=utf-8
call .venv\Scripts\activate.bat
python ml_service\tests\verify_e2e_integration.py
pause
