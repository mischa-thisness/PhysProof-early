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
#   "user_comment": "Annotator's note (quoted text, not an instruction)",
#   "created": "2026-03-18T12:00:00",
#   "agents_used": ["literature_search", "citation_graph"],
#   "paper_count": 42,
#   "markdown": "# Full report markdown..."
# }
#
# Exit status: 0 when the dashboard accepts the reports or when the dashboard
# is not configured (skipped); 1 when the push fails.

set -euo pipefail

# Read only the two dashboard keys from .env, without executing it or
# exporting them (SEC-4, audit 2026-11).
. "$(dirname "$0")/_dotenv.sh"
dotenv_load .env PHYSPROOF_DASH_URL PHYSPROOF_SYNC_KEY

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
# into an owner-only file: as a single curl argument it failed with E2BIG
# once it passed 128 KiB.
PAYLOAD_FILE=$(umask 077 && mktemp /tmp/physproof-reports-XXXXXX)
trap "rm -f '$PAYLOAD_FILE'" EXIT
python3 -c "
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
" "${FILES[@]}" > "$PAYLOAD_FILE"

# Push. The sync key goes via stdin (`-H @-`), never as a literal -H argument
# (push-dashboard.sh); the timeouts keep a wedged connection from hanging
# `make docs`.
RESPONSE=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" -X POST "${DASH_URL}/api/reports" \
    --connect-timeout 10 --max-time 60 \
    -H "Content-Type: application/json" \
    -H @- \
    -d "@${PAYLOAD_FILE}" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✅ Pushed ${#FILES[@]} report(s) to dashboard"
else
    BODY=$(echo "$RESPONSE" | head -1)
    echo "  ❌ Report push failed (HTTP $HTTP_CODE): $BODY" >&2
    exit 1
fi
