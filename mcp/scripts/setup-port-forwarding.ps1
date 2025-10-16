# WSL 2 Port Forwarding Script for MCP Gateway
# This script forwards port 7350 from WSL 2 to Windows localhost
# Run this script as Administrator on Windows whenever WSL restarts

$wslIp = bash.exe -c "hostname -I | awk '{print `$1}'"
$port = 7350

Write-Host "WSL 2 IP Address: $wslIp"
Write-Host "Setting up port forwarding for MCP Gateway on port $port..."

# Remove existing port forwarding if it exists
netsh interface portproxy delete v4tov4 listenport=$port listenaddress=0.0.0.0 2>$null

# Add new port forwarding from Windows to WSL 2
netsh interface portproxy add v4tov4 listenport=$port listenaddress=0.0.0.0 connectport=$port connectaddress=$wslIp

# Add firewall rule if it doesn't exist
$firewallRuleName = "MCP Gateway Port $port"
if (-not (Get-NetFirewallRule -DisplayName $firewallRuleName -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName $firewallRuleName -Direction Inbound -LocalPort $port -Protocol TCP -Action Allow
    Write-Host "Firewall rule created for port $port"
}

Write-Host ""
Write-Host "✅ Port forwarding configured successfully!"
Write-Host "Windows localhost:$port → WSL 2 $wslIp:$port"
Write-Host ""
Write-Host "Test the connection:"
Write-Host "  Invoke-WebRequest -Uri http://localhost:$port/sse"
Write-Host ""
Write-Host "To remove port forwarding later:"
Write-Host "  netsh interface portproxy delete v4tov4 listenport=$port listenaddress=0.0.0.0"