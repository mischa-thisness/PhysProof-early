#!/bin/zsh
# Rebuild every file in this folder, in dependency order, against the main checkout's built oleans.
# Read only with respect to the repo. Oleans land here.
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
cd "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/commutation"
export LEAN_PATH="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/commutation:${LEAN_PATH}"
for f in L3_Rate CommFrames Commutation Relations Separation WhiteNoise FrameToy Density HasMassGapChain; do
  echo "== $f"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "exit $?  errors: $(grep -c 'error' $f.out)  sorry warnings: $(grep -c 'declaration uses' $f.out)"
done
echo "== Headlines"
timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false Headlines.lean > Headlines.out 2>&1
echo "exit $?  errors: $(grep -c 'error' Headlines.out)  sorry warnings: $(grep -c 'declaration uses' Headlines.out)"
