#!/bin/bash
# deploy-dashboard.sh — Deploy the dashboard worker to Cloudflare
#
# Uses the Cloudflare Global API Key (from 1Password) to deploy to the
# thisness.us zone account where physproof.thisness.us is routed.
# API key is passed via temp file (not CLI args) to avoid exposure in `ps aux`.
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

# ── Build ──
echo "-> Building dashboard..."
(cd "$PROJECT_DIR/dashboard" && npm run build)

if [ ! -f "$WORKER_FILE" ]; then
    echo "  Build failed: $WORKER_FILE not found"
    exit 1
fi

# ── Pre-deploy smoke test ──
# Starts wrangler dev, verifies the Worker starts and serves valid HTML.
# This catches JS syntax errors, import failures, and startup crashes
# BEFORE pushing to production.
#
# NOTE: Local wrangler dev uses a local KV SQLite cache. The response
# may differ from production (cached papers page vs SPA). We test:
#   1. Worker starts and responds (catches import/syntax/bundling errors)
#   2. Response is valid HTML (catches blank pages and crashes)
#   3. No JS error markers in response (catches runtime exceptions)
echo "-> Pre-deploy smoke test..."

SMOKE_PORT=8788
cd "$PROJECT_DIR/dashboard"
npx wrangler dev --port "$SMOKE_PORT" 2>/dev/null &
SMOKE_WRANGLER_PID=$!
cd "$PROJECT_DIR"

# Wait for server (max 30s)
SMOKE_READY=false
for i in $(seq 1 60); do
    if curl -sf "http://localhost:$SMOKE_PORT/" >/dev/null 2>&1; then
        SMOKE_READY=true
        break
    fi
    sleep 0.5
done

SMOKE_OK=true

if [ "$SMOKE_READY" = false ]; then
    echo "  ❌ FAIL: Worker did not start within 30s"
    SMOKE_OK=false
