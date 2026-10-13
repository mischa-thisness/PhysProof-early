#!/usr/bin/env bash
# Called by the session owner after ingesting the session briefing.
# Creates a flag file used as a convention gate (checked by Claude, not by a hook).
#
# Usage: bash scripts/mark-briefing-ingested.sh [--transcript CALLER_PATH]
#        bash scripts/mark-briefing-ingested.sh --verify
#
# This should be called after:
# 1. Reading briefing metadata, sorry progress, session history synthesis (~600 lines)
# 2. Running the 6-dimension audit (build check, vacuous scan, axiom grep)
# 3. Reading specific target files relevant to chosen proof targets

set -euo pipefail

usage() {
    echo "Usage: bash scripts/mark-briefing-ingested.sh [--transcript CALLER_PATH] | --verify" >&2
    exit 2
}
VERIFY=0
CALLER_TRANSCRIPT=""
while [ "$#" -gt 0 ]; do
    case "$1" in
        --verify) [ "$VERIFY" -eq 0 ] || usage; VERIFY=1; shift ;;
        --transcript)
            [ "$#" -ge 2 ] && [ -n "$2" ] && [ -z "$CALLER_TRANSCRIPT" ] || usage
            [[ "$2" != --* ]] || usage
            CALLER_TRANSCRIPT="$2"; shift 2 ;;
        *) usage ;;
    esac
done
[ "$VERIFY" -eq 0 ] || [ -z "$CALLER_TRANSCRIPT" ] || usage

if [ ! -f ".session-briefing.md" ]; then
    echo "HANDSHAKE_INCOMPLETE: no .session-briefing.md; the integrator runs 'make session' first."
    exit 1
fi

# Match the emitter's explicit-session precedence. A stale environment must not
# stamp one briefing while publishing another session's start event.
SESSION_NUM="${PHYSPROOF_SESSION_ID:-${SESSION_ID:-}}"
if [ -z "$SESSION_NUM" ] && [ -s .session-number ]; then
    SESSION_NUM="$(cat .session-number)"
fi
if ! [[ "$SESSION_NUM" =~ ^[0-9]+m?$ ]]; then
    echo "HANDSHAKE_INCOMPLETE: no valid session identity" >&2
    exit 1
fi
SESSION_NUM="$(printf '%s' "$SESSION_NUM" | sed -E 's/^0+([0-9])/\1/')"
BRIEFING_SESSION="$(sed -nE '1s/^# Session ([0-9]+m?) Briefing.*/\1/p' .session-briefing.md)"
if [ "$SESSION_NUM" != "$BRIEFING_SESSION" ]; then
    echo "HANDSHAKE_INCOMPLETE: session $SESSION_NUM differs from briefing session ${BRIEFING_SESSION:-unknown}" >&2
    exit 1
fi
export PHYSPROOF_SESSION_ID="$SESSION_NUM"

# This is only a liveness proxy, never an attestation that documents were read.
# The event archive already carries dated, attributed events; date-less activity
# lines cannot establish freshness or ownership and deliberately do not count.
if [ "$VERIFY" -eq 1 ]; then
    python3 - "$SESSION_NUM" <<'PY_VERIFY'
import datetime as dt
import json
import sys
from pathlib import Path
session = sys.argv[1]
briefing_time = Path('.session-briefing.md').stat().st_mtime
now = dt.datetime.now(dt.timezone.utc).timestamp()
for path in (Path('JOURNAL/events') / session).glob('*.json'):
    try:
        event = json.loads(path.read_text(encoding='utf-8'))
        if str(event.get('session_id')) != session or event.get('type') not in ('strategy', 'insight'):
            continue
        stamp = dt.datetime.fromisoformat(event['timestamp'].replace('Z', '+00:00'))
        if stamp.tzinfo is None:
            continue
        if briefing_time <= stamp.timestamp() <= now:
            print(f'HANDSHAKE_OK: session {session} has a dated post-briefing strategy/insight (liveness only)')
            raise SystemExit(0)
    except (OSError, ValueError, TypeError, KeyError, AttributeError):
        continue
print(f'HANDSHAKE_INCOMPLETE: no dated post-briefing strategy/insight for session {session}; document reads remain separately verified')
raise SystemExit(1)
PY_VERIFY
    exit $?
fi

# Only the writing path creates the timestamp directory.
STAMPS_DIR=".state/stamps"
LEGACY_FLAGFILE=".briefing-ingested"
if [ -d ".state" ]; then
    mkdir -p "$STAMPS_DIR"
    FLAGFILE="$STAMPS_DIR/briefing-ingested"
