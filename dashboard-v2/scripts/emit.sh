#!/bin/bash
# emit.sh -- Push a live activity event to the PhysProof v2 dashboard
#
# Called BY Claude Code DURING sessions to show work in real-time.
# Fire-and-forget: never blocks the caller, silently exits if not configured.
#
# Usage:
#   ./dashboard-v2/scripts/emit.sh sorry_start "spectrum_real" "Beginning proof attempt"
#   ./dashboard-v2/scripts/emit.sh tactic_attempt "spectrum_real" "Trying simp + norm_num"
#   ./dashboard-v2/scripts/emit.sh tactic_fail "spectrum_real" "simp failed: goal not closed"
#   ./dashboard-v2/scripts/emit.sh sorry_resolved "spectrum_real" "47 lines, orthogonal complement approach"
#   ./dashboard-v2/scripts/emit.sh insight "spectrum_real" "Key lemma: Submodule.isClosed_orthogonal"
#   ./dashboard-v2/scripts/emit.sh session_start "015" "Target: spectral measures"
#   ./dashboard-v2/scripts/emit.sh session_end "015" "Proved 3 sorrys"
#   ./dashboard-v2/scripts/emit.sh build_complete "" "8167 jobs, 0 errors, 139 sorry warnings"
#
# Environment:
#   PHYSPROOF_V2_URL   - v2 dashboard URL (e.g. https://gsd.physproof.thisness.us)
#   PHYSPROOF_SYNC_KEY - API auth token for writes
#
# Event types (full taxonomy):
#   Core proof:    sorry_start, tactic_attempt, tactic_fail, sorry_resolved, insight
#   Session:       session_start, session_end, session_narrative, build_start, build_complete
#   Solver:        queue_updated, target_assigned, priority_changed
#
# This script is INDEPENDENT of v1's scripts/emit.sh.

set -uo pipefail

# Find project root relative to script location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# Load env
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs) 2>/dev/null || true
fi

V2_URL="${PHYSPROOF_V2_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

EVENT_TYPE="${1:-}"
TARGET="${2:-}"
MESSAGE="${3:-}"

# Silently exit if not configured -- don't interrupt Claude Code's flow
if [ -z "$V2_URL" ] || [ -z "$SYNC_KEY" ]; then
    exit 0
fi

# Reject non-HTTPS URLs to avoid sending SYNC_KEY in plaintext
case "$V2_URL" in
    https://*) ;;
    *) exit 0 ;;
esac

# Require event type
if [ -z "$EVENT_TYPE" ]; then
    exit 0
fi

# Get git context
GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "")
BRANCH=$(git branch --show-current 2>/dev/null || echo "")

# Build event payload
EMIT_ERR=$(mktemp)
trap "rm -f '$EMIT_ERR'" EXIT
PAYLOAD=$(GIT_HASH="$GIT_HASH" BRANCH="$BRANCH" python3 -c "
import json, sys, os
from datetime import datetime, timezone

event = {
    'type': sys.argv[1],
    'target': sys.argv[2],
    'message': sys.argv[3],
    'timestamp': datetime.now(timezone.utc).isoformat(),
    'git_hash': os.environ.get('GIT_HASH', ''),
    'branch': os.environ.get('BRANCH', ''),
}
print(json.dumps(event))
" "$EVENT_TYPE" "$TARGET" "$MESSAGE" 2>"$EMIT_ERR")

if [ -z "$PAYLOAD" ]; then
    # Log failure for debugging (don't print to stdout)
    if [ -s "$EMIT_ERR" ]; then
        mkdir -p JOURNAL
        echo "[$(date '+%H:%M:%S')] v2_emit_error | $EVENT_TYPE | $(head -1 "$EMIT_ERR")" >> JOURNAL/activity.log
    fi
    rm -f "$EMIT_ERR"
    exit 0
fi
rm -f "$EMIT_ERR"

# Resolve DNS via Cloudflare to avoid local DNS overrides
DASH_HOST=$(echo "$V2_URL" | sed 's|https://||;s|/.*||')
DASH_IP=$(dig +short "$DASH_HOST" @1.1.1.1 2>/dev/null | head -1)
RESOLVE_OPT=""
if [ -n "$DASH_IP" ]; then
    RESOLVE_OPT="--resolve ${DASH_HOST}:443:${DASH_IP}"
fi

# Push to dashboard (fire-and-forget, never block Claude Code)
curl -s $RESOLVE_OPT -X POST "${V2_URL}/api/event" \
    -H "Content-Type: application/json" \
    -H "X-Sync-Key: ${SYNC_KEY}" \
    -d "$PAYLOAD" \
    --max-time 3 \
    > /dev/null 2>&1 &

# Also append to local activity log
mkdir -p JOURNAL
echo "[$(date '+%H:%M:%S')] v2:$EVENT_TYPE | $TARGET | $MESSAGE" >> JOURNAL/activity.log
