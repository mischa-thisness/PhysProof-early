#!/bin/bash
# backfill-session-svgs.sh — Generate missing companion SVGs for all session journals.
# One-time operation. Safe to re-run (skips journals that already have SVGs).
#
# Usage: bash scripts/backfill-session-svgs.sh [--dry-run]

set -euo pipefail
cd "$(dirname "$0")/.."

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

generated=0
skipped=0
failed=0

for journal in JOURNAL/session-*.md; do
    svg="${journal%.md}.svg"
    if [ -f "$svg" ]; then
        skipped=$((skipped + 1))
        continue
    fi
    if $DRY_RUN; then
        echo "[dry-run] would generate: $svg"
        generated=$((generated + 1))
        continue
    fi
    if python3 scripts/generate-session-svg.py "$journal" 2>/dev/null; then
        generated=$((generated + 1))
    else
        echo "  FAILED: $journal" >&2
        failed=$((failed + 1))
    fi
done

echo "Backfill complete: $generated generated, $skipped already existed, $failed failed"
