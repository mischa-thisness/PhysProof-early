#!/bin/zsh
# Rebuild every module of this directory in dependency order, standalone against the built oleans.
# deps/ holds unedited copies of the abstract theorem's and the commutation predicate's modules.
T="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie"
. "$T/env.sh"
cd "$T/deps"
for f in FredenhagenCore Fredenhagen FredenhagenOperator FredenhagenBounded FredenhagenControls FredenhagenFreeNet L3_Rate FredenhagenSharp FredenhagenNet FredenhagenFinal CommFrames Commutation Relations Density; do
  echo "=== deps/$f"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "exit $?"
done
cd "$T"
for f in WightmanFredenhagen WightmanRealization WightmanFreeRealization WightmanNondegeneracy WightmanBoundedCyclic WightmanConverse ZeroMomentumGeometry ZeroMomentumVacuum ZeroMomentumTheory WightmanTieFinal; do
  echo "=== $f"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "exit $?"
  cat $f.out
done
