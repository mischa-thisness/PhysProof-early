#!/usr/bin/env bash
# Byte comparison with the previous build, then leanchecker replay. Bash, not zsh.
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$S/probes/round2/density
L=$D/notes/integrator
TC=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin
. "$S/leanenv.sh"
export LEAN_PATH="$D/build:$LEAN_PATH"
export PATH="$TC:$PATH"
echo "-- byte compare with previous build"
for o in "$D"/build/*.olean; do
  b=$(basename "$o")
  if [ -f "$D/scratch/integrator/build-prev/$b" ]; then
    if cmp -s "$o" "$D/scratch/integrator/build-prev/$b"; then echo "$b identical"; else echo "$b DIFFERS"; fi
  else echo "$b new"; fi
done
echo "-- replay"
cd "$D" || exit 2
for mod in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch \
           DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton \
           DensityEndToEnd DensityControls DensityCausalControl DensityAudit; do
  timeout 1800 "$TC/leanchecker" "$mod" > "$L/replay-$mod.log" 2>&1
  echo "$mod leanchecker exit=$? log_bytes=$(wc -c < "$L/replay-$mod.log")"
done
echo "-- negative control"
"$TC/leanchecker" DensityNoSuchModule > "$L/replay-negative.log" 2>&1
echo "DensityNoSuchModule leanchecker exit=$? : $(head -c 200 "$L/replay-negative.log")"
