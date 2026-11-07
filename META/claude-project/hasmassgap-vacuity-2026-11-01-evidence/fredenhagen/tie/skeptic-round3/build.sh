#!/bin/zsh
# Fresh build of the tie (deps first) from src/ into build/ (empty at start).
R="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/skeptic-round3"
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
export LEAN_PATH="${R}/build:${LEAN_PATH}"
mkdir -p "$R/build" "$R/logs"
c() { # $1 = source path, $2 = module name
  local t0=$(date +%s)
  ( cd "${1:h}" && timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$R/build/$2.olean" "${1:t}" > "$R/logs/$2.out" 2>&1 )
  local e=$?
  echo "=== $2 exit $e  errors: $(grep -c 'error' "$R/logs/$2.out")  sorry: $(grep -c 'declaration uses' "$R/logs/$2.out")  secs: $(( $(date +%s) - t0 ))"
}
for f in FredenhagenCore Fredenhagen FredenhagenOperator FredenhagenBounded FredenhagenControls FredenhagenFreeNet L3_Rate FredenhagenSharp FredenhagenNet FredenhagenFinal CommFrames Commutation Relations Density; do
  c "$R/src/deps/$f.lean" $f
done
for f in WightmanFredenhagen WightmanRealization WightmanFreeRealization WightmanNondegeneracy WightmanBoundedCyclic WightmanConverse ZeroMomentumGeometry ZeroMomentumVacuum ZeroMomentumTheory WightmanTieFinal; do
  c "$R/src/$f.lean" $f
done
