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

# 1. Audit scan
echo "-> Running audit scan..."
if ! bash scripts/audit-scan.sh 2>.audit-scan-errors; then
    echo "  (audit scan failed — see .audit-scan-errors)"
fi

# 2. Vacuous scan
echo "-> Running vacuous scan..."
VACUOUS_OUT=$(python3 scripts/detect-vacuous.py --summary 2>/dev/null || echo "(vacuous scan failed)")

# 3. Scan sorrys
echo "-> Scanning sorry's..."
if ! bash scripts/sorry-scan.sh 2>.sorry-scan-errors; then
    echo "  (scan failed — see .sorry-scan-errors)"
fi

# 4. Stale sorry-db check
echo "-> Checking sorry-db freshness..."
SORRY_DB_STALE=""
if [ -f .sorry-db ]; then
    DB_MTIME=$(stat -c %Y .sorry-db 2>/dev/null || stat -f %m .sorry-db 2>/dev/null || echo 0)
    NEWEST_LEAN=$(find PhysProof/ -name '*.lean' -printf '%T@\n' 2>/dev/null | sort -n | tail -1 | cut -d. -f1 || echo 0)
    if [ "$NEWEST_LEAN" -gt "$DB_MTIME" ] 2>/dev/null; then
        SORRY_DB_STALE="⚠️ .sorry-db is older than newest .lean file — sorry scan may be stale"
    fi
else
    SORRY_DB_STALE="⚠️ .sorry-db does not exist — run make scan"
fi

# 5. Build
echo "-> Building project..."
BUILD_OUT=$(lake build 2>&1 || true)
ERRORS=$(echo "$BUILD_OUT" | grep -c "error:" 2>/dev/null || true)
BUILD_ERRORS=""
if [ "$ERRORS" -gt 0 ]; then
    BUILD_ERRORS=$(echo "$BUILD_OUT" | grep -A2 "error:" | head -60)
fi

# 6. Git diff since last session
echo "-> Computing changes since last session..."
LAST_SESSION_COMMIT=$(git log --all --oneline --grep="^session\|^agent:\|^chore: session\|make end" --format="%H" -1 2>/dev/null || echo "")
GIT_DIFF_STAT=""
if [ -n "$LAST_SESSION_COMMIT" ]; then
    GIT_DIFF_STAT=$(git diff --stat "$LAST_SESSION_COMMIT"..HEAD 2>/dev/null || echo "(could not compute diff)")
    if [ -z "$GIT_DIFF_STAT" ]; then
        GIT_DIFF_STAT="(no changes since last session commit)"
    fi
else
    GIT_DIFF_STAT="(could not find last session commit)"
fi

