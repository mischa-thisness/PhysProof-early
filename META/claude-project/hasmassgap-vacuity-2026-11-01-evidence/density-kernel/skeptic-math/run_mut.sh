#!/bin/bash
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
B=$S/probes/round2/density/skeptic-math
. $S/leanenv.sh
export LEAN_PATH="$B/build:$LEAN_PATH"
cd $B/mut
for M in DensityMutWrongMass DensityMutDiamond DensityMutNoBound DensityMutNoCont DensityMutTarget DensityMutLerch DensityMutCrossBound DensityMutPositive; do
  timeout 600 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false "$M.lean" > "$M.log" 2>&1
  rc=$?
  echo "== $M rc=$rc errors=$(grep -c 'error' $M.log) sorry=$(grep -c 'declaration uses' $M.log)"
  grep -m2 -n "error" -A3 "$M.log" | cut -c1-170
done
