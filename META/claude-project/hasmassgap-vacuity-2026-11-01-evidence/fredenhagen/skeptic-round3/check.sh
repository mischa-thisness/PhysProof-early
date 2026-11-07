#!/bin/zsh
# Kernel replay (module-local) of my build oleans with the real leanchecker, one module per call.
SP=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
S=$SP/probes/round2/fredenhagen/skeptic-round3
. $SP/leanenv.sh
export LEAN_PATH="${S}/build:${LEAN_PATH}"
LC=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin/leanchecker
cd $S
for f in "$@"; do
  echo "=== $f $(date +%T)"
  timeout 1200 elan run leanprover/lean4:v4.36.0-rc2 leanchecker $f > $S/logs/lc-$f.out 2>&1
  echo "exit $? $(date +%T)"
  tail -3 $S/logs/lc-$f.out
done
