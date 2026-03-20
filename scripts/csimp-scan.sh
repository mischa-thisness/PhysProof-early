#!/bin/bash
# csimp-scan.sh — Scan for @[csimp] declarations that could smuggle axioms
#
# @[csimp] can silently replace definitions during compilation without
# propagating axiom dependencies through native_decide. See:
# https://github.com/leanprover/lean4/issues/7463
#
# This check is preemptive — PhysProof currently has no @[csimp] declarations.

set -euo pipefail

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

# Find all @[csimp] declarations in PhysProof source (not .lake/)
CSIMP_HITS=$(grep -rn '@\[csimp\]' --include='*.lean' PhysProof/ 2>/dev/null || true)
CSIMP_COUNT=$( (grep -rc '@\[csimp\]' --include='*.lean' PhysProof/ 2>/dev/null || true) | awk -F: '{s+=$2}END{print s+0}')

# Also check for @[implemented_by] and @[extern] (similar attack surface)
IMPL_BY_HITS=$(grep -rn '@\[implemented_by' --include='*.lean' PhysProof/ 2>/dev/null || true)
IMPL_BY_COUNT=$( (grep -rc '@\[implemented_by' --include='*.lean' PhysProof/ 2>/dev/null || true) | awk -F: '{s+=$2}END{print s+0}')

EXTERN_HITS=$(grep -rn '@\[extern' --include='*.lean' PhysProof/ 2>/dev/null || true)
EXTERN_COUNT=$( (grep -rc '@\[extern' --include='*.lean' PhysProof/ 2>/dev/null || true) | awk -F: '{s+=$2}END{print s+0}')

# Check for native_decide usage (relies on csimp/implemented_by soundness)
NATIVE_DECIDE_HITS=$(grep -rn 'native_decide' --include='*.lean' PhysProof/ 2>/dev/null || true)
NATIVE_DECIDE_COUNT=$( (grep -rc 'native_decide' --include='*.lean' PhysProof/ 2>/dev/null || true) | awk -F: '{s+=$2}END{print s+0}')

TOTAL=$((CSIMP_COUNT + IMPL_BY_COUNT + EXTERN_COUNT))

if $SUMMARY_MODE; then
    if [ "$TOTAL" -eq 0 ]; then
        echo "No @[csimp], @[implemented_by], or @[extern] declarations found. native_decide uses: $NATIVE_DECIDE_COUNT."
    else
        echo "WARNING: $TOTAL compiler-trust declarations found ($CSIMP_COUNT @[csimp], $IMPL_BY_COUNT @[implemented_by], $EXTERN_COUNT @[extern]). native_decide uses: $NATIVE_DECIDE_COUNT."
    fi
    exit 0
fi

echo "============================================================"
echo "  @[csimp] / Compiler Trust Scan"
echo "============================================================"
echo ""

if [ "$CSIMP_COUNT" -gt 0 ]; then
    echo "  !! @[csimp] declarations ($CSIMP_COUNT):"
    echo "$CSIMP_HITS" | sed 's/^/    /'
    echo ""
    echo "  RISK: @[csimp] can smuggle axioms into native_decide proofs."
    echo "  Each @[csimp] lemma must be manually audited for axiom dependencies."
else
    echo "  @[csimp]: none found ✓"
fi
echo ""

if [ "$IMPL_BY_COUNT" -gt 0 ]; then
    echo "  !! @[implemented_by] declarations ($IMPL_BY_COUNT):"
    echo "$IMPL_BY_HITS" | sed 's/^/    /'
else
    echo "  @[implemented_by]: none found ✓"
fi
echo ""

if [ "$EXTERN_COUNT" -gt 0 ]; then
    echo "  !! @[extern] declarations ($EXTERN_COUNT):"
    echo "$EXTERN_HITS" | sed 's/^/    /'
else
    echo "  @[extern]: none found ✓"
fi
echo ""

echo "  native_decide usage: $NATIVE_DECIDE_COUNT"
if [ "$NATIVE_DECIDE_COUNT" -gt 0 ]; then
    echo "$NATIVE_DECIDE_HITS" | sed 's/^/    /'
fi
echo ""

if [ "$TOTAL" -eq 0 ]; then
    echo "  All clear — no compiler-trust declarations in PhysProof source."
else
    echo "  TOTAL: $TOTAL compiler-trust declarations require manual audit."
fi
