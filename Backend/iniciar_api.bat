@echo off
cd /d "%~dp0"
if exist .venv\Scripts\activate.bat call .venv\Scripts\activate.bat
echo IP deste PC (use no SECRET_API_URL do ESP32):
ipconfig | findstr /i "IPv4"
echo.
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
pause
