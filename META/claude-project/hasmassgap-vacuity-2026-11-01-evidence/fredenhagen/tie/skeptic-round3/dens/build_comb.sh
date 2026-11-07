#!/bin/zsh
# Tie's final module against the chain's DensityReduction, then the combination. Into dens/build.
R="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/skeptic-round3"
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
export LEAN_PATH="${R}/dens/build:${R}/build:${LEAN_PATH}"
cd "$R/dens/src"
for f in WightmanTieFinalDR FreeRealizedNotHasMassGap; do
  t0=$(date +%s)
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$R/dens/build/$f.olean" "$f.lean" > "$R/dens/logs/$f.out" 2>&1
  e=$?
  echo "=== $f exit $e  errors: $(grep -c 'error' "$R/dens/logs/$f.out")  secs: $(( $(date +%s) - t0 ))"
done
