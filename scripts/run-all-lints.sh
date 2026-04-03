#!/bin/bash
# run-all-lints.sh — Run all PhysProof lint checks
#
# Runs: check-imports, citation-lint, dashboard-yaml-lint, proof-chain-lint,
#       sorry-doc-audit, and reports combined results.
#
# Usage:
#   bash scripts/run-all-lints.sh               # full report
#   bash scripts/run-all-lints.sh --summary      # one-line per check

set -uo pipefail

SUMMARY_MODE=false
if [[ "${1:-}" == "--summary" ]]; then
    SUMMARY_MODE=true
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PASS=0
FAIL=0
WARN=0

run_lint() {
    local name="$1"
    local cmd="$2"
    local exit_code=0

    if $SUMMARY_MODE; then
        output=$(eval "$cmd --summary" 2>&1) || exit_code=$?
        if [[ $exit_code -eq 0 ]]; then
            echo "[PASS] $output"
            PASS=$((PASS + 1))
        elif [[ $exit_code -eq 1 ]]; then
            echo "[FAIL] $output"
            FAIL=$((FAIL + 1))
        else
            echo "[ERR]  $name: exit $exit_code"
            FAIL=$((FAIL + 1))
        fi
    else
        echo ""
        echo "================================================================"
        echo "  $name"
        echo "================================================================"
        echo ""
        eval "$cmd" 2>&1 || exit_code=$?
        if [[ $exit_code -eq 0 ]]; then
            PASS=$((PASS + 1))
        else
            FAIL=$((FAIL + 1))
        fi
    fi
}

if $SUMMARY_MODE; then
    echo "=== PhysProof Lint Suite ==="
fi

# 1. Import hygiene
run_lint "Import Hygiene" "bash ${SCRIPT_DIR}/check-imports.sh"

# 2. Citation lint
run_lint "Citation Lint" "bash ${SCRIPT_DIR}/citation-lint.sh"

# 3. Dashboard YAML lint
run_lint "Dashboard YAML Lint" "bash ${SCRIPT_DIR}/dashboard-yaml-lint.sh"

# 4. Proof chain lint
run_lint "Proof Chain Lint" "python3 ${SCRIPT_DIR}/proof-chain-lint.py"

# 5. Sorry documentation audit
run_lint "Sorry Doc Audit" "python3 ${SCRIPT_DIR}/sorry-doc-audit.py"

# Final summary
echo ""
echo "================================================================"
echo "  LINT SUITE RESULTS: ${PASS} passed, ${FAIL} failed"
echo "================================================================"

if [[ $FAIL -gt 0 ]]; then
    exit 1
fi
exit 0
