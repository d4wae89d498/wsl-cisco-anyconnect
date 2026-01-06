@echo off
echo Installing WSL VPN Scheduled Tasks (Admin required)...
powershell -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0Install-ScheduledTasks.ps1\"'"

