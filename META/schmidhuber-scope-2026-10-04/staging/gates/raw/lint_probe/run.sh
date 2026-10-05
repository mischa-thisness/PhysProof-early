#!/bin/bash
S=/tmp/claude-1000/-home-mischa-projects-PhysProof/fc455fe6-e528-4db0-b6e9-27a6ce421c10/scratchpad
cd /home/mischa/projects/PhysProof
for k in CompressionProgress KolmogorovUncomputable BayesMixture ShortGapDetector; do
  ( timeout 600 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -Dweak.linter.mathlibStandardSet=true $S/lintprobe/${k}_lint.lean > $S/lintprobe/$k.out 2>&1; echo "[exit $?]" >> $S/lintprobe/$k.out ) &
done
wait; echo done > $S/lintprobe/.done
