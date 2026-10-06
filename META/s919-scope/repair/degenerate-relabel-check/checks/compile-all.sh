#!/bin/bash
cd /home/mischa/projects/PhysProof || exit 2
C=META/s919-scope/repair/degenerate-relabel-check
for kind in patched-axioms pristine-axioms; do
  for f in $C/$kind/*.lean; do
    b=$(basename $f .lean)
    ( s=$(date +%s)
      bash META/s919-scope/axiom-sweep/probe.sh -DautoImplicit=false -DrelaxedAutoImplicit=false \
        -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 -Dweak.linter.mathlibStandardSet=true \
        $f > $C/out/$b.$kind.out 2>&1
      echo "rc=$? secs=$(( $(date +%s) - s ))" > $C/out/$b.$kind.rc ) &
  done
done
wait
echo ALLDONE
