#!/bin/bash
# update-claude-context.sh — Regenerate the auto-generated section of CLAUDE.md
# Preserves everything above the AUTO-GENERATED marker, replaces below.
# Called by end-session.sh automatically.

set -euo pipefail

MARKER="<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->"

# Find marker line
if grep -qn "$MARKER" CLAUDE.md 2>/dev/null; then
    LINE=$(grep -n "$MARKER" CLAUDE.md | head -1 | cut -d: -f1)
    head -n "$LINE" CLAUDE.md > CLAUDE.md.tmp
else
    cp CLAUDE.md CLAUDE.md.tmp
    echo "" >> CLAUDE.md.tmp
    echo "$MARKER" >> CLAUDE.md.tmp
fi

# Build status
BUILD_OUT=$(lake build 2>&1 | tail -5 || echo "build not run")

# Sorry stats from scanner
SORRY_STATS=$(python3 -c "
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
" 2>/dev/null || echo "(scan not available)")

# Recently proven — extract from journal sorry status sections
RECENTLY_PROVEN=$(python3 -c "
import glob, re
proofs = []
for f in sorted(glob.glob('JOURNAL/session-*.md'), reverse=True):
    sid = re.search(r'session-(\d+)', f).group(1) if re.search(r'session-(\d+)', f) else '?'
    with open(f) as fh:
        content = fh.read()
    # Find sorry status changes with 'done' (handles **done**, bold markdown)
    for m in re.finditer(r'^\- .(\x60[^\x60]+\x60).*(?:\*\*done\*\*|done\b)', content, re.MULTILINE):
        proofs.append(f'- {m.group(1)} — session {sid}')
    # Also match 'NEW' proofs from '### ... — NEW' headers
    for m in re.finditer(r'^### (.+?) [\u2014—-] NEW', content, re.MULTILINE):
        name = m.group(1).strip()
        if name not in [p.split(' — ')[0].lstrip('- ') for p in proofs]:
            proofs.append(f'- \x60{name}\x60 — session {sid}')
    if len(proofs) >= 10:
        break
for p in proofs[:10]:
    print(p)
" 2>/dev/null || echo "(none yet)")

# Session count
SESSION_COUNT=$(ls JOURNAL/session-*.md 2>/dev/null | wc -l | tr -d ' ')

# Next priority — from latest journal's "Next session should" section
NEXT_PRIORITY=$(python3 -c "
import glob, re
files = sorted(glob.glob('JOURNAL/session-*.md'), reverse=True)
if files:
    with open(files[0]) as f:
        content = f.read()
    m = re.search(r'## Next session should\s*\n(.*?)(?=\n## |\Z)', content, re.DOTALL)
    if m:
        print(m.group(1).strip()[:500])
    else:
        print('(check latest journal)')
else:
    print('(no journals yet)')
" 2>/dev/null || echo "(check journals)")

# Write dynamic section
cat >> CLAUDE.md.tmp << DYNAMIC
<!-- Last updated: $(date -Iseconds) -->

## Current Project State

### Build
$BUILD_OUT

### Sorry Stats
$SORRY_STATS

### Recently Proven
$RECENTLY_PROVEN

### Sessions Completed
       $SESSION_COUNT sessions

### Next Priority
$NEXT_PRIORITY
DYNAMIC

mv CLAUDE.md.tmp CLAUDE.md
echo "CLAUDE.md updated with current project state."
