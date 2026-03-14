#!/bin/bash
# session-end-full.sh — Complete session end: scan, sync, commit, push, dashboard
#
# This is the SINGLE script that should run at the end of every session.
# It unifies all session-end actions into one pipeline:
#   1. Sorry scan → updates .sorry-db (graph node details)
#   2. Update CLAUDE.md dynamic section (next priority, sorry stats)
#   3. Bridge .claude/sessions/ → JOURNAL/ (if needed)
#   4. Git commit + push
#   5. Dashboard sync: sorry-db + sessions + state (all views)
#
# Usage: ./scripts/session-end-full.sh "session 009: prove spectrum_real"
#        ./scripts/session-end-full.sh  (uses default message)

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

MSG=${1:-"session update"}

echo "╔══════════════════════════════════════════╗"
echo "║   Session End — Full Pipeline            ║"
echo "╚══════════════════════════════════════════╝"

# 1. Sorry scan
echo "→ [1/5] Scanning sorry's..."
BEFORE_DONE=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        print(json.load(f).get('stats',{}).get('done', 0))
except: print(0)
" 2>/dev/null || echo 0)

bash scripts/sorry-scan.sh 2>/dev/null || echo "  (scan failed)"

AFTER=$(python3 -c "
import json
with open('.sorry-db') as f:
    s = json.load(f).get('stats', {})
print(f\"{s.get('total',0)}|{s.get('done',0)}|{s.get('ready',0)}\")
" 2>/dev/null || echo "?|?|?")
IFS='|' read -r TOTAL DONE READY <<< "$AFTER"
echo "  Sorry: $TOTAL open, $DONE done, $READY ready"

# 2. Update CLAUDE.md
echo "→ [2/5] Updating CLAUDE.md..."
bash scripts/update-claude-context.sh 2>/dev/null || echo "  (update failed)"

# 3. Bridge .claude/sessions/ → JOURNAL/ and validate
echo "→ [3/5] Bridging session journals..."
python3 -c "
import glob, re, os

journal_files = sorted(glob.glob('JOURNAL/session-*.md'))
existing_ids = set()
for f in journal_files:
    m = re.search(r'session-(\d+)', f)
    if m: existing_ids.add(int(m.group(1)))

claude_sessions = sorted(glob.glob('.claude/sessions/2026-*.md'))
bridged = 0

def extract_section(content, heading):
    \"\"\"Extract content under a ## heading, stopping at next ## or end.\"\"\"
    pattern = r'^## ' + re.escape(heading) + r'\s*\n(.+?)(?=\n## |\Z)'
    m = re.search(pattern, content, re.MULTILINE | re.DOTALL)
    return m.group(1).strip() if m else ''

for path in claude_sessions:
    with open(path) as f:
        content = f.read()
    if len(content) < 500: continue
    m = re.search(r'Session\s+(\d+)', content)
    if not m: continue
    sid = int(m.group(1))
    if sid in existing_ids: continue
    journal_path = f'JOURNAL/session-{sid:03d}.md'
    if not os.path.exists(journal_path):
        date_m = re.search(r'(\d{4}-\d{2}-\d{2})', os.path.basename(path))
        date = date_m.group(1) if date_m else ''

        # Extract all sections from .claude/sessions/ format
        goal = extract_section(content, 'Goal') or extract_section(content, 'Goals')
        if not goal: goal = f'Session {sid}'
        else: goal = goal.split('\n')[0]

        progress = extract_section(content, 'Progress')
        files = extract_section(content, 'Files modified') or extract_section(content, 'Files changed')
        advanced = extract_section(content, 'What I advanced') or extract_section(content, 'In progress')
        worked = extract_section(content, 'What worked')
        learned = extract_section(content, 'What I learned') or extract_section(content, 'Lessons')
        sorry = extract_section(content, 'Sorry status')
        next_s = extract_section(content, 'Next session')
        feedback = extract_section(content, 'Feedback') or extract_section(content, 'Changes to CLAUDE')

        with open(journal_path, 'w') as out:
            out.write(f'# Session {sid:03d} — {date}\n\n')
            out.write(f'## Goal\n{goal}\n\n')
            out.write(f'## What I proved\n')
            if progress: out.write(f'{progress}\n\n')
            else: out.write('\n')
            if advanced:
                out.write(f'## What I advanced but didn\'t complete\n{advanced}\n\n')
            if files:
                out.write(f'## Files modified\n{files}\n\n')
            if sorry:
                out.write(f'## Sorry status changes\n{sorry}\n\n')
            if worked:
                out.write(f'## What worked / what didn\'t\n{worked}\n\n')
            if learned:
                out.write(f'## What I learned\n{learned}\n\n')
            if next_s:
                out.write(f'## Next session should\n{next_s}\n\n')
            if feedback:
                out.write(f'## Feedback / changes to CLAUDE.md\n{feedback}\n\n')
        print(f'  Bridged session {sid:03d}')
        bridged += 1
if bridged == 0: print('  All sessions already in JOURNAL/')
" 2>/dev/null || true

LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$LATEST_JOURNAL" ]; then
    echo "  Latest: $LATEST_JOURNAL ($(wc -c < "$LATEST_JOURNAL" | tr -d ' ') bytes)"
fi

# 4. Git commit + push
echo "→ [4/5] Committing..."
git add -A 2>/dev/null || true
git commit -m "$MSG" 2>/dev/null && echo "  Committed" || echo "  (nothing to commit)"
echo "→ Pushing..."
git push origin main 2>/dev/null && echo "  Pushed" || echo "  (push failed or no remote)"

# 5. Dashboard sync (sorry-db + sessions + state → all dashboard views)
echo "→ [5/5] Syncing dashboard..."
SKIP_BUILD=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'

# Summary
NEW_PROOFS=$((DONE - BEFORE_DONE))
echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   Session Complete                       ║"
echo "╠══════════════════════════════════════════╣"
echo "║   Sorry:  $TOTAL open"
if [ "$NEW_PROOFS" -gt 0 ]; then
echo "║   Proved: $NEW_PROOFS new this session"
fi
echo "║   Ready:  $READY targets for next session"
echo "╚══════════════════════════════════════════╝"
