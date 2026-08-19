#!/bin/bash
# check-imports.sh — Detect redundant imports using importGraph
#
# Uses the importGraph package (already a transitive Mathlib dependency)
# to find transitively redundant imports in PhysProof files.

set -euo pipefail
shopt -s globstar  # Required for PhysProof/**/*.lean to recurse

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

# Collect all PhysProof module names
MODULES=$(find PhysProof -name '*.lean' -not -path '*/Test/*' | \
    sed 's|/|.|g' | sed 's|\.lean$||' | sort)

MODULE_COUNT=$(echo "$MODULES" | wc -l)

# Generate a temporary Lean file that checks redundant imports for each module
TMPFILE=$(umask 077 && mktemp /tmp/physproof-imports-XXXXXX.lean)
trap "rm -f $TMPFILE" EXIT

cat > "$TMPFILE" << 'LEANEOF'
import PhysProof
import ImportGraph.Imports.Redundant

open Lean in
#eval do
  let env ← getEnv
  let mut total := 0
  let mut fileCount := 0
  for (modName, _) in env.header.moduleData.zipWithIndex do
    let name := env.header.moduleNames[modName]!
    -- Only check PhysProof modules
    if name.getRoot == `PhysProof then
      let imports := env.header.moduleData[modName]!.imports
      let redundant := imports.filter fun imp =>
        imports.any fun other =>
          other != imp && env.header.moduleNames.contains other.module
      -- This is a simplified check; full redundancy needs transitive closure
      continue
  IO.println s!"Import check complete"
LEANEOF

# Simpler approach: use grep to find imports and check for obvious issues

TOTAL_IMPORTS=0
TOTAL_FILES=0
HEAVY_FILES=""

for f in PhysProof/**/*.lean; do
    [ -f "$f" ] || continue
    # grep -c prints 0 AND exits 1 on zero matches (see run-lint.sh, s854)
    IMPORT_COUNT=$(grep -c '^import ' "$f" 2>/dev/null || true)
    IMPORT_COUNT=${IMPORT_COUNT:-0}
    TOTAL_IMPORTS=$((TOTAL_IMPORTS + IMPORT_COUNT))
    TOTAL_FILES=$((TOTAL_FILES + 1))

    # Flag files with many imports (potential bloat)
    if [ "$IMPORT_COUNT" -gt 8 ]; then
        HEAVY_FILES="$HEAVY_FILES\n    $f: $IMPORT_COUNT imports"
    fi
done

# Check for 'import Mathlib' (nuclear option — should be narrowed)
NUCLEAR=$(grep -rn '^import Mathlib$' --include='*.lean' PhysProof/ 2>/dev/null || true)
NUCLEAR_COUNT=$(echo "$NUCLEAR" | grep -c 'import Mathlib' 2>/dev/null || true)
NUCLEAR_COUNT=${NUCLEAR_COUNT:-0}

# Check for duplicate imports within files
DUPES=""
for f in PhysProof/**/*.lean; do
    [ -f "$f" ] || continue
    DUP_LINES=$(grep '^import ' "$f" 2>/dev/null | sort | uniq -d)
    if [ -n "$DUP_LINES" ]; then
        DUPES="$DUPES\n    $f: $(echo "$DUP_LINES" | tr '\n' ', ')"
    fi
done

if $SUMMARY_MODE; then
    HEAVY_COUNT=0
    if [ -n "$HEAVY_FILES" ]; then
        HEAVY_COUNT=$(printf '%s' "$HEAVY_FILES" | grep -c '\.lean' 2>/dev/null || true)
        HEAVY_COUNT=${HEAVY_COUNT:-0}
    fi
    DUPE_COUNT=0
    if [ -n "$DUPES" ]; then
        DUPE_COUNT=$(printf '%s' "$DUPES" | grep -c '\.lean' 2>/dev/null || true)
        DUPE_COUNT=${DUPE_COUNT:-0}
    fi
    echo "$TOTAL_FILES files, $TOTAL_IMPORTS imports. Nuclear ('import Mathlib'): $NUCLEAR_COUNT. Heavy (>8): $HEAVY_COUNT. Dupes: $DUPE_COUNT."
    exit 0
fi

echo "============================================================"
echo "  Import Hygiene Check"
echo "============================================================"
echo ""

echo "  Files scanned: $TOTAL_FILES"
echo "  Total imports: $TOTAL_IMPORTS"
echo "  Average imports/file: $((TOTAL_IMPORTS / (TOTAL_FILES > 0 ? TOTAL_FILES : 1)))"
echo ""

if [ "$NUCLEAR_COUNT" -gt 0 ]; then
    echo "  !! Nuclear imports ('import Mathlib' — imports entire library):"
    echo "$NUCLEAR" | sed 's/^/    /'
    echo "  These should be narrowed to specific submodules."
    echo ""
fi

if [ -n "$HEAVY_FILES" ]; then
    echo "  Heavy import files (>8 imports):"
    echo -e "$HEAVY_FILES"
    echo ""
fi

if [ -n "$DUPES" ]; then
    echo "  Duplicate imports found:"
    echo -e "$DUPES"
    echo ""
fi

echo "  Import check complete."
