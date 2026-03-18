#!/bin/bash
# emit-context.sh — Emit current context window usage to the live dashboard
#
# Usage:
#   ./scripts/emit-context.sh <used> <total>
#   ./scripts/emit-context.sh 120000 1000000
#
# The dashboard renders this as a progress bar in the live feed.

set -uo pipefail

USED="${1:-0}"
TOTAL="${2:-0}"

if [ "$TOTAL" -eq 0 ] 2>/dev/null; then
    echo "Usage: $0 <used_tokens> <total_tokens>" >&2
    exit 1
fi

exec "$(dirname "$0")/emit.sh" context "" "${USED}/${TOTAL}"
