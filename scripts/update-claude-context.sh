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
    print(f\"- Done: {s.get('done', '?')} (genuine proofs)\")
    print(f\"- Vacuous: {s.get('vacuous', 0)} (trivial/True — not real proofs)\")
    print(f\"- Ready: {s.get('ready', '?')}\")
    print(f\"- Blocked: {s.get('blocked', '?')}\")
    print(f\"- Stuck: {s.get('stuck', '?')}\")
except: print('(run make scan first)')
" 2>/dev/null || echo "(scan not available)")

# Recently proven — extract from journal sorry status + "What I proved" sections
RECENTLY_PROVEN=$(python3 -c "
import glob, re
proofs = []
for f in sorted(glob.glob('JOURNAL/session-*.md'), reverse=True):
    sid = re.search(r'session-(\d+)', f).group(1) if re.search(r'session-(\d+)', f) else '?'
    with open(f) as fh:
        content = fh.read()
    # Pattern 1: backtick names with 'done' status
    for m in re.finditer(r'^\- .\x60([^\x60]+)\x60.*(?:\*\*done\*\*|done\b)', content, re.MULTILINE):
        proofs.append(f'- \x60{m.group(1)}\x60 — session {sid}')
    # Pattern 2: '### ... — NEW' headers
    for m in re.finditer(r'^### (.+?) [\u2014\u2013—-] NEW', content, re.MULTILINE):
        name = m.group(1).strip()
        if name not in [p.split(' — ')[0].lstrip('- \x60').rstrip('\x60') for p in proofs]:
            proofs.append(f'- \x60{name}\x60 — session {sid}')
    # Pattern 3: backtick names marked as 'eliminated' or 'proved'
    for m in re.finditer(r'^\s*-\s+\*\*?\x60([^\x60]+)\x60\*?\*?\s*[\u2014—:-]', content, re.MULTILINE):
        name = m.group(1).strip()
        if name not in [p.split(' — ')[0].lstrip('- \x60').rstrip('\x60') for p in proofs]:
            proofs.append(f'- \x60{name}\x60 — session {sid}')
    # Pattern 4: 'N sorrys eliminated' summary lines with file context
    for m in re.finditer(r'(\d+)\s+sorry(?:s)?\s+eliminated.*?(\w+\.lean)', content):
        proofs.append(f'- {m.group(1)} sorrys in {m.group(2)} — session {sid}')
    if len(proofs) >= 12:
        break
for p in proofs[:12]:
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

# Also update README.md project status table if it exists
if [ -f README.md ] && grep -q "Open sorrys" README.md; then
    LEAN_FILES=$(find PhysProof -name "*.lean" | wc -l | tr -d ' ')
    LEAN_LINES=$(find PhysProof -name "*.lean" -exec cat {} + 2>/dev/null | wc -l | tr -d ' ')
    OPEN_SORRYS=$(python3 -c "import json; print(json.load(open('.sorry-db')).get('stats',{}).get('total','?'))" 2>/dev/null || echo "?")
    DEF_COUNT=$(grep -rE "^(noncomputable )?def |^structure |^class |^instance " PhysProof/ --include="*.lean" 2>/dev/null | wc -l | tr -d ' ')
    THM_COUNT=$(grep -rE "^(protected )?theorem |^(protected )?lemma " PhysProof/ --include="*.lean" 2>/dev/null | wc -l | tr -d ' ')
    sed -i '' "s/| Lean source files | .*/| Lean source files | $LEAN_FILES |/" README.md 2>/dev/null || true
    sed -i '' "s/| Lines of Lean | .*/| Lines of Lean | ${LEAN_LINES} |/" README.md 2>/dev/null || true
    sed -i '' "s/| Open sorrys | .*/| Open sorrys | ${OPEN_SORRYS} (precisely typed) |/" README.md 2>/dev/null || true
    sed -i '' "s/| Development sessions | .*/| Development sessions | ${SESSION_COUNT} |/" README.md 2>/dev/null || true
    sed -i '' "s/| Definitions & structures | .*/| Definitions \& structures | ${DEF_COUNT} |/" README.md 2>/dev/null || true
    sed -i '' "s/| Theorems & lemmas | .*/| Theorems \& lemmas | ${THM_COUNT} |/" README.md 2>/dev/null || true
    echo "README.md project status updated."
fi
