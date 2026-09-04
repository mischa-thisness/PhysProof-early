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

# Portable temp file (s902): BSD mktemp does not randomise a template with a
# suffix — `mktemp /tmp/physproof-metrics-XXXXXX.lean` created that literal name, so an
# interrupted run left a file that made the next run die with "File exists".
# A random directory with the .lean inside works on GNU and BSD alike.
TMPDIR_X=$(umask 077 && mktemp -d /tmp/physproof-metrics-XXXXXX)
TMPFILE="$TMPDIR_X/probe.lean"
trap 'rm -rf "$TMPDIR_X"' EXIT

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
  -- s854: the count below is THEOREM DECLARATIONS, not the honest-count
  -- "proved" (577 genuine / 677 headline). It includes theorems whose bodies
  -- carry `sorry`, which is exactly the word the project has spent the most
  -- effort making precise. Counted separately so the two can never be read
  -- as the same number again.
  let withSorryRef ← IO.mkRef (0 : Nat)

  env.constants.map₁.forM fun name info => do
    unless name.getRoot == `PhysProof do return

    match info with
    | .thmInfo val =>
      provedRef.modify (· + 1)
      if val.value.hasSorry then withSorryRef.modify (· + 1)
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
  let withSorry ← withSorryRef.get
  let avgDepth := if proved > 0 then totalDepth / proved else 0
  IO.println s!"PROVED:{proved}"
  IO.println s!"AVG_DEPTH:{avgDepth}"
  IO.println s!"MAX_DEPTH:{maxDepth}"
  IO.println s!"MAX_NAME:{maxName}"
  IO.println s!"NONCOMP:{noncompCount}"
  IO.println s!"WITHSORRY:{withSorry}"
LEANEOF

echo "Computing proof term metrics..." >&2

METRICS_OUT=$(lake env lean "$TMPFILE" 2>&1 || true)

PROVED=$(echo "$METRICS_OUT" | grep '^PROVED:' | cut -d: -f2 || echo "?")
AVG_DEPTH=$(echo "$METRICS_OUT" | grep '^AVG_DEPTH:' | cut -d: -f2 || echo "?")
MAX_DEPTH=$(echo "$METRICS_OUT" | grep '^MAX_DEPTH:' | cut -d: -f2 || echo "?")
MAX_NAME=$(echo "$METRICS_OUT" | grep '^MAX_NAME:' | cut -d: -f2 || echo "?")
NONCOMP=$(echo "$METRICS_OUT" | grep '^NONCOMP:' | cut -d: -f2 || echo "?")
WITHSORRY=$(echo "$METRICS_OUT" | grep '^WITHSORRY:' | cut -d: -f2 || echo "?")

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
    # s854: 'proved' is retained as the DB key because the dashboard reads
    # it, but it means THEOREM DECLARATIONS in the environment -- not the
    # honest-count 'proved'. 'theorems_with_sorry' is the part of it whose
    # bodies carry a sorry. (No backticks in this string: it lives inside a
    # double-quoted python3 -c argument, where a backtick is command
    # substitution -- the s853 burn, repeated here within the hour.)
    'theorems_with_sorry': int('$WITHSORRY'),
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
    echo "Proof metrics: $PROVED theorem declarations ($WITHSORRY carry a sorry; NOT the honest-count 'proved'), avg depth $AVG_DEPTH, max depth $MAX_DEPTH ($MAX_NAME), $NONCOMP noncomputable defs."
    exit 0
fi

echo "============================================================"
echo "  Proof Term Metrics"
echo "============================================================"
echo ""
echo "  Theorem declarations:    $PROVED"
echo "    ...carrying a sorry:   $WITHSORRY"
echo "    (s854: this is every \`.thmInfo\` under \`PhysProof\`, including"
echo "     auto-generated ones and sorry-bearing bodies. The honest-count"
echo "     'proved' is a different, much smaller number -- see \`make honest\`.)"
echo "  Average proof depth:     $AVG_DEPTH"
echo "  Maximum proof depth:     $MAX_DEPTH ($MAX_NAME)"
echo "  Noncomputable defs:      $NONCOMP"
echo ""
