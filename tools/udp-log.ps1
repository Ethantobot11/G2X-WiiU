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

param([int]$Port = 4405)

$udp = New-Object System.Net.Sockets.UdpClient $Port
$udp.EnableBroadcast = $true
Write-Host "Listening for Wii U logs on UDP $Port ... (Ctrl+C to stop)"

$remote = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, 0)
while ($true) {
    $data = $udp.Receive([ref]$remote)
    $text = [Text.Encoding]::UTF8.GetString($data).TrimEnd()
    Write-Host ("[{0}] {1}" -f $remote.Address, $text)
}
