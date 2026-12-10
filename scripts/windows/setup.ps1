# One-time setup on Windows: installs PHP dependencies, builds the Rust app,
# creates both SQLite databases and seeds the same 1,000 posts into each.
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."

Write-Host "== Laravel PHP app" -ForegroundColor Cyan
Push-Location "$root\php-app"
composer install --no-dev --optimize-autoloader --no-interaction
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
php artisan key:generate --force
New-Item -ItemType File -Force database\database.sqlite | Out-Null
php artisan migrate:fresh --force
php artisan db:seed --force
php artisan optimize
Pop-Location

Write-Host "== Laravel Rust app" -ForegroundColor Cyan
Push-Location "$root\rust-app"
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
cargo build --release
$exe = ".\target\release\laravel-rust-benchmark.exe"
& $exe key:generate --force
Remove-Item storage\app\database.sqlite* -ErrorAction SilentlyContinue
& $exe migrate --force
& $exe db:seed --force
Pop-Location

Write-Host "Setup done. Next: scripts\windows\start-php.ps1 and scripts\windows\start-rust.ps1" -ForegroundColor Green
