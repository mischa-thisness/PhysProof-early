#!/usr/bin/env bash
U=$(cd "$(dirname "$0")" && pwd); P=/home/mischa/projects/PhysProof
run() { d="$U/envcheck/test-${1}--script-${2}"; mkdir -p "$d/tests" "$d/scripts"
  git -C $P show "${1}:tests/envcheck-wrapper-regression.sh" > "$d/tests/envcheck-wrapper-regression.sh"
  git -C $P show "${2}:scripts/envcheck.sh" > "$d/scripts/envcheck.sh"
  (cd "$d" && TMPDIR=$U/tmp timeout 120 bash tests/envcheck-wrapper-regression.sh > out.txt 2>&1; echo "test@${1} script@${2} rc=$? :: $(grep -v '^$' out.txt | tail -2 | tr '\n' ' ' | cut -c1-260)"); }
C=d9a7e1e9b; H=39e63df19
run $C $C; run $C $H; run $H $C; run $H $H
