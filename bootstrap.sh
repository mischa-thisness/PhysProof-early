#!/usr/bin/env bash
set -euo pipefail

# --- Install elan (Lean 4 version manager) if missing ---
if ! command -v elan &>/dev/null; then
  echo "Installing elan..."
  curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y --default-toolchain none
  export PATH="$HOME/.elan/bin:$PATH"
fi

echo "elan $(elan --version)"
echo "lake $(lake --version 2>&1 || true)"

# --- Scaffold Lean 4 + Mathlib project ---
echo "Creating Lean 4 project with Mathlib dependency..."
lake +leanprover-community/mathlib4:lean-toolchain init PhysProof math

echo ""
echo "Done! Next steps:"
echo "  cd PhysProof"
echo "  lake update"
echo "  lake exe cache get   # downloads ~5GB of Mathlib oleans"
echo "  lake build"
