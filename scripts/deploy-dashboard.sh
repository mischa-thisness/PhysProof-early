#!/bin/bash
# deploy-dashboard.sh — Deploy the dashboard worker to Cloudflare
#
# Uses the Cloudflare Global API Key (from 1Password) to deploy to the
# thisness.us zone account where physproof.thisness.us is routed.
#
# Usage: ./scripts/deploy-dashboard.sh
#        make deploy

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKER_FILE="$PROJECT_DIR/dashboard/dist/index.js"

ACCOUNT_ID="0e9177e2217d7e43ef702b28ef906314"
KV_NAMESPACE_ID="3997ceb3dec04d4b87bfbaaa20262a23"
WORKER_NAME="physproof-dash"
CF_EMAIL="cloudflare+mischa@thisness.us"
DOMAIN="physproof.thisness.us"

# Build the dashboard from modules
echo "-> Building dashboard..."
(cd "$PROJECT_DIR/dashboard" && npm run build) || { echo "Error: Dashboard build failed"; exit 1; }

if [ ! -f "$WORKER_FILE" ]; then
    echo "Error: $WORKER_FILE not found"
    exit 1
fi

# Get API key from 1Password
echo "-> Fetching Cloudflare API key from 1Password..."
CF_API_KEY=$(op read "op://OpenClaw/buzlgp6tlch7m26crxckb6kjcq/Global API Key" 2>/dev/null)
if [ -z "$CF_API_KEY" ]; then
    echo "Error: Could not read Cloudflare Global API Key from 1Password."
    echo "  Run: op signin"
    exit 1
fi

# Deploy worker as ES module
echo "-> Deploying $WORKER_NAME to account $ACCOUNT_ID..."

METADATA="{\"main_module\":\"index.js\",\"bindings\":[{\"type\":\"kv_namespace\",\"name\":\"PHYSPROOF\",\"namespace_id\":\"$KV_NAMESPACE_ID\"}]}"

RESPONSE=$(curl -s -w "\n%{http_code}" -X PUT \
    -H "X-Auth-Email: $CF_EMAIL" \
    -H "X-Auth-Key: $CF_API_KEY" \
    -F "metadata=$METADATA;type=application/json" \
    -F "index.js=@$WORKER_FILE;type=application/javascript+module" \
    "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/workers/scripts/$WORKER_NAME")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" = "200" ]; then
    echo "-> Deployed successfully to https://$DOMAIN/"
else
    echo "Error: Deploy failed (HTTP $HTTP_CODE)"
    echo "$BODY" | python3 -c "
