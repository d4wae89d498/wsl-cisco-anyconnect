# WSL 2 + Cisco AnyConnect VPN Workaround

Fixes WSL 2 networking issues when connected to Cisco AnyConnect VPN.  
This is a workaround for [microsoft/WSL#4277](https://github.com/microsoft/WSL/issues/4277).

---

## Quick Start

### Manual Fix (Double-click these batch files)

| File | When to use |
|------|-------------|
| `FixOnVpnOn.bat` | 🟢 After connecting to VPN |
| `FixOnVpnOff.bat` | 🔴 After disconnecting from VPN |

### Scheduled Tasks (Automatic)

| File | Purpose |
|------|---------|
| `InstallScheduledTasks.bat` | Install auto-fix on VPN connect/disconnect |
| `UninstallScheduledTasks.bat` | Remove scheduled tasks |
| `ShowTaskHistory.bat` | View task run history and VPN events |

---

## All Files

### Batch Files (Double-click to run)

| File | Description |
|------|-------------|
| `FixOnVpnOn.bat` | Fix WSL when VPN is ON (metric + DNS) |
| `FixOnVpnOff.bat` | Fix WSL when VPN is OFF (DNS only) |
| `InstallScheduledTasks.bat` | Setup automatic scheduled tasks |
| `UninstallScheduledTasks.bat` | Remove scheduled tasks |
| `ShowTaskHistory.bat` | View task history and logs |

### PowerShell Scripts

| File | Description |
|------|-------------|
| `setCiscoVpnMetric.ps1` | Sets VPN interface metric to 6000 |
| `setDns.ps1` | Updates WSL DNS (VPN DNS or public DNS) |
| `Install-ScheduledTasks.ps1` | Creates Windows Scheduled Tasks |
| `Uninstall-ScheduledTasks.ps1` | Removes Windows Scheduled Tasks |
| `Show-TaskHistory.ps1` | Shows task history and VPN events |

---

## How It Works

### Problem
When Cisco AnyConnect VPN connects, it changes network routing and breaks WSL 2 connectivity.

### Solution
1. **Interface Metric**: Set VPN adapter metric to 6000 so WSL traffic routes correctly
2. **DNS**: Update `/etc/resolv.conf` in WSL with appropriate DNS servers

### Scheduled Tasks
Tasks trigger on Cisco AnyConnect Event ID 3020 (VPN state change):
- **Interface Metric task**: Runs with admin privileges
- **DNS Update task**: Runs at logon and on VPN state change

---

## Configured WSL Distros

- Ubuntu

To add more distros, edit `setDns.ps1` and modify the `$distros` array.

---

## Manual PowerShell Commands

```powershell
# Fix interface metric (run as Admin)
Get-NetAdapter | Where-Object {$_.InterfaceDescription -Match "Cisco AnyConnect"} | Set-NetIPInterface -InterfaceMetric 6000

# Check current metric
Get-NetAdapter | Where-Object {$_.InterfaceDescription -Match "Cisco AnyConnect"} | Get-NetIPInterface | Select InterfaceAlias, InterfaceMetric

# Check DNS in WSL
wsl -d Ubuntu -- cat /etc/resolv.conf

# Test connectivity
wsl -d Ubuntu -- ping -c 2 google.com
```

---

## Troubleshooting

If scheduled tasks don't work:
1. Run `ShowTaskHistory.bat` to check task status
2. Use the manual batch files instead (`FixOnVpnOn.bat` / `FixOnVpnOff.bat`)
3. Reinstall tasks with `InstallScheduledTasks.bat`
