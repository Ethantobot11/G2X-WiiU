# Listens for the Wii U UDP log broadcast and prints every line.
#
# The Wii U build of hxcpp sends its boot markers (and the G2X boot log)
# to 255.255.255.255:4405 when compiled with -D HXCPP_WIIU_UDP_LOG.
#
# Usage (PowerShell):
#   .\tools\udp-log.ps1
#
# If nothing arrives, allow UDP 4405 through the Windows firewall and make
# sure the console and the PC are on the same network.
#
# Stop any other running copy first: two listeners cannot share the port.

param([int]$Port = 4405)

$udp = New-Object System.Net.Sockets.UdpClient
$udp.ExclusiveAddressUse = $false
$udp.Client.SetSocketOption(
    [System.Net.Sockets.SocketOptionLevel]::Socket,
    [System.Net.Sockets.SocketOptionName]::ReuseAddress, $true)
try {
    $udp.Client.Bind((New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, $Port)))
} catch {
    Write-Host "Could not listen on UDP ${Port}: $($_.Exception.Message)"
    Write-Host "Is another udp-log.ps1 already running?"
    exit 1
}
$udp.EnableBroadcast = $true
Write-Host "Listening for Wii U logs on UDP $Port ... (Ctrl+C to stop)"

while ($true) {
    $remote = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, 0)
    try {
        $data = $udp.Receive([ref]$remote)
    } catch {
        Write-Host "receive error: $($_.Exception.Message)"
        Start-Sleep -Milliseconds 250
        continue
    }
    if ($data -ne $null -and $data.Length -gt 0) {
        $text = [Text.Encoding]::UTF8.GetString($data).TrimEnd()
        if ($text.Length -gt 0) {
            Write-Host ("[{0}] {1}" -f $remote.Address, $text)
        }
    }
}
