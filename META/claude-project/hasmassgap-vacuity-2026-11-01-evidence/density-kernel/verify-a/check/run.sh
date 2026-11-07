#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a
. "$S/leanenv.sh"
export LEAN_PATH="$V/build:$LEAN_PATH"
cd "$V/check" || exit 2
for mod in DensityVerifyPin DensityVerifyCheck; do
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$V/build/$mod.olean" "$mod.lean" > "$V/logs/$mod.log" 2>&1
  echo "$mod exit=$?"
done
