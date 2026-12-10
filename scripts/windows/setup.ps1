# One-time setup on Windows: installs PHP dependencies, builds the Rust app,
# creates both SQLite databases and seeds the same 1,000 posts into each.
# Native tools (composer, cargo) write progress to stderr, which Windows
# PowerShell 5.1 turns into terminating errors under 'Stop', so we check exit codes instead.
$ErrorActionPreference = 'Continue'
$root = Resolve-Path "$PSScriptRoot\..\.."

function Invoke-Step {
    param([string]$Exe, [Parameter(ValueFromRemainingArguments)] $Rest)
    & $Exe @Rest 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { throw "Failed ($LASTEXITCODE): $Exe $Rest" }
}

Write-Host "== Laravel PHP app" -ForegroundColor Cyan
Push-Location "$root\php-app"
Invoke-Step composer install --no-dev --optimize-autoloader --no-interaction
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
Invoke-Step php artisan key:generate --force
New-Item -ItemType File -Force database\database.sqlite | Out-Null
Invoke-Step php artisan migrate:fresh --force
Invoke-Step php artisan db:seed --force
Invoke-Step php artisan optimize
Pop-Location

Write-Host "== Laravel Rust app" -ForegroundColor Cyan
Push-Location "$root\rust-app"
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
Invoke-Step cargo build --release
$exe = ".\target\release\laravel-rust-benchmark.exe"
Invoke-Step $exe key:generate --force
Remove-Item storage\app\database.sqlite* -ErrorAction SilentlyContinue
Invoke-Step $exe migrate --force
Invoke-Step $exe db:seed --force
Pop-Location

Write-Host "Setup done. Next: scripts\windows\start-php.ps1 and scripts\windows\start-rust.ps1" -ForegroundColor Green
