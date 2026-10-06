#!/bin/bash
# s919 gauge-division adversarial check runner.
# Usage: run.sh main|wt <file.lean-relative-to-check-dir-or-abs> <outfile>
#  main: the literal probe.sh (main tree, unpatched oleans: the BEFORE state)
#  wt:   the same semaphore/lean4checker-wait/timeout as probe.sh, but `lake env lean`
#        runs in the repair worktree, whose .lake/build holds the patched oleans
#        (probe.sh hard-codes the main tree, and `lake env` puts main's build first on
#        LEAN_PATH, so the patched oleans are unreachable through it).
C=/home/mischa/projects/PhysProof/META/s919-scope/repair/gauge-division-check
W=/home/mischa/projects/PhysProof/.claude/worktrees/wf_97f5dd96-6f2-1
OPTS="-DautoImplicit=false -DrelaxedAutoImplicit=false -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 -Dweak.linter.mathlibStandardSet=true"
mode=$1; f=$2; out=$3
start=$(date +%s)
if [ "$mode" = main ]; then
  bash /home/mischa/projects/PhysProof/META/s919-scope/axiom-sweep/probe.sh $OPTS "$f" > "$out" 2>&1
  rc=$?
else
  cd "$W" || exit 2
  while pgrep -x lean4checker >/dev/null 2>&1; do sleep 10; done
  LOCKDIR=/tmp/claude-1000/-home-mischa-projects-PhysProof/fae2d896-3e92-4d93-8850-cae661f3a80a/scratchpad/probe-slots
  mkdir -p "$LOCKDIR"
  rc=
  while [ -z "$rc" ]; do
    for i in 1 2 3 4 5; do
      exec {fd}>"$LOCKDIR/slot$i"
      if flock -n "$fd"; then
        timeout 900 lake env lean $OPTS "$f" > "$out" 2>&1
        rc=$?
        flock -u "$fd"; exec {fd}>&-
        break
      fi
      exec {fd}>&-
    done
    [ -z "$rc" ] && sleep 3
  done
fi
echo "rc=$rc secs=$(( $(date +%s)-start ))" >> "$out"
