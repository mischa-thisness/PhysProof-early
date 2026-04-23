#!/bin/bash
# backfill-session-svgs.sh — Report session journals missing companion SVGs.
#
# As of session 271, session SVGs are hand-composed by Claude from the journal
# content (no template fallback). This script no longer auto-generates —
# it lists the journals that need SVGs so Claude can compose them one at a time.
#
# Usage: bash scripts/backfill-session-svgs.sh

set -euo pipefail
cd "$(dirname "$0")/.."

missing=()
for journal in JOURNAL/session-*.md; do
    svg="${journal%.md}.svg"
    [ -f "$svg" ] || missing+=("$journal")
done

if [ ${#missing[@]} -eq 0 ]; then
    echo "All ${journal:+$(ls JOURNAL/session-*.md 2>/dev/null | wc -l) }session journals have companion SVGs."
    exit 0
fi

echo "Missing SVGs (${#missing[@]} journals):"
printf '  %s\n' "${missing[@]}"
echo ""
echo "Compose each fresh in Claude. No template — read the journal, embed"
echo "physics/computation/information concepts, viewBox 0 0 900 300."
echo "See CLAUDE.md > SVG Art Generation > Three SVG moments."
