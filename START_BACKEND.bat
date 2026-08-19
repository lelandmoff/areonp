@echo off
echo ========================================
echo   AREON BACKEND STARTUP
echo ========================================
echo.

echo [1/3] Checking MongoDB...
net start MongoDB >nul 2>&1
if %errorlevel% == 0 (
    echo    MongoDB started successfully
) else (
    echo    MongoDB already running or not installed
    echo    Make sure MongoDB is running before continuing
    pause
)

echo.
echo [2/3] Checking dependencies...
if not exist "node_modules\" (
    echo    Installing dependencies...
    call npm install
) else (
    echo    Dependencies OK
)

echo.
echo [3/3] Starting Areon Backend...
echo    Backend will start on port 3551
echo    Press Ctrl+C to stop
echo.
echo ========================================
node index.js

pause
