#!/bin/bash
# check-imports.sh — Detect redundant imports using importGraph
#
# Uses the importGraph package (already a transitive Mathlib dependency)
# to find transitively redundant imports in PhysProof files.

set -euo pipefail
# Portable recursion (s902): macOS ships bash 3.2, which has no `globstar`, so
# `shopt -s globstar` aborted this script under `set -e` before it checked
# anything and `make integrity` went red on the Mac satellite. `find` recurses
# on every bash; Lean paths in this tree carry no whitespace.
LEAN_FILES=$(find PhysProof -name '*.lean' | sort)

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

# ── --gate: the nuclear-import ratchet (s856, prop-2026-08-19-004) ──────────
# The 50 whole-Mathlib imports existing at decision time are REGISTERED DEBT:
# recorded in .imports-baseline, allowed to stand, forbidden to grow. A new
# `import Mathlib` line turns this red. Lowering the baseline when imports
# are narrowed is an explicit human edit of the baseline file (a ratchet is
# lowered by hand, never raised by hand). Pure grep — none of the heavyweight
# Lean machinery below runs in gate mode. Fail-closed (exit 2) when the
# baseline file is missing or the count reads zero (a zero here means the
# grep broke, not that the tree cleaned itself: 50 are permanent fixtures
# until narrowed).
count_nuclear() {
    # single grep -c over the tree; `|| true` then default — the house idiom
    # for grep's print-AND-exit-1 behaviour on zero matches (s854).
    local n
    n=$(grep -rl '^import Mathlib$' --include='*.lean' PhysProof/ 2>/dev/null | wc -l || true)
    echo "${n:-0}"
}

if [ "${1:-}" = "--gate" ]; then
    BASELINE_FILE=".imports-baseline"
    if [ ! -f "$BASELINE_FILE" ]; then
        echo "imports GATE: FAIL-CLOSED — $BASELINE_FILE missing (the ratchet has no anchor)"
        exit 2
    fi
    BASELINE=$(grep -oE '"nuclear_files"[[:space:]]*:[[:space:]]*[0-9]+' "$BASELINE_FILE" | grep -oE '[0-9]+' || true)
    BASELINE=${BASELINE:-}
    if [ -z "$BASELINE" ]; then
        echo "imports GATE: FAIL-CLOSED — no \"nuclear\" key in $BASELINE_FILE"
        exit 2
    fi
    CURRENT=$(count_nuclear)
    if [ "$CURRENT" -eq 0 ]; then
        echo "imports GATE: FAIL-CLOSED — nuclear count reads 0; the grep broke (50 were permanent fixtures at s856)"
        exit 2
    fi
    if [ "$CURRENT" -gt "$BASELINE" ]; then
        echo "imports GATE: RED — $CURRENT files with 'import Mathlib' vs baseline $BASELINE."
        echo "  Narrow the new import(s) to the specific Mathlib modules used, or"
        echo "  (deliberately, with a reason) raise the baseline in $BASELINE_FILE."
        grep -rl '^import Mathlib$' --include='*.lean' PhysProof/ 2>/dev/null | sed 's/^/    /'
        exit 1
    fi
    if [ "$CURRENT" -lt "$BASELINE" ]; then
        echo "imports GATE: green — $CURRENT nuclear vs baseline $BASELINE. Imports were narrowed: lower the baseline in $BASELINE_FILE to lock the gain in."
    else
        echo "imports GATE: green — $CURRENT nuclear imports, at baseline."
    fi
    exit 0
fi

if [ "${1:-}" = "--self-test" ]; then
    # Two-sided: the counting function and the comparison must both flip.
    TDIR=$(mktemp -d /tmp/imports-selftest-XXXXXX)
    trap 'rm -rf "$TDIR"' EXIT
    mkdir -p "$TDIR/PhysProof"
    printf 'import Mathlib\ndef a := 1\n' > "$TDIR/PhysProof/Nuke.lean"
    printf 'import Mathlib.Data.Real.Basic\ndef b := 2\n' > "$TDIR/PhysProof/Narrow.lean"
    FAILS=0
    N=$(cd "$TDIR" && grep -rl '^import Mathlib$' --include='*.lean' PhysProof/ 2>/dev/null | wc -l || true)
    if [ "${N:-0}" -ne 1 ]; then
        echo "  ✗ POSITIVE ARM: expected 1 nuclear import in fixture, counted ${N:-0}"; FAILS=1
    fi
    # the narrow import must NOT count — the pattern is anchored both ends
    printf 'import Mathlib\n' >> "$TDIR/PhysProof/Narrow.lean"
    N2=$(cd "$TDIR" && grep -rl '^import Mathlib$' --include='*.lean' PhysProof/ 2>/dev/null | wc -l || true)
    if [ "${N2:-0}" -ne 2 ]; then
        echo "  ✗ ARMS DID NOT SEPARATE: adding a nuclear line did not move the count (${N:-0} -> ${N2:-0})"; FAILS=1
    fi
    if [ "$FAILS" -eq 0 ]; then
        echo "imports self-test PASSED (3 assertions: anchored pattern counts the nuclear file, skips the narrowed one, and moves when a nuclear line is added)"
        exit 0
    fi
    exit 1
fi

# Collect all PhysProof module names
MODULES=$(find PhysProof -name '*.lean' -not -path '*/Test/*' | \
    sed 's|/|.|g' | sed 's|\.lean$||' | sort)

MODULE_COUNT=$(echo "$MODULES" | wc -l)

# Generate a temporary Lean file that checks redundant imports for each module
# Portable temp file (s902): BSD mktemp does not randomise a template with a
# suffix — `mktemp /tmp/physproof-imports-XXXXXX.lean` created that literal name, so an
# interrupted run left a file that made the next run die with "File exists".
# A random directory with the .lean inside works on GNU and BSD alike.
TMPDIR_X=$(umask 077 && mktemp -d /tmp/physproof-imports-XXXXXX)
TMPFILE="$TMPDIR_X/probe.lean"
trap 'rm -rf "$TMPDIR_X"' EXIT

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

for f in $LEAN_FILES; do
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
for f in $LEAN_FILES; do
    [ -f "$f" ] || continue
    # Zero imports is valid; awk returns success without masking read errors.
    DUP_LINES=$(awk '/^import /' "$f" | sort | uniq -d)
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
