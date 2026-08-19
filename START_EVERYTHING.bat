@echo off
echo ========================================
echo   AREON - START EVERYTHING
echo ========================================
echo.

echo This will start:
echo   1. MongoDB
echo   2. Backend Server
echo   3. ngrok Tunnel
echo   4. Launcher (Dev Mode)
echo.
echo Press any key to continue or Ctrl+C to cancel...
pause >nul

echo.
echo ========================================
echo [1/4] Starting MongoDB...
echo ========================================
net start MongoDB >nul 2>&1
if %errorlevel% == 0 (
    echo    ✅ MongoDB started successfully
) else (
    echo    ⚠️  MongoDB already running or not installed
)

echo.
echo ========================================
echo [2/4] Starting Backend Server...
echo ========================================
start "Areon Backend" cmd /k "cd /d C:\Users\Willus\Documents\Areon && title Areon Backend && color 0A && echo Starting Backend... && node index.js"
timeout /t 3 /nobreak >nul
echo    ✅ Backend started on port 3551

echo.
echo ========================================
echo [3/4] Starting ngrok Tunnel...
echo ========================================

REM Check if ngrok is installed
where ngrok >nul 2>&1
if %errorlevel% == 0 (
    echo    This will create a public URL for your backend
    echo    IMPORTANT: Copy the HTTPS URL shown in the ngrok window!
    echo.
    start "ngrok Tunnel" cmd /k "title ngrok Tunnel && color 0B && ngrok http 3551"
    timeout /t 2 /nobreak >nul
    echo    ✅ ngrok tunnel starting...
) else (
    echo    ⚠️  ngrok NOT FOUND - Skipping...
    echo    Backend will be LOCAL ONLY (http://localhost:3551)
    echo.
    echo    To enable internet access:
    echo    1. Download ngrok: https://ngrok.com/download
    echo    2. Extract ngrok.exe to a folder
    echo    3. Add that folder to PATH or put ngrok.exe in C:\Windows\
    echo.
    timeout /t 3 /nobreak >nul
)

echo.
echo ========================================
echo [4/4] Starting Launcher (Dev Mode)...
echo ========================================
echo    Waiting 5 seconds for backend to initialize...
timeout /t 5 /nobreak >nul
start "Areon Launcher" cmd /k "cd /d C:\Users\Willus\Documents\Areon\Areon-Launcher-Tauri\AreonLauncher && title Areon Launcher (Dev) && color 0E && npm run tauri dev"
echo    ✅ Launcher starting...

echo.
echo ========================================
echo ✅ ALL SERVICES STARTED!
echo ========================================
echo.
echo Three windows should be open:
echo   1. Backend Server (Green) - http://localhost:3551
echo   2. ngrok Tunnel (Cyan) - COPY THE URL! (if installed)
echo   3. Launcher Dev (Yellow)
echo.
echo ⚠️  If ngrok didn't start, backend is LOCAL ONLY
echo.
echo NEXT STEPS:
echo   - If ngrok is running: Copy the HTTPS URL
echo   - If no ngrok: Backend runs at http://localhost:3551
echo.
echo Press any key to exit this window...
pause >nul
