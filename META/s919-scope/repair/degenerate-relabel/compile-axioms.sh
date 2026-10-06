#!/bin/bash
# usage: bash compile-axioms.sh <pristine-axioms|patched-axioms> <File.lean>
set -u
D=META/s919-scope/repair/degenerate-relabel
kind=$1; f=$2; base=${f%.lean}
cd /home/mischa/projects/PhysProof || exit 2
bash META/s919-scope/axiom-sweep/probe.sh \
  -DautoImplicit=false -DrelaxedAutoImplicit=false \
  -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 \
  -Dweak.linter.mathlibStandardSet=true \
  "$D/$kind/$f" > "$D/out/$base.$kind.out" 2>&1
echo "rc=$?" > "$D/out/$base.$kind.rc"
