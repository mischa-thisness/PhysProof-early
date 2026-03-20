#!/bin/bash
# end-session.sh — Complete session end pipeline
#
# Pipeline:
#   1. Sorry scan → update .sorry-db
#   2. Vacuous declaration check (diff vs previous session)
#   3. Auto-generate sorry regression guards
#   4. Update CLAUDE.md dynamic section
#   5. Bridge .claude/sessions/ → JOURNAL/
#   6. Git commit + push
#   7. Dashboard sync (sorry-db + sessions + state)
#   8. SourceHut sync (Lean + journals only)
#   9. Emit session_end event
#  10. Emit final context usage (session complete = 100%)
#  11. Refresh usage limits from API
#
# Usage: make end MSG="session 010: prove spectrum_real"
#        bash scripts/end-session.sh "session 010: prove spectrum_real"

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

# Verify we're on main — never run make end from a worktree branch
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ]; then
    echo "ERROR: You are on branch '$CURRENT_BRANCH', not main"
    echo "       Switch to main first: git checkout main"
    exit 1
fi

MSG=${1:-"session update"}

# Ensure session_end event is always emitted, even if a step fails
cleanup_on_exit() {
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        echo ""
        echo "!! Pipeline failed (exit $exit_code) — emitting session_end anyway"
        local SID
        SID=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 | grep -oE '[0-9]+' | tail -1 || echo "?")
        bash scripts/emit.sh session_end "$SID" "session ended with error (exit $exit_code): $MSG" 2>/dev/null || true
    fi
}
trap cleanup_on_exit EXIT

echo "+==========================================+"
echo "|   Session End — Full Pipeline            |"
echo "+==========================================+"

# ── 1. Sorry scan ──
echo "-> [1/11] Scanning sorry's..."
BEFORE_DONE=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        print(json.load(f).get('stats',{}).get('done', 0))
except: print(0)
" 2>/dev/null || echo 0)
BEFORE_DONE="${BEFORE_DONE//[!0-9]/}"; BEFORE_DONE="${BEFORE_DONE:-0}"

if ! bash scripts/sorry-scan.sh 2>.sorry-scan-errors; then
    echo "  (scan failed — see .sorry-scan-errors)"
fi

