@echo off
echo ========================================
echo   AREON - START EVERYTHING (LOCAL)
echo ========================================
echo.

echo This will start (WITHOUT ngrok):
echo   1. MongoDB
echo   2. Backend Server (localhost:3551)
echo   3. Launcher (Dev Mode)
echo.
echo Press any key to continue or Ctrl+C to cancel...
pause >nul

echo.
echo ========================================
echo [1/3] Starting MongoDB...
echo ========================================
net start MongoDB >nul 2>&1
if %errorlevel% == 0 (
    echo    ✅ MongoDB started successfully
) else (
    echo    ⚠️  MongoDB already running or not installed
)

echo.
echo ========================================
echo [2/3] Starting Backend Server...
echo ========================================
start "Areon Backend" cmd /k "cd /d C:\Users\Willus\Documents\Areon && title Areon Backend && color 0A && echo Starting Backend on http://localhost:3551 && node index.js"
timeout /t 5 /nobreak >nul
echo    ✅ Backend started on http://localhost:3551

echo.
echo ========================================
echo [3/3] Starting Launcher (Dev Mode)...
echo ========================================
start "Areon Launcher" cmd /k "cd /d C:\Users\Willus\Documents\Areon\Areon-Launcher-Tauri\AreonLauncher && title Areon Launcher (Dev) && color 0E && npm run tauri dev"
echo    ✅ Launcher starting...

echo.
echo ========================================
echo ✅ ALL SERVICES STARTED!
echo ========================================
echo.
echo Two windows should be open:
echo   1. Backend Server (Green) - http://localhost:3551
echo   2. Launcher Dev (Yellow)
echo.
echo ⚠️  Backend is LOCAL ONLY (not accessible from internet)
echo    To enable internet access, install ngrok:
echo    https://ngrok.com/download
echo.
echo Press any key to exit this window...
pause >nul
