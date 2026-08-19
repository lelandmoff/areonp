@echo off
REM Open the inbound ports the backend uses so Radmin / LAN peers can reach it.
REM Must be run as Administrator (right-click -> Run as administrator).
REM Run once per machine; rules persist across reboots. Re-running is safe — it
REM deletes existing rules with the same name first.
REM
REM Ports:
REM   3551 / TCP   Backend HTTP API (auth, MCP, matchmaking ticket, session, etc.)
REM   8080 / TCP   Backend redirect API
REM   7777 / TCP   Backend XMPP + matchmaker WebSocket
REM   7777 / UDP   Magnesium / FortniteServer game traffic

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo *** This script must be run as Administrator. ***
    echo Right-click setup-firewall.bat and pick "Run as administrator".
    echo.
    pause
    exit /b 1
)

echo Adding Windows Firewall rules for Areon backend...
echo.

netsh advfirewall firewall delete rule name="Areon API"           >nul 2>&1
netsh advfirewall firewall delete rule name="Areon Redirect"      >nul 2>&1
netsh advfirewall firewall delete rule name="Areon Matchmaker"    >nul 2>&1
netsh advfirewall firewall delete rule name="Areon Game Server"   >nul 2>&1

netsh advfirewall firewall add rule name="Areon API"          dir=in action=allow protocol=TCP localport=3551 || goto :fail
netsh advfirewall firewall add rule name="Areon Redirect"     dir=in action=allow protocol=TCP localport=8080 || goto :fail
netsh advfirewall firewall add rule name="Areon Matchmaker"   dir=in action=allow protocol=TCP localport=7777 || goto :fail
netsh advfirewall firewall add rule name="Areon Game Server"  dir=in action=allow protocol=UDP localport=7777 || goto :fail

echo.
echo Done. Inbound rules are now in place for:
echo     3551 / TCP   (API)
echo     8080 / TCP   (Redirect)
echo     7777 / TCP   (Matchmaker WS)
echo     7777 / UDP   (Game server)
echo.
echo Radmin peers on your network can now reach this machine on those ports.
echo To undo:  netsh advfirewall firewall delete rule name="Areon API"   etc.
echo.
pause
exit /b 0

:fail
echo.
echo *** Failed to add at least one rule. Check the output above for details. ***
pause
exit /b 1
