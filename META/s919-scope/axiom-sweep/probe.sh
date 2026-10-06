#!/bin/bash
# s919 axiom-sweep probe runner: `bash META/s919-scope/axiom-sweep/probe.sh <file.lean>`
# Runs `lake env lean <file>` from the repo root under a 5-slot semaphore with a
# 900 s timeout, after waiting for any running lean4checker replay (it holds
# ~47 GB RSS; overlapping it with a probe fleet OOMs the 62 GB host).
# NOTE: `lake env lean` ignores lakefile options -- put
#   set_option autoImplicit false
# at the top of every probe so it elaborates like the library does.
cd /home/mischa/projects/PhysProof || exit 2
while pgrep -x lean4checker >/dev/null 2>&1; do sleep 10; done
LOCKDIR=/tmp/claude-1000/-home-mischa-projects-PhysProof/fae2d896-3e92-4d93-8850-cae661f3a80a/scratchpad/probe-slots
mkdir -p "$LOCKDIR"
while true; do
  for i in 1 2 3 4 5; do
    exec {fd}>"$LOCKDIR/slot$i"
    if flock -n "$fd"; then
      timeout 900 lake env lean "$@"
      rc=$?
      flock -u "$fd"; exec {fd}>&-
      exit $rc
    fi
    exec {fd}>&-
  done
  sleep 3
done
