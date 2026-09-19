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

# QW-5 (s469): stamps relocate to .state/stamps/ per the s308 migration plan.
# We resolve the new path FIRST and fall back to the legacy root location only
# if the .state/ directory doesn't exist. New runs always write the canonical
# new path; readers (scripts/_session_active.py, scripts/scope-creep-detect.py)
# probe the new path first then fall back to the legacy one for back-compat.
STAMPS_DIR=".state/stamps"
LEGACY_FLAGFILE=".briefing-ingested"
if [ -d ".state" ]; then
    mkdir -p "$STAMPS_DIR"
    FLAGFILE="$STAMPS_DIR/briefing-ingested"
else
    FLAGFILE="$LEGACY_FLAGFILE"
fi

# Session 308 handshake upgrade — `--verify` mode does NOT create the flag
# file; it checks whether Claude (or an automated caller) appears to have
# actually ingested the briefing. Signal: did any `strategy` or `insight`
# event fire in activity.log after the briefing's mtime? If not, emit
# HANDSHAKE_INCOMPLETE and exit 1. Never creates/updates the flag.
#
# SUPERSEDED for the docs contract (2026-08-11): this is a PROXY — "an event
# fired after the briefing" says nothing about whether the mandated docs were
# read. scripts/verify-docs-read.py answers that directly from the transcript.
# Kept because callers still use it as a liveness handshake.
#
# Known limitation, left in place deliberately: the comparison below is on
# HH:MM:SS strings, so a session crossing midnight reads the last event as
# earlier than the briefing and reports HANDSHAKE_INCOMPLETE. Fixing it means
# changing activity.log's timestamp format (it records no date), which is a
# wider change than this hook warrants — the docs verifier is date-safe and
# is now the load-bearing check.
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

# The flag is a SESSION-START TIMESTAMP, not an attestation of compliance.
#
# It used to double as both: writing it printed "Briefing ingestion confirmed",
# and .claude/hooks/enforce-briefing-ingestion.js gated agent dispatch on its
# existence. That made Claude the sole witness to its own compliance — and the
# measurement (50 transcripts, 2026-07-24 -> 2026-08-11) was median 0 of 36
# mandated docs actually read, with this flag present every single time.
#
# The gate now calls scripts/verify-docs-read.py, which measures from the
# session transcript instead. The flag survives ONLY as the mtime anchor that
# scripts/_session_active.py, scripts/scope-creep-detect.py and
# scripts/driverless-watchdog.sh use to tell whether a session is live. Do not
# reattach a compliance meaning to it.
echo "Writing session-start timestamp: ${FLAGFILE}"
date -Iseconds > "${FLAGFILE}"
echo "Session anchored at $(cat ${FLAGFILE}) (timestamp only — not a compliance claim)"

# Report the measured contract state. This does not gate anything here; it
# tells you now what the agent-dispatch gate will say later.
if [ -f scripts/verify-docs-read.py ]; then
    echo ""
    python3 scripts/verify-docs-read.py || true
    echo ""
fi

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

# s894: RETRACT a live driverless alert for this session.
#
# driverless-watchdog.sh fires the instant its 25-minute grace expires and
# never withdraws, so a handshake arriving two minutes later left a permanent
# `stuck` record that the cross-session digest then counted as a current
# blocker — 21 times. Measured over the whole archive: 26 firings, 23 distinct
# sessions, and 22 of those 23 went on to author commits and write a real
# journal. Sixteen of the 26 report an age of 25–28 minutes, i.e. within three
# minutes of the threshold; the ONE genuine phantom (s827) fired at 26 minutes,
# inside that same cluster, so age separates nothing and raising the grace
# would not have helped. What closes the loop is retraction at the moment the
# contradicting evidence arrives, which is here.
#
# The sentinel path is driverless-watchdog.sh's `$ROOT/.driverless-alerted`;
# that script's self-test case H pins the two names together so this cannot
# drift into a silent no-op.
DRIVERLESS_SENTINEL=".driverless-alerted"
if [ -f "${DRIVERLESS_SENTINEL}" ]; then
    _dw_episode="$(cat "${DRIVERLESS_SENTINEL}" 2>/dev/null || echo '')"
    case "${_dw_episode}" in
        "${SESSION_NUM}:"*)
            bash scripts/emit.sh calibration "driverless_session" \
                "RETRACTED for session ${SESSION_NUM}: the briefing was ingested after the alert fired, so the alert measured handshake latency, not a missing session. Episode ${_dw_episode} closed." 2>/dev/null || true
            rm -f "${DRIVERLESS_SENTINEL}" 2>/dev/null || true
            echo "Retracted a live driverless alert for session ${SESSION_NUM}."
            ;;
    esac
    unset _dw_episode
