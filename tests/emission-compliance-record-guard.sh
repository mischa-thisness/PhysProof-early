#!/usr/bin/env bash
#
# emission-compliance-record-guard.sh — exercise the --record guard in
# scripts/emission-compliance.py (prop-2026-08-19-002, s903).
#
# The defect, measured at s851: record_session() deduped by session number
# and appended, so a SECOND `make end` — measuring the near-empty window
# after the first close-out — replaced the session's true record (100/100
# became 22/100). This fixture replays that sequence against a COPY of the
# compliance DB and a synthetic activity log, via the --db / --activity-log
# seams, and asserts:
#   1  first record of session 9999999 (13 manual events)      -> written
#   2  second record, window with ZERO manual activity     -> KEPT, one line
#   3  second record, window with 2 manual events (< 13)   -> KEPT, one line
#   4  --force-record on that 2-event window               -> replaced
#   5  a window that runs past a session_end is labelled so
#   6  every score line carries `window since <event> at HH:MM`
# The real .emission-compliance.json is only read (copied), never written.
#
# Usage: bash tests/emission-compliance-record-guard.sh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$REPO_ROOT/scripts/emission-compliance.py"
REAL_DB="$REPO_ROOT/.emission-compliance.json"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/emission-guard.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
DB="$WORK/emission-compliance.json"
LOG="$WORK/activity.log"
if [ -f "$REAL_DB" ]; then cp "$REAL_DB" "$DB"; else echo '{"sessions": [], "updated": null}' > "$DB"; fi
REAL_DB_SUM=$(shasum "$REAL_DB" 2>/dev/null | cut -d' ' -f1 || true)
# The fixture sessions must not exist in the copied DB, or step 1 would find a
# prior record and keep it. 999 and 998 were used until 2026-11-09 and passed
# only because the real DB's 50-session window had moved past them.
python3 - "$DB" <<'PY' || { echo "  FAIL fixture session numbers collide with real records"; exit 1; }
import json, sys
used = {s.get('session') for s in json.load(open(sys.argv[1])).get('sessions', [])}
sys.exit(1 if used & {9999999, 9999998} else 0)
PY

PASS=0
FAIL=0
ok() {      # ok <description> <command...>
    local desc="$1"; shift
    if "$@"; then PASS=$((PASS + 1)); echo "  ok   $desc"
    else FAIL=$((FAIL + 1)); echo "  FAIL $desc"; fi
}
not_ok() {
    local desc="$1"; shift
    if "$@"; then FAIL=$((FAIL + 1)); echo "  FAIL $desc"
    else PASS=$((PASS + 1)); echo "  ok   $desc"; fi
}
contains() { grep -q -- "$2" <<< "$1"; }
run() { python3 "$SCRIPT" --db "$DB" --activity-log "$LOG" "$@" 2>&1; }
db_field() {  # db_field <session> <field>
    python3 - "$DB" "$1" "$2" <<'EOF'
import json, sys
db = json.load(open(sys.argv[1]))
rows = [s for s in db['sessions'] if s.get('session') == int(sys.argv[2])]
print(rows[-1].get(sys.argv[3], '') if rows else 'MISSING')
EOF
}

# ── the session's TRUE window: session_start, 13 manual events, session_end ──
cat > "$LOG" <<'EOF'
[10:00:00] session_start | session_9999999 | session 9999999 starting
[10:01:00] context | ctx | 12% used
[10:02:00] strategy | t1 | plan: this is a long message carrying the reasoning so that it counts as a rich event for the richness term of the score, well over one hundred and twenty characters
[10:03:00] discovery | t1 | found: this is a long message carrying the reasoning so that it counts as a rich event for the richness term of the score, well over one hundred and twenty characters || like finding a coin
[10:04:00] insight | t2 | seen: this is a long message carrying the reasoning so that it counts as a rich event for the richness term of the score, well over one hundred and twenty characters || like a key turning
[10:05:00] pivot | t2 | turned: this is a long message carrying the reasoning so that it counts as a rich event for the richness term of the score, well over one hundred and twenty characters
[10:06:00] calibration | t3 | measured: this is a long message carrying the reasoning so that it counts as a rich event for the richness term of the score, well over one hundred and twenty characters
[10:07:00] proved | t3 | closed || like a lid snapping shut
[10:08:00] proved | t4 | closed || like a lid snapping shut
[10:09:00] milestone | t4 | done || like a flag on a summit
[10:10:00] surprise | t5 | unexpected
[10:11:00] deadend | t5 | abandoned
[10:12:00] connection | t6 | linked || like two pipes joined
[10:13:00] pattern | t6 | recurring
[10:14:00] stuck | t7 | blocked
[10:15:00] figure | svg | <svg></svg>
[10:30:00] session_end | 9999999 | 3 proved
EOF

