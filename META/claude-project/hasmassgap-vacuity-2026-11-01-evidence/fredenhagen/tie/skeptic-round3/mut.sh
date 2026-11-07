#!/bin/zsh
# usage: mut.sh Name  -> compile mut/Name.lean into mut/build, log to mut/logs/Name.out
R="/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/skeptic-round3"
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/leanenv.sh"
export LEAN_PATH="${R}/mut/build:${R}/build:${LEAN_PATH}"
mkdir -p "$R/mut/build" "$R/mut/logs"
cd "$R/mut"
t0=$(date +%s)
timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o "$R/mut/build/$1.olean" "$1.lean" > "$R/mut/logs/$1.out" 2>&1
e=$?
echo "=== $1 exit $e  errors: $(grep -c ': error' "$R/mut/logs/$1.out")  secs: $(( $(date +%s) - t0 ))"
