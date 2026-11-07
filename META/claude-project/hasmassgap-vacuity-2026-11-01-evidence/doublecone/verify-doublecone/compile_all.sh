#!/bin/zsh
set -u
SP=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
V=$SP/probes/round2/doublecone/verify-doublecone
. $SP/leanenv.sh
export LEAN_PATH="${V}:${LEAN_PATH}"
cd $V
F="-DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false"
for n in DCCollar L3_Rate L3FramesCopy DCFreeNet; do
  s=$(date +%s)
  timeout 1500 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $n.olean -i $n.ilean $n.lean > $n.out 2>&1
  echo "$n exit=$? secs=$(( $(date +%s)-s ))" >> compile.log
done
echo DONE >> compile.log
