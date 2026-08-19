@echo off
echo ========================================
echo   AREON - STOP EVERYTHING
echo ========================================
echo.

echo Stopping all Areon services...
echo.

echo [1/4] Stopping Launcher...
taskkill /FI "WindowTitle eq Areon Launcher*" /F >nul 2>&1
taskkill /IM "areon-launcher.exe" /F >nul 2>&1
echo    ✅ Launcher stopped

echo.
echo [2/4] Stopping ngrok...
taskkill /IM ngrok.exe /F >nul 2>&1
taskkill /FI "WindowTitle eq ngrok*" /F >nul 2>&1
echo    ✅ ngrok stopped

echo.
echo [3/4] Stopping Backend...
taskkill /FI "WindowTitle eq Areon Backend*" /F >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon ^| find ":3551"') do taskkill /PID %%a /F >nul 2>&1
echo    ✅ Backend stopped

echo.
echo [4/4] Stopping MongoDB...
net stop MongoDB >nul 2>&1
if %errorlevel% == 0 (
    echo    ✅ MongoDB stopped
) else (
    echo    ⚠️  MongoDB not running or failed to stop
)

echo.
echo ========================================
echo ✅ ALL SERVICES STOPPED!
echo ========================================
echo.
pause
