#!/usr/bin/env bash
# Runs integrity gates on a scratch copy (git archive) of the branch tree; arg1 = tree dir
cd "$1" || exit 9
run() { echo "===== $*"; timeout 300 "$@" > .gate.out 2>&1; rc=$?; tail -${TAILN:-8} .gate.out; echo "rc=$rc"; }
run python3 scripts/check-architecture-layers.py --gate
run bash scripts/check-orphans.sh
run python3 scripts/check-admission-tags.py
run python3 scripts/detect-phantom-params.py --gate --summary
run python3 scripts/detect-construction-tautology.py --gate --summary
run python3 scripts/check-bound-widening.py
run bash scripts/nolint-audit.sh --check
run python3 scripts/lint-name-claim.py --summary
run python3 scripts/lint-name-existence.py --summary
run bash scripts/dashboard-yaml-lint.sh
run python3 scripts/check-module-header.py
run python3 scripts/detect-docstring-kind-mismatch.py
run python3 scripts/sorry-doc-audit.py --gate
run bash scripts/check-imports.sh --gate
