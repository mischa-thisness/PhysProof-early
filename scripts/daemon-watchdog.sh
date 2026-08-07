#!/bin/bash
# daemon-watchdog.sh — restart the dashboard metrics daemons ONLY when the
# header has actually gone stale.
#
# The live header (Session elapsed + 5h/7d budget bars) stays fresh while the
# sysmetrics daemon runs `emit.sh --stats` every ~60s — each run touches
# .emit-stats-done. This watchdog keys on that signal:
#
#   healthy  = .emit-stats-done fresh (< STALE_S) AND a sysmetrics process alive
#              → do nothing.
#   stale    = stamp older than STALE_S, OR no sysmetrics process at all
#              → hand off to start-daemons.sh (which (re)starts both daemons).
#
# Why not just always call start-daemons.sh? It kills any sysmetrics process
# that isn't its own registry PID as an "orphan" and restarts it. Under
# concurrent callers (this watchdog's Stop hook + systemd timer + a fresh
# `make session`) that turns into kill→restart churn. Gating on the freshness
# signal keeps the common case a no-op, so the daemon is left alone while it's
# doing its job. Shared by .claude/hooks/ensure-daemons.sh and the
# physproof-daemons.service systemd user unit.
set -u
cd "$(dirname "$0")/.." 2>/dev/null || exit 0

STALE_S="${PHYSPROOF_DAEMON_STALE_S:-300}"   # 5 min: well under shell.js's 5-min context / 30-min vitals hide thresholds
now=$(date +%s)

age=999999
if [ -f .emit-stats-done ]; then
    age=$(( now - $(stat -c %Y .emit-stats-done 2>/dev/null || echo 0) ))
fi

# ── Loop dormancy detection (2026-06-18) ─────────────────────────────
# Give .session-loop-yield a consumer. The autonomous loop keeps no process
# alive during proof work — liveness depends entirely on the agent re-invoking
# `session-loop.sh resume`, which re-arms .session-loop-yield each cycle. If the
# agent stops (crash / context loss / derail onto another task), nothing detects
# the loop went dormant: the "loop alive" pulse was emitted once at cold start
# and never refuted. When loop state says a loop is active but the yield sentinel
# has not been touched for DORMANT_S, emit a one-shot 'loop dormant' alert so the
# dormancy is at least visible on the feed. A clean `make loop-end` removes both
# files, so this never false-fires after a normal stop.
DORMANT_S="${PHYSPROOF_LOOP_DORMANT_S:-3600}"   # 1h with no resume = dormant
if [ -f .session-loop-state.json ] && [ -f .session-loop-yield ]; then
    yield_mtime=$(stat -c %Y .session-loop-yield 2>/dev/null || echo "$now")
    yield_age=$(( now - yield_mtime ))
    if [ "$yield_age" -ge "$DORMANT_S" ]; then
        # Alert once per dormancy episode (keyed on the sentinel's mtime: a new
        # resume re-arms it with a fresh mtime, re-enabling a future alert).
        alerted_for=$(cat .loop-dormant-alerted 2>/dev/null || echo "")
        if [ "$alerted_for" != "$yield_mtime" ]; then
            bash scripts/emit.sh stuck "loop_dormant" \
                "autonomous loop appears dormant — no 'resume' for ${yield_age}s (>${DORMANT_S}s); re-enter with: bash scripts/session-loop.sh resume \"...\"" 2>/dev/null || true
            echo "$yield_mtime" > .loop-dormant-alerted 2>/dev/null || true
        fi
    fi
fi

# ── Driverless-session detection (prop-2026-08-02-002, 2026-08-07) ──────
# Cognition-shaped sibling of the dormancy check above: session_start emitted
# + briefing composed but never ingested → one-shot 'stuck' alert. Hosted here
# rather than on the start-daemons roster (the proposal's placement) because
# this watchdog already runs on the timer/Stop-hook cadence and hosts the
# sibling dormancy check; a roster slot would add a long-lived process for
# what is a periodic stateless scan. Non-fatal by contract.
bash scripts/driverless-watchdog.sh 2>/dev/null || true

# Inverter health (2026-08-06 audit): the healthy-exit used to test ONLY
# sysmetrics, so a wedged inverter was invisible to the watchdog by
# construction — exactly the live incident (heartbeat 514s stale on a 60s
# loop, wedged on a timeout-less curl). Healthy now requires the inverter,
# WHEN registered, to have a fresh registry heartbeat (< 3x its interval).
# An inverter absent from the registry (no .env / HA_URL) stays a no-op.
inverter_ok=0
python3 - <<'PY' 2>/dev/null || inverter_ok=1
import json, sys, time
try:
    d = json.load(open('.daemon-registry.json'))["daemons"]
except Exception:
    sys.exit(0)          # no registry -> nothing registered -> OK
inv = d.get("inverter")
if not inv:
    sys.exit(0)          # never registered -> OK
stale = (time.time() - inv.get("heartbeat", 0)) > inv.get("interval", 60) * 3
sys.exit(1 if stale else 0)
PY

if [ "$age" -lt "$STALE_S" ] && [ "$inverter_ok" = "0" ] \
   && pgrep -u "$USER" -f "emit-sysmetrics\.py" >/dev/null 2>&1; then
    exit 0   # healthy — emit.sh --stats recent AND registered daemons' heartbeats fresh
fi

# Stale or absent — (re)start the daemons. start-daemons.sh is the canonical,
# registry-aware launcher; it handles cleanup of any wedged process.
exec bash "$(dirname "$0")/start-daemons.sh"
