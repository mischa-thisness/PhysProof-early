#!/bin/bash
# Compile one scratch copy through the s919 probe semaphore with the lakefile's leanOptions.
# usage: bash compile.sh <file.lean> <out.txt>
cd /home/mischa/projects/PhysProof || exit 2
start=$(date +%s)
bash META/s919-scope/axiom-sweep/probe.sh -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 \
  -Dweak.linter.mathlibStandardSet=true -DautoImplicit=false -DrelaxedAutoImplicit=false \
  -Dpp.unicode.fun=true "$1" > "$2" 2>&1
rc=$?
echo "rc=$rc elapsed=$(( $(date +%s) - start ))s" >> "$2"
