#!/usr/bin/env bash
set -u
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
export LEAN_PATH="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/build:$LEAN_PATH"
cd "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/scratch/integrator/mutants" || exit 2
for mod in DensityMutSorry DensityMutWrongRegion DensityMutPinWrong; do
  timeout 600 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false "$mod.lean" > "$mod.log" 2>&1
  echo "$mod exit=$?"
  cut -c1-200 "$mod.log" | head -6
done
