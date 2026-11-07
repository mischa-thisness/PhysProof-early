#!/usr/bin/env bash
# leanchecker replay of my fresh oleans (direct binary). Bash.
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$S/probes/round2/density/skeptic-round3
TC=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin
. "$S/leanenv.sh"
export LEAN_PATH="$D/build:$LEAN_PATH"
export PATH="$TC:$PATH"
cd "$D" || exit 2
for mod in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments \
           DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd DensityCausalControl L3_Rate DensityR3Joint; do
  start=$(date +%s)
  timeout 1800 "$TC/leanchecker" "$mod" > "$D/logs/replay-$mod.log" 2>&1
  echo "$mod leanchecker exit=$? secs=$(( $(date +%s) - start )) log_bytes=$(wc -c < "$D/logs/replay-$mod.log")"
done
"$TC/leanchecker" DensityNoSuchModuleR3 > "$D/logs/replay-negative.log" 2>&1
echo "negative control exit=$? : $(head -c 120 "$D/logs/replay-negative.log")"
