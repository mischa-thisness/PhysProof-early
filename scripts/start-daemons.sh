#!/bin/bash
# start-daemons.sh — Ensure the metric daemons for the live dashboard are up.
#
# Daemons: emit-sysmetrics.py (CPU/RAM/load/lean every 30s)
#          push-inverter.sh  (battery/solar/light/birds every 60s)
#
# Idempotent and concurrency-safe (hardened 2026-06-17). It is a NO-OP when a
# healthy daemon is already running — it never kills a working daemon. The old
# version killed everything first and restarted unconditionally, so every call
# churned the daemon (and concurrent callers killed each other's fresh daemon as
# an out-of-registry "orphan"). Now:
#   * a dedicated flock serializes invocations (check/kill/start is atomic);
#   * health is judged by the registry HEARTBEAT (each daemon self-reports every
#     interval), not the bookkeeping PID — so registry/PID drift never triggers
#     a kill, only a re-sync;
#   * duplicates are deduped (keep the oldest, kill the rest);
#   * a restart happens ONLY when the daemon is dead or wedged (alive but its
#     heartbeat has not advanced for 3x its interval).
#
# Callers: `make session`/`make metrics`, session-loop.sh, freshness-watchdog.py
# --repair, daemon-supervisor.py, and the Stop-hook watchdog (daemon-watchdog.sh).
# Uses .daemon-registry.json for lifecycle (PID, interval, started, heartbeat).

set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
REGISTRY="$PROJECT_DIR/.daemon-registry.json"

# ── Serialize concurrent invocations ──────────────────────────────
# Many callers can fire at once (session start + the loop + both watchdogs).
# Without a lock they race: one reads the registry before another writes, both
# decide to "restart", and they kill each other's just-started daemon. Hold an
# exclusive lock for the brief check/kill/start so the read-decide-write is
# atomic across processes. -w 30: a caller that genuinely needs daemons up (make
# session) waits for an in-flight (re)start rather than skipping with none up.
#
# CRUCIAL: the lock fd must NOT be inherited by the long-lived daemons we spawn,
# or flock stays held for the daemon's entire lifetime and the next invocation
# blocks 30s every time. Each daemon launch closes the fd with `9>&-`.
exec 9>"$PROJECT_DIR/.start-daemons.lock" || exit 0
if ! flock -w 30 9; then
    echo "   start-daemons: another instance holds the lock (>30s) — skipping"
    exit 0
fi

# Reap orphaned registry tmp files (2026-06-18). The four registry writers
# mkstemp a `.daemon-registry.*.tmp` then os.replace; a SIGKILL between the two
# leaves an orphan. Under the lock, sweep any older than 5 minutes so they do
# not accumulate in the repo root across sessions with the occasional kill -9.
find "$PROJECT_DIR" -maxdepth 1 -name '.daemon-registry.*.tmp' -mmin +5 -delete 2>/dev/null || true

# ── Registry helpers ──────────────────────────────────────────────
update_registry() {
    local name="$1" pid="$2" interval="$3"
    # Four writers share the registry (this, both daemons' heartbeats,
    # daemon-supervisor.py): serialize under .daemon-registry.lock, write to
    # a unique tmp (mkstemp) and rename — replaces the non-atomic
    # `echo > $REGISTRY` that could leave a truncated file mid-write.
    flock "$PROJECT_DIR/.daemon-registry.lock" \
        python3 - "$REGISTRY" "$name" "$pid" "$interval" <<'PY'
import json, os, sys, tempfile, time
path, name, pid, interval = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
r = {"daemons": {}}
if os.path.exists(path):
    try:
        with open(path) as f:
            r = json.load(f)
    except Exception:
        pass  # corrupt registry: rebuild with fresh state rather than drop the entry
now = int(time.time())
r.setdefault("daemons", {})[name] = {
    "pid": pid, "interval": interval, "started": now, "heartbeat": now}
fd, tmp = tempfile.mkstemp(
    dir=os.path.dirname(path) or ".", prefix=".daemon-registry.", suffix=".tmp")
try:
    with os.fdopen(fd, "w") as f:
        json.dump(r, f, indent=2)
    os.replace(tmp, path)
    tmp = None
finally:
    if tmp is not None:
        os.unlink(tmp)
PY
}

