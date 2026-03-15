#!/bin/bash
# deploy.sh -- Deploy the v2 dashboard Worker to Cloudflare
#
# Uses the Cloudflare Global API Key (from 1Password) to deploy via wrangler
# to the thisness.us zone account where gsd.physproof.thisness.us is routed.
#
# Usage: ./scripts/deploy.sh
#        npm run deploy

set -euo pipefail

# Get credentials from 1Password
echo "-> Fetching Cloudflare credentials from 1Password..."
export CLOUDFLARE_API_KEY=$(op read "op://OpenClaw/buzlgp6tlch7m26crxckb6kjcq/Global API Key" 2>/dev/null)
export CLOUDFLARE_EMAIL="cloudflare+mischa@thisness.us"

if [ -z "$CLOUDFLARE_API_KEY" ]; then
    echo "Error: Could not read Cloudflare Global API Key from 1Password."
    echo "  Run: op signin"
    exit 1
fi

cd "$(dirname "$0")/.."

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
    echo "-> Installing dependencies..."
    npm install
fi

# Check if KV namespace exists; if not, create it
WRANGLER_TOML="wrangler.toml"
CURRENT_KV_ID=$(grep 'id = ' "$WRANGLER_TOML" | head -1 | sed 's/.*id = "\(.*\)"/\1/')

if [ "$CURRENT_KV_ID" = "TBD_AFTER_CREATE" ]; then
    echo "-> Creating KV namespace PHYSPROOF_GSD..."
    KV_OUTPUT=$(npx wrangler kv namespace create PHYSPROOF_GSD 2>&1)
    echo "$KV_OUTPUT"

    # Extract the namespace ID from output
    KV_ID=$(echo "$KV_OUTPUT" | grep -oE '[0-9a-f]{32}' | head -1)

    if [ -z "$KV_ID" ]; then
        echo "Error: Could not extract KV namespace ID from wrangler output."
        echo "Please create the namespace manually and update wrangler.toml."
        exit 1
    fi

    echo "-> Updating wrangler.toml with KV namespace ID: $KV_ID"
    sed -i.bak "s/TBD_AFTER_CREATE/$KV_ID/" "$WRANGLER_TOML"
    rm -f "${WRANGLER_TOML}.bak"
fi

# Deploy
echo "-> Deploying physproof-v2..."
npx wrangler deploy

# Set SYNC_KEY secret (idempotent)
PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
if [ -f "$PROJECT_ROOT/.env" ]; then
    SYNC_KEY=$(grep PHYSPROOF_SYNC_KEY "$PROJECT_ROOT/.env" | cut -d= -f2)
    if [ -n "$SYNC_KEY" ]; then
        echo "-> Setting SYNC_KEY secret..."
        echo "$SYNC_KEY" | npx wrangler secret put SYNC_KEY 2>/dev/null || true
    fi
fi

echo ""
echo "-> Deployed successfully!"
echo "   URL: https://gsd.physproof.thisness.us/"
echo "   Worker: physproof-v2"
