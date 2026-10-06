#!/bin/bash
# Compile one full-copy file through the s919 probe semaphore with the
# lakefile's leanOptions passed explicitly (lake env lean ignores them).
# usage: bash compile.sh <pristine|patched> <File.lean>
set -u
D=META/s919-scope/repair/degenerate-relabel
kind=$1; f=$2; base=${f%.lean}
cd /home/mischa/projects/PhysProof || exit 2
start=$(date +%s)
bash META/s919-scope/axiom-sweep/probe.sh \
  -DautoImplicit=false -DrelaxedAutoImplicit=false \
  -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 \
  -Dweak.linter.mathlibStandardSet=true \
  "$D/$kind/$f" > "$D/out/$base.$kind.out" 2>&1
rc=$?
end=$(date +%s)
echo "rc=$rc secs=$((end-start))" > "$D/out/$base.$kind.rc"
