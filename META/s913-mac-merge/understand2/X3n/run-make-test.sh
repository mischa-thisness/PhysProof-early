#!/usr/bin/env bash
# usage: run-make-test.sh <tree> <label>   — full `make test` in a scratch tree, lake/lean/curl replaced by logging stubs.
U=$(cd "$(dirname "$0")" && pwd); cd "$1" || exit 2
for v in $(env | grep -o '^PHYSPROOF_[A-Z_]*'); do unset $v; done
export PATH=$U/fakebin:$PATH PYTHONDONTWRITEBYTECODE=1 XDG_CONFIG_HOME=$U/xdg WRANGLER_SEND_METRICS=false WRANGLER_LOG_PATH=$U/xdg/wrangler-logs CONTINUITY_SCREENSHOT_DIR=$U/shots
s=$(date +%s.%N); timeout 900 make test > "$U/runs/make-test-$2.out" 2>&1; rc=$?
printf 'make test [%s] rc=%s t=%.1fs\n' "$2" $rc "$(echo "$(date +%s.%N) - $s" | bc)"; tail -6 "$U/runs/make-test-$2.out"
