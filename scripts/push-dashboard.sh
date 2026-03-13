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

# Push ALL session journals with full markdown content (single bulk request)
python3 -c "
import json, glob, re, os, subprocess, sys

files = sorted(glob.glob('JOURNAL/session-*.md'))
if not files:
    sys.exit(0)

dash_url = os.environ.get('PHYSPROOF_DASH_URL', '')
sync_key = os.environ.get('PHYSPROOF_SYNC_KEY', '')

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
    proved = len(re.findall(r'done|proved|proven', content, re.IGNORECASE))
    entries.append({
        'session_id': sid,
        'goal': goal,
        'markdown': content,
        'sorrys_proved': proved,
    })

payload = json.dumps({'sessions': entries})
cmd = ['curl', '-s', '-X', 'POST', dash_url + '/api/session',
       '-H', 'Content-Type: application/json',
       '-H', 'X-Sync-Key: ' + sync_key,
       '-d', payload]
r = subprocess.run(cmd, capture_output=True, timeout=30)
print(f'  Pushed {len(entries)} session journals (bulk)')
" 2>/dev/null || echo "  Session journal push skipped"
