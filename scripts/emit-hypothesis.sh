#!/bin/bash
# emit-hypothesis.sh — Emit deferred Hypothesis annotation events to the live dashboard
#
# Called by Claude AFTER session_start has been emitted, so that on the live feed
# the sequence is: session_start → hypothesis annotations → work events.
#
# Reads .hypothesis-pending-emit.json (saved by fetch-hypothesis.py --defer-emit)
# and emits one consolidated [hypothesis] insight event per batch.
#
# Usage:
#   ./scripts/emit-hypothesis.sh SESSION_ID
#
# Example:
#   ./scripts/emit-hypothesis.sh 116

set -uo pipefail

SESSION_ID="${1:-}"
PENDING_FILE=".hypothesis-pending-emit.json"
EMIT_SCRIPT="./scripts/emit.sh"

if [ -z "$SESSION_ID" ]; then
    echo "Usage: ./scripts/emit-hypothesis.sh SESSION_ID" >&2
    exit 1
fi

if [ ! -f "$PENDING_FILE" ]; then
    # No pending annotations — nothing to emit
    exit 0
fi

if [ ! -f "$EMIT_SCRIPT" ]; then
    echo "emit.sh not found" >&2
    exit 1
fi

# Read pending data and emit
COUNT=$(python3 -c "
import json, sys
try:
    with open('$PENDING_FILE') as f:
        data = json.load(f)
    count = data.get('count', 0)
    anns = data.get('annotations', [])
    if count == 0:
        sys.exit(0)

    summaries = []
    for a in anns[:3]:
        c = a.get('comment', '')
        t = a.get('title', '')
        if c:
            summaries.append(c[:120])
        elif t:
            summaries.append(t[:120])

    msg = f'[hypothesis] {count} annotations ingested'
    if summaries:
        preview = '; '.join(summaries)
        if count > 3:
            preview += f' (+{count - 3} more)'
        msg += f': {preview}'

    print(msg[:500])
except Exception as e:
    print(f'Error: {e}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null)

if [ -n "$COUNT" ]; then
    "$EMIT_SCRIPT" insight "$SESSION_ID" "$COUNT"
    echo "Emitted hypothesis annotations for session $SESSION_ID" >&2
fi

# Clean up pending file
rm -f "$PENDING_FILE"
