#!/usr/bin/env bash
# DEPRECATED: The .emit-stats-done flag is now auto-created by emit-stats.sh.
# This script is kept for backward compatibility only — it's a no-op passthrough.
#
# Old usage: bash scripts/mark-stats-emitted.sh
# New usage: just run ./scripts/emit-stats.sh (flag is created automatically)

echo "Note: mark-stats-emitted.sh is deprecated. emit-stats.sh now creates .emit-stats-done automatically."

# Still create the flag in case someone calls this directly
date -Iseconds > "$(cd "$(dirname "$0")/.." && pwd)/.emit-stats-done"
