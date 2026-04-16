#!/bin/bash
# proof-metrics.sh — Track proof term complexity metrics
#
# For each proved PhysProof declaration, measures:
#   - Proof term depth (Expr.approxDepth)
#   - Declaration kind (theorem/def/etc.)
#   - Whether it's noncomputable
#
# Stores results in .proof-metrics-db for cross-session tracking.

set -euo pipefail

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

TMPFILE=$(umask 077 && mktemp /tmp/physproof-metrics-XXXXXX.lean)
trap "rm -f $TMPFILE" EXIT

cat > "$TMPFILE" << 'LEANEOF'
import PhysProof

open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  let provedRef ← IO.mkRef (0 : Nat)
  let totalDepthRef ← IO.mkRef (0 : Nat)
  let maxDepthRef ← IO.mkRef (0 : Nat)
  let maxNameRef ← IO.mkRef (Name.anonymous)
  let noncompRef ← IO.mkRef (0 : Nat)

  env.constants.map₁.forM fun name info => do
    unless name.getRoot == `PhysProof do return

    match info with
    | .thmInfo val =>
      provedRef.modify (· + 1)
      let depth := val.value.approxDepth.toNat
      totalDepthRef.modify (· + depth)
      let curMax ← maxDepthRef.get
      if depth > curMax then
        maxDepthRef.set depth
        maxNameRef.set name
    | .defnInfo val =>
      -- Noncomputable definitions have opaque hints
      if val.hints matches .opaque then
        noncompRef.modify (· + 1)
    | _ => return

  let proved ← provedRef.get
  let totalDepth ← totalDepthRef.get
  let maxDepth ← maxDepthRef.get
  let maxName ← maxNameRef.get
  let noncompCount ← noncompRef.get
  let avgDepth := if proved > 0 then totalDepth / proved else 0
  IO.println s!"PROVED:{proved}"
  IO.println s!"AVG_DEPTH:{avgDepth}"
  IO.println s!"MAX_DEPTH:{maxDepth}"
  IO.println s!"MAX_NAME:{maxName}"
  IO.println s!"NONCOMP:{noncompCount}"
LEANEOF

echo "Computing proof term metrics..." >&2

METRICS_OUT=$(lake env lean "$TMPFILE" 2>&1 || true)

PROVED=$(echo "$METRICS_OUT" | grep '^PROVED:' | cut -d: -f2 || echo "?")
AVG_DEPTH=$(echo "$METRICS_OUT" | grep '^AVG_DEPTH:' | cut -d: -f2 || echo "?")
MAX_DEPTH=$(echo "$METRICS_OUT" | grep '^MAX_DEPTH:' | cut -d: -f2 || echo "?")
MAX_NAME=$(echo "$METRICS_OUT" | grep '^MAX_NAME:' | cut -d: -f2 || echo "?")
NONCOMP=$(echo "$METRICS_OUT" | grep '^NONCOMP:' | cut -d: -f2 || echo "?")

# Skip DB write if metrics extraction failed (prevents "?" corruption)
if [ "$PROVED" = "?" ] || [ "$AVG_DEPTH" = "?" ]; then
    echo "WARNING: metrics extraction failed, skipping DB write" >&2
else
# Save to metrics db
python3 -c "
import json, os
from datetime import datetime

metrics = {
    'timestamp': datetime.now().isoformat(),
    'proved': int('$PROVED'),
    'avg_depth': int('$AVG_DEPTH'),
    'max_depth': int('$MAX_DEPTH'),
    'max_name': '$MAX_NAME',
    'noncomputable_defs': int('$NONCOMP'),
}

# Append to history
history_file = '.proof-metrics-db'
history = []
if os.path.exists(history_file):
    try:
        with open(history_file) as f:
            history = json.load(f)
    except: pass

history.append(metrics)
# Keep last 100 snapshots
history = history[-100:]

with open(history_file, 'w') as f:
    json.dump(history, f, indent=2)
" 2>/dev/null || true
fi

if $SUMMARY_MODE; then
    echo "Proof metrics: $PROVED proved, avg depth $AVG_DEPTH, max depth $MAX_DEPTH ($MAX_NAME), $NONCOMP noncomputable defs."
    exit 0
fi

echo "============================================================"
echo "  Proof Term Metrics"
echo "============================================================"
echo ""
echo "  Proved declarations:     $PROVED"
echo "  Average proof depth:     $AVG_DEPTH"
echo "  Maximum proof depth:     $MAX_DEPTH ($MAX_NAME)"
echo "  Noncomputable defs:      $NONCOMP"
echo ""
