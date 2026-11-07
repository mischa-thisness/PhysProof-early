#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a
. "$S/leanenv.sh"
d="$V/lakeopts"; rm -rf "$d"; mkdir -p "$d/build"
export LEAN_PATH="$d/build:$LEAN_PATH"
cd "$V/src"
for m in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd; do
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -Dpp.unicode.fun=true -DautoImplicit=false -DrelaxedAutoImplicit=false -Dweak.linter.mathlibStandardSet=true -DmaxSynthPendingDepth=3 -DmaxHeartbeats=500000 -o "$d/build/$m.olean" "$m.lean" > "$d/$m.log" 2>&1
  rc=$?
  echo "$m exit=$rc errors=$(grep -c ': error' "$d/$m.log") warnings=$(grep -c ': warning' "$d/$m.log")"
done
grep -n "free_scalar_not_hasMassGap'" "$d/DensityEndToEnd.log" | cut -c1-200
