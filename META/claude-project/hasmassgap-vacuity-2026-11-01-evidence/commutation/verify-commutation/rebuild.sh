#!/bin/zsh
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
cd "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/commutation/verify-commutation"
export LEAN_PATH="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/commutation/verify-commutation:${LEAN_PATH}"
for f in L3_Rate CommFrames Commutation Relations Separation WhiteNoise FrameToy Density HasMassGapChain; do
  s=$(date +%s)
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "$f exit $?  errors: $(grep -c ': error' $f.out)  sorry: $(grep -c 'declaration uses' $f.out)  secs: $(( $(date +%s)-s ))"
done
s=$(date +%s)
timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false Headlines.lean > Headlines.out 2>&1
echo "Headlines exit $?  errors: $(grep -c ': error' Headlines.out)  sorry: $(grep -c 'declaration uses' Headlines.out) secs: $(( $(date +%s)-s ))"
