#!/usr/bin/env bash
# Recompile each closure module from main's HEAD source against main's oleans, then compare kernel content.
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a; M=/home/mischa/projects/PhysProof
. "$S/leanenv.sh"
R="$V/repo-rebuild"
one() {
  mod=$1; p=${mod//./\/}
  s=$(date +%s)
  if [ ! -f "$R/$mod.olean" ]; then
    timeout 1500 elan run leanprover/lean4:v4.36.0-rc2 lean -R "$M" -Dpp.unicode.fun=true -DautoImplicit=false -DrelaxedAutoImplicit=false -Dweak.linter.mathlibStandardSet=true -DmaxSynthPendingDepth=3 -DmaxHeartbeats=500000 -o "$R/$mod.olean" "$M/$p.lean" > "$R/$mod.log" 2>&1
    rc=$?
  else rc=reused; fi
  r=$(cd "$V/tools" && timeout 600 elan run leanprover/lean4:v4.36.0-rc2 lean --run CompareOlean.lean "$R/$mod.olean" "$M/.lake/build/lib/lean/$p.olean" "$mod" 2>&1 | cut -c1-260 | head -2 | tr '\n' ' ')
  echo "exit=$rc secs=$(( $(date +%s)-s )) $r"
}
export -f one; export R M V
xargs -P 6 -I{} bash -c 'one {}' < "$V/src/notes/integrator/phys-import-closure.txt" > "$V/logs/rebuild-all.out" 2>&1
echo "done total=$(grep -c 'exit=' "$V/logs/rebuild-all.out") same=$(grep -c 'SAME KERNEL CONTENT' "$V/logs/rebuild-all.out")" | tee "$V/logs/rebuild-all.summary"