echo "Step 1: first close-out records the true window"
OUT=$(run --record 9999999 --summary)
printf '%s\n' "$OUT" | sed 's/^/    | /'
ok "summary carries window provenance" contains "$OUT" 'window since session_start at 10:00'
ACT1=$(db_field 9999999 manual_activity); SCORE1=$(db_field 9999999 score)
ok "record written with 13 manual events (got $ACT1)" [ "$ACT1" = "13" ]
ok "record stores window_since" [ "$(db_field 9999999 window_since)" = "session_start at 10:00, past session_end at 10:30" ]

echo "Step 2: a second close-out measures an EMPTY post-close-out window"
cat >> "$LOG" <<'EOF'
[10:35:00] session_start | session_9999999 | briefing ingested — session 9999999 active
[10:36:00] context | ctx | 14% used
[10:37:00] pipeline_step | phase_d | end: pushed
EOF
OUT=$(run --record 9999999 --summary); RC=$?
printf '%s\n' "$OUT" | sed 's/^/    | /'
ok "exit 0" [ "$RC" -eq 0 ]
ok "says the record was KEPT" contains "$OUT" 'record for session 9999999 KEPT'
ok "names both windows' start times" contains "$OUT" 'window since session_start at 10:00, past session_end at 10:30'
ok "names the incoming window too" contains "$OUT" "this run's 0/100 (0 activity, window since session_start at 10:35"
ok "DB still holds the true record (manual_activity=$ACT1, score=$SCORE1)" [ "$(db_field 9999999 manual_activity)" = "$ACT1" ]
ok "DB score unchanged" [ "$(db_field 9999999 score)" = "$SCORE1" ]

echo "Step 3: a later window with SOME activity (2 < 13) is still outranked"
cat >> "$LOG" <<'EOF'
[10:40:00] strategy | t9 | post-close-out tidy
[10:41:00] insight | t9 | post-close-out thought
EOF
OUT=$(run --record 9999999 --summary)
printf '%s\n' "$OUT" | sed 's/^/    | /'
ok "KEPT again" contains "$OUT" 'record for session 9999999 KEPT'
ok "incoming window reported as 2 activity" contains "$OUT" '(2 activity, window since session_start at 10:35)'
ok "DB manual_activity still $ACT1" [ "$(db_field 9999999 manual_activity)" = "$ACT1" ]

echo "Step 4: --force-record replaces it"
OUT=$(run --record 9999999 --force-record)
printf '%s\n' "$OUT" | head -3 | sed 's/^/    | /'
ok "says written" contains "$OUT" 'record for session 9999999 written (window since session_start at 10:35)'
ok "DB now holds the forced 2-activity window" [ "$(db_field 9999999 manual_activity)" = "2" ]
ok "DB window_since updated" [ "$(db_field 9999999 window_since)" = "session_start at 10:35" ]
ok "report score line carries provenance" contains "$OUT" 'window since session_start at 10:35'

echo "Step 5: a window running past session_end is labelled as such"
cat >> "$LOG" <<'EOF'
[10:50:00] session_end | 9999999 | second close-out
[10:51:00] strategy | t10 | after the second close-out
EOF
OUT=$(run --summary)
printf '%s\n' "$OUT" | sed 's/^/    | /'
ok "label names the session_end the window ran past" contains "$OUT" 'window since session_start at 10:35, past session_end at 10:50'

echo "Step 6: an empty-activity window with NO prior record is still written (nothing to keep)"
cat > "$LOG" <<'EOF'
[12:00:00] session_start | session_9999998 | session 9999998 starting
[12:01:00] context | ctx | 1% used
EOF
OUT=$(run --record 9999998 --summary)
ok "written" [ "$(db_field 9999998 manual_activity)" = "0" ]

echo "Guard: the real DB was never touched"
ok "real .emission-compliance.json checksum unchanged" [ "$(shasum "$REAL_DB" 2>/dev/null | cut -d' ' -f1 || true)" = "$REAL_DB_SUM" ]

echo ""
echo "record-guard: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
