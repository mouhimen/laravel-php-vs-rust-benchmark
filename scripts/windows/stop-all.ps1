# Stops only the processes this benchmark started.
$prefix = "$PSScriptRoot\nginx"
$nginx = "C:\webserver\nginx\nginx.exe"
if (Test-Path "$prefix\logs\nginx.pid") { & $nginx -p "$prefix\" -c conf/nginx.conf -s stop }
Get-CimInstance Win32_Process -Filter "Name='php-cgi.exe'" |
    Where-Object { $_.CommandLine -match '127\.0\.0\.1:90\d\d' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Get-Process laravel-rust-benchmark -ErrorAction SilentlyContinue | Stop-Process -Force
Write-Host "Stopped benchmark servers." -ForegroundColor Yellow