# 7. Axiom trace on milestone theorems
echo "-> Checking axiom traces on milestone theorems..."
AXIOM_TRACE=$(python3 -c "
import subprocess, re

# Key milestone theorems and their files
milestones = [
    ('yang_mills_existence_and_mass_gap', 'PhysProof/Targets/YangMillsMassGap.lean'),
    ('free_scalar_has_mass_gap', 'PhysProof/Targets/YangMillsMassGap.lean'),
    ('spectral_theorem', 'PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean'),
    ('stones_theorem', 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean'),
    ('it_from_bit', 'PhysProof/Foundations/ItFromBit/ItFromBit.lean'),
]

results = []
for name, filepath in milestones:
    try:
        # Generate a small Lean file that just prints axioms
        import tempfile, os
        module = filepath.replace('/', '.').replace('.lean', '')
        script = f'import {module}\n#print axioms {name}\n'
        with tempfile.NamedTemporaryFile(mode='w', suffix='.lean', dir='.', delete=False) as tf:
            tf.write(script)
            tf_path = tf.name
        try:
            out = subprocess.run(['lake', 'env', 'lean', tf_path],
                               capture_output=True, text=True, timeout=60)
        finally:
            os.unlink(tf_path)
        combined = out.stdout + out.stderr
        # Extract the axiom list
        axiom_lines = [l.strip() for l in combined.split('\n')
                      if l.strip() and not l.strip().startswith('import')
                      and 'Lean' not in l and 'lake' not in l.lower()]
        # Check for unexpected axioms
        unexpected = [a for a in axiom_lines
                     if a and 'sorryAx' not in a
                     and 'propext' not in a
                     and 'Quot.sound' not in a
                     and 'Classical.choice' not in a
                     and name not in a
                     and 'depends on' not in a.lower()
                     and \"'\" not in a]
        status = 'CLEAN' if not unexpected else f'UNEXPECTED: {unexpected}'
        has_sorry = any('sorryAx' in a for a in axiom_lines)
        results.append(f'- \`{name}\`: {\"sorryAx\" if has_sorry else \"no sorryAx\"} | {status}')
    except Exception as e:
        results.append(f'- \`{name}\`: (check failed: {e})')

print('\n'.join(results))
" 2>/dev/null || echo "(axiom trace check failed)")

# 8. Stats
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

# 9. Top targets
TARGETS=$(python3 scripts/next-target.py --top 3 2>/dev/null || echo "(run sorry-scan first)")

# 10. Hypothesis annotations
echo "-> Fetching Hypothesis annotations (tag: phys)..."
HYPOTHESIS_MD=$(python3 scripts/fetch-hypothesis.py --emit "$SESSION_ID" 2>.hypothesis-errors || echo "")
if [ -s .hypothesis-errors ]; then
    cat .hypothesis-errors | sed 's/^/  /' >&2
fi

# 11. History synthesis (replaces single previous-journal dump)
echo "-> Synthesizing session history..."
HISTORY_SYNTHESIS=$(python3 scripts/synthesize-history.py --recent 5 2>/dev/null || echo "(history synthesis failed)")

# 12. Lean source snapshot (full codebase for context)
echo "-> Capturing Lean source files..."
LEAN_SNAPSHOT=$(python3 -c "
import glob, os
files = sorted(glob.glob('PhysProof/**/*.lean', recursive=True))
total_bytes = 0
parts = []
for f in files:
    try:
        with open(f, encoding='utf-8', errors='replace') as fh:
            content = fh.read()
        total_bytes += len(content)
        rel = f  # already relative
        parts.append(f'### {rel}\n\`\`\`lean\n{content}\n\`\`\`')
    except OSError:
        continue
header = f'## Lean source snapshot ({len(files)} files, {total_bytes // 1024}KB)\n'
print(header)
print('\n'.join(parts))
" 2>/dev/null || echo "(Lean snapshot failed)")

# 13. Write briefing
cat > .session-briefing.md << BRIEF
# Session $SESSION_ID Briefing — $(date '+%Y-%m-%d %H:%M')

## Build status
$([ "$ERRORS" -eq 0 ] && echo "✅ Project compiles" || echo "❌ $ERRORS build errors — FIX THESE FIRST")
$([ -n "$BUILD_ERRORS" ] && echo "" && echo '```' && echo "$BUILD_ERRORS" && echo '```')

## Sorry progress
| Metric | Count |
|--------|-------|
| Open sorry's | $TOTAL |
| Proven (done) | $DONE |
| Ready to attempt | $READY |
| Blocked | $BLOCKED |
| Stuck | $STUCK |

$( [ -n "$SORRY_DB_STALE" ] && echo "$SORRY_DB_STALE" && echo "")
## Vacuous declarations
$VACUOUS_OUT

## Changes since last session
\`\`\`
$GIT_DIFF_STAT
\`\`\`

## Axiom traces (milestone theorems)
$AXIOM_TRACE

## Top proof targets
$TARGETS

## Hypothesis annotations
$HYPOTHESIS_MD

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

$HISTORY_SYNTHESIS

$LEAN_SNAPSHOT

## Your instructions for this session

1. **Read this briefing AND \`EMIT-PROTOCOL.md\`** — you must emit live events during work
2. **Emit session_start with your strategy** (single combined event — do NOT emit a separate strategy event):
   \`./scripts/emit.sh session_start "$SESSION_ID" "Your session strategy here"\`
3. **If build is broken**: fix compilation errors first
4. **Check Hypothesis annotations above** — if any are relevant to the session's proving or tooling work, emit an insight event:
   \`./scripts/emit.sh insight <target> "[hypothesis] <what the annotation contributes>"\`
   Incorporate relevant annotations into your approach (references, strategies, corrections from papers).
5. **Otherwise**: pick the top-ranked ready sorry from the targets above
6. **Work loop**: edit → \`lake build\` (or \`./scripts/lean-oracle.sh Module.Name\`) → emit events → fix → repeat
7. **Emit events**: Use \`./scripts/emit.sh <type> <target> <msg>\` throughout the session. Aim for 15-25 events per session.
   Standard: strategy, attempt, code, error, insight, proved, stuck, build.
   Reasoning (emit 3-5 per session): pivot, discovery, translation, counterexample, dependency, difficulty_revision, axiom_alarm, pattern.
8. **Before ending**, write \`$SESSION_FILE\` using the template in \`JOURNAL/TEMPLATE.md\`.
   Include a \`## Hypothesis annotations\` section listing which annotations were used and how.
   Update \`.sorry-db\` for any sorry you touched:
   \`python3 scripts/update-sorry.py <name> --status done\`
9. **End the session with ONE command**: \`make end MSG="session $SESSION_ID: [what you did]"\`
   This handles: sorry scan → CLAUDE.md update → journal bridge → git commit/push → dashboard sync → SourceHut sync.
   **NEVER manually git commit/push or sync dashboard/SourceHut separately.**
BRIEF

# 14. Journal file is created by Claude at session end (not as an empty skeleton)

# 15. Sync dashboard (sorry-db, sessions, build status)
#     Pass actual build result so dashboard shows correct status (not "unknown")
echo "-> Syncing dashboard..."
if [ "$ERRORS" -eq 0 ]; then
    BUILD_STATUS="clean" SKIP_BUILD=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'
else
    BUILD_STATUS="broken" SKIP_BUILD=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'
fi

# 16. session_start event is emitted by Claude after reading the briefing,
#     combined with the session strategy into a single event.
#     See EMIT-PROTOCOL.md for details.

# 17. Emit usage stats and reset context gauge for new session
#     Context window resets to 0 at session start (Claude hasn't started yet).
#     Usage limits are queried from the API if available.
echo "-> Emitting initial usage stats..."
bash scripts/emit-context.sh 0 1000000 2>/dev/null || true
bash scripts/emit-stats.sh 2>/dev/null || true

echo ""
echo "  Build:    $([ "$ERRORS" -eq 0 ] && echo "✅ Clean" || echo "❌ $ERRORS errors")"
echo "  Sorry's:  $TOTAL open, $DONE done, $READY ready"
echo "  Journal:  $SESSION_FILE"
echo ""
echo "Briefing written to .session-briefing.md"
echo ""
echo "=== Start Claude Code with: ==="
echo ""
echo "  1. Read briefing metadata + session synthesis (~600 lines of .session-briefing.md)"
echo "  2. Run 6-dimension audit (build, vacuous, axioms)"
echo "  3. bash scripts/mark-briefing-ingested.sh"
echo "  4. ./scripts/emit-stats.sh && ./scripts/emit-context.sh <est> 1000000"
echo "  5. bash scripts/mark-stats-emitted.sh"
echo "  6. Read specific target files, then pick targets and launch agents"
echo ""
echo "  Emit progress: ./scripts/emit.sh <type> <target> <message>"
echo "  When done, fill in $SESSION_FILE."
echo ""
