#!/usr/bin/env bash
set -u
S=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad; V=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density/verify-a; D=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad/probes/round2/density; M=/home/mischa/projects/PhysProof
. "$S/leanenv.sh"
export GIT_OPTIONAL_LOCKS=0
head=$(git --no-optional-locks -C "$M" rev-parse HEAD); echo "main HEAD now: $head"
# sources vs HEAD by blob, not by status
n=0; bad=0
while read -r mod; do
  p=${mod//./\/}.lean
  a=$(git --no-optional-locks -C "$M" rev-parse "HEAD:$p" 2>/dev/null)
  b=$(git --no-optional-locks -C "$M" hash-object --no-filters "$M/$p" 2>/dev/null)
  n=$((n+1)); [ "$a" = "$b" ] || { bad=$((bad+1)); echo "DIFF $p"; }
  ol="$M/.lake/build/lib/lean/${mod//./\/}.olean"
  [ "$ol" -nt "$M/$p" ] || echo "olean not newer: $mod"
done < "$V/src/notes/integrator/phys-import-closure.txt"
echo "closure modules $n, blob mismatches $bad"
# oleans I imported vs the ones the integrator hashed
cd "$M/.lake/build/lib/lean"; miss=0
while read -r h m; do
  x=$(sha256sum "${m//./\/}.olean" | cut -d' ' -f1); [ "$x" = "$h" ] || { miss=$((miss+1)); echo "OLEAN CHANGED $m"; }
done < "$D/notes/integrator/phys-import-oleans.sha256"
echo "olean hash mismatches vs integrator list: $miss"
ls "$M/.lake/build/lib/lean" | grep -i '^Density' ; echo "Density* in main build: done"
# rebuild the statement-bearing repo modules from HEAD sources and byte-compare with main's oleans
R="$V/repo-rebuild"; rm -rf "$R"; mkdir -p "$R"
one() {
  mod=$1; p=${mod//./\/}
  s=$(date +%s)
  timeout 1200 elan run leanprover/lean4:v4.36.0-rc2 lean -R "$M" -Dpp.unicode.fun=true -DautoImplicit=false -DrelaxedAutoImplicit=false -Dweak.linter.mathlibStandardSet=true -DmaxSynthPendingDepth=3 -DmaxHeartbeats=500000 -o "$R/$mod.olean" "$M/$p.lean" > "$R/$mod.log" 2>&1
  rc=$?
  if cmp -s "$R/$mod.olean" "$M/.lake/build/lib/lean/$p.olean"; then c=identical; else c=DIFFERS; fi
  echo "$mod exit=$rc secs=$(( $(date +%s)-s )) olean=$c"
}
export -f one; export R M
printf '%s\n' PhysProof.Physics.QFT.Axioms.HaagKastler PhysProof.Physics.QFT.FreeField.SegalFieldLocalAlgebras PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet PhysProof.Physics.QFT.FreeField.FreeScalarSeparatedCovarianceNonzero PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeGeometry PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction PhysProof.Physics.QFT.FreeField.FreeScalarLocalRealKleinGordon PhysProof.Physics.QFT.FreeField.FreeScalarKleinGordonRegularization | xargs -P 4 -I{} bash -c 'one {}'
