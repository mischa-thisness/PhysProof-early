#!/bin/bash
# usage: compile_one.sh Module [srcdir]
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
B=$S/probes/round2/density/skeptic-math
. $S/leanenv.sh
export LEAN_PATH="$B/build:$LEAN_PATH"
M=$1; D=${2:-$B/src}
cd $D
s=$(date +%s)
timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$B/build/$M.olean" "$M.lean" > "$B/logs/$M.log" 2>&1
rc=$?
e=$(date +%s)
echo "$M rc=$rc time=$((e-s))s"
