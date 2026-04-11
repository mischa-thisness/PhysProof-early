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
#
# Audience events (educate/engage viewers):
#   ./scripts/emit.sh struggle "spectral_theorem" "20 min on type unification — Lean wants ↥(Submodule.span ℝ S) but Mathlib gives ↥S, coercion chain 4 levels deep."
#   ./scripts/emit.sh explain "spectral_measure" "A spectral measure decomposes an operator into its frequencies — how you get from abstract math to numbers a physicist measures."
#   ./scripts/emit.sh connection "pvm_convergence" "Monotone convergence for PVM integrals is structurally identical to bounded martingale convergence. Same math, different physics."
#
# Optional depth parameter (4th arg): 1=general audience, 2=math-literate (default), 3=Lean/Mathlib-specific
#   ./scripts/emit.sh explain "born_rule" "Probability = |amplitude|². Why squares? Gleason's theorem: it's the ONLY consistent assignment." 1
#   ./scripts/emit.sh code "spectrum_real" "theorem spectrum_real (T : H →ₗ[ℂ] H) (hsa : IsSelfAdjoint T) : ..." 3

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
DEPTH="${4:-2}"  # 1=general audience, 2=math-literate (default), 3=Lean/Mathlib-specific

# Determine channel: gauge/telemetry events → metrics, everything else → activity
case "$EVENT_TYPE" in
    context|limits|sysmetrics|vitals|inverter) CHANNEL="metrics" ;;
    *) CHANNEL="activity" ;;
esac

# Auto-enrich proved events with sorry-db metadata
if [ "$EVENT_TYPE" = "proved" ] && [ -n "$TARGET" ]; then
    SORRY_DB="$(cd "$(dirname "$0")/.." && pwd)/.sorry-db"
    if [ -f "$SORRY_DB" ]; then
        ENRICHMENT=$(python3 -c "
import json, sys
try:
    with open(sys.argv[1]) as f:
        db = json.load(f)
    target = sys.argv[2]
    for entry in db.get('sorrys', []):
        dn = entry.get('decl_name', '')
        if dn == target or dn.endswith('.' + target):
            parts = []
            diff = entry.get('difficulty', '')
            if diff:
                parts.append(f'rated {diff}')
            att = entry.get('attempts', 0)
            if att > 0:
                parts.append(f'{att} prior attempt{\"s\" if att != 1 else \"\"}')
            blocks = entry.get('blocks', [])
            if blocks:
                parts.append(f'unblocks {len(blocks)}')
            if parts:
                print(' | '.join(parts))
            break
except Exception:
    pass
" "$SORRY_DB" "$TARGET" 2>/dev/null)
        if [ -n "$ENRICHMENT" ]; then
            MESSAGE="${MESSAGE} [${ENRICHMENT}]"
        fi
    fi
fi

# Truncate fields to reasonable lengths (sysmetrics payloads are structured JSON, don't truncate)
MAX_TARGET=120
TARGET="${TARGET:0:$MAX_TARGET}"
if [ "$EVENT_TYPE" != "sysmetrics" ] && [ "$EVENT_TYPE" != "vitals" ]; then
    # SVG payloads need more room (typical insight SVG is 1-3KB)
    case "$MESSAGE" in
        *"<svg"*) MAX_MESSAGE=4000 ;;
        *) MAX_MESSAGE=600 ;;
    esac
    MESSAGE="${MESSAGE:0:$MAX_MESSAGE}"
fi

# Always log locally, even if dashboard is unreachable
mkdir -p JOURNAL
printf '[%s] %s | %s | %s\n' "$(date '+%H:%M:%S')" "$EVENT_TYPE" "$TARGET" "$MESSAGE" >> JOURNAL/activity.log

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    # Skip remote push if dashboard not configured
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
PAYLOAD=$(GIT_HASH="$GIT_HASH" BRANCH="$BRANCH" CHANNEL="$CHANNEL" DEPTH="$DEPTH" python3 -c "
import json, sys, os
from datetime import datetime

event = {
    'type': sys.argv[1],
    'target': sys.argv[2],
    'message': sys.argv[3],
    'timestamp': datetime.now().isoformat(),
    'git_hash': os.environ.get('GIT_HASH', ''),
    'branch': os.environ.get('BRANCH', ''),
    'channel': os.environ.get('CHANNEL', 'activity'),
    'depth': int(os.environ.get('DEPTH', '2')),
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

# Note: Local activity log write is above (before DASH_URL check) so events
# are always logged locally even when the dashboard is unreachable.
# Stats refresh is handled by the emit-sysmetrics.py daemon (every 60s).
