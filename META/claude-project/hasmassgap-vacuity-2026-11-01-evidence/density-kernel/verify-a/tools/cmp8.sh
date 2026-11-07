#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a; M=/home/mischa/projects/PhysProof
. "$S/leanenv.sh"
R="$V/repo-rebuild"
cd "$V/tools"
for f in "$R"/*.olean; do
  mod=$(basename "$f" .olean); p=${mod//./\/}
  timeout 300 elan run leanprover/lean4:v4.36.0-rc2 lean --run CompareOlean.lean "$f" "$M/.lake/build/lib/lean/$p.olean" "$mod" 2>&1 | cut -c1-300
done
