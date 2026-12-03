#!/bin/bash
# push-annotations.sh — Push Hypothesis annotations to the dashboard
#
# Reads .hypothesis-inbox.json and pushes annotations to the dashboard KV store.
# Called automatically by push-dashboard.sh, or run standalone after adding
# relevance analysis.
#
# Usage:
#   ./scripts/push-annotations.sh                    # Push from .hypothesis-inbox.json
#   ./scripts/push-annotations.sh --with-relevance   # Also include relevance from .hypothesis-relevance.json
#
# Exit status: 0 when the dashboard accepts the annotations, or when there is
# nothing to push or no dashboard configured (skipped); 1 when the payload
# cannot be built or the push fails.

set -euo pipefail

# Read only the two dashboard keys from .env, without executing it or
# exporting them (SEC-4, audit 2026-11).
. "$(dirname "$0")/_dotenv.sh"
dotenv_load .env PHYSPROOF_DASH_URL PHYSPROOF_SYNC_KEY

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    echo "PHYSPROOF_DASH_URL or PHYSPROOF_SYNC_KEY not set. Skipping." >&2
    exit 0
fi

case "$DASH_URL" in
    https://*) ;;
    *)
        echo "PHYSPROOF_DASH_URL must use https://. Skipping." >&2
        exit 0
        ;;
esac

INBOX=".hypothesis-inbox.json"
RELEVANCE=".hypothesis-relevance.json"
WITH_RELEVANCE=false

if [[ "${1:-}" == "--with-relevance" ]]; then
    WITH_RELEVANCE=true
fi

if [ ! -f "$INBOX" ]; then
    echo "No .hypothesis-inbox.json found. Nothing to push."
    exit 0
fi


# Build payload
PAYLOAD_FILE=$(umask 077 && mktemp /tmp/physproof-ann-XXXXXX.json)
export PAYLOAD_FILE
trap "rm -f '$PAYLOAD_FILE'" EXIT

WITH_RELEVANCE="$WITH_RELEVANCE" RELEVANCE="$RELEVANCE" python3 -c "
import json, os, hashlib

with open('.hypothesis-inbox.json') as f:
    raw = json.load(f)

# Load relevance data if available
relevance_map = {}
if os.environ.get('WITH_RELEVANCE') == 'true':
    rel_path = os.environ.get('RELEVANCE', '.hypothesis-relevance.json')
    if os.path.isfile(rel_path):
        with open(rel_path) as f:
            rels = json.load(f)
        for r in rels:
            if 'id' in r:
                relevance_map[r['id']] = r.get('relevance', {})

annotations = []
for ann in raw:
    doc = ann.get('document', {})
    titles = doc.get('title', [])
    quote = ''
    for target in ann.get('target', []):
        for sel in target.get('selector', []):
            if sel.get('type') == 'TextQuoteSelector':
                quote = sel.get('exact', '')
                break
    ann_id = ann.get('id', hashlib.md5(ann.get('uri', '').encode()).hexdigest()[:12])
    annotations.append({
        'id': ann_id,
        'uri': ann.get('uri', ''),
        'doc_title': titles[0] if titles else '',
        'quote': quote,
        'comment': ann.get('text', '').strip(),
        'created': ann.get('created', '')[:10],
        'tags': [t for t in ann.get('tags', []) if t not in ('phys', 'phys-ingested')],
        'source_context': ann.get('source_context', {}),
        'relevance': relevance_map.get(ann_id, ann.get('relevance', None)),
        'session_id': '',
    })

with open(os.environ.get('PAYLOAD_FILE', '/dev/null'), 'w') as f:
    json.dump({'annotations': annotations}, f)

print(f'{len(annotations)} annotations prepared')
" 2>/dev/null

if [ ! -s "$PAYLOAD_FILE" ]; then
    echo "Failed to build annotation payload."
    exit 1
fi

# The sync key goes via stdin (`-H @-`), never as a literal -H argument: a CLI
# arg is readable in /proc/*/cmdline (push-dashboard.sh).
RESPONSE=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" -X POST "${DASH_URL}/api/annotations" \
    --connect-timeout 10 --max-time 60 \
    -H "Content-Type: application/json" \
    -H @- \
    -d "@${PAYLOAD_FILE}" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "Annotations synced to dashboard"
else
    BODY=$(echo "$RESPONSE" | head -1)
    echo "Annotation sync failed (HTTP $HTTP_CODE): $BODY" >&2
    exit 1
fi