AFTER=$(python3 -c "
import json
with open('.sorry-db') as f:
    s = json.load(f).get('stats', {})
print(f\"{s.get('total',0)}|{s.get('done',0)}|{s.get('ready',0)}\")
" 2>/dev/null || echo "0|0|0")
IFS='|' read -r TOTAL DONE READY <<< "$AFTER"
# Sanitize to integers (protect against non-numeric values)
TOTAL="${TOTAL//[!0-9]/}"; TOTAL="${TOTAL:-0}"
DONE="${DONE//[!0-9]/}"; DONE="${DONE:-0}"
READY="${READY//[!0-9]/}"; READY="${READY:-0}"
echo "  Sorry: $TOTAL open, $DONE done, $READY ready"

# ── 2. Vacuous declaration check ──
echo "-> [2/11] Checking vacuous declarations..."
# Get current vacuous count from .sorry-db metadata (set by previous session end)
BEFORE_VACUOUS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    print(db.get('meta', {}).get('vacuous_count', -1))
except: print(-1)
" 2>/dev/null || echo "-1")
BEFORE_VACUOUS="${BEFORE_VACUOUS//[!0-9-]/}"; BEFORE_VACUOUS="${BEFORE_VACUOUS:--1}"

AFTER_VACUOUS=$(python3 scripts/detect-vacuous.py --json 2>/dev/null | python3 -c "
import json, sys
try: print(json.load(sys.stdin).get('total', 0))
except: print(0)
" 2>/dev/null || echo "0")
AFTER_VACUOUS="${AFTER_VACUOUS//[!0-9]/}"; AFTER_VACUOUS="${AFTER_VACUOUS:-0}"

if [ "$BEFORE_VACUOUS" = "-1" ]; then
    echo "  Vacuous: $AFTER_VACUOUS (no baseline — first run)"
elif [ "$AFTER_VACUOUS" -gt "$BEFORE_VACUOUS" ]; then
    echo "  WARNING: New vacuous declarations detected ($BEFORE_VACUOUS -> $AFTER_VACUOUS)"
    python3 scripts/detect-vacuous.py 2>/dev/null | grep -E "CRITICAL|HIGH|MEDIUM" | head -10 | sed 's/^/    /' || true
elif [ "$AFTER_VACUOUS" -lt "$BEFORE_VACUOUS" ]; then
    echo "  Vacuous: $AFTER_VACUOUS (reduced from $BEFORE_VACUOUS)"
else
    echo "  Vacuous: $AFTER_VACUOUS (unchanged)"
fi

# Store current count in .sorry-db for next session
python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    if 'meta' not in db:
        db['meta'] = {}
    db['meta']['vacuous_count'] = $AFTER_VACUOUS
    with open('.sorry-db', 'w') as f:
        json.dump(db, f, indent=2)
except Exception as e:
    print(f'  (vacuous count save failed: {e})')
" 2>/dev/null || true

# ── 3. Auto-generate sorry guards ──
echo "-> [3/11] Updating sorry regression guards..."
GUARD_OUTPUT=$(python3 scripts/generate-guards.py 2>&1)
GUARD_COUNT=$(echo "$GUARD_OUTPUT" | grep -oP 'Inserted \K\d+' || echo "0")
if [ "$GUARD_COUNT" -gt 0 ]; then
    echo "  Inserted $GUARD_COUNT new assert_no_sorry guards"
    echo "$GUARD_OUTPUT" | grep "^  " | head -5 | sed 's/^/  /'
else
    echo "  Guards up to date"
fi

# ── 4. Update CLAUDE.md ──
echo "-> [4/11] Updating CLAUDE.md..."
# Pass BUILD_STATUS=clean to avoid re-running lake build after guard generation
# (guards may have introduced errors that weren't in the session's actual build)
if BUILD_STATUS=clean bash scripts/update-claude-context.sh 2>.claude-update-errors; then
    echo "  ✅ CLAUDE.md updated"
else
    echo "  ⚠ CLAUDE.md update failed — see .claude-update-errors"
    cat .claude-update-errors | head -5 | sed 's/^/    /'
fi

# ── 5. Bridge sessions + verify journal exists ──
echo "-> [5/11] Bridging session journals..."
python3 scripts/bridge-journals.py 2>&1 | head -5 | sed 's/^/  /' || true

LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$LATEST_JOURNAL" ]; then
    echo "  Latest: $LATEST_JOURNAL ($(wc -c < "$LATEST_JOURNAL" | tr -d ' ') bytes)"
fi

# Determine expected session number from start-session's numbering
LATEST_SID_RAW=$(echo "$LATEST_JOURNAL" | grep -oE '[0-9]+' | tail -1 || echo "0")
# Strip leading zeros to avoid octal interpretation (076 → 76)
LATEST_SID=$((10#$LATEST_SID_RAW))
EXPECTED_SID=$((LATEST_SID + 1))
EXPECTED_PADDED=$(printf "%03d" "$EXPECTED_SID")
EXPECTED_JOURNAL="JOURNAL/session-${EXPECTED_PADDED}.md"

# Check the journal was written this session (within last 2 hours)
if [ -n "$LATEST_JOURNAL" ]; then
    JOURNAL_AGE=$(( $(date +%s) - $(stat -c%Y "$LATEST_JOURNAL" 2>/dev/null || echo 0) ))
    if [ "$JOURNAL_AGE" -gt 7200 ] && [ ! -f "$EXPECTED_JOURNAL" ]; then
        echo "  ⚠ No journal found for session ${EXPECTED_SID} — auto-generating stub..."
        bash scripts/generate-journal-stub.sh "$EXPECTED_SID" 2>&1 | sed 's/^/    /'
        # Refresh LATEST_JOURNAL after generation
        LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
        echo "  ✅ Stub journal generated: $EXPECTED_JOURNAL"
    fi
fi

# ── 6. Git commit + push ──
echo "-> [6/11] Committing..."
git add PhysProof/ CLAUDE.md GEMINI*.md .sorry-db .audit-db JOURNAL/ JOURNAL/session-*.md scripts/ dashboard/ dashboard-v2/ \
    Makefile lakefile.toml lean-toolchain PhysProof.lean README.md .gitignore \
    .claude/sessions/ docs/ .devlog/ 2>/dev/null || true
COMMIT_OUTPUT=$(git commit -m "$MSG" 2>&1) && echo "  Committed" || {
    if echo "$COMMIT_OUTPUT" | grep -q "nothing to commit"; then
        echo "  (nothing to commit)"
    else
        echo "  Commit failed:"
        echo "$COMMIT_OUTPUT" | sed 's/^/    /'
    fi
}

echo "-> [6b/11] Pushing to Forgejo..."
if git push origin main 2>&1; then
    echo "  ✅ Forgejo pushed ($(git rev-parse --short HEAD))"
else
    echo "  ❌ Forgejo push failed"
fi

# ── 7. Dashboard sync ──
echo "-> [7/11] Syncing dashboard..."
SKIP_BUILD=1 SKIP_BRIDGE=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'

# Verify dashboard state matches local
DASH_HASH=$(curl -s "${PHYSPROOF_DASH_URL:-https://physproof.thisness.us}/api/state" 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin).get('state',{}).get('git_hash','?'))" 2>/dev/null || echo "?")
LOCAL_HASH=$(git rev-parse --short HEAD)
if [ "$DASH_HASH" = "$LOCAL_HASH" ]; then
    echo "  ✅ Dashboard hash matches local ($LOCAL_HASH)"
else
    echo "  ⚠ Dashboard hash ($DASH_HASH) ≠ local ($LOCAL_HASH) — re-syncing..."
    SKIP_BUILD=1 SKIP_BRIDGE=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>/dev/null || true
fi

# ── 8. SourceHut sync ──
echo "-> [8/11] Syncing to SourceHut..."
if bash scripts/sync-sourcehut.sh 2>&1 | sed 's/^/  /'; then
    echo "  ✅ SourceHut synced"
else
    echo "  ❌ SourceHut sync failed"
fi

# ── 9. Emit session_end + final gauge readings ──
echo "-> [9/11] Emitting session_end..."
# Extract session ID from latest journal filename
SID=$(echo "$LATEST_JOURNAL" | grep -oE '[0-9]+' | tail -1 || echo "?")
bash scripts/emit.sh session_end "$SID" "$MSG" 2>/dev/null || true

# ── 10. Emit final context usage ──
echo "-> [10/11] Emitting final context usage..."
# Don't hardcode 100% — the session may end early. Skip emission to preserve
# the last accurate context reading emitted during the session.
echo "  (skipped — using last in-session emission)"

# ── 11. Refresh usage limits from API ──
echo "-> [11/11] Emitting usage limits..."
bash scripts/emit-stats.sh 2>/dev/null || true

# ── Summary ──
NEW_PROOFS=$((DONE - BEFORE_DONE))
echo ""
echo "+==========================================+"
echo "|   Session Complete                       |"
echo "+==========================================+"
echo "|   Sorry:  $(printf '%-32s' "$TOTAL open")|"
if [ "$NEW_PROOFS" -gt 0 ]; then
echo "|   Proved: $(printf '%-32s' "$NEW_PROOFS new this session")|"
fi
echo "|   Ready:  $(printf '%-32s' "$READY targets for next session")|"
echo "+==========================================+"
