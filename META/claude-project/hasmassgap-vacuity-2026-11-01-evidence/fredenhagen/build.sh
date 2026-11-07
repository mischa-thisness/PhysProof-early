#!/bin/zsh
# Rebuild every file in this directory in dependency order, standalone against the built oleans.
SP=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$SP/probes/round2/fredenhagen
cd $D
. $SP/leanenv.sh
export LEAN_PATH="${D}:${LEAN_PATH}"
for f in FredenhagenCore Fredenhagen FredenhagenOperator FredenhagenBounded FredenhagenControls FredenhagenFreeNet L3_Rate FredenhagenSharp FredenhagenNet FredenhagenFinal; do
  echo "=== $f"
  timeout 600 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean 2>&1
  echo "exit $?"
done
