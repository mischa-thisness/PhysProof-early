#!/bin/bash
# push-dashboard.sh — Push current state to the PhysProof dashboard
#
# Usage: ./scripts/push-dashboard.sh
# Called automatically by end-session.sh, or run manually.
#
# Requires .env in project root (git-ignored):
#   PHYSPROOF_DASH_URL=https://physproof.thisness.us
#   PHYSPROOF_SYNC_KEY=<sync key>
#
# To deploy code changes to the dashboard itself, use: make deploy

set -euo pipefail

# Load .env if present
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ]; then
    echo "⚠ PHYSPROOF_DASH_URL not set. Skipping dashboard sync."
    echo "  Set it in .env or your shell profile."
    exit 0
fi

if [ -z "$SYNC_KEY" ]; then
    echo "⚠ PHYSPROOF_SYNC_KEY not set. Skipping dashboard sync."
    exit 0
fi

echo "→ Syncing to dashboard..."

# Gather state (skip lake build if SKIP_BUILD is set — used by post-commit hook)
BUILD_STATUS="unknown"
if [ -z "${SKIP_BUILD:-}" ]; then
    if lake build 2>&1 | grep -qE "^error:|: error:"; then
        BUILD_STATUS="broken"
    else
        BUILD_STATUS="clean"
    fi
fi

GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