else
    SMOKE_HTML=$(curl -sf "http://localhost:$SMOKE_PORT/" 2>/dev/null || echo "")
    SMOKE_LEN=${#SMOKE_HTML}

    # Must return substantial HTML
    if [ "$SMOKE_LEN" -lt 1000 ]; then
        echo "  ❌ FAIL: Worker returned too little content ($SMOKE_LEN bytes)"
        SMOKE_OK=false
    fi

    # Must have DOCTYPE and title
    if ! echo "$SMOKE_HTML" | grep -qi "<!DOCTYPE html>"; then
        echo "  ❌ FAIL: Response missing <!DOCTYPE html>"
        SMOKE_OK=false
    fi
    if ! echo "$SMOKE_HTML" | grep -qi "<title>"; then
        echo "  ❌ FAIL: Response missing <title> tag"
        SMOKE_OK=false
    fi

    # No JS runtime errors in HTML response
    if echo "$SMOKE_HTML" | grep -qi "internal server error\|worker threw exception\|ReferenceError\|SyntaxError\|TypeError.*undefined"; then
        echo "  ❌ FAIL: Worker returned an error response"
        SMOKE_OK=false
    fi
fi

# Tear down
kill "$SMOKE_WRANGLER_PID" 2>/dev/null
wait "$SMOKE_WRANGLER_PID" 2>/dev/null

if [ "$SMOKE_OK" = true ]; then
    echo "  ✅ Pre-deploy smoke test passed (Worker started, ${SMOKE_LEN:-0}B HTML, no errors)"
else
    echo "  ❌ Pre-deploy smoke test FAILED — aborting deploy"
    echo "  Fix the issue, then re-run: make deploy"
    exit 1
fi

# ── Get API key from 1Password ──
echo "-> Fetching Cloudflare API key from 1Password..."
CF_API_KEY=$(op item get buzlgp6tlch7m26crxckb6kjcq --fields label="Global API Key" --reveal 2>/dev/null || echo "")
if [ -z "$CF_API_KEY" ]; then
    echo "  Could not read Cloudflare API key from 1Password."
    echo "   Run: op signin"
    exit 1
fi

# ── Deploy worker ──
echo "-> Deploying $WORKER_NAME to account $ACCOUNT_ID..."

# Write auth headers to temp file to avoid exposing API key in ps aux
CF_HEADERS_FILE=$(mktemp /tmp/cf-headers-XXXXXX)
trap 'rm -f "$CF_HEADERS_FILE"' EXIT
chmod 600 "$CF_HEADERS_FILE"
printf 'X-Auth-Email: %s\nX-Auth-Key: %s\n' "$CF_EMAIL" "$CF_API_KEY" > "$CF_HEADERS_FILE"

DEPLOY_RESPONSE=$(curl -sf -X PUT \
    "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/scripts/${WORKER_NAME}" \
    -H @"$CF_HEADERS_FILE" \
    -F "metadata=@-;type=application/json;filename=metadata.json" <<METADATA \
    -F "script=@${WORKER_FILE};type=application/javascript+module;filename=index.js"
{
  "main_module": "index.js",
  "bindings": [
    {
      "name": "PHYSPROOF",
      "type": "kv_namespace",
      "namespace_id": "${KV_NAMESPACE_ID}"
    }
  ],
  "compatibility_date": "2025-12-01"
}
METADATA
)

if echo "$DEPLOY_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(0 if d.get('success') else 1)" 2>/dev/null; then
    echo "-> Deployed successfully to https://${DOMAIN}/"
else
    echo "  Deploy failed:"
    echo "$DEPLOY_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(json.dumps(d.get('errors',[]),indent=2))" 2>/dev/null || echo "$DEPLOY_RESPONSE"
    exit 1
fi

# ── Sync supporting data to KV ──

kv_put_file() {
    local key="$1"
    local file="$2"
    curl -sf -X PUT \
        "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${key}" \
        -H @"$CF_HEADERS_FILE" \
        -H "Content-Type: application/octet-stream" \
        --data-binary "@${file}" >/dev/null 2>&1
}

# Sync CLAUDE.md
echo "-> Syncing CLAUDE.md to KV..."
if [ -f "$PROJECT_DIR/CLAUDE.md" ]; then
    kv_put_file "claude-md" "$PROJECT_DIR/CLAUDE.md"
    echo "   CLAUDE.md synced"
fi

# Sync Lean files
echo "-> Syncing Lean files to KV..."
LEAN_COUNT=$(find "$PROJECT_DIR/PhysProof" -name '*.lean' -type f | wc -l)
find "$PROJECT_DIR/PhysProof" -name "*.lean" -type f | while read -r f; do
    rel="${f#$PROJECT_DIR/}"
    key="lean:${rel}"
    kv_put_file "$key" "$f"
done
echo "   $LEAN_COUNT Lean files synced"

# Generate and sync blueprints
echo "-> Generating blueprints..."
if [ -f "$PROJECT_DIR/scripts/generate-blueprints.py" ]; then
    CF_API_KEY="$CF_API_KEY" python3 "$PROJECT_DIR/scripts/generate-blueprints.py" --kv-sync \
        --account-id "$ACCOUNT_ID" \
        --namespace-id "$KV_NAMESPACE_ID" \
        --email "$CF_EMAIL" 2>/dev/null && echo "   $(echo $LEAN_COUNT) blueprints synced" || echo "   (blueprint sync failed)"
fi

# Sync papers
echo "-> Syncing papers..."
if [ -f "$PROJECT_DIR/scripts/sync-papers.py" ]; then
    CF_API_KEY="$CF_API_KEY" python3 "$PROJECT_DIR/scripts/sync-papers.py" --kv-sync \
        --account-id "$ACCOUNT_ID" \
        --namespace-id "$KV_NAMESPACE_ID" \
        --email "$CF_EMAIL" 2>/dev/null && echo "   Papers synced" || echo "   (paper sync failed)"
fi

# Post-deploy verification
echo "-> Post-deploy verification..."
PROD_HTML=$(curl -sf "https://${DOMAIN}/" 2>/dev/null || echo "")
PROD_LEN=${#PROD_HTML}
PROD_TITLE=$(echo "$PROD_HTML" | grep -o '<title>[^<]*</title>' || echo "no title")
PROD_OK=true

if [ "$PROD_LEN" -lt 1000 ]; then
    echo "  ⚠ WARNING: Production response is small ($PROD_LEN bytes)"
    PROD_OK=false
fi
for marker in "app-shell" "id=\"header\"" "id=\"content\""; do
    if ! echo "$PROD_HTML" | grep -q "$marker"; then
        echo "  ⚠ WARNING: Production missing '$marker'"
        PROD_OK=false
    fi
done

if [ "$PROD_OK" = true ]; then
    echo "  ✅ Production verified ($PROD_LEN bytes, $PROD_TITLE)"
else
    echo "  ⚠ Post-deploy issues detected — check https://${DOMAIN}/ manually"
fi
echo "-> Dashboard live at https://${DOMAIN}/"

# Sync sorry-db + audit data
echo "-> Syncing to dashboard..."
SKIP_BUILD=1 bash "$PROJECT_DIR/scripts/push-dashboard.sh" 2>&1 || echo "   (push-dashboard failed)"
