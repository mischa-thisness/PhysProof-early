#!/bin/bash
# end-session.sh — Wrap up a Claude Code session
# Run at the end of each session to:
#   1. Scan sorry's (detect newly proven theorems)
#   2. Update CLAUDE.md dynamic section
#   3. Commit everything
#   4. Show progress summary
#
# Usage: ./scripts/end-session.sh "What I did this session"

set -euo pipefail

MSG=${1:-"session update"}

echo "╔══════════════════════════════════════════╗"
echo "║   Wrapping up session                    ║"
echo "╚══════════════════════════════════════════╝"

# 1. Get before-state from sorry-db
BEFORE_DONE=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        print(json.load(f).get('stats',{}).get('done', 0))
except: print(0)
" 2>/dev/null || echo 0)

# 2. Rescan sorry's
echo "→ Scanning sorry's..."
bash scripts/sorry-scan.sh 2>/dev/null

# 3. Get after-state
AFTER=$(python3 -c "
import json
with open('.sorry-db') as f:
    s = json.load(f).get('stats', {})
print(f\"{s.get('total',0)}|{s.get('done',0)}|{s.get('ready',0)}\")
" 2>/dev/null || echo "?|?|?")
IFS='|' read -r TOTAL DONE READY <<< "$AFTER"

NEW_PROOFS=$((DONE - BEFORE_DONE))

# 4. Update CLAUDE.md
echo "→ Updating CLAUDE.md..."
bash scripts/update-claude-context.sh 2>/dev/null || true

# 5. Build check
echo "→ Checking build..."
if lake build 2>&1 | grep -q "error:"; then
    BUILD_STATUS="❌ Build broken"
else
    BUILD_STATUS="✅ Build clean"
fi

# 6. Validate session journal exists
LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$LATEST_JOURNAL" ]; then
    JOURNAL_SIZE=$(wc -c < "$LATEST_JOURNAL" | tr -d ' ')
    if [ "$JOURNAL_SIZE" -lt 200 ]; then
        echo "  ⚠  Journal $LATEST_JOURNAL looks incomplete ($JOURNAL_SIZE bytes)"
        echo "     Please fill it in before ending the session."
    else
        echo "  ✅ Journal: $LATEST_JOURNAL ($JOURNAL_SIZE bytes)"
    fi
else
    echo "  ⚠  No session journal found in JOURNAL/"
fi

# 7. Stage and commit
echo "→ Committing..."
git add -A
git commit -m "$MSG" 2>/dev/null || echo "  (nothing to commit)"

# 8. Push to remote (post-commit hook handles dashboard sync)
echo "→ Pushing to remote..."
git push origin main 2>/dev/null || echo "  (push failed or no remote)"

# 9. Summary
echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   Session Complete                       ║"
echo "╠══════════════════════════════════════════╣"
echo "║   Build:      $BUILD_STATUS"
echo "║   Sorry's:    $TOTAL open, $DONE done"
if [ "$NEW_PROOFS" -gt 0 ]; then
echo "║   🎉 Proved:   $NEW_PROOFS new theorem(s)!"
fi
echo "║   Ready:      $READY targets for next session"
echo "╚══════════════════════════════════════════╝"
echo ""
echo "Next: ./scripts/start-session.sh"
