# WSL2 Cisco AnyConnect - Show Scheduled Task History

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " WSL VPN Scheduled Tasks History" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Show current task status
Write-Host "=== Current Task Status ===" -ForegroundColor Yellow
$tasks = Get-ScheduledTask -TaskPath "\WSL\" -ErrorAction SilentlyContinue
if ($tasks) {
    $tasks | ForEach-Object {
        $info = Get-ScheduledTaskInfo -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue
        Write-Host ""
        Write-Host "Task: $($_.TaskName)" -ForegroundColor Cyan
        Write-Host "  State: $($_.State)"
        if ($info) {
            Write-Host "  Last Run: $($info.LastRunTime)"
            Write-Host "  Last Result: $($info.LastTaskResult)"
            Write-Host "  Next Run: $($info.NextRunTime)"
        }
    }
} else {
    Write-Host "No WSL scheduled tasks found." -ForegroundColor Gray
    Write-Host "Run Install-ScheduledTasks.ps1 as Admin to create them." -ForegroundColor Yellow
}

# Show recent Cisco VPN events
Write-Host ""
Write-Host "=== Recent Cisco VPN Events (last 20) ===" -ForegroundColor Yellow
$events = Get-WinEvent -LogName "Cisco AnyConnect Secure Mobility Client" -MaxEvents 20 -ErrorAction SilentlyContinue | 
    Where-Object { $_.Id -in @(3020, 3021, 3027) } |
    Select-Object TimeCreated, Id, @{N='Message';E={
        if ($_.Message.Length -gt 60) { $_.Message.Substring(0,60) + "..." } else { $_.Message }
    }}

if ($events) {
    $events | Format-Table -AutoSize
} else {
    Write-Host "No recent VPN events found." -ForegroundColor Gray
}

# Show Task Scheduler events for WSL tasks
Write-Host "=== Recent Task Scheduler Events (WSL tasks) ===" -ForegroundColor Yellow
$taskEvents = Get-WinEvent -LogName "Microsoft-Windows-TaskScheduler/Operational" -MaxEvents 100 -ErrorAction SilentlyContinue | 
    Where-Object { $_.Message -like "*WSL*" } |
    Select-Object -First 15 TimeCreated, Id, @{N='Message';E={
        if ($_.Message.Length -gt 70) { $_.Message.Substring(0,70) + "..." } else { $_.Message }
    }}

if ($taskEvents) {
    $taskEvents | Format-Table -AutoSize
} else {
    Write-Host "No recent task scheduler events for WSL tasks." -ForegroundColor Gray
}

Write-Host ""
pause

