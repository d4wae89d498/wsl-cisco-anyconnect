@echo off
echo ========================================
echo  WSL Fix - VPN Disconnected
echo ========================================
echo.
echo Setting DNS to public servers (1.1.1.1, 8.8.8.8)...
powershell -ExecutionPolicy Bypass -File "%~dp0setDns.ps1"
echo.
echo Done!
pause
