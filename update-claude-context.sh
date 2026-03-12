#!/bin/bash
# update-claude-context.sh — Appends current project state to CLAUDE.md
# Run after each session to keep CLAUDE.md current.
# Preserves everything above the AUTO-GENERATED marker, replaces below.

set -euo pipefail

MARKER="<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->"

# Find marker line or append it
if grep -qn "$MARKER" CLAUDE.md 2>/dev/null; then
    LINE=$(grep -n "$MARKER" CLAUDE.md | head -1 | cut -d: -f1)
    head -n "$((LINE - 1))" CLAUDE.md > CLAUDE.md.tmp
else
    cp CLAUDE.md CLAUDE.md.tmp
    echo "" >> CLAUDE.md.tmp
fi

# Generate dynamic section
cat >> CLAUDE.md.tmp << DYNAMIC

$MARKER
<!-- Last updated: $(date -Iseconds) -->

## Current Project State

### Build
$(lake build 2>&1 | tail -5 || echo "build not run")

### Sorry Stats
$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        s = json.load(f).get('stats', {})
    print(f\"- Open: {s.get('total', '?')}\")
    print(f\"- Done: {s.get('done', '?')}\")
    print(f\"- Ready: {s.get('ready', '?')}\")
    print(f\"- Blocked: {s.get('blocked', '?')}\")
    print(f\"- Stuck: {s.get('stuck', '?')}\")
except: print('(run make scan first)')
")

### Recently Proven
$(git log --oneline -10 2>/dev/null | grep -iE 'prov|done|QED|discharg|complet|solved' || echo "(none yet)")

### Sessions Completed
$(ls JOURNAL/session-*.md 2>/dev/null | wc -l || echo 0) sessions

### Accumulated Lessons
$(cat JOURNAL/lessons-learned.md 2>/dev/null | grep -v '^#' | grep -v '^$' | grep -v '(populated' | head -30 || echo "(none yet)")

DYNAMIC

mv CLAUDE.md.tmp CLAUDE.md
echo "CLAUDE.md updated with current project state."
