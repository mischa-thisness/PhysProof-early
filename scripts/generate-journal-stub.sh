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
# This template MUST match JOURNAL/TEMPLATE.md — all sections, same order, same headers.
# Sections are grouped into three acts + reference appendix:
#   Act 1 (What happened): Goal, Proved, Advanced
#   Act 2 (What it means): Worked, Patterns, Calibration, Literature, Insights, Mass gap
#   Act 3 (What's next): Next + predictions, Open questions
#   Reference: Sorry changes, Audit, Files, Activity log
# ── OTS banner (prepended to journal stub when tracker available) ──
# Banner surfaces OPERATION TRANQUIL STALLMAN state at top of every journal:
# current horizon, day-N-of-M, deliverables-done/total, this session's
# targets, recent OTS completions. Degrades gracefully when tracker absent.
OTS_BANNER=""
if [ -x "$(command -v python3)" ] && [ -f "scripts/ots-status.py" ]; then
    OTS_BANNER=$(python3 scripts/ots-status.py --format=journal-banner 2>/dev/null || echo "")
fi

cat > "$JOURNAL_FILE" << JOURNAL_EOF
${OTS_BANNER}# Session ${PADDED} — ${TODAY}${PARALLEL_SUFFIX}

## Goal
(Edit with the session's actual objective — what you targeted, WHY it matters, your strategy.)

**Outcome:** (N/M targets proved, K false statements found, J restructured.)

## What we proved
${AGENT_WORK}

## What we advanced but didn't complete
(Partial progress with SPECIFIC blockers — not "stuck on X" but "X needs Y which needs Z because...")

## What worked / what didn't
(Approaches that succeeded vs failed. Include rejected alternatives and WHY. What did errors REVEAL about the mathematics?)

## Proof patterns discovered
(Name the pattern, state when it applies, give the key lemma or tactic sequence.)

## Difficulty calibration
(Expected vs actual for each sorry touched. Format: \`name\`: rated X, actually Y — reason.)

## Literature
(Citations for each theorem proved or attempted. Include original source, our proof vs standard, what formalization revealed. Use WebSearch for DOIs/URLs.)

## Formalization insights
(What did formalization reveal? Cover BOTH: (a) what Lean forced us to be more precise about than textbooks — dependent-type constraints, definitional gaps, hidden hypotheses, false generalizations; and (b) what was surprising, counterintuitive, or deeply revealing about this session — why the math is secretly harder/easier/different than it appears.)

## How this connects to the mass gap
(How does today's work pull the thread toward Yang-Mills? Not "this is important" but HOW — through which intermediary theorems, structures, phenomena. Note the "It from Bit" angle when applicable.)

## What should happen next
${NEXT_TARGETS}

### Previous predictions
(How did last session's predictions hold up? Format: \`target\`: predicted X, actual Y — reason.)

### Predictions for next session
(Format: \`target\` (file): DIFFICULTY — approach, lines, key risk.)

## Open questions
(Things you noticed but couldn't resolve. Only include when genuine. Skip if nothing arose.)

---

## Sorry status changes
${SORRY_CHANGES}

## Session audit (23 dimensions)
Run \`make integrity\` for the full automated integrity suite. Copy the summary here.

## Files modified
${LEAN_FILES}

Total: ${LEAN_COUNT} .lean files modified.

## Activity log highlights
${ACTIVITY_HIGHLIGHTS}
JOURNAL_EOF

echo "Generated journal: $JOURNAL_FILE"
echo "  ${AGENT_COUNT} agent merges, ${LEAN_COUNT} .lean files modified"
echo "  Review and edit before running make end."
