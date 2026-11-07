#!/usr/bin/env bash
# Replay every PhysProof module in the import closure of the density chain. Reads oleans only.
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$S/probes/round2/density
L=$D/notes/integrator
TC=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin
. "$S/leanenv.sh"
export LEAN_PATH="$D/build:$LEAN_PATH"
export PATH="$TC:$PATH"
export TC L
one() {
  mod=$1
  start=$(date +%s)
  out=$(timeout 1200 "$TC/leanchecker" "$mod" 2>&1)
  rc=$?
  echo "$mod exit=$rc secs=$(( $(date +%s) - start )) out=$(printf '%s' "$out" | head -c 200 | tr '\n' ' ')"
}
export -f one
: > "$L/replay-imports.out"
xargs -P 6 -I{} bash -c 'one {}' < "$L/phys-import-closure.txt" >> "$L/replay-imports.out" 2>&1
echo "done total=$(grep -c ' exit=' "$L/replay-imports.out") nonzero=$(grep -c -v ' exit=0 ' "$L/replay-imports.out")" >> "$L/replay-imports.summary"
