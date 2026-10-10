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
    if grep -q "Build completed successfully" <<< "$BUILD_RESULT"; then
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
import glob, re, sys
sys.path.insert(0, 'scripts')
from journal_utils import journal_sort_key
proofs = []
seen = set()
for f in sorted(glob.glob('JOURNAL/session-*.md'), key=journal_sort_key, reverse=True):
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
import glob, re, sys
sys.path.insert(0, 'scripts')
from journal_utils import journal_sort_key
files = sorted(glob.glob('JOURNAL/session-*.md'), key=journal_sort_key, reverse=True)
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

### Recorded build report
$BUILD_OUT

This is a lifecycle report at snapshot generation time, not an exact-commit verification receipt.

### Sorry Stats
$SORRY_STATS

### Closures extracted from historical journals
$RECENTLY_PROVEN

### Sessions Completed
       $SESSION_COUNT sessions

### Next Priority
$NEXT_PRIORITY
DYNAMIC

mv CLAUDE.md.tmp CLAUDE.md
echo "CLAUDE.md updated with current project state."

# README.md is NOT touched here any more (session 789).
#
# This block used to sed four rows of the project-status table. That made
# README a two-writer file: these `s/| Row | .*/.../` expressions replace
# everything after the second pipe, so any AUTO-STATE marker placed in those
# rows was destroyed on the next run — while `update-doc-state.py` refilled
# markers elsewhere in the same table. The two writers disagreed in public:
# the sed-written "Development sessions" row read 788 while the marker-written
# session count two hundred lines below read 789.
#
# Two of the six seds were already dead (the "Definitions & structures" and
# "Theorems & lemmas" rows no longer exist), and a third published a number
# this script's own comment at the top of the file identifies as wrong —
# `stats.total` counts orphaned records, so it printed 8 where the source has 7.
#
# Those rows are now AUTO-STATE markers (`lean-files`, `lean-loc`,
# `counts:open` + `sorrys:permanent` + `sorrys:open-tokens`, `session`) filled
# by scripts/update-doc-state.py, which runs at four lifecycle points instead
# of this one. Single writer. Do not re-add a sed here.
