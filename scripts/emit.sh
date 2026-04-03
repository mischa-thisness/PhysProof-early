#!/bin/bash
# emit.sh — Push a live activity event to the PhysProof dashboard
#
# Called BY Claude Code DURING sessions to show work in real-time.
# Add these calls throughout your session workflow.
#
# Usage:
#   ./scripts/emit.sh attempt "spectrum_real" "Trying orthogonal complement approach"
#   ./scripts/emit.sh error "spectrum_real" "Type mismatch: expected Set ℝ, got Set ℂ"
#   ./scripts/emit.sh insight "spectrum_real" "Mathlib's Submodule.isClosed_orthogonal is the key lemma"
#   ./scripts/emit.sh proved "spectrum_real" "47 lines, used bounded transform strategy"
#   ./scripts/emit.sh stuck "spectral_theorem" "Need distribution theory on manifolds first"
#   ./scripts/emit.sh code "spectrum_real" "theorem spectrum_real (T : UnboundedOperator H) ..."
#   ./scripts/emit.sh strategy "spectral_theorem" "Plan: bounded transform B=T(1+T²)^{-1/2}, apply Mathlib bounded spectral thm, lift back"
#   ./scripts/emit.sh milestone "spectral_theorem" "First spectral theorem for unbounded operators in any proof assistant"
#   ./scripts/emit.sh build "clean" "All 47 files compile, 89 sorry's remaining"
#   ./scripts/emit.sh build "broken" "3 errors in UnboundedOperator/Adjoint.lean"
#   ./scripts/emit.sh context "" "120000/1000000"       # Context usage: used/total tokens
#   ./scripts/emit.sh session_start "003" "Target: prove spectrum_real and start spectral measures"
#   ./scripts/emit.sh session_end "003" "Proved spectrum_real, learned orthogonal complement pattern"
#
# Reasoning events (showcase intelligence):
#   ./scripts/emit.sh pivot "spectrum_real" "Bounded transform fails: T isn't densely defined. Switching to Cayley transform which only needs closedness."
#   ./scripts/emit.sh discovery "spectrum_real" "Found Dense.eq_of_inner_left in Mathlib.Analysis.InnerProductSpace.Dual — the missing extensionality lemma"
#   ./scripts/emit.sh translation "gauge_invariance" "Physicist's 'gauge invariance' → ∀ g : GaugeGroup, yangMillsAction (gaugeTransform g A) = yangMillsAction A"
#   ./scripts/emit.sh counterexample "spectrum_compact" "Spectrum of unbounded op is NOT compact — only closed. Must weaken theorem statement."
#   ./scripts/emit.sh dependency "stones_theorem" "Needs spectral theorem → needs spectral measure integral. 3 layers of unsolved prerequisites."
#   ./scripts/emit.sh difficulty_revision "liealgebra_dim" "Marked 'trivial' but needs explicit basis construction for so(n). Revising to 'medium'."
#   ./scripts/emit.sh axiom_alarm "sl2c_to_lorentz" "Sorry'd morphism used in PoincareCover group law — if it doesn't preserve multiplication, group law is inconsistent."
#   ./scripts/emit.sh pattern "adjoint_closed" "Orthogonal complement trick from Adjoint.lean (session 003) applies here — same shape: dense subspace + Riesz + uniqueness."

set -uo pipefail

# Load env — extract only the keys we need (avoid leaking secrets into env)
if [ -f .env ]; then
    PHYSPROOF_DASH_URL="${PHYSPROOF_DASH_URL:-$(grep PHYSPROOF_DASH_URL .env 2>/dev/null | cut -d= -f2-)}"
    PHYSPROOF_SYNC_KEY="${PHYSPROOF_SYNC_KEY:-$(grep PHYSPROOF_SYNC_KEY .env 2>/dev/null | cut -d= -f2-)}"
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

EVENT_TYPE="${1:-note}"
TARGET="${2:-}"
MESSAGE="${3:-}"

# Truncate fields to reasonable lengths (sysmetrics payloads are structured JSON, don't truncate)
MAX_TARGET=120
TARGET="${TARGET:0:$MAX_TARGET}"
if [ "$EVENT_TYPE" != "sysmetrics" ] && [ "$EVENT_TYPE" != "vitals" ]; then
    MAX_MESSAGE=500
    MESSAGE="${MESSAGE:0:$MAX_MESSAGE}"
fi

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    # Silently skip if dashboard not configured — don't interrupt Claude Code's flow
    exit 0
fi

# Reject non-HTTPS URLs to avoid sending SYNC_KEY in plaintext
case "$DASH_URL" in
    https://*) ;;
    *) exit 0 ;;
esac

# Get git context
GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "")
BRANCH=$(git branch --show-current 2>/dev/null || echo "")

# Build event payload
EMIT_ERR=$(mktemp)
trap "rm -f '$EMIT_ERR'" EXIT
PAYLOAD=$(GIT_HASH="$GIT_HASH" BRANCH="$BRANCH" python3 -c "
import json, sys, os
from datetime import datetime

event = {
    'type': sys.argv[1],
    'target': sys.argv[2],
    'message': sys.argv[3],
    'timestamp': datetime.now().isoformat(),
    'git_hash': os.environ.get('GIT_HASH', ''),
    'branch': os.environ.get('BRANCH', ''),
}
print(json.dumps(event))
" "$EVENT_TYPE" "$TARGET" "$MESSAGE" 2>"$EMIT_ERR")

if [ -z "$PAYLOAD" ]; then
    # Log failure for debugging (don't print to stdout — avoid interrupting Claude Code)
    if [ -s "$EMIT_ERR" ]; then
        mkdir -p JOURNAL
        echo "[$(date '+%H:%M:%S')] emit_error | $EVENT_TYPE | $(cat "$EMIT_ERR" | head -1)" >> JOURNAL/activity.log
    fi
    rm -f "$EMIT_ERR"
    exit 0
fi
rm -f "$EMIT_ERR"

# Push to dashboard (fire-and-forget, never block Claude Code)
# Use --header @- to avoid SYNC_KEY appearing in ps aux
printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -X POST "${DASH_URL}/api/event" \
    -H "Content-Type: application/json" \
    -H @- \
    -d "$PAYLOAD" \
    --max-time 5 \
    > /dev/null 2>&1

# Also append to local activity log
mkdir -p JOURNAL
printf '[%s] %s | %s | %s\n' "$(date '+%H:%M:%S')" "$EVENT_TYPE" "$TARGET" "$MESSAGE" >> JOURNAL/activity.log

# Piggyback usage stats refresh (cooldown: 60s, background, never block)
# Skip if this IS a gauge event (context/limits/sysmetrics) to avoid loops
if [ "$EVENT_TYPE" != "context" ] && [ "$EVENT_TYPE" != "limits" ] && [ "$EVENT_TYPE" != "sysmetrics" ] && [ "$EVENT_TYPE" != "vitals" ]; then
    STATS_COOLDOWN_FILE="/tmp/.physproof-stats-cooldown"
    STATS_COOLDOWN=60  # seconds
    NOW=$(date +%s)
    LAST_EMIT=0
    if [ -f "$STATS_COOLDOWN_FILE" ]; then
        LAST_EMIT=$(cat "$STATS_COOLDOWN_FILE" 2>/dev/null || echo 0)
    fi
    if [ $(( NOW - LAST_EMIT )) -ge $STATS_COOLDOWN ]; then
        echo "$NOW" > "$STATS_COOLDOWN_FILE"
        DIR="$(cd "$(dirname "$0")" && pwd)"
        "$DIR/emit-stats.sh" > /dev/null 2>&1 &
    fi
fi
