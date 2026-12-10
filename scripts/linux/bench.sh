#!/usr/bin/env bash
# Same test on Linux/macOS. Start Laravel PHP on :8000 (php-fpm + nginx, or Octane)
# and Laravel Rust on :8001 (cargo run --release -- serve) first. Needs oha.
set -euo pipefail
DURATION=${DURATION:-20s}; CONNECTIONS=${CONNECTIONS:-50}
for ep in hello posts compute; do
  for app in "Laravel PHP|8000" "Laravel Rust|8001"; do
    name=${app%|*}; port=${app#*|}
    oha -z 5s -c "$CONNECTIONS" --no-tui --output-format quiet "http://127.0.0.1:$port/api/$ep" >/dev/null
    echo "== $name /api/$ep"
    oha -z "$DURATION" -c "$CONNECTIONS" --no-tui "http://127.0.0.1:$port/api/$ep" | grep -E "Requests/sec|50.00%|99.00%|Success rate"
  done
done
