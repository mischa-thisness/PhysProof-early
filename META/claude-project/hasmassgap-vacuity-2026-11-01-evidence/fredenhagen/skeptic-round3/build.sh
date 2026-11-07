#!/bin/zsh
# Recompile the copied subject sources from an empty build dir, standalone against main's oleans.
SP=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
S=$SP/probes/round2/fredenhagen/skeptic-round3
. $SP/leanenv.sh
export LEAN_PATH="${S}/build:${LEAN_PATH}"
cd $S/src
for f in "$@"; do
  echo "=== $f $(date +%T)"
  timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $S/build/$f.olean $f.lean > $S/logs/$f.out 2>&1
  echo "exit $? $(date +%T)"
done
