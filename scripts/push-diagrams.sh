#!/usr/bin/env bash
# push-diagrams.sh — Upload SVG diagrams to Cloudflare KV for dashboard /learn view
#
# Exit status: 0 when every batch is accepted or there is no diagrams
# directory; 1 when SYNC_KEY is missing or any batch is refused; curl's own
# exit code when a request cannot complete (7 refused, 28 timed out).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
DIAGRAM_DIR="$PROJECT_DIR/docs/diagrams"

# Read only the keys this script uses from .env, without executing it or
# exporting them (SEC-4, audit 2026-11).
. "$SCRIPT_DIR/_dotenv.sh"
dotenv_load "$PROJECT_DIR/.env" PHYSPROOF_DASH_URL PHYSPROOF_SYNC_KEY PHYSPROOF_CRED_FILE \
  PHYSPROOF_OP_SYNC_KEY_REF

# SYNC_KEY resolution, in order: env / .env, then the unattended credentials
# file, then 1Password. The credentials-file layer (s820) matters because this
# script also runs inside agent worktrees, which carry no .env — it is
# gitignored — and from detached loops with no desktop session.
#
# The `op read` is timeout-bounded for the same reason every `op` call in
# deploy-dashboard.sh is: on a locked vault, with nobody present to answer the
# unlock prompt, it blocks INDEFINITELY rather than failing. This call used to
# be unbounded and was only ever harmless because `.env` short-circuited the
# expansion before `op` could run.
CRED_FILE="${PHYSPROOF_CRED_FILE:-$HOME/.config/physproof/deploy.env}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"
if [ -z "$SYNC_KEY" ] && [ -f "$CRED_FILE" ]; then
  SYNC_KEY=$(grep -m1 -E '^PHYSPROOF_SYNC_KEY=' "$CRED_FILE" 2>/dev/null | cut -d= -f2- || true)
fi
# The 1Password secret reference (op://<vault>/<item>/<field>) is per machine:
# set PHYSPROOF_OP_SYNC_KEY_REF in .env or the shell. The repository carries
# no vault or item name (SEC-21, audit 2026-11); unset, this layer is skipped.
if [ -z "$SYNC_KEY" ] && [ -n "${PHYSPROOF_OP_SYNC_KEY_REF:-}" ] && command -v op >/dev/null 2>&1; then
  SYNC_KEY=$(timeout -s KILL 20 op read "$PHYSPROOF_OP_SYNC_KEY_REF" 2>/dev/null || echo '')
fi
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
FAILED=0

upload_batch() {
  if [ "$BATCH" = "[]" ]; then return; fi
  local STATUS
  # The sync key goes via stdin (`-H @-`), never as a literal -H argument: a
  # CLI arg is readable in /proc/*/cmdline (push-dashboard.sh).
  STATUS=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -o /dev/null -w "%{http_code}" \
    --connect-timeout 10 --max-time 60 \
    -X POST "$DASHBOARD_URL/api/diagrams" \
    -H "Content-Type: application/json" \
    -H @- \
    --data-raw "{\"diagrams\":$BATCH}")
  if [ "$STATUS" = "200" ]; then
    echo "  batch ok ($COUNT files)"
  else
    echo "  batch FAILED (status $STATUS)"
    FAILED=$((FAILED + COUNT))
  fi
  BATCH="[]"
  COUNT=0
}

for svg_file in "$DIAGRAM_DIR"/*.svg; do
  [ -f "$svg_file" ] || continue
  name=$(basename "$svg_file" .svg)

  # JSON-encode the whole entry in Python. The path and name go in as argv,
  # never into the Python source or a hand-built JSON string, so a crafted
  # file name cannot break out of either (SEC-19, audit 2026-11).
  entry=$(python3 -c "
import json, sys
with open(sys.argv[1], 'r') as f:
    print(json.dumps({'name': sys.argv[2], 'content': f.read()}))
" "$svg_file" "$name")

  # Append to batch
  if [ "$BATCH" = "[]" ]; then
    BATCH="[$entry"
  else
    BATCH="$BATCH,$entry"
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

if [ "$FAILED" -gt 0 ]; then
  echo "✗ $FAILED of $TOTAL diagrams were not uploaded to $DASHBOARD_URL/learn"
  exit 1
fi
echo "✓ Uploaded $TOTAL diagrams to $DASHBOARD_URL/learn"
