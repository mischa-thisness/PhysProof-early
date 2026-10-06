#!/bin/bash
# Compile a scratch file under the s919 probe semaphore with the lakefile's leanOptions.
# Usage: bash META/s919-scope/repair/freescalar-sign/compile.sh <file.lean>  (writes <file>.out)
cd /home/mischa/projects/PhysProof || exit 2
f="$1"; out="${f%.lean}.out"
start=$(date +%s)
bash META/s919-scope/axiom-sweep/probe.sh -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 \
  -DrelaxedAutoImplicit=false -DautoImplicit=false -Dweak.linter.mathlibStandardSet=true \
  "$f" > "$out" 2>&1
rc=$?
echo "EXIT $rc ELAPSED $(( $(date +%s) - start ))s" >> "$out"
tail -1 "$out"
grep -E "^[^ ]+:[0-9]+:[0-9]+: error" "$out" | head -20
