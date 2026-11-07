#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a
. "$S/leanenv.sh"
d="$V/mut/M12b_sorry_in_leaf_M"; rm -rf "$d"; mkdir -p "$d/build"
for m in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd; do cp "$V/src/$m.lean" "$d/"; done
/usr/bin/python3 - "$d/DensityLeafExpMoments.lean" <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
a=s.index(":= by\n  classical\n"); b=s.index("#print axioms eq_zero_of_exp_moments")
assert a<b
open(p,"w").write(s[:a]+":= by\n  sorry\n\n"+s[b:])
PY
export LEAN_PATH="$d/build:$LEAN_PATH"
cd "$d"
for m in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd; do
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$d/build/$m.olean" "$m.lean" > "$d/$m.log" 2>&1
  echo "$m exit=$?"
done
grep -n "free_scalar_not_hasMassGap'\|oneParticleTubeDensity'" -A3 "$d/DensityEndToEnd.log" | cut -c1-200
