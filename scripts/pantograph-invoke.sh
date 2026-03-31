#!/usr/bin/env bash
# pantograph-invoke.sh — Thin wrapper for Pantograph REPL
# Usage: echo 'command {"args": ...}' | pantograph-invoke.sh [MODULE...]
# Or:    pantograph-invoke.sh [MODULE...] < commands.json
#
# Sets LEAN_PATH from lake, handles ulimit, validates JSON responses.
# Modules are Lean module names to import (e.g., PhysProof.Physics.Classical.Maxwell)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PANTOGRAPH_BIN="/home/mischa/projects/Pantograph/.lake/build/bin/repl"

# Verify binary exists
if [[ ! -x "$PANTOGRAPH_BIN" ]]; then
    echo "ERROR: Pantograph binary not found at $PANTOGRAPH_BIN" >&2
    echo "Run: cd /home/mischa/projects/Pantograph && lake build" >&2
    exit 1
fi

# Set LEAN_PATH from lake (includes Mathlib, PhysProof, all deps)
cd "$PROJECT_DIR"
export LEAN_PATH=$(lake env printenv LEAN_PATH 2>/dev/null)

if [[ -z "$LEAN_PATH" ]]; then
    echo "ERROR: Could not determine LEAN_PATH from lake" >&2
    exit 1
fi

# Increase stack size for large catalogs (Mathlib has ~90K symbols)
ulimit -s unlimited 2>/dev/null || true

# Pass through all arguments as module imports
exec "$PANTOGRAPH_BIN" "$@"
