#!/bin/bash
# generate-journal-stub.sh — Auto-generate a rich session journal from session artifacts
#
# Called by end-session.sh when no journal was written for the current session.
# Extracts REAL content from git history, sorry-db diffs, activity log, and
# agent commits to produce a journal that tells the session's story.
#
# Usage: bash scripts/generate-journal-stub.sh <session_number>

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

SID_RAW=${1:?Usage: generate-journal-stub.sh <session_number>}
SID=$((10#$SID_RAW))
PADDED=$(printf "%03d" "$SID")
JOURNAL_FILE="JOURNAL/session-${PADDED}.md"
TODAY=$(date +%Y-%m-%d)

if [ -f "$JOURNAL_FILE" ]; then
    echo "Journal already exists: $JOURNAL_FILE"
    exit 0
fi

# Find the commit of the previous session
PREV_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
PREV_COMMIT=""
if [ -n "$PREV_JOURNAL" ]; then
    PREV_COMMIT=$(git log -1 --format="%H" -- "$PREV_JOURNAL" 2>/dev/null || echo "")
fi
PREV_COMMIT=${PREV_COMMIT:-HEAD~20}

# ── Extract agent work from git history ──
AGENT_WORK=$(python3 -c "
import subprocess, re

prev = '$PREV_COMMIT'
commits = subprocess.run(
    ['git', 'log', '--oneline', '--no-merges', f'{prev}..HEAD'],
    capture_output=True, text=True
).stdout.strip().split('\n')

agents = {}
for line in commits:
    if not line.strip():
        continue
    # Match agent commits: 'hash agent: Module — summary'
    m = re.match(r'^[a-f0-9]+ agent:\s*(\S+)\s*[—–-]\s*(.*)', line)
    if m:
        module = m.group(1)
        summary = m.group(2).strip()
        agents.setdefault(module, []).append(summary)

if agents:
    for module, summaries in sorted(agents.items()):
        print(f'### Agent: {module}')
        for s in summaries:
            print(f'- {s}')
        print()
else:
    # No agent commits — extract from regular commits
    for line in commits[:10]:
        if line.strip():
            print(f'- {line.split(\" \", 1)[1] if \" \" in line else line}')
" 2>/dev/null || echo "- (no commits detected)")

# ── Count agents from merge commits ──
AGENT_COUNT=$(git log --oneline "${PREV_COMMIT}..HEAD" 2>/dev/null | grep -c 'Merge branch.*worktree-agent' 2>/dev/null || echo "0")
AGENT_COUNT=${AGENT_COUNT:-0}
PARALLEL_SUFFIX=""
if [ "${AGENT_COUNT}" -gt 0 ] 2>/dev/null; then
    PARALLEL_SUFFIX=" (Parallel: ${AGENT_COUNT} agents)"
fi

# ── Sorry-db diff ──
SORRY_CHANGES=$(python3 -c "
import json

try:
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = db.get('sorrys', [])
    stats = db.get('stats', {})

    # Find recently changed entries (last_attempt today)
    from datetime import date
    today = date.today().isoformat()
    changed = [s for s in sorrys if (s.get('last_attempt') or '').startswith(today)]

    done_today = [s for s in changed if s.get('status') == 'done']
    if done_today:
        for s in done_today:
            print(f\"- \\\`{s['decl_name']}\\\`: open → **done**\")
    else:
        print(f\"Scanner: {stats.get('total', '?')} open, {stats.get('done', '?')} done\")
        print('(no sorrys changed status today)')
except Exception as e:
    print(f'(sorry-db read failed: {e})')
" 2>/dev/null || echo "- (sorry-db not available)")

# ── Activity log highlights for this session ──
ACTIVITY_HIGHLIGHTS=$(python3 -c "
import re

HIGHLIGHT_TYPES = {'proved', 'stuck', 'milestone', 'discovery', 'pivot',
                   'counterexample', 'pattern', 'axiom_alarm', 'insight'}

# Read the last ~200 non-sysmetrics lines
highlights = []
with open('JOURNAL/activity.log') as f:
    for line in f:
        m = re.match(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)', line)
        if not m:
            continue
        ts, etype, target, msg = m.groups()
        if etype in HIGHLIGHT_TYPES:
            highlights.append((ts, etype, target.strip(), msg.strip()))

# Show last 15 highlights
for ts, etype, target, msg in highlights[-15:]:
    label = etype.replace('_', ' ')
    t = f' **{target}**:' if target else ''
    print(f'- [{ts}] {label}{t} {msg[:150]}')

if not highlights:
    print('(no highlight events in activity log)')
" 2>/dev/null || echo "- (activity log not available)")

# ── Modified .lean files with line counts ──
LEAN_FILES=$(git diff --stat "${PREV_COMMIT}..HEAD" -- 'PhysProof/' 2>/dev/null | grep '\.lean' | sed 's/^/- /' || echo "- (none detected)")
LEAN_COUNT=$(git diff --name-only "${PREV_COMMIT}..HEAD" -- 'PhysProof/*.lean' 2>/dev/null | wc -l | tr -d ' ' || echo "0")

# ── Top targets for next session ──
NEXT_TARGETS=$(python3 scripts/next-target.py --top 3 2>/dev/null | grep '^ ' | head -6 || echo "1. Check make targets for current priorities")

# ── Generate the journal ──
cat > "$JOURNAL_FILE" << JOURNAL_EOF
# Session ${PADDED} — ${TODAY}${PARALLEL_SUFFIX}

## Goal
(Auto-generated from session artifacts. Edit with the session's actual objective.)

## What we proved
${AGENT_WORK}

## What we advanced but didn't complete
(Review agent transcripts and git diff for partial progress.)

## Session audit (13 dimensions)
Run \`make integrity\` for the full automated integrity suite.

## Sorry status changes
${SORRY_CHANGES}

## What should happen next
${NEXT_TARGETS}

## What worked / what didn't
(Review agent transcripts for successful vs failed approaches.)

## Proof patterns discovered
(Extract reusable patterns from successful proofs above.)

## Difficulty calibration
(Compare expected difficulty ratings in .sorry-db against actual effort.)

## Files modified
${LEAN_FILES}

Total: ${LEAN_COUNT} .lean files modified.

## Activity log highlights
${ACTIVITY_HIGHLIGHTS}

## How this connects to the mass gap
(Every proof builds toward the Yang-Mills theorem. Connect today's work to the critical path.)
JOURNAL_EOF

echo "Generated journal: $JOURNAL_FILE"
echo "  ${AGENT_COUNT} agent merges, ${LEAN_COUNT} .lean files modified"
echo "  Review and edit before running make end."
