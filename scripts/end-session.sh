#!/bin/bash
# end-session.sh — Complete session end pipeline
#
# Pipeline:
#   1. Sorry scan → update .sorry-db
#   2. Update CLAUDE.md dynamic section
#   3. Bridge .claude/sessions/ → JOURNAL/
#   4. Git commit + push
#   5. Dashboard sync (sorry-db + sessions + state)
#   6. SourceHut sync (Lean + journals only)
#   7. Emit session_end event
#
# Usage: make end MSG="session 010: prove spectrum_real"
#        bash scripts/end-session.sh "session 010: prove spectrum_real"

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

MSG=${1:-"session update"}

echo "+==========================================+"
echo "|   Session End — Full Pipeline            |"
echo "+==========================================+"

# ── 1. Sorry scan ──
echo "-> [1/7] Scanning sorry's..."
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

# ── 2. Update CLAUDE.md ──
echo "-> [2/7] Updating CLAUDE.md..."
if bash scripts/update-claude-context.sh 2>.claude-update-errors; then
    echo "  ✅ CLAUDE.md updated"
else
    echo "  ⚠ CLAUDE.md update failed — see .claude-update-errors"
    cat .claude-update-errors | head -5 | sed 's/^/    /'
fi

# ── 3. Bridge sessions ──
echo "-> [3/7] Bridging session journals..."
python3 scripts/bridge-journals.py 2>/dev/null || true

LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$LATEST_JOURNAL" ]; then
    echo "  Latest: $LATEST_JOURNAL ($(wc -c < "$LATEST_JOURNAL" | tr -d ' ') bytes)"
fi

# ── 4. Git commit + push ──
echo "-> [4/7] Committing..."
git add PhysProof/ CLAUDE.md GEMINI*.md .sorry-db JOURNAL/ scripts/ dashboard/ dashboard-v2/ \
    Makefile lakefile.toml lean-toolchain PhysProof.lean README.md \
    .claude/sessions/ docs/ .devlog/ 2>/dev/null || true
COMMIT_OUTPUT=$(git commit -m "$MSG" 2>&1) && echo "  Committed" || {
    if echo "$COMMIT_OUTPUT" | grep -q "nothing to commit"; then
        echo "  (nothing to commit)"
    else
        echo "  Commit failed:"
        echo "$COMMIT_OUTPUT" | sed 's/^/    /'
    fi
}

echo "-> [4b/7] Pushing to Forgejo..."
if git push origin main 2>&1; then
    echo "  ✅ Forgejo pushed ($(git rev-parse --short HEAD))"
else
    echo "  ❌ Forgejo push failed"
fi

# ── 5. Dashboard sync ──
echo "-> [5/7] Syncing dashboard..."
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

# ── 6. SourceHut sync ──
echo "-> [6/7] Syncing to SourceHut..."
if bash scripts/sync-sourcehut.sh 2>&1 | sed 's/^/  /'; then
    echo "  ✅ SourceHut synced"
else
    echo "  ❌ SourceHut sync failed"
fi

# ── 7. Emit session_end ──
echo "-> [7/7] Emitting session_end..."
# Extract session ID from latest journal filename
SID=$(echo "$LATEST_JOURNAL" | grep -oE '[0-9]+' | tail -1 || echo "?")
bash scripts/emit.sh session_end "$SID" "$MSG" 2>/dev/null || true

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
