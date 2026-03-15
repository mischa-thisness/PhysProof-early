#!/bin/bash
# seed.sh -- Seed the v2 dashboard KV with current sorry-db data
#
# Runs the scanner to produce the full sorry/edge/proof dataset,
# then POSTs it to the v2 API. Use this on first deploy or whenever
# you want to reset the dashboard to the current Lean source state.
#
# Usage:
#   ./dashboard-v2/scripts/seed.sh
#
# Environment:
#   PHYSPROOF_V2_URL   - v2 dashboard URL (required)
#   PHYSPROOF_SYNC_KEY - API auth token for writes (required)

set -euo pipefail

# Find project root relative to script location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# Load env
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs) 2>/dev/null || true
fi

V2_URL="${PHYSPROOF_V2_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

# Require both to be set
if [ -z "$V2_URL" ]; then
    echo "ERROR: PHYSPROOF_V2_URL not set. Add it to .env or export it." >&2
    exit 1
fi
if [ -z "$SYNC_KEY" ]; then
    echo "ERROR: PHYSPROOF_SYNC_KEY not set. Add it to .env or export it." >&2
    exit 1
fi

# Reject non-HTTPS
case "$V2_URL" in
    https://*) ;;
    *)
        echo "ERROR: PHYSPROOF_V2_URL must be HTTPS (got: $V2_URL)" >&2
        exit 1
        ;;
esac

echo "Running v2 sorry scanner..."

# Run scanner (suppress its stderr summary, capture JSON from stdout)
SCAN_OUTPUT=$(bash "$SCRIPT_DIR/scan.sh" 2>/dev/null)

if [ -z "$SCAN_OUTPUT" ]; then
    echo "ERROR: Scanner produced no output" >&2
    exit 1
fi

# Extract counts for display
SORRY_COUNT=$(echo "$SCAN_OUTPUT" | python3 -c "import sys,json; print(len(json.load(sys.stdin)['sorry_db']['sorrys']))")
EDGE_COUNT=$(echo "$SCAN_OUTPUT" | python3 -c "import sys,json; print(len(json.load(sys.stdin)['sorry_db']['edges']))")
PROOF_COUNT=$(echo "$SCAN_OUTPUT" | python3 -c "import sys,json; print(len(json.load(sys.stdin)['sorry_db']['proofs']))")

echo "Scanner output: ${SORRY_COUNT} sorrys, ${EDGE_COUNT} edges, ${PROOF_COUNT} proofs"

# Resolve DNS via Cloudflare
DASH_HOST=$(echo "$V2_URL" | sed 's|https://||;s|/.*||')
DASH_IP=$(dig +short "$DASH_HOST" @1.1.1.1 2>/dev/null | head -1)
RESOLVE_OPT=""
if [ -n "$DASH_IP" ]; then
    RESOLVE_OPT="--resolve ${DASH_HOST}:443:${DASH_IP}"
fi

# POST scanner output to v2 API
echo "Posting to ${V2_URL}/api/state..."
HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' $RESOLVE_OPT -X POST "${V2_URL}/api/state" \
    -H "Content-Type: application/json" \
    -H "X-Sync-Key: ${SYNC_KEY}" \
    -d "$SCAN_OUTPUT" \
    --max-time 15)

if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
    echo "KV seeded successfully (HTTP ${HTTP_CODE})"
else
    echo "WARNING: POST returned HTTP ${HTTP_CODE}" >&2
fi

# Emit a session_start event to mark the seeding
bash "$SCRIPT_DIR/emit.sh" session_start "" "Dashboard v2 seeded with current sorry-db state: ${SORRY_COUNT} sorrys, ${EDGE_COUNT} edges" 2>/dev/null || true

echo "KV seeded with ${SORRY_COUNT} sorrys, ${EDGE_COUNT} edges"
