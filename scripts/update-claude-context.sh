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

# Build status — use BUILD_STATUS env var if set (from end-session.sh),
# otherwise run lake build. This avoids re-running a 2-minute build after
# generate-guards.py may have inserted broken guards.
if [ -n "${BUILD_STATUS:-}" ]; then
    if [ "$BUILD_STATUS" = "clean" ]; then
        BUILD_OUT="Build completed successfully."
    else
        BUILD_OUT="$BUILD_STATUS"
    fi
else
    BUILD_RESULT=$(bash scripts/lake-build.sh 2>&1 || true)
    if echo "$BUILD_RESULT" | grep -q "Build completed successfully"; then
        BUILD_OUT="Build completed successfully."
    else
        BUILD_OUT=$(echo "$BUILD_RESULT" | grep "^error:" | head -5)
        [ -z "$BUILD_OUT" ] && BUILD_OUT="build not run"
    fi
fi

# Sorry stats from scanner
SORRY_STATS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    s = db.get('stats', {})

    # audit 2026-07-28 — two labelling defects fixed here.
    #
    # (1) 'Open' printed stats.total, which counts ORPHANED entries: records
    #     whose declaration no longer exists anywhere (file '', line 0). One
    #     such record made the always-loaded headline read 8 where the source
    #     has 7. Count the real open entries instead.
    # (2) 'Done' was labelled '(genuine proofs, provenance-verified)' against
    #     the full 682. The project's own honest-count classifier decomposes
    #     that same number as 589 genuine + 73 axiom-discharged + 20 specified
    #     — so 93 of them are precisely what the honest-count framework exists
    #     to distinguish FROM genuine. Print the decomposition; never assert a
    #     kind the classifier has not confirmed.
    # Also surfaced: the permanent-by-design sorrys, which are real 'sorry'
    #     tokens in the source (20) and appeared on no line of this block, so
    #     a reader saw 8 where the tree carries 27.
    open_real = sum(1 for e in db.get('sorrys', []) if e.get('status') == 'open')
    orphaned = sum(1 for e in db.get('sorrys', []) if e.get('status') == 'orphaned')
    perm = s.get('permanent', 0)

    open_line = f\"- Open: {open_real}\"
    if orphaned:
        open_line += f\" (+{orphaned} orphaned DB record(s) with no live declaration)\"
    print(open_line)
    if perm:
        print(f\"- Permanent (by design): {perm} — documented admissions; DO NOT DISCHARGE\")
        print(f\"- Sorry tokens in source: {open_real + perm} (= open + permanent)\")

    done = s.get('done', '?')
    try:
        with open('.proof-kind-summary.json') as f:
            pk = json.load(f).get('counts', {})
        print(f\"- Done: {done} — {pk.get('genuine','?')} genuine · \"
              f\"{pk.get('axiom_discharged','?')} axiom-discharged · \"
              f\"{pk.get('specified','?')} specified (conditional-form)\")
    except Exception:
        print(f\"- Done: {done} (kind decomposition unavailable — run \`make proof-kind\`)\")

    hist = s.get('done_historical')
    cen = s.get('provenance_census', {}) or {}
    stale = cen.get('vanished', 0) + cen.get('missing', 0) + cen.get('axiomatized', 0)
    if hist is not None and stale:
        print(f\"- Done (historical): {hist} — {stale} excluded as stale: {cen.get('vanished',0)} vanished, {cen.get('missing',0)} missing-file, {cen.get('axiomatized',0)} now-axiom (provenance recount 2026-06-16)\")
    print(f\"- Vacuous: {s.get('vacuous', 0)} (trivial/True — not real proofs)\")
    print(f\"- Ready: {s.get('ready', '?')}\")
    print(f\"- Blocked: {s.get('blocked', '?')}\")
    print(f\"- Stuck: {s.get('stuck', '?')}\")
except: print('(run make scan first)')
" 2>/dev/null || echo "(scan not available)")

# Recently proven — extract from journal sorry status sections
RECENTLY_PROVEN=$(python3 << 'PYEOF'
import glob, re
proofs = []
seen = set()
for f in sorted(glob.glob('JOURNAL/session-*.md'), reverse=True):
    sid = re.search(r'session-(\d+)', f).group(1) if re.search(r'session-(\d+)', f) else '?'
    with open(f) as fh:
        content = fh.read()
    # Find sorry status section
    m = re.search(r'## Sorry status changes\s*\n(.*?)(?=\n## |\Z)', content, re.DOTALL)
    if not m:
        continue
    status_section = m.group(1)
    # Extract names with open → **done**
    for line in status_section.split('\n'):
        lm = re.match(r'^-\s+`([^`]+)`.*?open\s*→\s*\*\*done\*\*', line)
        if lm:
            name = lm.group(1).strip()
            if name not in seen:
                seen.add(name)
                proofs.append(f'- `{name}` — session {sid}')
    if len(proofs) >= 12:
        break
for p in proofs[:12]:
    print(p)
PYEOF
)

# Session count — use highest session number from filenames, not file count
# (more robust: handles gaps, counts from the latest session ID)
SESSION_COUNT=$(ls JOURNAL/session-*.md 2>/dev/null | grep -oE '[0-9]+' | sort -n | tail -1 || echo "0")
SESSION_COUNT="${SESSION_COUNT##0}"  # strip leading zeros
SESSION_COUNT="${SESSION_COUNT:-0}"

# Next priority — from latest journal's next-session section (multiple header variants)
NEXT_PRIORITY=$(python3 -c "
import glob, re
files = sorted(glob.glob('JOURNAL/session-*.md'), reverse=True)
if files:
    with open(files[0]) as f:
        content = f.read()
    # Try multiple header variants used across sessions
    for pattern in [
        r'## What should happen next\s*\n(.*?)(?=\n## |\Z)',
        r'## Next session should\s*\n(.*?)(?=\n## |\Z)',
        r'## Next session\s*\n(.*?)(?=\n## |\Z)',
    ]:
        m = re.search(pattern, content, re.DOTALL)
        if m:
            text = m.group(1).strip()
            # Truncate at whole-line boundaries (a hard char slice cut
            # mid-word: 'bmv_falsi', sessions 613-646)
            if len(text) > 600:
                kept, total = [], 0
                for line in text.split('\n'):
                    if total + len(line) > 600 and kept:
                        kept.append('- …(truncated — see latest journal)')
                        break
                    kept.append(line)
                    total += len(line) + 1
                text = '\n'.join(kept)
            print(text)
            break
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
    sed -i "s/| Lean source files | .*/| Lean source files | $LEAN_FILES |/" README.md 2>/dev/null || true
    sed -i "s/| Lines of Lean | .*/| Lines of Lean | ${LEAN_LINES} |/" README.md 2>/dev/null || true
    sed -i "s/| Open sorrys | .*/| Open sorrys | ${OPEN_SORRYS} (precisely typed) |/" README.md 2>/dev/null || true
    sed -i "s/| Development sessions | .*/| Development sessions | ${SESSION_COUNT} |/" README.md 2>/dev/null || true
    sed -i "s/| Definitions & structures | .*/| Definitions \& structures | ${DEF_COUNT} |/" README.md 2>/dev/null || true
    sed -i "s/| Theorems & lemmas | .*/| Theorems \& lemmas | ${THM_COUNT} |/" README.md 2>/dev/null || true
    echo "README.md project status updated."
fi