fi

# Session 310: auto-emit a 900×70 briefing SVG as the session's opening
# frame. Uses live sorry-db + build status to generate a non-deterministic
# scene. This replaces the aspirational "Claude hand-crafts 3 SVGs per
# session" target with a reliable one that fires on every briefing ingest.
# Silent failure: if the generator errors, the rest of the session-start
# path continues; missing an SVG is not worth blocking on.
{
    # Pull live stats for the SVG. All reads are best-effort.
    BUILD_LABEL="CLEAN"
    if [ -f .audit-db ]; then
        if grep -q '"build_status":\s*"error"' .audit-db 2>/dev/null; then
            BUILD_LABEL="ERROR"
        fi
    fi
    OPEN_SORRYS=0
    DONE_SORRYS=0
    READY_SORRYS=0
    STUCK_SORRYS=0
    if [ -f .sorry-db ] && command -v python3 >/dev/null; then
        COUNTS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f: db = json.load(f)
    sorrys = db.get('sorrys', [])
    open_c = sum(1 for s in sorrys if s.get('status') == 'open')
    done_c = sum(1 for s in sorrys if s.get('status') == 'done')
    ready_c = sum(1 for s in sorrys if s.get('status') == 'ready')
    stuck_c = sum(1 for s in sorrys if s.get('status') == 'stuck')
    print(f'{open_c} {done_c} {ready_c} {stuck_c}')
except Exception:
    print('0 0 0 0')
" 2>/dev/null)
        if [ -n "$COUNTS" ]; then
            read -r OPEN_SORRYS DONE_SORRYS READY_SORRYS STUCK_SORRYS <<< "$COUNTS"
        fi
    fi
    COMPLETION_PCT=0
    if [ "$((OPEN_SORRYS + DONE_SORRYS))" -gt 0 ]; then
        COMPLETION_PCT=$((100 * DONE_SORRYS / (OPEN_SORRYS + DONE_SORRYS + STUCK_SORRYS)))
    fi
    LAST_SCORE="?"
    if [ -f .emission-compliance.json ] && command -v python3 >/dev/null; then
        LAST_SCORE=$(python3 -c "
import json
try:
    with open('.emission-compliance.json') as f: db = json.load(f)
    sessions = [s for s in db.get('sessions', []) if s.get('session')]
    # ids are ints or 'NNNm' (Mac-line sessions re-keyed 2026-09-18)
    sessions.sort(key=lambda s: (int(str(s['session']).rstrip('m')), str(s['session'])))
    print(sessions[-1].get('score', '?') if sessions else '?')
except Exception:
    print('?')
" 2>/dev/null || echo '?')
    fi
    BRIEFING_SVG=$(python3 scripts/generate-briefing-svg.py \
        "$SESSION_NUM" "$BUILD_LABEL" \
        "$OPEN_SORRYS" "$DONE_SORRYS" "$READY_SORRYS" "$STUCK_SORRYS" \
        "$COMPLETION_PCT" "$LAST_SCORE" \
        --priority .priority-ranking.json --db .sorry-db 2>/dev/null)
    if [ -n "$BRIEFING_SVG" ]; then
        bash scripts/emit.sh figure "session_${SESSION_NUM}_briefing" "$BRIEFING_SVG" 2>/dev/null || true
    fi
} || true

echo ""
echo "CREATIVE EMISSION REMINDER (session 310 protocol: 15 activity + 3 thinking + 1 SVG per session):"
echo "  emit.sh strategy <target> \"...\"       — declare approach before acting"
echo "  emit.sh discovery <target> \"...\"      — found key lemma / structure"
echo "  emit.sh pivot <target> \"...\"          — strategy failed, switching"
echo "  emit.sh stuck <target> \"...\"          — hit hard blocker with named referent"
echo "  emit.sh counterexample <target> \"...\" — statement is false (concrete witness)"
echo "  emit.sh calibration <target> \"...\"    — prediction vs reality mismatch"
echo "  emit.sh connection <target> \"...\"     — cross-domain link (subsumes question/translation)"
echo "  emit.sh pattern <target> \"...\"        — reusable approach"
echo "  emit.sh insight <target> \"<svg...>\"   — unexpected finding (SVG payloads welcome)"
echo "  emit.sh explain <target> \"...\" 1      — physics intuition, depth 1 (general audience)"
echo "  emit.sh milestone <target> \"...\"      — module sorry-free"
echo ""
echo "Briefing SVG auto-emitted. Celebration SVGs auto-emit on every 'proved' event."
echo "You may now launch agents."
