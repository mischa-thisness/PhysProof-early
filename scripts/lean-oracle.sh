#!/bin/bash
# lean-oracle.sh — Build wrapper that produces structured error analysis
# Usage: 
#   ./scripts/lean-oracle.sh                              # full build
#   ./scripts/lean-oracle.sh Analysis.UnboundedOperator.Basic  # single module
#
# Parses lake build output into categorized errors that Claude Code
# can reason about efficiently. Saves full output to .last-build-output.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE=${1:-""}

echo "=== Lean Oracle ===  $(date '+%H:%M:%S')"

if [ -n "$MODULE" ]; then
    TARGET="PhysProof.$MODULE"
    echo "Target: $TARGET"
    BUILD_EXIT=0
    OUTPUT=$(LAKE_BUILD_LOG=.last-build-output bash "$SCRIPT_DIR/lake-build.sh" "$TARGET" 2>&1) || BUILD_EXIT=$?
else
    echo "Target: full project"
    BUILD_EXIT=0
    OUTPUT=$(LAKE_BUILD_LOG=.last-build-output bash "$SCRIPT_DIR/lake-build.sh" 2>&1) || BUILD_EXIT=$?
fi

# Count issues
ERRORS=$(echo "$OUTPUT" | grep -c "error:" 2>/dev/null || echo 0)
WARNINGS=$(echo "$OUTPUT" | grep -c "warning:" 2>/dev/null || echo 0)
SORRY_WARNS=$(echo "$OUTPUT" | grep -c "uses 'sorry'" 2>/dev/null || echo 0)

echo ""
if [ "$ERRORS" -eq 0 ] && [ "$BUILD_EXIT" -eq 0 ]; then
    echo "✅ COMPILES  ($WARNINGS warnings, $SORRY_WARNS sorry's)"
    echo ""
    if [ "$SORRY_WARNS" -gt 0 ]; then
        echo "Sorry locations:"
        echo "$OUTPUT" | grep "sorry" | sed 's/^/  /' | head -15
    fi
    exit 0
fi

echo "❌ $ERRORS ERRORS  ($WARNINGS warnings)"
echo ""

# Categorize errors
echo "------ Error Categories ------"
echo ""

# 1. Unknown identifiers
UK=$(echo "$OUTPUT" | grep "unknown identifier" 2>/dev/null || true)
if [ -n "$UK" ]; then
    UK_COUNT=$(echo "$UK" | wc -l)
    echo "🔍 UNKNOWN IDENTIFIERS ($UK_COUNT)"
    echo "$UK" | while IFS= read -r line; do
        ident=$(echo "$line" | sed -n "s/.*unknown identifier '\\([^']*\\)'.*/\\1/p")
        ident=${ident:-?}
        file=$(echo "$line" | cut -d: -f1)
        lnum=$(echo "$line" | cut -d: -f2)
        echo "   $ident  ($file:$lnum)"
    done | head -8
    echo "   Fix: Check imports. Search Mathlib: grep -r '$ident' \$(lake env printPaths)"
    echo ""
fi

# 2. Type mismatches
TM=$(echo "$OUTPUT" | grep -c "type mismatch" 2>/dev/null || echo 0)
if [ "$TM" -gt 0 ]; then
    echo "🔀 TYPE MISMATCHES ($TM)"
    echo "$OUTPUT" | grep -B1 -A4 "type mismatch" | head -25 | sed 's/^/   /'
    echo ""
    echo "   Fixes: explicit coercion (↑x), 'show' tactic, check universe levels"
    echo ""
fi

# 3. Failed synthesis
FS=$(echo "$OUTPUT" | grep "failed to synthesize" 2>/dev/null || true)
if [ -n "$FS" ]; then
    FS_COUNT=$(echo "$FS" | wc -l)
    echo "🏗️  MISSING INSTANCES ($FS_COUNT)"
    echo "$FS" | while IFS= read -r line; do
        inst=$(echo "$line" | sed -n 's/.*failed to synthesize[[:space:]]*//p' | head -1)
        inst=${inst:-?}
        echo "   $inst"
    done | head -5
    echo "   Fix: Add instance to variable block, or import providing module"
    echo ""
fi

# 4. Application type mismatch
AT=$(echo "$OUTPUT" | grep -c "application type mismatch" 2>/dev/null || echo 0)
if [ "$AT" -gt 0 ]; then
    echo "📎 APPLICATION TYPE MISMATCH ($AT)"
    echo "$OUTPUT" | grep -A6 "application type mismatch" | head -20 | sed 's/^/   /'
    echo ""
fi

# 5. Universe issues
UV=$(echo "$OUTPUT" | grep -ci "universe" 2>/dev/null || echo 0)
if [ "$UV" -gt 0 ]; then
    echo "🌌 UNIVERSE ISSUES ($UV)"
    echo "$OUTPUT" | grep -i "universe" | head -5 | sed 's/^/   /'
    echo "   Fix: Physics types (ℝ, ℂ) live in Type. Use ULift for polymorphism."
    echo ""
fi

# 6. Everything else
OTHER=$(echo "$OUTPUT" | grep "error:" | grep -v "unknown identifier\|type mismatch\|failed to synthesize\|application type mismatch\|universe" 2>/dev/null || true)
if [ -n "$OTHER" ]; then
    OTHER_COUNT=$(echo "$OTHER" | wc -l)
    echo "⚠️  OTHER ERRORS ($OTHER_COUNT)"
    echo "$OTHER" | head -8 | sed 's/^/   /'
    echo ""
fi

echo "------ Full error log: cat .last-build-output ------"
