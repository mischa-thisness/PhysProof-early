#!/bin/bash
# Compile one check file via the s919 probe runner with the lakefile leanOptions.
cd /home/mischa/projects/PhysProof || exit 2
C=META/s919-scope/repair/cameron-martin-check
f=$1
start=$(date +%s)
bash META/s919-scope/axiom-sweep/probe.sh -DautoImplicit=false -DrelaxedAutoImplicit=false \
  -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 -Dweak.linter.mathlibStandardSet=true \
  "$C/$f.lean" > "$C/$f.out" 2>&1
echo "rc=$? secs=$(( $(date +%s)-start ))" >> "$C/$f.out"