# Build payload using file I/O to avoid shell quoting issues with large JSON
PAYLOAD=$(python3 -c "
import json, sys, os

sorry_db = {'stats': {}, 'sorrys': []}
if os.path.isfile('.sorry-db'):
    with open('.sorry-db') as f:
        sorry_db = json.load(f)

lessons = ''
if os.path.isfile('JOURNAL/lessons-learned.md'):
    with open('JOURNAL/lessons-learned.md') as f:
        lessons = ''.join(f.readlines()[:100])[:2000]

claude_md = ''
if os.path.isfile('CLAUDE.md'):
    with open('CLAUDE.md') as f:
        claude_md = f.read()[:50000]

payload = {
    'sorry_db': sorry_db,
    'build_status': '$BUILD_STATUS',
    'git_hash': '$GIT_HASH',
    'lessons': lessons,
    'claude_md': claude_md,
}
print(json.dumps(payload))
" 2>/dev/null)

if [ -z "$PAYLOAD" ]; then
    echo "  Failed to build payload. Skipping."
    exit 1
fi

# Resolve DNS via Cloudflare to avoid local DNS overrides
DASH_HOST=$(echo "$DASH_URL" | sed 's|https://||;s|/.*||')
DASH_IP=$(dig +short "$DASH_HOST" @1.1.1.1 2>/dev/null | head -1)
RESOLVE_OPT=""
if [ -n "$DASH_IP" ]; then
    RESOLVE_OPT="--resolve ${DASH_HOST}:443:${DASH_IP}"
fi
export _RESOLVE_OPT="$RESOLVE_OPT"

# Push to worker
RESPONSE=$(curl -s -w "\n%{http_code}" $RESOLVE_OPT -X POST "${DASH_URL}/api/sync" \
    -H "Content-Type: application/json" \
    -H "X-Sync-Key: ${SYNC_KEY}" \
    -d "$PAYLOAD" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | head -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✅ Dashboard synced (${DASH_URL})"
else
    echo "  ❌ Sync failed (HTTP $HTTP_CODE): $BODY"
fi

# Bridge .claude/sessions/ → JOURNAL/ for any sessions with content but no JOURNAL entry
python3 -c "
import glob, re, os

# Find highest existing JOURNAL session number
journal_files = sorted(glob.glob('JOURNAL/session-*.md'))
existing_ids = set()
max_id = 0
for f in journal_files:
    m = re.search(r'session-(\d+)', f)
    if m:
        sid = int(m.group(1))
        existing_ids.add(sid)
        max_id = max(max_id, sid)

# Check .claude/sessions/ for substantive sessions not in JOURNAL
claude_sessions = sorted(glob.glob('.claude/sessions/2026-*.md'))
bridged = 0
for path in claude_sessions:
    with open(path) as f:
        content = f.read()
    # Skip trivial sessions (< 500 bytes or no progress logged)
    if len(content) < 500:
        continue
    # Extract session number from content (e.g., 'Session 009')
    m = re.search(r'Session\s+(\d+)', content)
    if not m:
        continue
    sid = int(m.group(1))
    if sid in existing_ids:
        continue
    # This session has no JOURNAL entry — bridge it
    journal_path = f'JOURNAL/session-{sid:03d}.md'
    if not os.path.exists(journal_path):
        # Convert .claude/sessions/ format to JOURNAL format
        # Extract goal from ## Goals section
        goal_m = re.search(r'^## Goals?\s*\n(.+?)(?=\n##|\Z)', content, re.MULTILINE | re.DOTALL)
        goal = goal_m.group(1).strip().split('\n')[0] if goal_m else 'Session ' + str(sid)
        # Write a JOURNAL entry with the full content
        date_m = re.search(r'(\d{4}-\d{2}-\d{2})', os.path.basename(path))
        date = date_m.group(1) if date_m else ''
        with open(journal_path, 'w') as out:
            out.write(f'# Session {sid:03d} — {date}\n\n')
            out.write(f'## Goal\n{goal}\n\n')
            out.write(f'## Session Log\n\n')
            # Include progress from .claude/sessions/ content
            progress_m = re.search(r'^## Progress\s*\n(.+?)(?=\n## Session End|\Z)', content, re.MULTILINE | re.DOTALL)
            if progress_m:
                out.write(progress_m.group(1).strip() + '\n')
        print(f'  Bridged .claude/sessions/ → JOURNAL/session-{sid:03d}.md')
        bridged += 1

if bridged:
    print(f'  {bridged} new journal(s) bridged from .claude/sessions/')
" 2>/dev/null || true

# Push ALL session journals with full markdown content (single bulk request)
echo "→ Pushing session journals..."
python3 -c "
import json, glob, re, os, subprocess, sys

files = sorted(glob.glob('JOURNAL/session-*.md'))
if not files:
    print('  No session journals found')
    sys.exit(0)

dash_url = os.environ.get('PHYSPROOF_DASH_URL', '')
sync_key = os.environ.get('PHYSPROOF_SYNC_KEY', '')

if not dash_url or not sync_key:
    print('  ⚠ DASH_URL or SYNC_KEY not set, skipping journal push')
    sys.exit(0)

entries = []
for path in files:
    m = re.search(r'session-(\d+)', path)
    if not m:
        continue
    sid = m.group(1)
    with open(path) as f:
        content = f.read()
    goal = ''
    gm = re.search(r'^## Goal\s*\n(.+)', content, re.MULTILINE)
    if gm:
        goal = gm.group(1).strip()[:200]
    # Count sorry status changes: '→ done' or '→ **done**'
    status_section = re.search(r'## Sorry status changes\s*\n(.*?)(?=\n## |\Z)', content, re.DOTALL)
    if status_section:
        proved = len(re.findall(r'(?:\*\*done\*\*|→\s*done\b)', status_section.group(1)))
    else:
        proved = 0
    entries.append({
        'session_id': sid,
        'goal': goal,
        'markdown': content,
        'sorrys_proved': proved,
    })

entries.sort(key=lambda e: e['session_id'])
payload = json.dumps({'sessions': entries})
resolve = os.environ.get('_RESOLVE_OPT', '')
cmd = ['curl', '-s', '-w', '\\n%{http_code}', '-X', 'POST', dash_url + '/api/session',
       '-H', 'Content-Type: application/json',
       '-H', 'X-Sync-Key: ' + sync_key,
       '-d', payload]
try:
    r = subprocess.run(cmd, capture_output=True, timeout=30, text=True)
    lines = r.stdout.strip().split('\\n')
    code = lines[-1] if lines else '?'
    if code == '200':
        print(f'  ✅ Pushed {len(entries)} session journals')
    else:
        print(f'  ❌ Journal push failed (HTTP {code})')
except Exception as e:
    print(f'  ❌ Journal push error: {e}')
" || echo "  Session journal push failed"
