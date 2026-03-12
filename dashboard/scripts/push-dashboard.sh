#!/bin/bash
# push-dashboard.sh — Push current state to the Cloudflare dashboard
#
# Usage: ./scripts/push-dashboard.sh
# Called automatically by end-session.sh, or run manually.
#
# Requires:
#   PHYSPROOF_DASH_URL  — your worker URL (e.g. https://physproof-dash.you.workers.dev)
#   PHYSPROOF_SYNC_KEY  — the sync key you set with `wrangler secret put SYNC_KEY`
#
# Set these in your shell profile (~/.bashrc or ~/.zshrc):
#   export PHYSPROOF_DASH_URL="https://physproof-dash.your-subdomain.workers.dev"
#   export PHYSPROOF_SYNC_KEY="your-secret-key-here"
#
# Or create a .env file in the project root (git-ignored):
#   PHYSPROOF_DASH_URL=https://physproof-dash.your-subdomain.workers.dev
#   PHYSPROOF_SYNC_KEY=your-secret-key-here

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

# Gather state
SORRY_DB="{}"
if [ -f .sorry-db ]; then
    SORRY_DB=$(cat .sorry-db)
fi

BUILD_STATUS="unknown"
if lake build 2>&1 | grep -q "error:"; then
    BUILD_STATUS="broken"
else
    BUILD_STATUS="clean"
fi

GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

LESSONS=""
if [ -f JOURNAL/lessons-learned.md ]; then
    LESSONS=$(cat JOURNAL/lessons-learned.md | head -100)
fi

# Build payload
PAYLOAD=$(python3 -c "
import json, sys
sorry_db = json.loads('''$SORRY_DB''') if '''$SORRY_DB''' != '{}' else {'stats':{}, 'sorrys':[]}
payload = {
    'sorry_db': sorry_db,
    'build_status': '$BUILD_STATUS',
    'git_hash': '$GIT_HASH',
    'lessons': '''$LESSONS'''[:2000],
}
print(json.dumps(payload))
" 2>/dev/null)

if [ -z "$PAYLOAD" ]; then
    echo "  Failed to build payload. Skipping."
    exit 1
fi

# Push to worker
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "${DASH_URL}/api/sync" \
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

# Also push session summary if there's a recent journal
LATEST_SESSION=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$LATEST_SESSION" ]; then
    SESSION_ID=$(echo "$LATEST_SESSION" | grep -oP '\d+' | tail -1)
    GOAL=$(grep -A1 "^## Goal" "$LATEST_SESSION" 2>/dev/null | tail -1 | head -c 200 || echo "")
    SUMMARY=$(grep -A1 "^## What I" "$LATEST_SESSION" 2>/dev/null | tail -1 | head -c 200 || echo "")

    # Count new proofs this session
    PROVED=$(grep -c "done\|proved\|proven" "$LATEST_SESSION" 2>/dev/null || echo 0)

    SESSION_PAYLOAD=$(python3 -c "
import json
print(json.dumps({
    'session_id': '$SESSION_ID',
    'goal': '''$GOAL'''[:200],
    'summary': '''$SUMMARY'''[:200],
    'sorrys_proved': int('$PROVED'),
}))
" 2>/dev/null || echo "")

    if [ -n "$SESSION_PAYLOAD" ]; then
        curl -s -X POST "${DASH_URL}/api/session" \
            -H "Content-Type: application/json" \
            -H "X-Sync-Key: ${SYNC_KEY}" \
            -d "$SESSION_PAYLOAD" > /dev/null 2>&1 || true
    fi
fi
