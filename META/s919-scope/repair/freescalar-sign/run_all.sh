#!/bin/bash
# Rebuild and recompile every s919 freescalar-sign artefact (patch mode; no tree edits).
cd /home/mischa/projects/PhysProof || exit 2
D=META/s919-scope/repair/freescalar-sign
R=PhysProof/Physics/QFT/FreeField/ScalarField.lean
cmp -s $R $D/ScalarFieldPristine.lean || { echo "tree ScalarField differs from pristine copy"; exit 3; }
# patch
diff -u --label a/$R --label b/$R $R $D/ScalarFieldPatched.lean > $D/freescalar-sign.patch
sed -i "1i diff --git a/$R b/$R" $D/freescalar-sign.patch
git apply --check $D/freescalar-sign.patch && echo "git apply --check: OK"
# derived scratch files
python3 $D/build_check.py $D
python3 $D/build_freeze.py $D
python3 - "$D" <<'PY'
import sys,re
D=sys.argv[1]
src=open(f'{D}/ScalarFieldPatched.lean',encoding='utf-8').read()
txt=open(f'{D}/ScalarFieldPatchedAxioms.lean',encoding='utf-8').read()
i=txt.index('\n-- ======================================================================\n-- s919 CLOSURE APPENDIX')
open(f'{D}/ScalarFieldPatchedAxioms.lean','w',encoding='utf-8').write(src+txt[i:])
rep=open(f'{D}/RefutationReplay.lean',encoding='utf-8').read()
j=rep.index('\n\n-- ======================================================================\n-- s919 REPLAY')
open(f'{D}/RefutationReplay.lean','w',encoding='utf-8').write(src+rep[j:])
print('rebuilt PatchedAxioms + RefutationReplay from the current patched copy')
PY
for f in ScalarFieldPristine ScalarFieldPatched ScalarFieldPatchedAxioms RecordCheck FreezeCheck RefutationReplay; do
  echo "== $f"; bash $D/compile.sh $D/$f.lean
done
norm() { grep -E "^[^ ]+:[0-9]+:[0-9]+: (warning|error)" "$1" | sed -E 's/^[^:]+:[0-9]+:[0-9]+: //' | sort; }
diff <(norm $D/ScalarFieldPristine.out) <(norm $D/ScalarFieldPatched.out) > /dev/null && echo "warnings: patched == pristine (no new warnings)"