pid_matches() {
    # PID-reuse guard: before trusting (or killing) a registry/pidfile PID,
    # argv[0] must be the daemon's interpreter AND an argv element must name
    # its script. Rejects e.g. `vim scripts/emit-sysmetrics.py` after reboot
    # PID recycling — registry + PID files persist across reboots.
    local pid="$1" name="$2" interp="" script=""
    case "$name" in
        sysmetrics) interp="python" script="emit-sysmetrics.py" ;;
        inverter)   interp="bash"   script="push-inverter.sh" ;;
        *) return 1 ;;
    esac
    local cmd argv0
    cmd=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null) || return 1
    [ -n "$cmd" ] || return 1
    case "$cmd" in
        *"$script"*) ;;
        *) return 1 ;;
    esac
    argv0="${cmd%% *}"
    case "${argv0##*/}" in
        "$interp"*) return 0 ;;
        *) return 1 ;;
    esac
}

interval_for() { case "$1" in sysmetrics) echo 30 ;; inverter) echo 60 ;; *) echo 60 ;; esac; }

registry_pid() {
    [ -f "$REGISTRY" ] || { echo 0; return; }
    python3 -c "import json
try:
    print(json.load(open('$REGISTRY')).get('daemons',{}).get('$1',{}).get('pid',0))
except Exception:
    print(0)" 2>/dev/null || echo 0
}

heartbeat_fresh() {
    # 0 (true) iff the registry's by-name heartbeat is within 3x its interval.
    # Each daemon rewrites this field every loop, so it is the live health
    # signal — independent of which PID the registry happens to record.
    python3 - "$REGISTRY" "$1" <<'PY' 2>/dev/null
import json, sys, time
try:
    d = json.load(open(sys.argv[1]))["daemons"][sys.argv[2]]
    sys.exit(0 if (time.time() - d.get("heartbeat", 0)) <= d.get("interval", 60) * 3 else 1)
except Exception:
    sys.exit(1)
PY
}

live_pids() {
    # Identity-verified live PIDs for a daemon, one per line, oldest (lowest) first.
    local name="$1" script=""
    case "$name" in
        sysmetrics) script="emit-sysmetrics\.py" ;;
        inverter)   script="push-inverter\.sh" ;;
        *) return 0 ;;
    esac
    local pid out=""
    for pid in $(pgrep -u "$USER" -f "$script" 2>/dev/null); do
        [ "$pid" = "$$" ] && continue
        pid_matches "$pid" "$name" && out="${out}${pid}"$'\n'
    done
    out="$(printf '%s' "$out" | sed '/^$/d' | sort -n)"
    # Drop child subshells (2026-08-06 audit): bash's command-substitution
    # subshells carry the parent daemon's argv, so pgrep -f matches them and
    # the dedupe below would SIGKILL a healthy in-flight poll as a
    # "duplicate". A candidate whose PPID is itself a candidate is a child
    # of the real daemon, not a second daemon — exclude it.
    local filtered="" ppid
    for pid in $out; do
        ppid=$(awk '{print $4}' "/proc/$pid/stat" 2>/dev/null || echo 0)
        if printf '%s\n' "$out" | grep -qx "$ppid"; then
            continue
        fi
        filtered="${filtered}${pid}"$'\n'
    done
    printf '%s' "$filtered" | sed '/^$/d'
}

