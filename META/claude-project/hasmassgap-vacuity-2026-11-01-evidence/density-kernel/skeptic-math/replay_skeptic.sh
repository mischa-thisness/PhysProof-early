#!/bin/bash
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
B=$S/probes/round2/density/skeptic-math
. $S/leanenv.sh
export LEAN_PATH="$B/build:$LEAN_PATH"
TC=/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin
export PATH="$TC:$PATH"
for M in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd DensitySkepticCross DensitySkepticJunk DensitySkepticPin; do
  timeout 300 $TC/leanchecker $M > $B/logs/replay-$M.log 2>&1; echo "$M leanchecker rc=$?"
done
timeout 60 $TC/leanchecker DensityNoSuchModule > /dev/null 2>&1; echo "negative control rc=$?"
