#!/bin/bash
# push-reports.sh — Push research reports to PhysProof dashboard KV
#
# Usage:
#   ./scripts/push-reports.sh                    # Push all reports from docs/reports/
#   ./scripts/push-reports.sh report.json        # Push a single report JSON file
#
# Report JSON format:
# {
#   "id": "abc12345",
#   "title": "Report Title",
#   "uri": "https://...",
#   "user_comment": "Research directive",
#   "created": "2026-03-18T12:00:00",
#   "agents_used": ["literature_search", "citation_graph"],
#   "paper_count": 42,
#   "markdown": "# Full report markdown..."
# }

set -euo pipefail

# Load .env
if [ -f .env ]; then
    set -a
    source .env
    set +a
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    echo "⚠ PHYSPROOF_DASH_URL or PHYSPROOF_SYNC_KEY not set. Skipping."
    exit 0
fi

case "$DASH_URL" in
    https://*) ;;
    *)
        echo "⚠ PHYSPROOF_DASH_URL must use https://. Skipping."
        exit 0
        ;;
esac

# Collect report files
if [ -n "${1:-}" ]; then
    FILES=("$1")
else
    FILES=()
    for f in docs/reports/*.json; do
        [ -f "$f" ] && FILES+=("$f")
    done
fi

if [ ${#FILES[@]} -eq 0 ]; then
    echo "No report JSON files found."
    exit 0
fi

echo "-> Pushing ${#FILES[@]} report(s) to dashboard..."

# Build bulk payload (replace mode: dashboard index will match local docs/reports/)
PAYLOAD=$(python3 -c "
import json, sys

reports = []
for path in sys.argv[1:]:
    try:
        with open(path) as f:
            data = json.load(f)
        # Ensure required fields
        if 'id' in data and 'markdown' in data:
            reports.append(data)
    except Exception as e:
        print(f'  Warning: skipping {path}: {e}', file=sys.stderr)

print(json.dumps({'reports': reports, 'replace': True}))
" "${FILES[@]}")

# Resolve DNS via Cloudflare
DASH_HOST=$(echo "$DASH_URL" | sed 's|https://||;s|/.*||')
DASH_IP=$(dig +short "$DASH_HOST" @1.1.1.1 2>/dev/null | head -1)
RESOLVE_OPT=""
if [ -n "$DASH_IP" ]; then
    RESOLVE_OPT="--resolve ${DASH_HOST}:443:${DASH_IP}"
fi

# Push
RESPONSE=$(curl -s -w "\n%{http_code}" $RESOLVE_OPT -X POST "${DASH_URL}/api/reports" \
    -H "Content-Type: application/json" \
    -H "X-Sync-Key: ${SYNC_KEY}" \
    -d "$PAYLOAD" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✅ Pushed ${#FILES[@]} report(s) to dashboard"
else
    BODY=$(echo "$RESPONSE" | head -1)
    echo "  ❌ Report push failed (HTTP $HTTP_CODE): $BODY"
fi
