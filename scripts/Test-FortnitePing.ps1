param(
    [string]$HostName = "ping-nae.ds.on.epicgames.com",
    [ValidateRange(1, 500)]
    [int]$Count = 50
)

$ErrorActionPreference = "Stop"

Write-Host "Pinging $HostName ($Count requests)..."
Write-Host "This tests ICMP reachability, not Fortnite's exact gameplay traffic."

try {
    $results = Test-Connection -ComputerName $HostName -Count $Count -ErrorAction SilentlyContinue
} catch {
    Write-Error "Ping test failed: $($_.Exception.Message)"
    exit 1
}

$received = @($results | Where-Object { $_.Status -eq "Success" -or $_.ResponseTime -ge 0 })
$receivedCount = $received.Count
$lostCount = $Count - $receivedCount
$lossPercent = [math]::Round(($lostCount / $Count) * 100, 1)

if ($receivedCount -gt 0) {
    $times = @($received | ForEach-Object { [double]$_.ResponseTime })
    $average = [math]::Round(($times | Measure-Object -Average).Average, 1)
    $minimum = [math]::Round(($times | Measure-Object -Minimum).Minimum, 1)
    $maximum = [math]::Round(($times | Measure-Object -Maximum).Maximum, 1)

    Write-Host ""
    Write-Host "Received: $receivedCount / $Count"
    Write-Host "Packet loss: $lossPercent%"
    Write-Host "Latency (ms): min $minimum | average $average | max $maximum"
} else {
    Write-Host ""
    Write-Host "No replies received. Packet loss: 100%"
    Write-Host "The endpoint or network may block ICMP, so this alone does not prove Fortnite is unreachable."
    exit 1
}
