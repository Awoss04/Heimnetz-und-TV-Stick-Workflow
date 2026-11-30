<#
.SYNOPSIS
    Anonymisierte Windows-Diagnose & paralleler ADB-Port-5555-Scan für Remote-Einsätze ([B]).
.DESCRIPTION
    Erstellt ein isoliertes Sitzungsverzeichnis unter $env:TEMP\heimnetz_session_<TIMESTAMP>,
    misst WLAN-Link, Gateway-Ping, DNS-Latenz und scannt das lokale /24-Subnetz parallel
    per System.Net.Sockets.TcpClient in < 3 Sekunden auf Port 5555.
    Mit -Cleanup wird der temporäre Sitzungsordner rückstandslos gelöscht.
#>
param(
    [ValidateSet("vorher", "nachher")]
    [string]$Phase = "vorher",
    [string]$SessionDir = "",
    [switch]$Cleanup
)

$ErrorActionPreference = "SilentlyContinue"

if ($Cleanup) {
    if ($SessionDir -and (Test-Path $SessionDir)) {
        Remove-Item -Path $SessionDir -Recurse -Force
        Write-Host "CLEANUP_VERIFIED: $( -not (Test-Path $SessionDir) )"
    } else {
        $targets = Get-ChildItem -Path $env:TEMP -Directory -Filter "heimnetz_session_*"
        foreach ($t in $targets) {
            Remove-Item -Path $t.FullName -Recurse -Force
        }
        $remaining = (Get-ChildItem -Path $env:TEMP -Directory -Filter "heimnetz_session_*").Count
        Write-Host "CLEANUP_VERIFIED: $($remaining -eq 0)"
    }
    exit 0
}

if (-not $SessionDir) {
    $ts = Get-Date -Format "yyyyMMdd_HHmmss"
    $SessionDir = Join-Path $env:TEMP "heimnetz_session_$ts"
}
New-Item -ItemType Directory -Path $SessionDir -Force | Out-Null
$LogFile = Join-Path $SessionDir "diag_$Phase.txt"

function Write-Log {
    param([string]$Text)
    $Text | Tee-Object -FilePath $LogFile -Append
}

Write-Log "========================================================================"
Write-Log " Remote-Diagnose (Windows) | Phase: $Phase | Zeit: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Log " SessionDir: $SessionDir"
Write-Log "========================================================================"

Write-Log "`n[1/5] WLAN-Schnittstelle (ohne SSID/MAC)"
$wlanInfo = netsh wlan show interfaces | Select-String "Funktyp|Kanal|Signal|Empfangsrate|Übertragungsrate|Radio type|Channel|Signal|Receive rate|Transmit rate"
if ($wlanInfo) {
    $wlanInfo | ForEach-Object { Write-Log ("  " + $_.Line.Trim()) }
} else {
    Write-Log "  Kein aktives WLAN-Interface (LAN/Ethernet aktiv)."
}

Write-Log "`n[2/5] Nachbar-WLAN-Kanalscan (anonymisiert, ohne SSID/BSSID)"
$netScan = netsh wlan show networks mode=bssid 2>$null
if ($netScan) {
    $channels = @()
    $curSignal = ""
    foreach ($line in $netScan) {
        if ($line -match '^\s*Signal\s*:\s*(.+)$') {
            $curSignal = $Matches[1].Trim()
        } elseif ($line -match '^\s*(?:Kanal|Channel)\s*:\s*(\d+)') {
            $ch = $Matches[1].Trim()
            if ($curSignal) {
                $channels += "Kanal $ch (Signal $curSignal)"
            } else {
                $channels += "Kanal $ch"
            }
            $curSignal = ""
        }
    }
    if ($channels.Count -gt 0) {
        $channels | Group-Object | Sort-Object Count -Descending | Select-Object -First 15 | ForEach-Object {
            Write-Log ("  - {0}x | {1}" -f $_.Count, $_.Name)
        }
    } else {
        Write-Log "  Keine Nachbar-Kanäle über netsh erfasst."
    }
} else {
    Write-Log "  WLAN-Umgebungsscan nicht verfügbar."
}

Write-Log "`n[3/5] Gateway & DNS-Server"
$defaultRoute = Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1
$gw = $defaultRoute.NextHop
$dnsServers = (Get-DnsClientServerAddress -InterfaceIndex $defaultRoute.InterfaceIndex -AddressFamily IPv4).ServerAddresses
Write-Log "  Gateway : $gw"
Write-Log ("  DNS     : " + ($dnsServers -join ", "))

Write-Log "`n[4/5] Gateway-Ping (10 Pings) & DNS-Aufloesung"
if ($gw) {
    $pings = Test-Connection -ComputerName $gw -Count 10
    if ($pings) {
        $times = $pings | ForEach-Object {
            if ($null -ne $_.ResponseTime) { $_.ResponseTime }
            elseif ($null -ne $_.Latency) { $_.Latency }
        } | Where-Object { $null -ne $_ }
        if ($times) {
            $stats = $times | Measure-Object -Minimum -Average -Maximum
            $loss = [math]::Max(0, (10 - $times.Count) * 10)
            Write-Log ("  Gateway-Ping: Min={0} ms | Avg={1:N1} ms | Max={2} ms | Loss={3}%" -f $stats.Minimum, $stats.Average, $stats.Maximum, $loss)
        } else {
            Write-Log "  Gateway-Ping: Keine Latenzwerte ermittelbar."
        }
    }
}
foreach ($label in @("System-DNS", "1.1.1.1", "9.9.9.9")) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    if ($label -eq "System-DNS") {
        $res = Resolve-DnsName -Name "example.com" -QuickTimeout
    } else {
        $res = Resolve-DnsName -Name "example.com" -Server $label -QuickTimeout
    }
    $sw.Stop()
    if ($res) {
        Write-Log ("  DNS {0,-10}: {1:N1} ms" -f $label, $sw.Elapsed.TotalMilliseconds)
    } else {
        Write-Log ("  DNS {0,-10}: Timeout/Fehler" -f $label)
    }
}

Write-Log "`n[5/5] Paralleler ADB-Port-5555-Scan (/24-Subnetz)"
if ($gw -and ($gw -match '^(\d+\.\d+\.\d+)\.\d+$')) {
    $prefix = $Matches[1]
    $timeoutMs = 500
    $tasks = @()
    for ($i = 1; $i -le 254; $i++) {
        $ip = "$prefix.$i"
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($ip, 5555, $null, $null)
        $tasks += [PSCustomObject]@{ IP = $ip; Client = $client; Handle = $iar }
    }
    Start-Sleep -Milliseconds $timeoutMs
    $found = @()
    foreach ($t in $tasks) {
        try {
            if ($t.Handle.IsCompleted -and $t.Client.Connected) {
                $t.Client.EndConnect($t.Handle)
                $found += $t.IP
            }
        } catch {} finally {
            $t.Client.Close()
        }
    }
    if ($found.Count -gt 0) {
        foreach ($f in $found) { Write-Log "  ADB_FOUND:$f" }
    } else {
        Write-Log "  Kein offener Port 5555 gefunden (ggf. Router-Geraeteliste oder 5s-USB-Trick nutzen)."
    }
}

Write-Log "`n========================================================================"
Write-Log " Diagnose abgeschlossen. Aufraeumen am Ende mit:"
Write-Log " .\remote_diag.ps1 -Cleanup -SessionDir `"$SessionDir`""
Write-Log "========================================================================"
