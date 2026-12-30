$ErrorActionPreference = 'Stop'

$backupDirectory = Join-Path $env:LOCALAPPDATA 'FortnitePerformanceToolkit'
$backupFile = Join-Path $backupDirectory 'backup.json'
$profile = @(
    @{ Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'AllowAutoGameMode'; Value = 1 },
    @{ Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'AutoGameModeEnabled'; Value = 1 },
    @{ Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_Enabled'; Value = 0 },
    @{ Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'AppCaptureEnabled'; Value = 0 }
)

function Save-OriginalSettings {
    if (Test-Path $backupFile) {
        return
    }

    New-Item -ItemType Directory -Path $backupDirectory -Force | Out-Null
    $original = foreach ($entry in $profile) {
        $keyExists = Test-Path $entry.Path
        $valueExists = $false
        $oldValue = $null

        if ($keyExists) {
            $properties = Get-ItemProperty -Path $entry.Path -ErrorAction SilentlyContinue
            $property = $properties.PSObject.Properties[$entry.Name]
            if ($null -ne $property) {
                $valueExists = $true
                $oldValue = $property.Value
            }
        }

        [pscustomobject]@{
            Path = $entry.Path
            Name = $entry.Name
            KeyExisted = $keyExists
            ValueExisted = $valueExists
            Value = $oldValue
        }
    }

    $activePowerText = (& powercfg /getactivescheme 2>$null | Out-String)
    $powerMatch = [regex]::Match($activePowerText, '[0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}')
    $activePowerGuid = if ($powerMatch.Success) { $powerMatch.Value } else { $null }

    [pscustomobject]@{ SavedAt = (Get-Date).ToString('o'); Values = @($original); PowerScheme = $activePowerGuid } |
        ConvertTo-Json -Depth 5 |
        Set-Content -LiteralPath $backupFile -Encoding UTF8
}

function Apply-Profile {
    Save-OriginalSettings
    foreach ($entry in $profile) {
        New-Item -Path $entry.Path -Force | Out-Null
        New-ItemProperty -Path $entry.Path -Name $entry.Name -PropertyType DWord -Value $entry.Value -Force | Out-Null
    }

    $highPerformanceGuid = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
    $availablePlans = (& powercfg /list 2>$null | Out-String)
    if ($availablePlans -match [regex]::Escape($highPerformanceGuid)) {
        & powercfg /setactive $highPerformanceGuid | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host 'Windows did not switch power plans; your current plan was left active.' -ForegroundColor Yellow
        } else {
            Write-Host 'Power plan: High performance (if available on this PC).'
        }
    } else {
        Write-Host 'High performance power plan is not available; your current plan was left active.' -ForegroundColor Yellow
    }

    Write-Host "`nApplied: Windows Game Mode on; background game capture off." -ForegroundColor Green
    Write-Host 'Your original Windows values and power plan are saved for Restore. Restart Fortnite before comparing.'
    Write-Host 'FPS gains depend on your PC and may be small. High performance mode can use more power and create more heat.'
}

function Restore-Profile {
    if (-not (Test-Path $backupFile)) {
        Write-Host "`nNo saved backup was found, so there is nothing to restore." -ForegroundColor Yellow
        return
    }

    $backup = Get-Content -LiteralPath $backupFile -Raw | ConvertFrom-Json
    foreach ($entry in $backup.Values) {
        if ($entry.ValueExisted) {
            if (-not (Test-Path $entry.Path)) {
                New-Item -Path $entry.Path -Force | Out-Null
            }
            New-ItemProperty -Path $entry.Path -Name $entry.Name -PropertyType DWord -Value ([int]$entry.Value) -Force | Out-Null
        } else {
            Remove-ItemProperty -Path $entry.Path -Name $entry.Name -ErrorAction SilentlyContinue
        }
    }

    if ($backup.PowerScheme -match '^[0-9a-fA-F-]{36}$') {
        & powercfg /setactive $backup.PowerScheme | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host 'Could not restore the previous power plan; select it in Windows Power settings.' -ForegroundColor Yellow
        }
    }

    Remove-Item -LiteralPath $backupFile -Force
    Write-Host "`nRestored the Windows values saved before the first Apply." -ForegroundColor Green
    Write-Host 'Restart Fortnite for the restored settings to take effect.'
}

function Test-ConnectionQuality {
    $hostName = 'ping-nae.ds.on.epicgames.com'
    $count = 50
    Write-Host "`nPinging $hostName ($count requests). This is an ICMP route check, not Fortnite gameplay traffic."
    $replies = @(Test-Connection -ComputerName $hostName -Count $count -ErrorAction SilentlyContinue)
    $times = @($replies | ForEach-Object { [double]$_.ResponseTime })
    $received = $times.Count
    $loss = [math]::Round((($count - $received) / $count) * 100, 1)
    if ($received -eq 0) {
        Write-Host 'No replies. The endpoint or network may block ping; this does not prove Fortnite is unreachable.' -ForegroundColor Yellow
        return
    }

    $average = [math]::Round(($times | Measure-Object -Average).Average, 1)
    $minimum = [math]::Round(($times | Measure-Object -Minimum).Minimum, 1)
    $maximum = [math]::Round(($times | Measure-Object -Maximum).Maximum, 1)
    Write-Host "Received: $received/$count | Loss: $loss% | Min/avg/max: $minimum/$average/$maximum ms"
    Write-Host 'For actual match quality, also check Fortnite network stats while playing.'
}

if ($env:OS -ne 'Windows_NT') {
    Write-Error 'This utility is for Windows.'
    exit 1
}

while ($true) {
    Write-Host "`nFORTNITE PERFORMANCE TOOLKIT" -ForegroundColor Cyan
    Write-Host '1. Apply safe Windows gaming profile'
    Write-Host '2. Restore saved Windows settings'
    Write-Host '3. Check ping and packet loss'
    Write-Host '4. Exit'
    $choice = Read-Host 'Choose 1-4'

    try {
        switch ($choice) {
            '1' { Apply-Profile }
            '2' { Restore-Profile }
            '3' { Test-ConnectionQuality }
            '4' { return }
            default { Write-Host 'Choose 1, 2, 3, or 4.' -ForegroundColor Yellow }
        }
    } catch {
        Write-Host "`nSomething went wrong: $($_.Exception.Message)" -ForegroundColor Red
    }
}
