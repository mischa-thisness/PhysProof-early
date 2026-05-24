#!/usr/bin/env bash
# ots-skip.sh — mark a deliverable as skipped:user.
# Usage: ./scripts/ots-skip.sh <deliverable_id> [reason]

set -uo pipefail
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || cd "$(dirname "$0")/.."

DID="${1:?Usage: ots-skip.sh <deliverable_id> [reason]}"
REASON="${2:-user-skip}"
OTS_JSON=".operation-tranquil-stallman.json"

if ! command -v jq >/dev/null 2>&1; then
    echo "FATAL: jq required" >&2
    exit 2
fi

if ! jq -e ".deliverables[] | select(.id == \"$DID\")" "$OTS_JSON" >/dev/null 2>&1; then
    echo "deliverable '$DID' not found in $OTS_JSON" >&2
    exit 1
fi

tmp="${OTS_JSON}.tmp"
jq "(.deliverables[] | select(.id == \"$DID\") | .status) = \"skipped\"
  | (.deliverables[] | select(.id == \"$DID\") | .blocker) = \"$REASON\"
  | .last_updated = \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"" \
    "$OTS_JSON" > "$tmp" && mv "$tmp" "$OTS_JSON"

echo "Marked $DID as skipped (reason: $REASON)"
bash scripts/emit.sh ots_advance "$DID" "skipped by user: $REASON" 1 >/dev/null 2>&1 || true
