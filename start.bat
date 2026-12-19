@echo off
setlocal
cd /d "%~dp0"
title SpareX Launcher
echo ==========================================
echo   SpareX - starting application
echo ==========================================

where python >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Python was not found. Install Python 3.11 or 3.12 and tick "Add python.exe to PATH".
  pause
  exit /b 1
)
where npm >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js / npm was not found. Install Node.js LTS from https://nodejs.org
  pause
  exit /b 1
)

if not exist ".env" (
  copy ".env.example" ".env" >nul
  echo Created .env from .env.example
)

if not exist "backend\venv\Scripts\python.exe" (
  echo [1/3] Creating Python virtual environment...
  python -m venv backend\venv
  if errorlevel 1 (
    echo [ERROR] Could not create the virtual environment.
    pause
    exit /b 1
  )
)
if not exist "backend\venv\.installed" (
  echo [2/3] Installing backend packages - this can take a few minutes...
  backend\venv\Scripts\python.exe -m pip install --upgrade pip
  backend\venv\Scripts\python.exe -m pip install -r backend\requirements.txt
  if errorlevel 1 (
    echo [ERROR] Backend package installation failed. See the message above.
    pause
    exit /b 1
  )
  echo ok> backend\venv\.installed
)
if not exist "frontend\node_modules" (
  echo [3/3] Installing frontend packages - this can take a few minutes...
  pushd frontend
  call npm install
  if errorlevel 1 (
    popd
    echo [ERROR] Frontend package installation failed. See the message above.
    pause
    exit /b 1
  )
  popd
)

echo Starting backend on http://127.0.0.1:8000 ...
start "SpareX Backend" cmd /k "cd /d %~dp0backend && venv\Scripts\python.exe -m uvicorn app.main:app --port 8000"
echo Starting frontend on http://localhost:5173 ...
start "SpareX Frontend" cmd /k "cd /d %~dp0frontend && npm run dev"

echo Waiting for servers to start...
timeout /t 8 >nul
start http://localhost:5173
echo.
echo SpareX is running. Two black windows opened - keep them open while you use the app.
echo Close those two windows to stop SpareX.
echo If the browser shows an error, wait 10 seconds and press F5.
pause
