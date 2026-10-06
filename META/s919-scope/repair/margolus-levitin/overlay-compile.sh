#!/bin/bash
# Compile against an olean overlay holding the PATCHED upstream modules (staged-olean recipe,
# memory s917): takes one slot of the same s919 probe semaphore as axiom-sweep/probe.sh, waits
# for any lean4checker replay, applies the lakefile leanOptions, prepends $OVERLAY to LEAN_PATH.
# usage: bash overlay-compile.sh <out.txt> <lean args...>   (OVERLAY, STAGE env vars required)
cd /home/mischa/projects/PhysProof || exit 2
out="$1"; shift
: "${OVERLAY:?}"
while pgrep -x lean4checker >/dev/null 2>&1; do sleep 10; done
LOCKDIR=/tmp/claude-1000/-home-mischa-projects-PhysProof/fae2d896-3e92-4d93-8850-cae661f3a80a/scratchpad/probe-slots
mkdir -p "$LOCKDIR"
start=$(date +%s)
while true; do
  for i in 1 2 3 4 5; do
    exec {fd}>"$LOCKDIR/slot$i"
    if flock -n "$fd"; then
      timeout 900 lake env bash -c 'LEAN_PATH="$0:$LEAN_PATH" exec lean "$@"' "$OVERLAY" \
        -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 \
        -Dweak.linter.mathlibStandardSet=true -DautoImplicit=false -DrelaxedAutoImplicit=false \
        -Dpp.unicode.fun=true "$@" > "$out" 2>&1
      rc=$?
      flock -u "$fd"; exec {fd}>&-
      echo "rc=$rc elapsed=$(( $(date +%s) - start ))s" >> "$out"
      exit $rc
    fi
    exec {fd}>&-
  done
  sleep 3
done
