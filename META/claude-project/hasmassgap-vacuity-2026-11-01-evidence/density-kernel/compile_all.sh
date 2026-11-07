#!/usr/bin/env bash
# Fresh compile of the density chain, in dependency order. Bash, not zsh.
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$S/probes/round2/density
. "$S/leanenv.sh"
export LEAN_PATH="$D/build:$LEAN_PATH"
LOG=$D/notes/integrator
mkdir -p "$D/build" "$LOG"
cd "$D" || exit 2
rc_all=0
for mod in DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch \
           DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton \
           DensityEndToEnd DensityControls DensityCausalControl DensityAudit; do
  start=$(date +%s)
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 \
    -DautoImplicit=false -DrelaxedAutoImplicit=false \
    -o "$D/build/$mod.olean" "$mod.lean" > "$LOG/$mod.log" 2>&1
  rc=$?
  echo "$mod exit=$rc secs=$(( $(date +%s) - start )) errors=$(grep -c ': error' "$LOG/$mod.log") sorry_warnings=$(grep -c "declaration uses 'sorry'\|declaration uses \`sorry\`" "$LOG/$mod.log")"
  [ "$rc" -ne 0 ] && rc_all=$rc
done
exit "$rc_all"
