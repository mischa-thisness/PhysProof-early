#!/usr/bin/env bash
# pantograph-emit.sh — Emit Pantograph intelligence events to the live dashboard
#
# Wrapper around emit.sh that validates the event type is a Pantograph-specific type.
#
# Usage:
#   ./scripts/pantograph-emit.sh goal_state "spectrum_real" "⊢ ∀ (T : UnboundedOperator H), T.IsSelfAdjoint → ∀ λ ∈ σ(T), λ ∈ ℝ"
#   ./scripts/pantograph-emit.sh tactic_progress "spectrum_real" "apply spectral_theorem; exact hsa"
#   ./scripts/pantograph-emit.sh eureka "spectrum_real" "Key insight: bounded transform B = T(1+T²)^{-1/2} is self-adjoint bounded op"
#   ./scripts/pantograph-emit.sh loogle_hit "spectrum_real" "IsSelfAdjoint.spectralMeasure — exact match for PVM construction"
#   ./scripts/pantograph-emit.sh leansearch_hit "spectrum_real" "Found: MeasureTheory.Measure.map_apply for spectral measure pushforward"

set -euo pipefail

VALID_TYPES="goal_state tactic_progress eureka loogle_hit leansearch_hit"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ $# -lt 3 ]; then
  echo "Usage: pantograph-emit.sh <type> <target> <message>" >&2
  echo "Valid types: $VALID_TYPES" >&2
  exit 1
fi

TYPE="$1"
TARGET="$2"
MESSAGE="$3"

# Validate type
VALID=0
for t in $VALID_TYPES; do
  if [ "$t" = "$TYPE" ]; then
    VALID=1
    break
  fi
done

if [ "$VALID" -eq 0 ]; then
  echo "Error: '$TYPE' is not a valid Pantograph event type." >&2
  echo "Valid types: $VALID_TYPES" >&2
  exit 1
fi

# Forward to emit.sh
exec "$SCRIPT_DIR/emit.sh" "$TYPE" "$TARGET" "$MESSAGE"
