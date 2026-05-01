#!/bin/bash
# start-daemons.sh — Start metric daemons for live dashboard feeds
#
# Starts: emit-sysmetrics.py (CPU/RAM/load/lean every 30s)
#         push-inverter.sh (battery/solar/light/birds every 60s)
#
# Safe to call multiple times — kills existing daemons first.
# Called by `make session` and `make metrics`.
#
# Uses .daemon-registry.json for lifecycle management:
#   - Tracks PID, start time, interval, heartbeat
#   - Detects stale heartbeats (3x interval = dead)
#   - Auto-restarts dead daemons

set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
REGISTRY="$PROJECT_DIR/.daemon-registry.json"

# ── Registry helpers ──────────────────────────────────────────────
update_registry() {
    local name="$1" pid="$2" interval="$3"
    local now
    now=$(date +%s)

    # Read existing or create new
    if [ -f "$REGISTRY" ]; then
        local tmp
        tmp=$(python3 -c "
import json, sys
r = json.load(open('$REGISTRY'))
r.setdefault('daemons', {})['$name'] = {
    'pid': $pid, 'interval': $interval,
    'started': $now, 'heartbeat': $now
}
json.dump(r, sys.stdout, indent=2)
" 2>/dev/null)
        if [ -n "$tmp" ]; then
            echo "$tmp" > "$REGISTRY"
        fi
    else
        python3 -c "
import json, sys
r = {'daemons': {'$name': {
    'pid': $pid, 'interval': $interval,
    'started': $now, 'heartbeat': $now
}}}
json.dump(r, sys.stdout, indent=2)
" > "$REGISTRY"
    fi
}

check_daemon_alive() {
    local name="$1"
    if [ ! -f "$REGISTRY" ]; then
        return 1
    fi

    local pid
    pid=$(python3 -c "
import json
r = json.load(open('$REGISTRY'))
d = r.get('daemons', {}).get('$name', {})
print(d.get('pid', 0))
" 2>/dev/null)

    if [ -z "$pid" ] || [ "$pid" = "0" ]; then
        return 1
    fi

    if kill -0 "$pid" 2>/dev/null; then
        # Check heartbeat freshness
        local stale
        stale=$(python3 -c "
import json, time
r = json.load(open('$REGISTRY'))
d = r.get('daemons', {}).get('$name', {})
hb = d.get('heartbeat', 0)
interval = d.get('interval', 60)
stale = (time.time() - hb) > (interval * 3)
print('stale' if stale else 'fresh')
" 2>/dev/null)
        if [ "$stale" = "stale" ]; then
            echo "   $name: PID $pid alive but heartbeat stale — restarting"
            kill "$pid" 2>/dev/null
            sleep 1
            return 1
        fi
        echo "   $name: already running (PID $pid, heartbeat fresh)"
        return 0
    fi

    return 1
}

kill_daemon() {
    local name="$1"

    # 1. Try registry first (cheap, accurate when registry is fresh)
    if [ -f "$REGISTRY" ]; then
        local pid
        pid=$(python3 -c "
import json
r = json.load(open('$REGISTRY'))
print(r.get('daemons', {}).get('$name', {}).get('pid', 0))
" 2>/dev/null)
        if [ -n "$pid" ] && [ "$pid" != "0" ] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null
        fi
    fi

    # 2. Try legacy PID file
    local pid_file="$PROJECT_DIR/.${name}.pid"
    if [ -f "$pid_file" ]; then
        local pid
        pid=$(cat "$pid_file" 2>/dev/null)
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null
        fi
        rm -f "$pid_file"
    fi

    # 3. pgrep for ORPHANS — daemons alive but not in registry or PID file.
    #    (Fixes session 248 bug: two push-inverter daemons ran side-by-side.)
    #    Uses anchored patterns against the full command line so shell/IDE
    #    processes that mention the daemon name in a string don't match.
    local pattern=""
    case "$name" in
        sysmetrics) pattern="^[0-9]+ python3? [^ ]*emit-sysmetrics\.py" ;;
        inverter)   pattern="^[0-9]+ bash [^ ]*push-inverter\.sh --loop" ;;
    esac
    if [ -n "$pattern" ]; then
        local orphans
        # pgrep -a outputs "PID command"; anchor pattern with ^[0-9]+ to match.
        # awk strips leading PID for the kill list.
        orphans=$(pgrep -u "$USER" -a -f "push-inverter\.sh|emit-sysmetrics\.py" 2>/dev/null \
                  | grep -E "$pattern" \
                  | awk '{print $1}' \
                  | grep -v "^$$$" || true)
        if [ -n "$orphans" ]; then
            local count
            count=$(echo "$orphans" | wc -l)
            echo "   $name: killing $count orphan(s): $(echo "$orphans" | tr '\n' ' ')"
            echo "$orphans" | xargs -r kill 2>/dev/null || true
            sleep 0.5
            # SIGKILL stragglers
            orphans=$(pgrep -u "$USER" -a -f "push-inverter\.sh|emit-sysmetrics\.py" 2>/dev/null \
                      | grep -E "$pattern" \
                      | awk '{print $1}' || true)
            [ -n "$orphans" ] && echo "$orphans" | xargs -r kill -9 2>/dev/null || true
        fi
    fi
}

# ── Kill existing daemons ──────────────────────────────────────────
kill_daemon sysmetrics
kill_daemon inverter

# ── Start sysmetrics ──────────────────────────────────────────────
if ! check_daemon_alive sysmetrics; then
    if command -v python3 &>/dev/null && python3 -c "import psutil" 2>/dev/null; then
        # Detach stdio so the daemon does not hold a pipe open when the
        # parent shell's stdout is connected to `| tail` (session 283 bug:
        # tail -40 in `session-loop.sh resume` never EOFed because these
        # daemons inherited the pipe).
        nohup python3 "$SCRIPT_DIR/emit-sysmetrics.py" --interval 30 \
            </dev/null >/dev/null 2>&1 &
        SYSPID=$!
        echo $SYSPID > "$PROJECT_DIR/.sysmetrics.pid"
        update_registry sysmetrics "$SYSPID" 30
        echo "   Sysmetrics daemon: PID $SYSPID (30s interval)"
    else
        echo "   Sysmetrics: skipped (psutil not installed)"
    fi
fi

# ── Start inverter ──────────────────────────────────────────────
if ! check_daemon_alive inverter; then
    if [ -f "$PROJECT_DIR/.env" ] && grep -q "HA_URL" "$PROJECT_DIR/.env" 2>/dev/null; then
        # Same detach rationale as sysmetrics above.
        nohup bash "$SCRIPT_DIR/push-inverter.sh" --loop 60 \
            </dev/null >/dev/null 2>&1 &
        INVPID=$!
        echo $INVPID > "$PROJECT_DIR/.inverter.pid"
        update_registry inverter "$INVPID" 60
        echo "   Inverter daemon: PID $INVPID (60s interval)"
    else
        echo "   Inverter: skipped (no .env or HA_URL)"
    fi
fi
