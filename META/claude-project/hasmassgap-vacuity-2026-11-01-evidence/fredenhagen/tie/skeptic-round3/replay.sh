#!/bin/zsh
R="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/skeptic-round3"
TC=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
export LEAN_PATH="${R}/dens/build:${R}/build:${LEAN_PATH}"
export PATH="${TC}:${PATH}"
mkdir -p "$R/replay"
cd "$R"
for mod in FredenhagenCore Fredenhagen FredenhagenOperator FredenhagenBounded FredenhagenControls FredenhagenFreeNet L3_Rate FredenhagenSharp FredenhagenNet FredenhagenFinal CommFrames Commutation Relations Density WightmanFredenhagen WightmanRealization WightmanFreeRealization WightmanNondegeneracy WightmanBoundedCyclic WightmanConverse ZeroMomentumGeometry ZeroMomentumVacuum ZeroMomentumTheory WightmanTieFinal DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton WightmanTieFinalDR FreeRealizedNotHasMassGap; do
  timeout 1800 "$TC/leanchecker" "$mod" > "$R/replay/$mod.log" 2>&1
  echo "$mod leanchecker exit=$? bytes=$(wc -c < "$R/replay/$mod.log")"
done
"$TC/leanchecker" NoSuchModuleSkeptic3 > "$R/replay/negative.log" 2>&1
echo "negative control exit=$? : $(head -c 160 "$R/replay/negative.log")"
