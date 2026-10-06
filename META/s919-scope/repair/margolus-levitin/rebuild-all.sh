#!/bin/bash
# Reproduce every compile in this directory. Overlay + staging live in the session scratchpad
# (symlink mirror of .lake/build; never commit it).
set -u
cd /home/mischa/projects/PhysProof || exit 2
D=META/s919-scope/repair/margolus-levitin
SP=/tmp/claude-1000/-home-mischa-projects-PhysProof/fae2d896-3e92-4d93-8850-cae661f3a80a/scratchpad
export OVERLAY=$SP/ml-overlay
ST=$SP/ml-stage
rm -rf "$OVERLAY" "$ST"; mkdir -p "$OVERLAY" "$ST"
cp -as "$PWD/.lake/build/lib/lean/PhysProof" "$OVERLAY/PhysProof"
cp -as "$PWD/.lake/build/lib/lean/PhysProof.olean" "$OVERLAY/"
mods="Axioms/MathLibDebt:MathLibDebt Foundations/InformationThermodynamics/MargolusLevitin:MargolusLevitin Validation/QuantumSpeedLimitDatumTest:QuantumSpeedLimitDatumTest Wheeler/Thermodynamics:WheelerThermodynamics"
for p in $mods; do
  m=${p%%:*}; n=${p##*:}
  mkdir -p "$ST/PhysProof/$(dirname $m)"
  if [ -f "$D/patched/$n.lean" ]; then cp "$D/patched/$n.lean" "$ST/PhysProof/$m.lean"; else cp "$D/pristine/$n.lean" "$ST/PhysProof/$m.lean"; fi
  rm -f "$OVERLAY/PhysProof/$m.olean" "$OVERLAY/PhysProof/$m.ilean"
done
# checked copies = patched + appended #print axioms
python3 - "$D" <<'PY'
import sys
D=sys.argv[1]
prints={
'MathLibDebt':["PhysProof.Axioms.piHbarHalfJouleSeconds","PhysProof.Axioms.margolus_levitin_bare_positivity_yields_false","PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom"],
'MargolusLevitin':["PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four","PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four","PhysProof.InformationThermodynamics.margolus_levitin_action_lower_bound","PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_pos","PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos","PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos_threshold","PhysProof.InformationThermodynamics.margolus_levitin_threshold_above_one","PhysProof.InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational"],
'QuantumSpeedLimitDatumTest':["PhysProof.ml_axiom_predicts_action_datum_in_Ici","PhysProof.ml_falsified_by_sub_threshold_datum"],
}
for f,ps in prints.items():
    s=open(f'{D}/patched/{f}.lean').read()
    s+="\n-- s919 margolus-levitin repair: measured axiom closures (scratch copy only; not in the patch)\n"
    s+="".join(f"#print axioms {p}\n" for p in ps)
    open(f'{D}/checked/{f}.lean','w').write(s)
PY
ol() { bash $D/overlay-compile.sh "$1" --root=$ST -o "$OVERLAY/PhysProof/$2.olean" -i "$OVERLAY/PhysProof/$2.ilean" "$ST/PhysProof/$2.lean"; }
# layer 0: pristine copies (HEAD oleans) and the patched MathLibDebt
for n in MathLibDebt MargolusLevitin WheelerThermodynamics QuantumSpeedLimitDatumTest; do bash $D/compile.sh $D/pristine/$n.lean $D/pristine/$n.out & done
bash $D/compile.sh $D/before-closures.lean $D/before-closures.out &
bash $D/compile.sh $D/evidence/PreRepairModels.lean $D/evidence/PreRepairModels.real.out &
bash $D/compile.sh $D/evidence/ExportedAxiomsAudit.lean $D/evidence/ExportedAxiomsAudit.real.out &
wait
bash $D/compile.sh $D/patched/MathLibDebt.lean $D/patched/MathLibDebt.out &
bash $D/compile.sh $D/checked/MathLibDebt.lean $D/checked/MathLibDebt.out &
ol $D/patched/MathLibDebt.overlay.out Axioms/MathLibDebt &
wait
# layer 1
bash $D/overlay-compile.sh $D/patched/MargolusLevitin.out $D/patched/MargolusLevitin.lean &
bash $D/overlay-compile.sh $D/checked/MargolusLevitin.out $D/checked/MargolusLevitin.lean &
bash $D/overlay-compile.sh $D/evidence/ExportedAxiomsAudit.patched.out $D/evidence/ExportedAxiomsAudit.lean &
ol $D/patched/MargolusLevitin.overlay.out Foundations/InformationThermodynamics/MargolusLevitin &
wait
# layer 2
bash $D/overlay-compile.sh $D/patched/QuantumSpeedLimitDatumTest.out $D/patched/QuantumSpeedLimitDatumTest.lean &
bash $D/overlay-compile.sh $D/checked/QuantumSpeedLimitDatumTest.out $D/checked/QuantumSpeedLimitDatumTest.lean &
bash $D/overlay-compile.sh $D/checked/WheelerThermodynamics.out $D/checked/WheelerThermodynamics.lean &
bash $D/overlay-compile.sh $D/evidence/PostRepairModels.patched.out $D/evidence/PostRepairModels.lean &
bash $D/overlay-compile.sh $D/evidence/PreRepairModels.patched.out $D/evidence/PreRepairModels.lean &
ol $D/patched/QuantumSpeedLimitDatumTest.overlay.out Validation/QuantumSpeedLimitDatumTest &
ol $D/checked/WheelerThermodynamics.overlay.out Wheeler/Thermodynamics &
wait
# layer 3: after-closures through patched oleans of all four modules
bash $D/overlay-compile.sh $D/after-closures.out $D/before-closures.lean
