#!/usr/bin/env bash
# R2-verify: CONTROL experiment for R2's REGENERATE.md. Runs the 22 listed commands on a scratch export of
# THEIRS2 (39e63df19) placed OUTSIDE every git worktree, with no network (unshare -r -n), with git/curl/lake/lean/...
# replaced by logging stubs, and with ONLY the 22 generators + the 6 modules they load exported (no emit.sh exists there).
# Purpose: (a) which files each command writes; (b) does it reproduce the Mac line's committed file modulo timestamps.
set -u
SP=/tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad
S=$SP/r2v-regen
REF=39e63df19
rm -rf "$S" "$SP/r2v-stubs"; mkdir -p "$S" "$SP/r2v-stubs"
GEN="sorry-scan.sh scan-references.py audit-scan.sh detect-axiom-discharge.py detect-conditional-form.py detect-exfalso-vacuous.py detect-unused-hypothesis.py detect-conclusion-defeq-axiom.py detect-construction-tautology.py detect-degenerate-witness.py detect-dimensional-inconsistency.py detect-totalised-operator-axiom.py detect-allsets-quantification.py axiom-stratification.py axiom-dependency-matrix.py export-module-import-graph.py extract-sketches.py validate-statements.py triage-statements.py mathlib-gaps.py effort-check.py extract-experiment-benchmark.py"
MODS="_lean_decl_re.py _ledger_lists.py _atomic_json.py _sorry_classify.py plg_lib.py detect-kernel-trust-extension.py"
OUTS=".sorry-db .references-db .audit-db .axiom-discharge-report.json .conditional-form-report.json .exfalso-vacuous-report.json .unused-hypothesis-report.json .conclusion-defeq-report.json .construction-tautology-report.json .degenerate-witness-report.json .dimensional-consistency-report.json .totalised-operator-axiom-report.json .allsets-quantification-report.json .axiom-stratification.json .axiom-dependency-matrix.json .module-import-graph.json .sketch-db.json .statement-validation.json .triage-report.json .mathlib-gaps.json .effort-summary.json data/experiment-benchmark.json"
INS=".contagion-db .conditional-form-allowlist.json .refused-escapes.json .refuted-axioms.json"
paths="PhysProof"
for g in $GEN $MODS; do GIT_OPTIONAL_LOCKS=0 git -C /home/mischa/projects/PhysProof cat-file -e $REF:scripts/$g 2>/dev/null && paths="$paths scripts/$g" || echo "note: scripts/$g absent at $REF"; done
for f in $OUTS $INS; do GIT_OPTIONAL_LOCKS=0 git -C /home/mischa/projects/PhysProof cat-file -e $REF:$f 2>/dev/null && paths="$paths $f" || echo "note: $f absent at $REF"; done
GIT_OPTIONAL_LOCKS=0 git -C /home/mischa/projects/PhysProof archive $REF $paths | tar -x -C "$S"
for c in git curl wget lake lean ssh scp rsync nc wrangler npx node make; do
  printf '#!/bin/sh\necho "STUB-CALLED %s $*" >> %s/stub-calls.log\nexit 97\n' "$c" "$SP/r2v-stubs" > "$SP/r2v-stubs/$c"; chmod +x "$SP/r2v-stubs/$c"
done
: > "$SP/r2v-stubs/stub-calls.log"
mkdir -p "$S/.committed"; for f in $OUTS; do mkdir -p "$S/.committed/$(dirname $f)"; cp "$S/$f" "$S/.committed/$f" 2>/dev/null; done
cd "$S" || exit 1
export GIT_CEILING_DIRECTORIES="$SP" PATH="$SP/r2v-stubs:$PATH" PYTHONDONTWRITEBYTECODE=
run() {  # name, command...
  local name="$1"; shift
  touch "$S/.marker"; sleep 1
  unshare -r -n "$@" > "$S/.run-$name.out" 2> "$S/.run-$name.err"; local rc=$?
  local wrote; wrote=$(find . -newer "$S/.marker" -type f ! -name '.run-*' ! -path './.committed/*' ! -name '.marker' | sort | tr '\n' ' ')
  echo "[$name] exit $rc | wrote: $wrote"
}
run 01 bash scripts/sorry-scan.sh
run 02 python3 scripts/scan-references.py
run 03 bash scripts/audit-scan.sh
run 04 python3 scripts/detect-axiom-discharge.py
run 05 python3 scripts/detect-conditional-form.py
run 06 python3 scripts/detect-exfalso-vacuous.py
run 07 python3 scripts/detect-unused-hypothesis.py
run 08 python3 scripts/detect-conclusion-defeq-axiom.py
run 09 python3 scripts/detect-construction-tautology.py
run 10 python3 scripts/detect-degenerate-witness.py
run 11 python3 scripts/detect-dimensional-inconsistency.py
run 12 python3 scripts/detect-totalised-operator-axiom.py
run 13 python3 scripts/detect-allsets-quantification.py
run 14 python3 scripts/axiom-stratification.py
run 15 python3 scripts/axiom-dependency-matrix.py
run 16 python3 scripts/export-module-import-graph.py
run 17 python3 scripts/extract-sketches.py --json
run 18 python3 scripts/validate-statements.py
run 19 python3 scripts/triage-statements.py --json
run 20 python3 scripts/mathlib-gaps.py --json
run 21 python3 scripts/effort-check.py --write-json .effort-summary.json
run 22 python3 scripts/extract-experiment-benchmark.py
echo "stub calls:"; cat "$SP/r2v-stubs/stub-calls.log"; echo "(end stub calls)"
echo "extra files in scratch root after all runs:"; ls -a "$S" | grep -v -E '^\.run-|^\.committed$|^\.marker$|^\.\.?$' | tr '\n' ' '; echo
ls -a "$S/scripts" | grep -v '\.py$\|\.sh$' | tr '\n' ' '; echo
