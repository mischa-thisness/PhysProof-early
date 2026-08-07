#!/bin/bash
# driverless-watchdog.sh — detect a DRIVERLESS session (prop-2026-08-02-002).
#
# Three sessions in two days shared one shape: a session-loop resume's warm
# start composes the briefing and emits session_start, but no agent ever
# ingests the briefing — the machinery survives while the cognition goes
# missing. The s772 improvised watcher caught one on first real use; this
# makes it permanent.
#
# COGNITION-SHAPED, NOT LIVENESS-SHAPED. Trigger: "session_start emitted AND
# no briefing-ingestion signal within DRIVERLESS_MIN minutes". Process
# liveness is never consulted. On fire: ONE 'stuck' event per episode.
# NEVER auto-drives, never restarts anything. All failure modes exit 0.
#
# Ingestion signal — two, either one silences (bias to silence):
#   (a) PRIMARY, file-based: mark-briefing-ingested.sh stamps
#       .state/stamps/briefing-ingested (legacy .briefing-ingested). Marker
#       mtime >= .session-briefing.md mtime  <=>  the CURRENT briefing was
#       ingested. Chosen primary because mtimes are date-aware epochs;
#       activity.log's [HH:MM:SS] prefixes alias at 24h and the log rotates.
#   (b) SECONDARY, log-based: mark-briefing-ingested.sh also emits
#       `strategy | session_<N> | session <N>: briefing ingested; ...` and
#       `session_start | session_<N> | briefing ingested — ...`. A full-log
#       grep for either, keyed on the session number of the LAST session_start
#       in the tail. Rescues (a) when a briefing is recomposed mid-session
#       after ingestion; also means a re-used session number that ingested
#       earlier stays silent by design (the live s797 warm re-start shape).
# Grace is anchored on the briefing's mtime: the warm start emits
# session_start FIRST, then composes (s797: start 17:20:36, compose complete
# 17:22:57), so the briefing mtime is the later, conservative anchor.
#
# Companion invariant (same tail scan, the ghost-773 shape): a recent
# `session_end | <M> | ...` with no `session_start | session_<M> |` earlier
# in the log → one 'stuck' per session number. (Log rotation could orphan a
# legitimate end; the per-number sentinel caps that at one alert ever.)
#
# Detection window: the tail scan covers ~1.5-2 h of pure-telemetry lines at
# the daemons' ~65 s cadence — ample for a 25-min grace on a timer-cadence
# caller (daemon-watchdog.sh hosts us next to its dormancy sibling).
#
# Env: PHYSPROOF_DRIVERLESS_MIN (grace, default 25), PHYSPROOF_ACTIVITY_LOG,
# PHYSPROOF_DRIVERLESS_TAIL (default 400). Test seams (defaults = live
# behavior): PHYSPROOF_DRIVERLESS_ROOT (dir holding briefing / marker /
# sentinels), PHYSPROOF_EMIT_SH (stubbed in the sandbox test).
set -u
cd "$(dirname "$0")/.." 2>/dev/null || exit 0

DRIVERLESS_MIN="${PHYSPROOF_DRIVERLESS_MIN:-25}"
ROOT="${PHYSPROOF_DRIVERLESS_ROOT:-.}"
LOG="${PHYSPROOF_ACTIVITY_LOG:-$ROOT/JOURNAL/activity.log}"
EMIT="${PHYSPROOF_EMIT_SH:-scripts/emit.sh}"
TAIL_N="${PHYSPROOF_DRIVERLESS_TAIL:-400}"
[ -f "$LOG" ] || exit 0
now=$(date +%s)
tailbuf=$(tail -n "$TAIL_N" "$LOG" 2>/dev/null) || exit 0

