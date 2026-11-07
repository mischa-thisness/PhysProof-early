#!/bin/zsh
SP=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
V=$SP/probes/round2/doublecone/verify-doublecone
. $SP/leanenv.sh
export LEAN_PATH="$V/overlaycheck:$SP/probes/patch/overlay:$LEAN_PATH"
cd $V/overlaycheck
for n in DCCollar L3_Rate L3FramesCopy DCFreeNet CandTransfer; do
 timeout 1200 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $n.olean $n.lean > $n.out 2>&1; echo "$n exit=$?" >> run.log
done
echo DONE >> run.log