import sys, json, re
try:
    data = json.load(sys.stdin)
    for e in data.get('errors', []):
        msg = e.get('message', '')
        # Scrub any auth tokens/keys that might appear in error messages
        msg = re.sub(r'[A-Za-z0-9]{32,}', '[REDACTED]', msg)
        print(f\"  {msg} [{e.get('code')}]\")
except:
    raw = sys.stdin.read()
    raw = re.sub(r'[A-Za-z0-9]{32,}', '[REDACTED]', raw)
    print(raw)
" 2>/dev/null
    exit 1
fi

# Sync CLAUDE.md to KV so dashboard always has latest
if [ -f "$PROJECT_DIR/CLAUDE.md" ]; then
    echo "-> Syncing CLAUDE.md to KV..."
    curl -s -X PUT \
        -H "X-Auth-Email: $CF_EMAIL" \
        -H "X-Auth-Key: $CF_API_KEY" \
        -H "Content-Type: text/plain" \
        --data-binary "@$PROJECT_DIR/CLAUDE.md" \
        "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/storage/kv/namespaces/$KV_NAMESPACE_ID/values/claude-md" > /dev/null 2>&1 \
        && echo "   CLAUDE.md synced" \
        || echo "   Warning: CLAUDE.md sync failed"
fi

# Sync Lean files to KV (bulk write via temp file to avoid shell arg limits)
echo "-> Syncing Lean files to KV..."
LEAN_TMP=$(mktemp)
find "$PROJECT_DIR/PhysProof" -name "*.lean" -type f 2>/dev/null | python3 -c "
import sys, json, base64, os
entries = []
for line in sys.stdin:
    fpath = line.strip()
    if not fpath: continue
    rel = os.path.relpath(fpath, '$PROJECT_DIR')
    try:
        with open(fpath, 'r') as f:
            content = f.read()
        entries.append({'key': 'lean-file:' + rel, 'value': base64.b64encode(content.encode()).decode(), 'base64': True})
    except: pass
print(json.dumps(entries))
" > "$LEAN_TMP" 2>/dev/null

LEAN_COUNT=$(python3 -c "import sys,json; print(len(json.load(open('$LEAN_TMP'))))" 2>/dev/null)
if [ -n "$LEAN_COUNT" ] && [ "$LEAN_COUNT" != "0" ]; then
    curl -s -X PUT \
        -H "X-Auth-Email: $CF_EMAIL" \
        -H "X-Auth-Key: $CF_API_KEY" \
        -H "Content-Type: application/json" \
        --data-binary "@$LEAN_TMP" \
        "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/storage/kv/namespaces/$KV_NAMESPACE_ID/bulk" > /dev/null 2>&1 \
        && echo "   $LEAN_COUNT Lean files synced" \
        || echo "   Warning: Lean file sync failed"
else
    echo "   No Lean files found"
fi
rm -f "$LEAN_TMP"

# Generate and sync blueprints (via temp file to avoid shell arg limits)
echo "-> Generating blueprints..."
BP_TMP=$(mktemp)
python3 "$SCRIPT_DIR/generate-blueprints.py" 2>/dev/null | python3 -c "
import json, sys, base64
bps = json.load(sys.stdin)
entries = []
for path, html in bps.items():
    entries.append({'key': 'blueprint:' + path, 'value': base64.b64encode(html.encode()).decode(), 'base64': True})
print(json.dumps(entries))
" > "$BP_TMP" 2>/dev/null

BP_COUNT=$(python3 -c "import sys,json; print(len(json.load(open('$BP_TMP'))))" 2>/dev/null)
if [ -n "$BP_COUNT" ] && [ "$BP_COUNT" != "0" ]; then
    curl -s -X PUT \
        -H "X-Auth-Email: $CF_EMAIL" \
        -H "X-Auth-Key: $CF_API_KEY" \
        -H "Content-Type: application/json" \
        --data-binary "@$BP_TMP" \
        "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/storage/kv/namespaces/$KV_NAMESPACE_ID/bulk" > /dev/null 2>&1 \
        && echo "   $BP_COUNT blueprints synced" \
        || echo "   Warning: Blueprint sync failed"
else
    echo "   No blueprints generated"
fi
rm -f "$BP_TMP"

# Sync papers (from .papers-db)
echo "-> Syncing papers..."
PAPER_TMP=$(mktemp)
if [ -f ".papers-db" ]; then
    python3 -c "
import json, sys, base64
with open('.papers-db') as f:
    db = json.load(f)
entries = []
for path, data in db.get('files', {}).items():
    paper = data.get('paper', '')
    if paper:
        entries.append({'key': 'paper:' + path, 'value': base64.b64encode(paper.encode()).decode(), 'base64': True})
print(json.dumps(entries))
" > "$PAPER_TMP" 2>/dev/null

    PAPER_COUNT=$(python3 -c "import json; print(len(json.load(open('$PAPER_TMP'))))" 2>/dev/null || echo "0")
    if [ "$PAPER_COUNT" != "0" ] && [ "$PAPER_COUNT" != "" ]; then
        curl -s -X PUT \
            -H "X-Auth-Email: $CF_EMAIL" \
            -H "X-Auth-Key: $CF_API_KEY" \
            -H "Content-Type: application/json" \
            --data-binary "@$PAPER_TMP" \
            "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/storage/kv/namespaces/$KV_NAMESPACE_ID/bulk" > /dev/null 2>&1 \
            && echo "   $PAPER_COUNT papers synced" \
            || echo "   Warning: Paper sync failed"
    else
        echo "   No papers to sync"
    fi
else
    echo "   No .papers-db found (run 'make papers' first)"
fi
rm -f "$PAPER_TMP"

# Verify deployment
echo "-> Verifying..."
sleep 2
TITLE=$(curl -s -H "Cache-Control: no-cache" "https://$DOMAIN/?_v=$(date +%s)" 2>/dev/null | grep -o '<title>[^<]*</title>' | head -1)
echo "   $TITLE"

if echo "$TITLE" | grep -q "Dependency Graph"; then
    echo "-> Dashboard live at https://$DOMAIN/"
else
    echo "Warning: Unexpected title. May need a moment to propagate."
fi

# Always push all session journals after deploy
echo "-> Syncing session journals..."
SKIP_BUILD=1 BUILD_STATUS=clean bash "$SCRIPT_DIR/push-dashboard.sh" 2>/dev/null || echo "   Journal sync skipped"