# ── Companion: ghost session_end (no session_start earlier in the log) ──
ends=$(printf '%s\n' "$tailbuf" | grep -E '^\[[0-9:]+\] session_end \| [0-9]+ \|' 2>/dev/null)
while IFS= read -r end_line; do
    [ -n "$end_line" ] || continue
    M=$(printf '%s' "$end_line" | sed -E 's/^\[[0-9:]+\] session_end \| ([0-9]+) \|.*/\1/')
    case "$M" in ''|*[!0-9]*) continue ;; esac
    grep -qx "$M" "$ROOT/.ghost-session-alerted" 2>/dev/null && continue
    end_ln=$(grep -nF "$end_line" "$LOG" 2>/dev/null | head -1 | cut -d: -f1)
    [ -n "$end_ln" ] || continue
    if ! head -n "$(( end_ln - 1 ))" "$LOG" 2>/dev/null \
            | grep -qE "^\[[0-9:]+\] session_start \| session_${M} \|"; then
        bash "$EMIT" stuck "ghost_session_end" \
            "session_end for session ${M} has no session_start earlier in the log (ghost-773 shape) — a close-out ran for a session that never opened; investigate the loop's session accounting, do not auto-repair" 2>/dev/null || true
        echo "$M" >> "$ROOT/.ghost-session-alerted" 2>/dev/null || true
    fi
done <<GHOST_EOF
$ends
GHOST_EOF

# ── Main: driverless session (session_start, briefing never ingested) ──
last_start=$(printf '%s\n' "$tailbuf" | grep -E '^\[[0-9:]+\] session_start \| session_[0-9]+ \|' | tail -1)
[ -n "$last_start" ] || exit 0            # no recent session_start — nothing to check
N=$(printf '%s' "$last_start" | sed -E 's/^\[[0-9:]+\] session_start \| session_([0-9]+) \|.*/\1/')
case "$N" in ''|*[!0-9]*) exit 0 ;; esac

# A session_end after the last session_start closes the episode → silent.
start_ln=$(printf '%s\n' "$tailbuf" | grep -nF "$last_start" | tail -1 | cut -d: -f1)
[ -n "$start_ln" ] || exit 0
if printf '%s\n' "$tailbuf" | tail -n "+$(( start_ln + 1 ))" \
        | grep -qE '^\[[0-9:]+\] session_end \| [0-9]+ \|'; then
    exit 0
fi

# Ingestion signal (b): per-session-number emissions, anywhere in the log.
if grep -qE "^\[[0-9:]+\] (strategy|session_start) \| session_${N} \| .*briefing ingested" "$LOG" 2>/dev/null; then
    exit 0
fi

# Ingestion signal (a): marker mtime vs briefing mtime.
BRIEFING="$ROOT/.session-briefing.md"
[ -f "$BRIEFING" ] || exit 0              # nothing composed — not the driverless shape
b_mtime=$(stat -c %Y "$BRIEFING" 2>/dev/null) || exit 0
case "$b_mtime" in ''|*[!0-9]*) exit 0 ;; esac
marker=""
[ -f "$ROOT/.state/stamps/briefing-ingested" ] && marker="$ROOT/.state/stamps/briefing-ingested"
[ -z "$marker" ] && [ -f "$ROOT/.briefing-ingested" ] && marker="$ROOT/.briefing-ingested"
if [ -n "$marker" ]; then
    m_mtime=$(stat -c %Y "$marker" 2>/dev/null || echo 0)
    [ "$m_mtime" -ge "$b_mtime" ] 2>/dev/null && exit 0   # current briefing WAS ingested
fi

# Grace: the agent may legitimately still be reading the briefing.
age=$(( now - b_mtime ))
[ "$age" -lt $(( DRIVERLESS_MIN * 60 )) ] && exit 0

# Once per episode — keyed on session number + the triggering compose's mtime
# (a fresh compose re-arms the alert, exactly like .loop-dormant-alerted).
episode="${N}:${b_mtime}"
[ "$(cat "$ROOT/.driverless-alerted" 2>/dev/null || echo '')" = "$episode" ] && exit 0

age_min=$(( age / 60 ))
bash "$EMIT" stuck "driverless_session" \
    "session ${N} appears DRIVERLESS — session_start emitted and briefing composed ${age_min}m ago (>${DRIVERLESS_MIN}m) but never ingested (no mark-briefing-ingested signal): machinery alive, cognition missing. NOT auto-driving; re-enter with the briefing." 2>/dev/null || true
echo "$episode" > "$ROOT/.driverless-alerted" 2>/dev/null || true
exit 0