# ── Ensure exactly one healthy daemon of a kind ───────────────────
ensure_daemon() {
    local name="$1" start_fn="$2"
    local pids; pids="$(live_pids "$name")"

    if [ -n "$pids" ]; then
        # Dedupe: keep the oldest, kill any extras (the session-248 dup class).
        local keep extras
        keep="$(printf '%s\n' "$pids" | head -1)"
        extras="$(printf '%s\n' "$pids" | tail -n +2)"
        if [ -n "$extras" ]; then
            echo "   $name: killing $(printf '%s\n' "$extras" | grep -c .) duplicate(s): $(printf '%s' "$extras" | tr '\n' ' ')"
            printf '%s\n' "$extras" | xargs -r kill 2>/dev/null || true
            sleep 0.3
            printf '%s\n' "$extras" | xargs -r kill -9 2>/dev/null || true
        fi

        if heartbeat_fresh "$name"; then
            # Healthy. Re-sync registry/PID-file to the survivor ONLY if drifted
            # — never kill a working daemon just because bookkeeping is stale.
            if [ "$keep" != "$(registry_pid "$name")" ]; then
                echo "$keep" > "$PROJECT_DIR/.${name}.pid"
                update_registry "$name" "$keep" "$(interval_for "$name")"
                echo "   $name: already running (PID $keep) — registry re-synced"
            else
                echo "   $name: already running (PID $keep, heartbeat fresh)"
            fi
            return 0
        fi

        # Alive but heartbeat hasn't advanced → wedged. Kill, then restart below.
        echo "   $name: PID $keep alive but heartbeat stale — restarting"
        kill "$keep" 2>/dev/null; sleep 1; kill -9 "$keep" 2>/dev/null || true
    fi

    # Dead or just-killed-wedged → clean the leftover PID file and (re)start.
    rm -f "$PROJECT_DIR/.${name}.pid"
    "$start_fn"
}

# ── Daemon launchers ──────────────────────────────────────────────
start_sysmetrics() {
    if command -v python3 &>/dev/null && python3 -c "import psutil" 2>/dev/null; then
        # Detach stdio so the daemon does not hold a pipe open when a caller's
        # stdout is `| tail` (session 283 bug). 9>&- drops the start-daemons
        # lock fd so flock releases when this script exits (see header).
        nohup python3 "$SCRIPT_DIR/emit-sysmetrics.py" --interval 30 \
            </dev/null >/dev/null 2>&1 9>&- &
        local pid=$!
        # Verify the process survived startup before registering it — a daemon
        # that exits on its own flock failure used to be registered with a
        # fresh heartbeat, masking its death for 3x interval (2026-08-06 audit).
        sleep 1
        if ! kill -0 "$pid" 2>/dev/null; then
            echo "   Sysmetrics daemon: FAILED to start (PID $pid exited immediately) — NOT registered"
            return 1
        fi
        echo "$pid" > "$PROJECT_DIR/.sysmetrics.pid"
        update_registry sysmetrics "$pid" 30
        echo "   Sysmetrics daemon: PID $pid (30s interval)"
    else
        echo "   Sysmetrics: skipped (psutil not installed)"
    fi
}

start_inverter() {
    if [ -f "$PROJECT_DIR/.env" ] && grep -q "HA_URL" "$PROJECT_DIR/.env" 2>/dev/null; then
        nohup bash "$SCRIPT_DIR/push-inverter.sh" --loop 60 \
            </dev/null >/dev/null 2>&1 9>&- &
        local pid=$!
        # Same verify-alive as sysmetrics: push-inverter exits after a failed
        # `flock -w 10` (predecessor's orphan pinning the lock) — waiting 11s
        # catches exactly that window before writing a false-fresh heartbeat.
        sleep 11
        if ! kill -0 "$pid" 2>/dev/null; then
            echo "   Inverter daemon: FAILED to start (PID $pid exited — likely lock held by an orphan; check: fuser .push-inverter.lock) — NOT registered"
            return 1
        fi
        echo "$pid" > "$PROJECT_DIR/.inverter.pid"
        update_registry inverter "$pid" 60
        echo "   Inverter daemon: PID $pid (60s interval)"
    else
        echo "   Inverter: skipped (no .env or HA_URL)"
    fi
}

# ── Ensure both daemons ───────────────────────────────────────────
ensure_daemon sysmetrics start_sysmetrics
ensure_daemon inverter   start_inverter
