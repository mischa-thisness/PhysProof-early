#!/bin/bash
# csimp-scan.sh — thin delegate to scripts/compiler-trust-scan.py (s853).
#
# The bash implementation this replaced was wrong in BOTH directions at once
# and could not fail, so nobody reconciled it: it RAW-grepped, so docstrings
# that merely mention `@[csimp]` / `@[implemented_by]` counted as escape
# sites, and it matched only the `@[implemented_by ...]` block syntax, so it
# could not see the two real sites in the tree — which use
# `attribute [implemented_by f] g`. Its own header still claimed "PhysProof
# currently has no @[csimp] declarations".
#
# Kept as a delegate rather than deleted: start-session.sh, superend-session.sh
# and the Makefile all call this path.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
exec python3 "$DIR/compiler-trust-scan.py" "$@"
