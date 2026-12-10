# Starts Laravel PHP the production way on Windows: nginx in front of a pool of
# php-cgi FastCGI workers (Windows has no php-fpm). Listens on http://127.0.0.1:8000
param(
    [string]$PhpCgi = "C:\webserver\php\php-cgi.exe",
    [string]$Nginx = "C:\webserver\nginx\nginx.exe",
    [int]$Workers = [Environment]::ProcessorCount,
    [switch]$Jit
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$prefix = "$PSScriptRoot\nginx"
New-Item -ItemType Directory -Force "$prefix\logs", "$prefix\temp" | Out-Null

$env:PHP_FCGI_MAX_REQUESTS = "0"
$opts = @("-d", "opcache.enable=1", "-d", "opcache.memory_consumption=256", "-d", "opcache.validate_timestamps=0")
if ($Jit) { $opts += @("-d", "opcache.jit=tracing", "-d", "opcache.jit_buffer_size=128M") }

$upstream = ""
for ($i = 1; $i -le $Workers; $i++) {
    $port = 9000 + $i
    Start-Process -FilePath $PhpCgi -ArgumentList ($opts + @("-b", "127.0.0.1:$port")) -WindowStyle Hidden
    $upstream += "        server 127.0.0.1:$port;`n"
}

$public = ("$root\php-app\public") -replace '\\', '/'
(Get-Content "$prefix\conf\nginx.conf.template" -Raw).
    Replace("__UPSTREAM__", $upstream).
    Replace("__ROOT__", $public) | Set-Content "$prefix\conf\nginx.conf" -Encoding ascii

Start-Process -FilePath $Nginx -ArgumentList @("-p", "$prefix\", "-c", "conf/nginx.conf") -WorkingDirectory $prefix -WindowStyle Hidden
Start-Sleep -Seconds 2
Write-Host "Laravel PHP: nginx + $Workers php-cgi workers on http://127.0.0.1:8000 (JIT: $Jit)" -ForegroundColor Green
Invoke-RestMethod http://127.0.0.1:8000/api/hello
