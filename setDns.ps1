# WSL DNS Update Script for Cisco AnyConnect VPN
# Updates /etc/resolv.conf in WSL distros based on VPN connection status

$distros = @("Ubuntu") #, "NixOS")

# Try to get DNS servers from Cisco AnyConnect VPN adapter
$dnsServers = $null
try {
    $vpnAdapter = Get-NetAdapter | Where-Object InterfaceDescription -like "Cisco AnyConnect*" | Where-Object Status -eq "Up"
    if ($vpnAdapter) {
        $dnsServers = ($vpnAdapter | Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
    }
} catch {
    # Ignore errors - will fall through to default DNS
}

if ($dnsServers -and $dnsServers.Count -gt 0) {
    # VPN is connected with DNS servers - use VPN DNS
    $resolvContent = ($dnsServers | ForEach-Object { "nameserver $_" }) -join "\n"
    Write-Host "VPN connected - using VPN DNS: $($dnsServers -join ', ')"
} else {
    # VPN disconnected or no DNS - use public DNS (Cloudflare + Google)
    $resolvContent = "nameserver 1.1.1.1\nnameserver 8.8.8.8"
    Write-Host "VPN disconnected - using public DNS: 1.1.1.1, 8.8.8.8"
}

# Update DNS for each WSL distro
foreach ($distro in $distros) {
    try {
        wsl.exe -d $distro -u root -- bash -c "printf '$resolvContent\n' > /etc/resolv.conf" 2>$null
        Write-Host "  Updated DNS for $distro"
    } catch {
        Write-Host "  Failed to update DNS for $distro"
    }
}

