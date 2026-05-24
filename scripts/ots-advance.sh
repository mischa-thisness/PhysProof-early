#!/usr/bin/env bash
# ots-advance.sh — update a deliverable's status atomically.
# Usage: ./scripts/ots-advance.sh <deliverable_id> <new_status> [session]
#
# new_status: in_progress | complete | blocked | cancelled
# session   : session number that did the update (default: current from OTS)

set -uo pipefail
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || cd "$(dirname "$0")/.."

DID="${1:?Usage: ots-advance.sh <deliverable_id> <new_status> [session]}"
NEW_STATUS="${2:?Usage: ots-advance.sh <deliverable_id> <new_status> [session]}"
SESSION="${3:-}"
OTS_JSON=".operation-tranquil-stallman.json"

if ! command -v jq >/dev/null 2>&1; then
    echo "FATAL: jq required" >&2
    exit 2
fi

if [ -z "$SESSION" ]; then
    SESSION=$(jq -r '.current_session // 0' "$OTS_JSON")
fi

case "$NEW_STATUS" in
    in_progress)
        FIELDS="(.deliverables[] | select(.id == \"$DID\") | .status) = \"in_progress\"
            | (.deliverables[] | select(.id == \"$DID\") | .session_started) //= $SESSION"
        ;;
    complete|completed)
        FIELDS="(.deliverables[] | select(.id == \"$DID\") | .status) = \"complete\"
            | (.deliverables[] | select(.id == \"$DID\") | .session_completed) = $SESSION"
        ;;
    blocked)
        FIELDS="(.deliverables[] | select(.id == \"$DID\") | .status) = \"blocked\""
        ;;
    cancelled)
        FIELDS="(.deliverables[] | select(.id == \"$DID\") | .status) = \"cancelled\""
        ;;
    *)
        echo "Unknown status: $NEW_STATUS (expected in_progress|complete|blocked|cancelled)" >&2
        exit 1
        ;;
esac

tmp="${OTS_JSON}.tmp"
jq --argjson SESSION "$SESSION" "$FIELDS
  | .last_updated = \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  | .last_updated_session = $SESSION" \
    "$OTS_JSON" > "$tmp" && mv "$tmp" "$OTS_JSON"

# Recompute horizon pct + deliverable count
for hid in $(jq -r '.horizons | keys[]' "$OTS_JSON"); do
    done_n=$(jq "[.deliverables[] | select(.horizon == \"$hid\") | select(.status == \"complete\" or .status == \"completed\" or .status == \"cancelled\" or .status == \"skipped\")] | length" "$OTS_JSON")
    total_n=$(jq "[.deliverables[] | select(.horizon == \"$hid\")] | length" "$OTS_JSON")
    if [ "$total_n" -gt 0 ]; then
        pct=$(python3 -c "print(round($done_n / $total_n * 100, 1))")
    else
        pct=0
    fi
    tmp2="${OTS_JSON}.tmp"
    jq --arg hid "$hid" --argjson pct "$pct" --argjson done "$done_n" \
        ".horizons[\$hid].pct_complete = \$pct
         | .horizons[\$hid].completed_count = \$done" \
        "$OTS_JSON" > "$tmp2" && mv "$tmp2" "$OTS_JSON"
done

echo "OTS: $DID → $NEW_STATUS (session $SESSION)"
bash scripts/emit.sh ots_advance "$DID" "$NEW_STATUS at s$SESSION" 1 >/dev/null 2>&1 || true