else
    FLAGFILE="$LEGACY_FLAGFILE"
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
echo "Session anchored at $(cat "${FLAGFILE}") (timestamp only — not a compliance claim)"

# Advisory snapshot only. Never use newest-transcript discovery here: a peer's
# Claude transcript cannot establish the caller's reading coverage. The caller
# supplies its actual harness path; a later dispatch check has its own inputs.
echo ""
python3 - "$CALLER_TRANSCRIPT" <<'PY_DOCS' || echo "UNDETERMINED — UNVERIFIED: documentation advisory could not run."
import json
import os
from pathlib import Path
import subprocess
import sys

def unverified(reason):
    print('UNDETERMINED — UNVERIFIED: ' + reason)

def main():
    caller = sys.argv[1]
    if not caller.strip():
        unverified('no caller transcript supplied; pass --transcript PATH. No peer transcript was sampled.')
        return
    verifier = Path('scripts/verify-docs-read.py')
    if not verifier.is_file():
        unverified('documentation verifier is unavailable.')
        return
    sys.path.insert(0, str(Path('scripts').resolve()))
    try:
        import mandatory_docs
        rows = [line[len('Selected topics: '):] for line in Path('.session-briefing.md').read_text().splitlines()
                if line.startswith('Selected topics: ')]
        if len(rows) != 1:
            raise ValueError('briefing topic scope is unavailable or ambiguous')
        if rows[0] == 'core only; select topics before specialist work':
            selected = []
        else:
            selected = [part.strip() for part in rows[0].split(',')]
            if not all(selected):
                raise ValueError('briefing topic scope contains an empty entry')
        topics = mandatory_docs.selected_topics(selected)
        if 'PHYSPROOF_DOC_TOPICS' in os.environ and set(mandatory_docs.selected_topics()) != set(topics):
            raise ValueError('explicit topic scope differs from the briefing; keep startup and reading scope consistent')
        mandated = mandatory_docs.session_tier(topics)
        command = [sys.executable, str(verifier), '--json', '--transcript', caller]
        for topic in topics:
            command += ['--topic', topic]
        # Explicit empty scope must not inherit unrelated environment defaults.
        env = {**os.environ, 'PHYSPROOF_DOC_TOPICS': ','.join(topics)}
        result = subprocess.run(command, capture_output=True, text=True, timeout=10, env=env)
        verdict = json.loads(result.stdout)
        expected_exit = {'ok': 0, 'incomplete': 1, 'undetermined': 2}
        if (not isinstance(verdict, dict) or verdict.get('status') not in expected_exit
                or result.returncode != expected_exit[verdict['status']]
                or not isinstance(verdict.get('transcript'), str)
                or Path(verdict['transcript']).resolve() != Path(caller).resolve()
                or type(verdict.get('mandated')) is not int or verdict['mandated'] != len(mandated)):
            raise ValueError('verifier failed or returned inconsistent transcript/scope evidence')
        if verdict['status'] == 'undetermined':
            unverified('caller transcript coverage cannot be determined: ' + str(verdict.get('reason', 'unsupported evidence')))
            return
        if verdict['status'] == 'ok':
            if (verdict.get('transcript_format') != 'claude'
                    or type(verdict.get('read')) is not int or verdict['read'] != len(mandated)
                    or type(verdict.get('partial_count')) is not int or verdict['partial_count'] != 0
                    or type(verdict.get('unread_count')) is not int or verdict['unread_count'] != 0
                    or verdict.get('partial') != [] or verdict.get('unread') != []):
                raise ValueError('successful verifier response lacks complete supported coverage')
            print(f"CONTRACT MET: {verdict['read']}/{len(mandated)} mandated docs fully read in the supplied transcript.")
        else:
            print(f"CONTRACT NOT MET: supplied transcript has unread or partial files ({len(mandated)} mandated).")
        print('Advisory topic scope: ' + (', '.join(topics) or 'core only') + '; this snapshot grants no dispatch permission.')
    except (OSError, ValueError, TypeError, AttributeError, ImportError, subprocess.TimeoutExpired, RecursionError):
        unverified('documentation check failed or its transcript/topic evidence is inconsistent; no compliance claim.')

main()
PY_DOCS
echo ""

# Seed a generic session-plan strategy event so every session begins with at
# least one thinking-class emission. Claude should follow up with more
# specific strategy / question / connection events as decisions are made.
# Session 269: guarantees the creative-event stream opens on briefing ingest.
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
    BUILD_LABEL="UNKNOWN"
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
echo "ACTIVITY REMINDER: report meaningful changes and evidence; frequency is not an event quota."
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
echo "Briefing SVG generation/emission was attempted; publication requires separate readback."
echo "This timestamp does not authorize dispatch; the transcript documentation check remains separate."
