# Results

Machine: AMD Ryzen 7 7735HS with Radeon Graphics, 16 threads, 23 GB RAM, Microsoft Windows 11 Pro
Load: oha, 50 connections, 20s per run after a 5 s warm-up. Date: 2026-12-11 00:03 (Riyadh)

| Endpoint | App | Requests/sec | p50 (ms) | p99 (ms) | Success | Peak RAM (MB) |
|---|---|---:|---:|---:|---:|---:|
| /api/hello | Laravel PHP | 1027 | 42.66 | 126.49 | 100.0% | 842.1 |
| /api/hello | Laravel Rust | 63064 | 0.68 | 2.05 | 100.0% | 20.8 |
| /api/posts | Laravel PHP | 873 | 50.47 | 144.25 | 100.0% | 881.4 |
| /api/posts | Laravel Rust | 21934 | 2.19 | 3.69 | 100.0% | 35.1 |
| /api/compute | Laravel PHP | 413 | 104.14 | 353.96 | 100.0% | 880.7 |
| /api/compute | Laravel Rust | 10926 | 4.44 | 9.24 | 100.0% | 24.9 |

- /api/hello : Laravel Rust handled **61.4x** the requests per second of Laravel PHP
- /api/posts : Laravel Rust handled **25.1x** the requests per second of Laravel PHP
- /api/compute : Laravel Rust handled **26.5x** the requests per second of Laravel PHP

## Notes

- PHP 8.5.9 (ZTS, x64) as nginx 1.30.8 + 16 php-cgi FastCGI workers, OPcache on, JIT off. Rust 1.100.1 release build. oha 1.17.0 ran on the same PC, sharing the CPU with both servers.
- An earlier run 7 minutes before gave similar numbers (PHP 1194 / 964 / 521 req/s, Rust 67439 / 24895 / 12995 req/s), so expect about 15-20% run-to-run variation.
- Peak RAM is the working set of all server processes (16 php-cgi + nginx, or the one Rust binary).
- PHP JIT (`start-php.ps1 -Jit`): with `opcache.jit=tracing`, several php-cgi workers crashed under load on this ZTS Windows build (access violation in php8ts.dll), so no JIT numbers are published. A single JIT worker ran fine.
- Windows has no php-fpm. On Linux with php-fpm, PHP usually does better, so treat the ratio as the story, not the exact number.
