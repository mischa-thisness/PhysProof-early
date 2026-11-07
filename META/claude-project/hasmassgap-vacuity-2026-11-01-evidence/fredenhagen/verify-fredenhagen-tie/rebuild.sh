#!/bin/zsh
V="${0:A:h}"
. "$V/env.sh"
cd "$V/deps"
for f in FredenhagenCore Fredenhagen FredenhagenOperator FredenhagenBounded FredenhagenControls FredenhagenFreeNet L3_Rate FredenhagenSharp FredenhagenNet FredenhagenFinal CommFrames Commutation Relations Density; do
  echo "=== deps/$f $(date +%T)"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "exit $?"
done
cd "$V"
for f in WightmanFredenhagen WightmanRealization WightmanFreeRealization WightmanNondegeneracy WightmanBoundedCyclic WightmanConverse ZeroMomentumGeometry ZeroMomentumVacuum ZeroMomentumTheory WightmanTieFinal; do
  echo "=== $f $(date +%T)"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $f.out 2>&1
  echo "exit $?"
done
echo DONE
