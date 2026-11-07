#!/bin/zsh
# Compile, unedited, copies of the abstract theorem's modules and the commutation predicate's modules into deps/.
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
cd "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/deps"
export LEAN_PATH="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/deps:${LEAN_PATH}"
for f in FredenhagenCore Fredenhagen FredenhagenOperator FredenhagenBounded FredenhagenControls FredenhagenFreeNet L3_Rate FredenhagenSharp FredenhagenNet FredenhagenFinal CommFrames Commutation Relations; do
  echo "== $f"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "exit $?  errors: $(grep -c 'error' $f.out)  sorries: $(grep -c 'declaration uses' $f.out)"
done
