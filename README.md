# Laravel PHP vs Laravel Rust: a real benchmark

The **same tiny JSON API** built twice, once with **Laravel PHP 13** and once with **[Laravel Rust](https://laravel.com/rust)** (beta, announced 1 Dec 2026), then load-tested on the same Windows PC with the same tool.

Made for the Take Away Supports video *Laravel PHP vs Laravel Rust* by **Abd Almouhimen Shamout** ([mouhimen.dev](https://mouhimen.dev)).

## Watch and read

- 🎬 **Video:** [Laravel PHP vs Rust: Which Is Faster? (Real Benchmark)](https://youtu.be/2w1MheyJihE), part of the [Laravel & PHP APIs playlist](https://www.youtube.com/playlist?list=PLYdpn7kZJ_gE)
- 📝 **Full written guide:** [Laravel PHP vs Laravel Rust: Real Benchmark Results](https://mouhimen.dev/2026/12/11/laravel-php-vs-rust/) on mouhimen.dev
- 📺 **Channel:** [Take Away Supports](https://www.youtube.com/@TakeAwaySupports), with weekly practical IT fixes and hands-on tutorials

## What is tested

Both apps expose identical endpoints and return identical JSON:

| Endpoint | What it measures |
|---|---|
| `GET /api/hello` | Framework overhead: route + small JSON response, no I/O |
| `GET /api/posts` | A typical API read: the 20 most viewed of 1,000 posts in SQLite (query builder) |
| `GET /api/compute` | CPU work: count the prime numbers below 20,000 (same loop in both languages) |

- Laravel PHP: `php-app/` — `app/Http/Controllers/BenchmarkController.php`, `routes/api.php`
- Laravel Rust: `rust-app/` — `src/http/handlers/benchmark.rs`, `src/routes/api.rs`

Both seed the same 1,000 posts (`database/seeders`).

## How each app runs (production-style)

- **Laravel PHP**: `APP_ENV=production`, `APP_DEBUG=false`, `composer install --no-dev -o`, `php artisan optimize`, OPcache on. Served by **nginx + one php-cgi FastCGI worker per CPU thread** (Windows has no php-fpm).
- **Laravel Rust**: `cargo build --release`, one native binary (Axum + Tokio).

## Run it yourself on Windows

Requirements: PHP 8.3+ with `pdo_sqlite`, Composer, nginx, Rust 1.99+ (with VS C++ Build Tools), and [oha](https://github.com/hatoo/oha) (`winget install hatoo.oha`).

```powershell
git clone https://github.com/mouhimen/laravel-php-vs-rust-benchmark
cd laravel-php-vs-rust-benchmark
.\scripts\windows\setup.ps1        # install, build, migrate, seed both apps
.\scripts\windows\start-php.ps1    # nginx + php-cgi pool on :8000 (add -Jit to try the PHP JIT)
.\scripts\windows\start-rust.ps1   # release binary on :8001
.\scripts\windows\bench.ps1        # writes results\summary.md
.\scripts\windows\stop-all.ps1
```

The paths of `php-cgi.exe` and `nginx.exe` default to `C:\webserver\...`; pass `-PhpCgi` and `-Nginx` to `start-php.ps1` if yours differ.

Linux/macOS: start PHP on :8000 and Rust on :8001, then run `scripts/linux/bench.sh`.

## Results

Measured on the video's PC (Ryzen 7 7735HS, 16 threads, Windows 11), 50 connections, 20 s per run. Full table: [`results/summary.md`](results/summary.md).

| Endpoint | Laravel PHP | Laravel Rust | Rust vs PHP |
|---|---:|---:|---:|
| `/api/hello` | 1,027 req/s | 63,064 req/s | **61x** |
| `/api/posts` (SQLite) | 873 req/s | 21,934 req/s | **25x** |
| `/api/compute` (CPU) | 413 req/s | 10,926 req/s | **26.5x** |
| Peak RAM under load | ~880 MB (16 workers) | ~35 MB | |

Your numbers will differ with your hardware and OS (PHP on Linux with php-fpm usually does better than nginx + php-cgi on Windows); the ratio is what matters.

## Read the numbers honestly

- This is a small, simple app. Real apps spend much of their time waiting on databases and other services, so the gap is usually smaller than in a pure framework test.
- Laravel Rust is in **beta** (0.x); APIs can change before 1.0.
- Laravel PHP is **not** being replaced. Taylor Otwell: Laravel PHP "is not going anywhere" and both frameworks are developed in parallel ([letter](https://laravel.com/blog/a-letter-to-the-laravel-community)).
- Laravel's own benchmark on Laravel Cloud: [laravel.com/blog/laravel-rust-benchmark](https://laravel.com/blog/laravel-rust-benchmark).

## License

MIT
