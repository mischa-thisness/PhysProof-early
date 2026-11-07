#!/usr/bin/env bash
# usage: compile_dir.sh <srcdir> Mod... ; compiles each against skeptic-round3/build, no -o (check-only), logs next to source
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
D=$S/probes/round2/density/skeptic-round3
. "$S/leanenv.sh"
export LEAN_PATH="$D/build:$LEAN_PATH"
dir=$1; shift
cd "$dir" || exit 2
for mod in "$@"; do
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 \
    -DautoImplicit=false -DrelaxedAutoImplicit=false "$mod.lean" > "$mod.log" 2>&1
  rc=$?
  echo "$mod exit=$rc errors=$(grep -c ': error' "$mod.log") sorryAx=$(grep -c 'sorryAx' "$mod.log") declUsesSorry=$(grep -c 'declaration uses' "$mod.log")"
done
