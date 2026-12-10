# Starts the compiled Laravel Rust app (release build) on http://127.0.0.1:8001
$ErrorActionPreference = 'Stop'
$app = (Resolve-Path "$PSScriptRoot\..\..\rust-app").Path
Start-Process -FilePath "$app\target\release\laravel-rust-benchmark.exe" -ArgumentList "serve" -WorkingDirectory $app -WindowStyle Hidden
Start-Sleep -Seconds 2
Write-Host "Laravel Rust on http://127.0.0.1:8001" -ForegroundColor Green
Invoke-RestMethod http://127.0.0.1:8001/api/hello
