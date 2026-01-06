@echo off
echo Uninstalling WSL VPN Scheduled Tasks (Admin required)...
powershell -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0Uninstall-ScheduledTasks.ps1\"'"

