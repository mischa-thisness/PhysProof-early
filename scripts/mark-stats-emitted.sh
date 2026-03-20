#!/usr/bin/env bash
# Called by Claude after emitting usage stats to the dashboard.
# Creates a flag file that the PreToolUse hook checks before allowing Agent calls.
#
# Usage: bash scripts/mark-stats-emitted.sh
#
# This should ONLY be called after:
# 1. ./scripts/emit-stats.sh (queries API limits)
# 2. ./scripts/emit-context.sh <estimated_used> 1000000 (context gauge)

set -euo pipefail

FLAGFILE=".emit-stats-done"
date -Iseconds > "${FLAGFILE}"
echo "Stats emission confirmed at $(cat ${FLAGFILE})"
