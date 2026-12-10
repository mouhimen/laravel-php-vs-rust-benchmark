# Runs the same load test against both apps and writes results\summary.md
# Requires oha (winget install hatoo.oha). Start both apps first.
param(
    [string]$Duration = "20s",
    [int]$Connections = 50,
    [string[]]$Endpoints = @("hello", "posts", "compute")
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$out = "$root\results"
New-Item -ItemType Directory -Force "$out\raw" | Out-Null

$apps = [ordered]@{
    "Laravel PHP"  = @{ Url = "http://127.0.0.1:8000"; Procs = @("php-cgi", "nginx") }
    "Laravel Rust" = @{ Url = "http://127.0.0.1:8001"; Procs = @("laravel-rust-benchmark") }
}

function MemoryMB($names) {
    $sum = (Get-Process -Name $names -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum
    [math]::Round($sum / 1MB, 1)
}

$rows = @()
foreach ($ep in $Endpoints) {
    foreach ($name in $apps.Keys) {
        $app = $apps[$name]
        $url = "$($app.Url)/api/$ep"
        Write-Host "== $name  /api/$ep  ($Duration, $Connections connections)" -ForegroundColor Cyan
        oha -z 5s -c $Connections --no-tui --output-format quiet $url | Out-Null   # warm-up
        $file = "$out\raw\$($name -replace ' ', '-')-$ep.json".ToLower()
        $job = Start-Job { param($n) $peak = 0; while ($true) { $m = (Get-Process -Name $n -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum; if ($m -gt $peak) { $peak = $m; Set-Content "$env:TEMP\bench-peak.txt" $peak }; Start-Sleep -Milliseconds 500 } } -ArgumentList (,$app.Procs)
        oha -z $Duration -c $Connections --no-tui --output-format json -o $file $url
        Stop-Job $job; Remove-Job $job
        $peakMB = [math]::Round(([double](Get-Content "$env:TEMP\bench-peak.txt")) / 1MB, 1)
        Remove-Item "$env:TEMP\bench-peak.txt" -ErrorAction SilentlyContinue
        $r = Get-Content $file -Raw | ConvertFrom-Json
        $rows += [pscustomobject]@{
            Endpoint = "/api/$ep"
            App      = $name
            RPS      = [math]::Round($r.summary.requestsPerSec, 0)
            P50ms    = [math]::Round($r.latencyPercentiles.p50 * 1000, 2)
            P99ms    = [math]::Round($r.latencyPercentiles.p99 * 1000, 2)
            Success  = "{0:P1}" -f $r.summary.successRate
            PeakMB   = $peakMB
        }
        Write-Host ("   {0:N0} req/s, p50 {1} ms, p99 {2} ms, peak RAM {3} MB" -f $rows[-1].RPS, $rows[-1].P50ms, $rows[-1].P99ms, $peakMB)
    }
}

$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
$lines = @(
    "# Results",
    "",
    "Machine: $cpu, $([Environment]::ProcessorCount) threads, $([math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)) GB RAM, $((Get-CimInstance Win32_OperatingSystem).Caption)",
    "Load: oha, $Connections connections, $Duration per run after a 5 s warm-up. Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm')",
    "",
    "| Endpoint | App | Requests/sec | p50 (ms) | p99 (ms) | Success | Peak RAM (MB) |",
    "|---|---|---:|---:|---:|---:|---:|"
)
foreach ($r in $rows) { $lines += "| $($r.Endpoint) | $($r.App) | $($r.RPS) | $($r.P50ms) | $($r.P99ms) | $($r.Success) | $($r.PeakMB) |" }
$lines += ""
foreach ($ep in $Endpoints) {
    $php = ($rows | Where-Object { $_.Endpoint -eq "/api/$ep" -and $_.App -eq "Laravel PHP" }).RPS
    $rs = ($rows | Where-Object { $_.Endpoint -eq "/api/$ep" -and $_.App -eq "Laravel Rust" }).RPS
    if ($php -gt 0) { $lines += "- /api/$ep : Laravel Rust handled **{0:N1}x** the requests per second of Laravel PHP" -f ($rs / $php) }
}
$lines | Set-Content "$out\summary.md" -Encoding utf8
Write-Host "`nSaved $out\summary.md" -ForegroundColor Green
Get-Content "$out\summary.md"
