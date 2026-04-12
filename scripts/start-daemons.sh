#!/bin/bash
# start-daemons.sh — Start metric daemons for live dashboard feeds
#
# Starts: emit-sysmetrics.py (CPU/RAM/load/lean every 30s)
#         push-inverter.sh (battery/solar/light/birds every 60s)
#
# Safe to call multiple times — kills existing daemons first.
# Called by `make session` and `make metrics`.

set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Kill existing daemons
if [ -f "$PROJECT_DIR/.sysmetrics.pid" ]; then
    pid=$(cat "$PROJECT_DIR/.sysmetrics.pid" 2>/dev/null)
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
        kill "$pid" 2>/dev/null
    fi
    rm -f "$PROJECT_DIR/.sysmetrics.pid"
fi

if [ -f "$PROJECT_DIR/.inverter.pid" ]; then
    pid=$(cat "$PROJECT_DIR/.inverter.pid" 2>/dev/null)
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
        kill "$pid" 2>/dev/null
    fi
    rm -f "$PROJECT_DIR/.inverter.pid"
fi

# Start sysmetrics
if command -v python3 &>/dev/null && python3 -c "import psutil" 2>/dev/null; then
    python3 "$SCRIPT_DIR/emit-sysmetrics.py" --interval 30 &
    echo $! > "$PROJECT_DIR/.sysmetrics.pid"
    echo "   Sysmetrics daemon: PID $! (30s interval)"
else
    echo "   Sysmetrics: skipped (psutil not installed)"
fi

# Start inverter (needs .env with HA_URL/HA_TOKEN)
if [ -f "$PROJECT_DIR/.env" ] && grep -q "HA_URL" "$PROJECT_DIR/.env" 2>/dev/null; then
    bash "$SCRIPT_DIR/push-inverter.sh" --loop 60 &
    echo $! > "$PROJECT_DIR/.inverter.pid"
    echo "   Inverter daemon: PID $! (60s interval)"
else
    echo "   Inverter: skipped (no .env or HA_URL)"
fi
