# WSL2 Cisco AnyConnect Workaround - Install Scheduled Tasks
# Run this script as Administrator!

$scriptDir = $PSScriptRoot
if (-not $scriptDir) { $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Install WSL VPN Scheduled Tasks" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Scripts location: $scriptDir"
Write-Host ""

# Check for admin privileges
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

$taskPath = "\WSL\"

# Delete existing tasks first
Write-Host "Removing existing tasks..." -ForegroundColor Yellow
Unregister-ScheduledTask -TaskPath $taskPath -TaskName "Update AnyConnect Adapter Interface Metric for WSL2" -Confirm:$false -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskPath $taskPath -TaskName "Update DNS in WSL2 Linux VMs" -Confirm:$false -ErrorAction SilentlyContinue

# Create WSL folder in Task Scheduler
try { 
    $schedule = New-Object -ComObject Schedule.Service
    $schedule.Connect()
    $rootFolder = $schedule.GetFolder("\")
    $rootFolder.CreateFolder($taskPath.TrimEnd("\"))
    Write-Host "[OK] Created WSL folder in Task Scheduler" -ForegroundColor Green
} catch {
    Write-Host "[INFO] WSL folder already exists" -ForegroundColor Cyan
}

# Get CIM trigger class for event-based triggers
$CIMTriggerClass = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler

# Helper function to create event trigger
function New-CiscoEventTrigger($eventId) {
    $trigger = New-CimInstance -CimClass $CIMTriggerClass -ClientOnly
    $trigger.Subscription = "<QueryList><Query Id=`"0`" Path=`"Cisco AnyConnect Secure Mobility Client`"><Select Path=`"Cisco AnyConnect Secure Mobility Client`">*[System[EventID=$eventId]]</Select></Query></QueryList>"
    $trigger.Enabled = $True
    return $trigger
}

# ============================================
# TASK 1: Update AnyConnect Adapter Interface Metric
# ============================================
Write-Host "`nCreating Task 1: Interface Metric Fix..." -ForegroundColor Cyan

$taskName1 = "Update AnyConnect Adapter Interface Metric for WSL2"
$action1 = New-ScheduledTaskAction -Execute "Powershell.exe" -Argument "-WindowStyle Hidden -NonInteractive -ExecutionPolicy Bypass -File `"$scriptDir\setCiscoVpnMetric.ps1`""

$triggers1 = @((New-CiscoEventTrigger 3020))

$settings1 = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew
$principal1 = New-ScheduledTaskPrincipal -UserId "$env:USERNAME" -RunLevel Highest -LogonType S4U

try {
    Register-ScheduledTask -TaskName $taskName1 -TaskPath $taskPath -Action $action1 -Trigger $triggers1 -Settings $settings1 -Principal $principal1 -Force | Out-Null
    Write-Host "[OK] Task 1 created" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Failed: $_" -ForegroundColor Red
}

# ============================================
# TASK 2: Update DNS in WSL2 Linux VMs
# ============================================
Write-Host "`nCreating Task 2: DNS Update..." -ForegroundColor Cyan

$taskName2 = "Update DNS in WSL2 Linux VMs"
$action2 = New-ScheduledTaskAction -Execute "Powershell.exe" -Argument "-WindowStyle Hidden -NonInteractive -ExecutionPolicy Bypass -File `"$scriptDir\setDns.ps1`""

$triggerLogon = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERNAME"
$triggers2 = @($triggerLogon, (New-CiscoEventTrigger 3020))

$settings2 = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew
$principal2 = New-ScheduledTaskPrincipal -UserId "$env:USERNAME" -LogonType S4U

try {
    Register-ScheduledTask -TaskName $taskName2 -TaskPath $taskPath -Action $action2 -Trigger $triggers2 -Settings $settings2 -Principal $principal2 -Force | Out-Null
    Write-Host "[OK] Task 2 created" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Failed: $_" -ForegroundColor Red
}

# ============================================
# Summary
# ============================================
Write-Host "`n========================================" -ForegroundColor Green
Write-Host " Installation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nTasks created in: Task Scheduler > WSL"
Write-Host "Trigger: Event ID 3020 (VPN state change)"
Write-Host ""
pause

