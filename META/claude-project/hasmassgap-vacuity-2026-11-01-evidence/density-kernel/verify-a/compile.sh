#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a
. "$S/leanenv.sh"
export LEAN_PATH="$V/build:$LEAN_PATH"
echo "LEAN_PATH head: ${LEAN_PATH%%:*}"
case ":$LEAN_PATH:" in *":/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/build:"*) echo "OLD BUILD ON PATH"; exit 3;; esac
cd "$V/src" || exit 2
rc_all=0
for mod in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd DensityControls DensityCausalControl DensityAudit; do
  s=$(date +%s.%N)
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$V/build/$mod.olean" "$mod.lean" > "$V/logs/$mod.log" 2>&1
  rc=$?
  e=$(date +%s.%N)
  echo "$mod exit=$rc secs=$(echo "$e - $s" | bc) errors=$(grep -c ': error' "$V/logs/$mod.log") sorry=$(grep -ci "uses .sorry" "$V/logs/$mod.log")"
  [ "$rc" -ne 0 ] && rc_all=$rc
done
exit "$rc_all"
