@echo off
echo ========================================
echo  WSL Fix - VPN Connected
echo ========================================
echo.
echo 1. Setting VPN interface metric to 6000 (Admin required)...
powershell -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0setCiscoVpnMetric.ps1\"' -Wait"
echo.
echo 2. Setting DNS to VPN servers...
powershell -ExecutionPolicy Bypass -File "%~dp0setDns.ps1"
echo.
echo Done!
pause
