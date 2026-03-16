#!/bin/bash
# start-session.sh — Prepare context for a Claude Code session
# Usage: ./scripts/start-session.sh
#
# Generates .session-briefing.md with everything Claude Code needs
# to pick up where the last session left off.

set -euo pipefail

mkdir -p JOURNAL

# Determine session number (find highest existing, not count of files)
SESSION_NUM=$(ls -1 JOURNAL/session-*.md 2>/dev/null | sed 's/.*session-0*//' | sed 's/\.md//' | sort -n | tail -1 || echo 0)
SESSION_NUM=${SESSION_NUM:-0}
SESSION_NUM=$((SESSION_NUM + 1))
SESSION_ID=$(printf '%03d' $SESSION_NUM)
SESSION_FILE="JOURNAL/session-${SESSION_ID}.md"

echo "+==========================================+"
echo "|   PhysProof Session $SESSION_ID                 |"
echo "+==========================================+"

# 1. Scan sorrys
echo "-> Scanning sorry's..."
if ! bash scripts/sorry-scan.sh 2>.sorry-scan-errors; then
    echo "  (scan failed — see .sorry-scan-errors)"
fi

# 2. Build
echo "-> Building project..."
BUILD_OUT=$(lake build 2>&1 || true)
ERRORS=$(echo "$BUILD_OUT" | grep -c "error:" 2>/dev/null || true)

# 3. Stats
SORRY_COUNT=$(grep -rc 'sorry' --include='*.lean' PhysProof/ 2>/dev/null | awk -F: '{s+=$2}END{print s}' || echo "?")

