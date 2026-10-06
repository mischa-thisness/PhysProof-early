#!/bin/bash
# Compile one probe through the s919 probe semaphore (axiom-sweep/probe.sh) with the lakefile's
# leanOptions. usage: bash compile.sh <file.lean> <out.txt> [extra lean args...]
cd /home/mischa/projects/PhysProof || exit 2
f="$1"; o="$2"; shift 2
start=$(date +%s)
bash META/s919-scope/axiom-sweep/probe.sh -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 \
  -Dweak.linter.mathlibStandardSet=true -DautoImplicit=false -DrelaxedAutoImplicit=false \
  -Dpp.unicode.fun=true "$@" "$f" > "$o" 2>&1
rc=$?
echo "rc=$rc elapsed=$(( $(date +%s) - start ))s" >> "$o"
