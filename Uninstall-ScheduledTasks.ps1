# WSL2 Cisco AnyConnect Workaround - Uninstall Scheduled Tasks
# Run this script as Administrator!

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Uninstall WSL VPN Scheduled Tasks" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check for admin privileges
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

$taskPath = "\WSL\"

Write-Host "Removing scheduled tasks..." -ForegroundColor Yellow

# Remove Task 1
try {
    Unregister-ScheduledTask -TaskPath $taskPath -TaskName "Update AnyConnect Adapter Interface Metric for WSL2" -Confirm:$false -ErrorAction Stop
    Write-Host "[OK] Removed: Interface Metric task" -ForegroundColor Green
} catch {
    Write-Host "[SKIP] Interface Metric task not found" -ForegroundColor Gray
}

# Remove Task 2
try {
    Unregister-ScheduledTask -TaskPath $taskPath -TaskName "Update DNS in WSL2 Linux VMs" -Confirm:$false -ErrorAction Stop
    Write-Host "[OK] Removed: DNS Update task" -ForegroundColor Green
} catch {
    Write-Host "[SKIP] DNS Update task not found" -ForegroundColor Gray
}

# Try to remove the WSL folder
try {
    $schedule = New-Object -ComObject Schedule.Service
    $schedule.Connect()
    $rootFolder = $schedule.GetFolder("\")
    $rootFolder.DeleteFolder("WSL", 0)
    Write-Host "[OK] Removed: WSL folder from Task Scheduler" -ForegroundColor Green
} catch {
    Write-Host "[INFO] WSL folder not empty or not found" -ForegroundColor Gray
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host " Uninstallation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nScheduled tasks have been removed."
Write-Host "You can still use the batch files manually."
Write-Host ""
pause

