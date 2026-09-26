#!/bin/bash
# Stop hook: self-heal the metrics daemons mid-session.
#
# The dashboard's live header (Session elapsed + the 5h/7d budget bars) stays
# fresh only while the sysmetrics daemon runs `emit.sh --stats` every 60s. That
# daemon dies between sessions and is otherwise only restarted at session start
# (start-session.sh → freshness-watchdog.py --repair). If it dies *mid*-session
# the header silently goes stale (shell.js hides vitals >30min, context >5min).
#
# This hook closes that gap: at the end of each turn it ensures the daemon is
# alive, restarting only when dead or wedged. start-daemons.sh is singleton-
# guarded and idempotent (prints "already running" and exits fast in the common
# case), so this is cheap. Throttled to once per ~2 min so it never runs on
# every turn. Paired with the */3 cron watchdog (covers the no-session case).
# Silent by design — never blocks or annotates Claude.
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || exit 0

STAMP=".daemon-watchdog-stamp"
now=$(date +%s)
if [ -f "$STAMP" ]; then
    last=$(stat -c %Y "$STAMP" 2>/dev/null || echo 0)
    [ $((now - last)) -lt 120 ] && exit 0
fi
touch "$STAMP" 2>/dev/null || true

# Fire-and-forget so the turn never waits. daemon-watchdog.sh is a no-op when
# the daemon is alive and emitting (it only restarts on a stale .emit-stats-done
# signal), so this never churns a healthy daemon.
nohup bash scripts/daemon-watchdog.sh >/dev/null 2>&1 &

exit 0
