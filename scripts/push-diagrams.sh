#!/usr/bin/env bash
# push-diagrams.sh — Upload SVG diagrams to Cloudflare KV for dashboard /learn view
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
DIAGRAM_DIR="$PROJECT_DIR/docs/diagrams"

# Load env
if [ -f "$PROJECT_DIR/.env" ]; then
  source "$PROJECT_DIR/.env"
fi

SYNC_KEY="${PHYSPROOF_SYNC_KEY:-$(op read 'op://Dev/PhysProof Dashboard/SYNC_KEY' 2>/dev/null || echo '')}"
DASHBOARD_URL="${PHYSPROOF_DASH_URL:-https://physproof.thisness.us}"

if [ ! -d "$DIAGRAM_DIR" ]; then
  echo "No diagrams directory at $DIAGRAM_DIR — skipping."
  exit 0
fi

if [ -z "$SYNC_KEY" ]; then
  echo "ERROR: SYNC_KEY not available"
  exit 1
fi

echo "Uploading diagrams to $DASHBOARD_URL..."

# Upload diagrams in batches of 3 to avoid arg length limits
BATCH="[]"
COUNT=0
TOTAL=0

upload_batch() {
  if [ "$BATCH" = "[]" ]; then return; fi
  local STATUS
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -X POST "$DASHBOARD_URL/api/diagrams" \
    -H "Content-Type: application/json" \
    -H "X-Sync-Key: $SYNC_KEY" \
    --data-raw "{\"diagrams\":$BATCH}")
  if [ "$STATUS" = "200" ]; then
    echo "  batch ok ($COUNT files)"
  else
    echo "  batch FAILED (status $STATUS)"
  fi
  BATCH="[]"
  COUNT=0
}

for svg_file in "$DIAGRAM_DIR"/*.svg; do
  [ -f "$svg_file" ] || continue
  name=$(basename "$svg_file" .svg)

  # JSON-encode the SVG content via python
  encoded=$(python3 -c "
import json
with open('$svg_file', 'r') as f:
    print(json.dumps(f.read()))
")

  # Append to batch
  if [ "$BATCH" = "[]" ]; then
    BATCH="[{\"name\":\"$name\",\"content\":$encoded}"
  else
    BATCH="$BATCH,{\"name\":\"$name\",\"content\":$encoded}"
  fi
  COUNT=$((COUNT + 1))
  TOTAL=$((TOTAL + 1))

  # Upload every 3 files
  if [ "$COUNT" -ge 3 ]; then
    BATCH="$BATCH]"
    upload_batch
  fi
done

# Upload remaining
if [ "$COUNT" -gt 0 ]; then
  BATCH="$BATCH]"
  upload_batch
fi

echo "✓ Uploaded $TOTAL diagrams to $DASHBOARD_URL/learn"
