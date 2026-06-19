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

if [ "$age" -lt "$STALE_S" ] && pgrep -u "$USER" -f "emit-sysmetrics\.py" >/dev/null 2>&1; then
    exit 0   # healthy — emit.sh --stats is running and recent
fi

# Stale or absent — (re)start the daemons. start-daemons.sh is the canonical,
# registry-aware launcher; it handles cleanup of any wedged process.
exec bash "$(dirname "$0")/start-daemons.sh"
