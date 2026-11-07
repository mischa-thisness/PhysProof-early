#!/usr/bin/env bash
# Fresh compile of the density chain into skeptic-round3/build (empty at start). Bash.
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$S/probes/round2/density/skeptic-round3
. "$S/leanenv.sh"
export LEAN_PATH="$D/build:$LEAN_PATH"
cd "$D/src" || exit 2
rc_all=0
for mod in "$@"; do
  start=$(date +%s)
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 \
    -DautoImplicit=false -DrelaxedAutoImplicit=false \
    -o "$D/build/$mod.olean" "$mod.lean" > "$D/logs/$mod.log" 2>&1
  rc=$?
  echo "$mod exit=$rc secs=$(( $(date +%s) - start )) errors=$(grep -c ': error' "$D/logs/$mod.log") sorry=$(grep -c "sorry" "$D/logs/$mod.log")"
  [ "$rc" -ne 0 ] && rc_all=$rc
done
exit "$rc_all"
