@echo off
REM Enable and start the MongoDB service so the backend can connect.
REM Right-click -> Run as administrator.
REM
REM Idempotent: re-running is safe. Sets the service to start automatically
REM on every boot, then starts it now.

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo *** This script must be run as Administrator. ***
    echo Right-click enable-mongodb.bat and pick "Run as administrator".
    echo.
    pause
    exit /b 1
)

echo Setting MongoDB service to start automatically on boot...
sc config MongoDB start= auto
if errorlevel 1 (
    echo *** Failed to reconfigure MongoDB service. Is MongoDB installed?
    pause
    exit /b 1
)

echo Starting MongoDB service...
sc start MongoDB
if errorlevel 1 (
    echo Note: "service already running" is fine. Anything else means MongoDB failed to start - check Event Viewer.
)

echo.
echo Current state:
sc query MongoDB

echo.
echo MongoDB should now be listening on localhost:27017.
echo You can verify with:  netstat -ano -p tcp ^| findstr :27017
echo Then run start.bat to boot the backend.
echo.
pause
