#!/bin/bash
# emit-limits.sh — Emit 5-hour and 7-day usage limits to the live dashboard
#
# Usage:
#   ./scripts/emit-limits.sh <5h_used> <5h_total> <5h_reset_secs> <7d_used> <7d_total> <7d_reset_secs>
#   ./scripts/emit-limits.sh 62000 100000 7200 350000 1000000 432000
#
# The dashboard renders these as progress bars with "resets in Xh Ym" labels.

set -uo pipefail

H5_USED="${1:-0}"
H5_TOTAL="${2:-0}"
H5_RESET="${3:-0}"
D7_USED="${4:-0}"
D7_TOTAL="${5:-0}"
D7_RESET="${6:-0}"

if [ "$H5_TOTAL" -eq 0 ] 2>/dev/null && [ "$D7_TOTAL" -eq 0 ] 2>/dev/null; then
    echo "Usage: $0 <5h_used> <5h_total> <5h_reset_secs> <7d_used> <7d_total> <7d_reset_secs>" >&2
    exit 1
fi

exec "$(dirname "$0")/emit.sh" limits "" "5h:${H5_USED}/${H5_TOTAL}/${H5_RESET},7d:${D7_USED}/${D7_TOTAL}/${D7_RESET}"
