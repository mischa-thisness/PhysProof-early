#!/bin/zsh
# usage: c.sh Name   compile tie/Name.lean to tie/Name.olean, keep output in Name.out
. "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie/env.sh"
cd "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/fredenhagen/tie"
timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $1.olean $1.lean > $1.out 2>&1
echo "exit $? errors: $(grep -c 'error' $1.out) sorries: $(grep -c 'declaration uses' $1.out)"
