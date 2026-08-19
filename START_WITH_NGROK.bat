@echo off
echo ========================================
echo   AREON BACKEND + NGROK STARTUP
echo ========================================
echo.

echo [1/4] Starting MongoDB...
net start MongoDB >nul 2>&1
if %errorlevel% == 0 (
    echo    MongoDB started successfully
) else (
    echo    MongoDB already running
)

echo.
echo [2/4] Starting Backend...
start "Areon Backend" cmd /k "cd /d C:\Users\Willus\Documents\Areon && node index.js"
timeout /t 3 /nobreak >nul
echo    Backend started on port 3551

echo.
echo [3/4] Starting ngrok tunnel...
echo    This will create a public URL for your backend
start "ngrok" cmd /k "ngrok http 3551"

echo.
echo [4/4] Setup Complete!
echo ========================================
echo.
echo IMPORTANT:
echo 1. Wait for ngrok to show the HTTPS URL
echo 2. Copy the URL (looks like: https://abc-123.ngrok-free.dev)
echo 3. Update launcher config with that URL
echo.
echo Backend running at: http://localhost:3551
echo.
echo Press any key to continue...
pause >nul
