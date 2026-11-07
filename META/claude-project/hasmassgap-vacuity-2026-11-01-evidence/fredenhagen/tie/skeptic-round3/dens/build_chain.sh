#!/bin/zsh
# Fresh compile of copies of the density chain (DensityDefs .. DensityEndToEnd) into dens/build (empty at start).
R="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/skeptic-round3"
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
export LEAN_PATH="${R}/dens/build:${LEAN_PATH}"
cd "$R/dens/src"
for f in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd; do
  t0=$(date +%s)
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$R/dens/build/$f.olean" "$f.lean" > "$R/dens/logs/$f.out" 2>&1
  e=$?
  echo "=== $f exit $e  errors: $(grep -c 'error' "$R/dens/logs/$f.out")  sorry: $(grep -c 'declaration uses' "$R/dens/logs/$f.out")  secs: $(( $(date +%s) - t0 ))"
done
