#!/usr/bin/env bash
# Called by Claude after ingesting the session briefing.
# Creates a flag file used as a convention gate (checked by Claude, not by a hook).
#
# Usage: bash scripts/mark-briefing-ingested.sh
#
# This should be called after:
# 1. Reading briefing metadata, sorry progress, session history synthesis (~600 lines)
# 2. Running the 6-dimension audit (build check, vacuous scan, axiom grep)
# 3. Reading specific target files relevant to chosen proof targets

set -euo pipefail

FLAGFILE=".briefing-ingested"

# Session 308 handshake upgrade — `--verify` mode does NOT create the flag
# file; it checks whether Claude (or an automated caller) appears to have
# actually ingested the briefing. Signal: did any `strategy` or `insight`
# event fire in activity.log after the briefing's mtime? If not, emit
# HANDSHAKE_INCOMPLETE and exit 1. Never creates/updates the flag.
if [ "${1:-}" = "--verify" ]; then
    if [ ! -f ".session-briefing.md" ]; then
        echo "HANDSHAKE_INCOMPLETE: no .session-briefing.md"
        exit 1
    fi
    briefing_mtime=$(stat -c%Y .session-briefing.md 2>/dev/null || stat -f%m .session-briefing.md 2>/dev/null)
    if [ -z "$briefing_mtime" ] || ! [ -f JOURNAL/activity.log ]; then
        echo "HANDSHAKE_INCOMPLETE: cannot read briefing mtime or activity.log"
        exit 1
    fi
    # Parse HH:MM:SS out of [HH:MM:SS] prefixes and compare to briefing time-of-day.
    # Crude but sufficient: if the latest strategy/insight timestamp is earlier
    # than the briefing's time-of-day, Claude hasn't emitted post-ingest.
    briefing_hhmm=$(date -d "@${briefing_mtime}" '+%H:%M:%S' 2>/dev/null || date -r "${briefing_mtime}" '+%H:%M:%S')
    last_strategy_time=$(grep -E '^\[[0-9:]+\] (strategy|insight) ' JOURNAL/activity.log 2>/dev/null \
                          | tail -1 | grep -oE '^\[[0-9:]+\]' | tr -d '[]')
    if [ -z "$last_strategy_time" ]; then
        echo "HANDSHAKE_INCOMPLETE: no strategy/insight events recorded yet"
        exit 1
    fi
    # Compare as HH:MM:SS strings (works within a single day).
    if [[ "$last_strategy_time" < "$briefing_hhmm" ]]; then
        echo "HANDSHAKE_INCOMPLETE: last strategy event ($last_strategy_time) predates briefing ($briefing_hhmm)"
        exit 1
    fi
    echo "HANDSHAKE_OK: last strategy/insight at $last_strategy_time (briefing $briefing_hhmm)"
    exit 0
fi

if [ ! -f ".session-briefing.md" ]; then
    echo "ERROR: No .session-briefing.md found. Run 'make session' first."
    exit 1
fi

LINES=$(wc -l < .session-briefing.md)
echo "Session briefing: ${LINES} lines"
echo "Creating flag: ${FLAGFILE}"
date -Iseconds > "${FLAGFILE}"
echo "Briefing ingestion confirmed at $(cat ${FLAGFILE})"

# Seed a generic session-plan strategy event so every session begins with at
# least one thinking-class emission. Claude should follow up with more
# specific strategy / question / connection events as decisions are made.
# Session 269: guarantees the creative-event stream opens on briefing ingest.
# Resolve session number from .session-number, then the environment, then
# the newest JOURNAL/session-NNN.md. The old `date +%y%m%d` fallback
# produced ghost ids like 260422 that polluted analytics.
if [ -n "${SESSION_ID:-}" ]; then
    SESSION_NUM="$(printf '%s' "$SESSION_ID" | sed 's/^0*//')"
    [ -z "$SESSION_NUM" ] && SESSION_NUM=0
elif [ -s .session-number ]; then
    SESSION_NUM="$(cat .session-number)"
else
    SESSION_NUM="$(ls -1 JOURNAL/session-*.md 2>/dev/null \
        | sed -E 's|.*session-0*([0-9]+)\.md|\1|' \
        | sort -n | tail -1)"
    SESSION_NUM="${SESSION_NUM:-0}"
fi
PLAN_TEXT="session ${SESSION_NUM}: briefing ingested; specific strategy events to follow as work begins"
bash scripts/emit.sh strategy "session_${SESSION_NUM}" "${PLAN_TEXT}" 2>/dev/null || true
bash scripts/emit.sh session_start "session_${SESSION_NUM}" "briefing ingested — session ${SESSION_NUM} active" 2>/dev/null || true

echo ""
echo "CREATIVE EMISSION REMINDER (compliance target: 10 thinking + 15 activity / session):"
echo "  emit.sh strategy <target> \"...\"       — declare approach before acting"
echo "  emit.sh discovery <target> \"...\"      — found key lemma / structure"
echo "  emit.sh pivot <target> \"...\"          — strategy failed, switching"
echo "  emit.sh stuck <target> \"...\"          — hit hard blocker"
echo "  emit.sh counterexample <target> \"...\" — statement is false"
echo "  emit.sh wrong <target> \"...\"          — was wrong, learned"
echo "  emit.sh question <target> \"...\"       — right question to ask"
echo "  emit.sh connection <target> \"...\"     — cross-domain link"
echo "  emit.sh pattern <target> \"...\"        — reusable approach"
echo "  emit.sh struggle <target> \"...\"       — audience-facing friction"
echo "  emit.sh explain <target> \"...\" 1      — physics intuition, depth 1"
echo ""
echo "You may now launch agents."
