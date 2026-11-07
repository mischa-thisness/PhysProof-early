#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a
TC=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin
. "$S/leanenv.sh"
export LEAN_PATH="$V/build:$LEAN_PATH"
export PATH="$TC:$PATH"
cd "$V"
for mod in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd DensityControls DensityCausalControl DensityAudit; do
  out=$(timeout 1800 "$TC/leanchecker" "$mod" 2>&1); rc=$?
  echo "$mod leanchecker exit=$rc bytes=${#out}"
done
out=$("$TC/leanchecker" DensityNoSuchModule 2>&1); echo "negative exit=$? : ${out:0:90}"
export TC
one() { m=$1; s=$(date +%s); out=$(timeout 1200 "$TC/leanchecker" "$m" 2>&1); rc=$?; echo "$m exit=$rc secs=$(( $(date +%s)-s )) bytes=${#out}"; }
export -f one
xargs -P 6 -I{} bash -c 'one {}' < "$V/src/notes/integrator/phys-import-closure.txt" > "$V/logs/replay-imports.out" 2>&1
echo "imports replayed: total=$(grep -c ' exit=' "$V/logs/replay-imports.out") nonzero=$(grep -c -v ' exit=0 ' "$V/logs/replay-imports.out")"
