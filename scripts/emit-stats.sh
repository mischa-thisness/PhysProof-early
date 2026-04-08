#!/bin/bash
# emit-stats.sh — Emit context and usage limit stats to the live dashboard
#
# Automatically queries the Anthropic OAuth API for real utilization data
# when no explicit values are provided. This is the SINGLE entry point
# for emitting all usage gauges.
#
# Usage:
#   ./scripts/emit-stats.sh                          # auto-query API (preferred)
#   ./scripts/emit-stats.sh <ctx_used> <ctx_total>   # override context values
#
# Context and limit values can also be passed via environment variables:
#   CTX_USED=250000 CTX_TOTAL=1000000 ./scripts/emit-stats.sh
#   H5_USED=62000 H5_TOTAL=100000 H5_RESET=7200 ./scripts/emit-stats.sh
#   D7_USED=350000 D7_TOTAL=1000000 D7_RESET=432000 ./scripts/emit-stats.sh

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

# Context window — from args or env (empty = not provided)
CTX_USED="${1:-${CTX_USED:-}}"
CTX_TOTAL="${2:-${CTX_TOTAL:-}}"

# Usage limits — from env (explicit overrides)
H5_USED="${H5_USED:-0}"
H5_TOTAL="${H5_TOTAL:-0}"
H5_RESET="${H5_RESET:-0}"
D7_USED="${D7_USED:-0}"
D7_TOTAL="${D7_TOTAL:-0}"
D7_RESET="${D7_RESET:-0}"

# If no explicit limit values provided, auto-query the OAuth API
if [ "$H5_TOTAL" -eq 0 ] 2>/dev/null && [ "$D7_TOTAL" -eq 0 ] 2>/dev/null; then
    if [ -x "$DIR/usage-stats.sh" ]; then
        API_JSON_FILE=$(mktemp /tmp/physproof-api-XXXXXX.json)
        trap "rm -f '$API_JSON_FILE'" EXIT
        "$DIR/usage-stats.sh" --json > "$API_JSON_FILE" 2>/dev/null || echo '{}' > "$API_JSON_FILE"
        # Parse the JSON and convert utilization percentages to used/total=100
        eval "$(python3 -c "
import json, sys, datetime

try:
    with open(sys.argv[1]) as f:
        d = json.load(f)
except:
    d = {}

h5 = d.get('five_hour_pct', -1)
d7 = d.get('seven_day_pct', -1)
h5_reset_iso = d.get('five_hour_resets', '')
d7_reset_iso = d.get('seven_day_resets', '')

# Convert percentages to used/total (total=100 so pct=used directly)
if h5 >= 0:
    print(f'H5_USED={round(h5)}')
    print('H5_TOTAL=100')
else:
    print('H5_USED=0')
    print('H5_TOTAL=0')

if d7 >= 0:
    print(f'D7_USED={round(d7)}')
    print('D7_TOTAL=100')
else:
    print('D7_USED=0')
    print('D7_TOTAL=0')

# Convert ISO reset times to seconds-from-now
now = datetime.datetime.now(datetime.timezone.utc)
for var, iso in [('H5_RESET', h5_reset_iso), ('D7_RESET', d7_reset_iso)]:
    if iso:
        try:
            reset_dt = datetime.datetime.fromisoformat(iso)
            secs = max(0, int((reset_dt - now).total_seconds()))
            print(f'{var}={secs}')
        except:
            print(f'{var}=0')
    else:
        print(f'{var}=0')
" "$API_JSON_FILE" 2>/dev/null)" 2>/dev/null || true
        rm -f "$API_JSON_FILE"
    fi
fi

# Emit context window: use explicit values if provided, otherwise auto-detect from JSONL
if [ -n "$CTX_TOTAL" ] && [ "$CTX_TOTAL" -gt 0 ] 2>/dev/null; then
    "$DIR/emit-context.sh" "${CTX_USED:-0}" "$CTX_TOTAL"
else
    "$DIR/emit-context.sh"
fi

# Emit usage limits if available
if [ "$H5_TOTAL" -gt 0 ] 2>/dev/null || [ "$D7_TOTAL" -gt 0 ] 2>/dev/null; then
    "$DIR/emit-limits.sh" "$H5_USED" "$H5_TOTAL" "$H5_RESET" "$D7_USED" "$D7_TOTAL" "$D7_RESET"
fi

# Emit session vitals
if [ -f "$DIR/session-vitals.py" ]; then
    VITALS=$(python3 "$DIR/session-vitals.py" 2>/dev/null)
    if [ -n "$VITALS" ] && [ "$VITALS" != "{}" ]; then
        "$DIR/emit.sh" vitals "" "$VITALS"
    fi
fi

# Mark stats as emitted (gates Agent spawning via enforce-briefing-ingestion hook)
PROJECT_DIR="$(cd "$DIR/.." && pwd)"
date -Iseconds > "${PROJECT_DIR}/.emit-stats-done"