STATS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        s = json.load(f).get('stats', {})
    print(f\"{s.get('total','?')}|{s.get('done','?')}|{s.get('ready','?')}|{s.get('blocked','?')}|{s.get('stuck','?')}\")
except: print('?|?|?|?|?')
" 2>/dev/null || echo "?|?|?|?|?")
IFS='|' read -r TOTAL DONE READY BLOCKED STUCK <<< "$STATS"

# 4. Top targets
TARGETS=$(python3 scripts/next-target.py --top 3 2>/dev/null || echo "(run sorry-scan first)")

# 5. Previous session
PREV_JOURNAL=""
PREV_FILE=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$PREV_FILE" ]; then
    PREV_JOURNAL=$(cat "$PREV_FILE")
fi

# 6. (Lessons learned removed)

# 7. Write briefing
cat > .session-briefing.md << BRIEF
# Session $SESSION_ID Briefing — $(date '+%Y-%m-%d %H:%M')

## Build status
$([ "$ERRORS" -eq 0 ] && echo "✅ Project compiles" || echo "❌ $ERRORS build errors — FIX THESE FIRST")

## Sorry progress
| Metric | Count |
|--------|-------|
| Open sorry's | $TOTAL |
| Proven (done) | $DONE |
| Ready to attempt | $READY |
| Blocked | $BLOCKED |
| Stuck | $STUCK |

## Top proof targets
$TARGETS

## Batch targets (easy/trivial sorrys grouped by file)

$(python3 -c "
import json, os
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = db.get('sorrys', [])
    easy = [s for s in sorrys
            if s.get('status') != 'done'
            and s.get('difficulty') in ('trivial', 'easy')]
    if not easy:
        print('No trivial/easy sorrys remaining.')
    else:
        # Group by file basename
        by_file = {}
        for s in easy:
            basename = os.path.basename(s.get('file', ''))
            by_file.setdefault(basename, []).append(s)
        # Sort files by cluster size descending
        clusters = sorted(by_file.items(), key=lambda x: -len(x[1]))
        print(f'{len(easy)} easy/trivial sorrys across {len(clusters)} files:')
        print()
        print('| File | Line | Sorry | Difficulty |')
        print('|------|------|-------|------------|')
        shown = 0
        for fname, group in clusters:
            for s in sorted(group, key=lambda x: x.get('line', 0)):
                if shown >= 15:
                    break
                decl = s.get('decl_name', s.get('name', '?'))
                print(f'| \`{fname}\` | {s.get(\"line\",\"?\")} | {decl} | {s.get(\"difficulty\",\"?\")} |')
                shown += 1
            if shown >= 15:
                remaining = len(easy) - shown
                if remaining > 0:
                    print(f'| ... | | +{remaining} more | |')
                break
except Exception as e:
    print(f'(batch target generation failed: {e})')
" 2>/dev/null || echo "(sorry-db not available — run make scan)")

## Codebase Audit (dynamic)

$(python3 -c "
import json, os
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = db.get('sorrys', [])
    open_s = [s for s in sorrys if s.get('status') != 'done']
    done_s = [s for s in sorrys if s.get('status') == 'done']

    # Definition sorrys (cascade risk)
    def_sorrys = [s for s in open_s if s.get('kind') in ('def', 'structure', 'class', 'instance')]
    thm_sorrys = [s for s in open_s if s.get('kind') in ('theorem', 'lemma')]

    # Group by difficulty
    by_diff = {}
    for s in open_s:
        d = s.get('difficulty', 'unknown')
        by_diff[d] = by_diff.get(d, 0) + 1

    # Top files by sorry count
    by_file = {}
    for s in open_s:
        f = os.path.basename(s.get('file', ''))
        by_file[f] = by_file.get(f, 0) + s.get('sorry_count', 1)
    top_files = sorted(by_file.items(), key=lambda x: -x[1])[:8]

    print('### Sorry breakdown')
    print()
    print('| Difficulty | Count |')
    print('|-----------|-------|')
    for d in ['trivial', 'easy', 'medium', 'hard', 'very-hard', 'unknown']:
        if d in by_diff:
            print(f'| {d} | {by_diff[d]} |')
    print()
    print(f'Definition/instance sorrys (cascade risk): {len(def_sorrys)}')
    print(f'Theorem/lemma sorrys: {len(thm_sorrys)}')
    print()
    print('### Top files by open sorry tokens')
    print()
    for f, c in top_files:
        print(f'- \`{f}\`: {c} tokens')
except Exception as e:
    print(f'(audit generation failed: {e})')
" 2>/dev/null || echo "(sorry-db not available — run make scan)")

## Previous session
$PREV_JOURNAL

## Your instructions for this session

1. **Read this briefing AND \`EMIT-PROTOCOL.md\`** — you must emit live events during work
2. **If build is broken**: fix compilation errors first
3. **Otherwise**: pick the top-ranked ready sorry from the targets above
4. **Work loop**: edit → \`lake build\` (or \`./scripts/lean-oracle.sh Module.Name\`) → emit events → fix → repeat
5. **Emit events**: Use \`./scripts/emit.sh <type> <target> <msg>\` throughout the session (strategy, attempt, code, error, insight, proved, stuck, build). Aim for 10-20 events per session.
5. **When done** (proved something OR got stuck), do ALL of these:
   a. \`git add -A && git commit -m "session $SESSION_ID: [what you did]"\`
   b. Write \`$SESSION_FILE\` with this template:

\`\`\`markdown
# Session $SESSION_ID — $(date '+%Y-%m-%d')

## Goal
[What sorry you targeted]

## What I proved
[Theorems completed with strategy summaries]

## What I advanced but didn't complete
[Work-in-progress: partial proofs, blockers, proof sketches left as sorry]

## Files modified
[List of files changed with brief description]

## Sorry status changes
[Which sorrys changed status: open→done, open→stuck, new→open, etc.]

## What worked / what didn't
[Approaches that succeeded vs failed — technical details future sessions need]

## What I learned
[Generalizable insights about Lean4, Mathlib, or physics formalization]

## Next session should
[Concrete next steps with specific proof strategies]

## Feedback / changes to CLAUDE.md
[New lessons, gotchas, or corrections to add to CLAUDE.md accumulated lessons]
\`\`\`

   c. Update \`.sorry-db\`: change status/attempts/notes for any sorry you touched:
      \`python3 scripts/update-sorry.py <name> --status done\`
      \`python3 scripts/update-sorry.py <name> --status stuck --notes "reason"\`
6. **End the session with ONE command**: \`make end MSG="session $SESSION_ID: [what you did]"\`
   This handles: sorry scan → CLAUDE.md update → journal bridge → git commit/push → dashboard sync → SourceHut sync.
   **NEVER manually git commit/push or sync dashboard/SourceHut separately.**
BRIEF

# 8. Create journal skeleton if it doesn't exist
if [ ! -f "$SESSION_FILE" ]; then
    cat > "$SESSION_FILE" << JOURNAL
# Session $SESSION_ID — $(date '+%Y-%m-%d')

## Goal
[What sorry you targeted]

## What I proved

## What I advanced but didn't complete

## Files modified

## Sorry status changes

## What worked / what didn't

## What I learned

## Next session should
JOURNAL
    echo "-> Created journal skeleton: $SESSION_FILE"
fi

# 9. Sync dashboard (sorry-db, sessions, build status)
echo "-> Syncing dashboard..."
SKIP_BUILD=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'

# 10. Emit session_start event to dashboard
echo "-> Emitting session_start to dashboard..."
bash scripts/emit.sh session_start "$SESSION_ID" "Starting session $SESSION_ID" 2>/dev/null || true

echo ""
echo "  Build:    $([ "$ERRORS" -eq 0 ] && echo "✅ Clean" || echo "❌ $ERRORS errors")"
echo "  Sorry's:  $TOTAL open, $DONE done, $READY ready"
echo "  Journal:  $SESSION_FILE"
echo ""
echo "Briefing written to .session-briefing.md"
echo ""
echo "=== Start Claude Code with: ==="
echo ""
echo "  Read .session-briefing.md and CLAUDE.md."
echo "  Pick the highest-impact ready sorry and work on it."
echo "  Emit progress: ./scripts/emit.sh <type> <target> <message>"
echo "  When done, fill in $SESSION_FILE."
echo ""
