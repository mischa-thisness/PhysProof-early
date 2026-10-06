#!/bin/bash
# s919 adversarial check of the freescalar-sign repair (read-only; no tree edits).
# Rebuilds every artefact of the check. All compiles go through probe.sh.
cd /home/mischa/projects/PhysProof || exit 2
C=$PWD/META/s919-scope/repair/freescalar-sign-check
D=META/s919-scope/repair/freescalar-sign
P=META/s919-scope/axiom-sweep/probe.sh
OPTS="-DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 -DrelaxedAutoImplicit=false \
-DautoImplicit=false -Dweak.linter.mathlibStandardSet=true"
R=PhysProof/Physics/QFT/FreeField/ScalarField.lean
# 1. the patch applies to the tree and reproduces the patched copy byte for byte
git apply --check $D/freescalar-sign.patch && echo "git apply --check: OK"
patch -s -o $C/applied_out.lean $R $D/freescalar-sign.patch
cmp $C/applied_out.lean $D/ScalarFieldPatched.lean && echo "patch reproduces ScalarFieldPatched.lean"
# 2. closures before/after (copies of the repair's appendix files)
cp $D/ScalarFieldPristineAxioms.lean $C/PristineAxiomsRecheck.lean
cp $D/ScalarFieldPatchedAxioms.lean $C/PatchedAxiomsRecheck.lean
cp $D/FreezeCheck.lean $C/FreezeRecheck.lean
cp $D/RefutationReplay.lean $C/ReplayRecheck.lean
for f in PristineAxiomsRecheck PatchedAxiomsRecheck FreezeRecheck ReplayRecheck; do
  echo "== $f"; bash $D/compile.sh $C/$f.lean
done
# 3. STANDALONE record: build the patched ScalarField as its own module
#    (S919Check.ScalarFieldPatched, a fresh name, so no shadowing is needed) and
#    compile the record as a separate module importing it. lake env appends the
#    pre-set LEAN_PATH, which is enough to find a module name the tree lacks.
mkdir -p $C/overlay/S919Check
cp $D/ScalarFieldPatched.lean $C/overlay/S919Check/ScalarFieldPatched.lean
bash $P $OPTS --root=$C/overlay -o $C/overlay/S919Check/ScalarFieldPatched.olean \
  -i $C/overlay/S919Check/ScalarFieldPatched.ilean \
  $C/overlay/S919Check/ScalarFieldPatched.lean > $C/overlay_build.out 2>&1
echo "overlay build EXIT $?"
sed 's/^import PhysProof\.Physics\.QFT\.FreeField\.ScalarField$/import S919Check.ScalarFieldPatched/' \
  $D/ScalarFieldSignDefect.lean > $C/RecordStandalone.lean
LEAN_PATH=$C/overlay bash $P $OPTS $C/RecordStandalone.lean > $C/RecordStandalone.out 2>&1
echo "record standalone EXIT $?"
# 4. mutant: a guard that must fail (stone_oneParticle carries bosonGramPerm_cons_laplace)
cp $C/RecordStandalone.lean $C/RecordGuardMutant.lean
printf '\nnamespace PhysProof.FreeScalarSignDefect\nassert_pure_kernel stone_oneParticle\nend PhysProof.FreeScalarSignDefect\n' \
  >> $C/RecordGuardMutant.lean
LEAN_PATH=$C/overlay bash $P $OPTS $C/RecordGuardMutant.lean > $C/RecordGuardMutant.out 2>&1
echo "mutant EXIT $? (expected 1)"
