#!/usr/bin/env bash
# R2-verify: REHEARSAL of R2's REGENERATE.md on a COPY of the merged tree, in the scratchpad (outside every git
# worktree), no network (unshare -r -n), git/curl/lake/lean/... stubbed, only the 22 generators + the modules they
# load copied (no emit.sh in the sandbox). Inputs: merge worktree's PhysProof/ (read only), apply.py's merged
# stores from R2-verify/dryrun/tree (so .sorry-db is the file apply.py would write), worktree's allowlists.
set -u
WT=/home/mischa/projects/.physproof-merge-s913
V=$WT/META/s913-mac-merge/resolve/R2-verify
SP=/tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad
S=$SP/r2v-rehearsalB
rm -rf "$S" "$SP/r2v-stubs3"; mkdir -p "$S/scripts" "$S/data" "$SP/r2v-stubs3"
GEN="sorry-scan.sh scan-references.py audit-scan.sh detect-axiom-discharge.py detect-conditional-form.py detect-exfalso-vacuous.py detect-unused-hypothesis.py detect-conclusion-defeq-axiom.py detect-construction-tautology.py detect-degenerate-witness.py detect-dimensional-inconsistency.py detect-totalised-operator-axiom.py detect-allsets-quantification.py axiom-stratification.py axiom-dependency-matrix.py export-module-import-graph.py extract-sketches.py validate-statements.py triage-statements.py mathlib-gaps.py effort-check.py extract-experiment-benchmark.py"
MODS="_lean_decl_re.py _ledger_lists.py _atomic_json.py _sorry_classify.py plg_lib.py detect-kernel-trust-extension.py"
OUTS=".sorry-db .references-db .audit-db .axiom-discharge-report.json .conditional-form-report.json .exfalso-vacuous-report.json .unused-hypothesis-report.json .conclusion-defeq-report.json .construction-tautology-report.json .degenerate-witness-report.json .dimensional-consistency-report.json .totalised-operator-axiom-report.json .allsets-quantification-report.json .axiom-stratification.json .axiom-dependency-matrix.json .module-import-graph.json .sketch-db.json .statement-validation.json .triage-report.json .mathlib-gaps.json .effort-summary.json data/experiment-benchmark.json"
INS=".contagion-db .conditional-form-allowlist.json .refused-escapes.json .refuted-axioms.json"
cp -a "$WT/PhysProof" "$S/PhysProof"
for g in $GEN $MODS; do cp "$WT/scripts/$g" "$S/scripts/$g" || echo "MISSING scripts/$g"; done
for f in $OUTS; do cp "$V/dryrun/tree/$f" "$S/$f" || echo "MISSING dryrun $f"; done
for f in $INS; do if [ -f "$V/dryrun/tree/$f" ]; then cp "$V/dryrun/tree/$f" "$S/$f"; elif [ -f "$WT/$f" ]; then cp "$WT/$f" "$S/$f"; echo "input $f taken from the worktree (not an R2 path)"; else echo "note: input $f absent"; fi; done
( cd "$S" && find PhysProof -name '*.lean' | wc -l | sed 's/^/lean files copied: /' )
for c in git curl wget lake lean ssh scp rsync nc wrangler npx node make; do
  printf '#!/bin/sh\necho "STUB-CALLED %s $*" >> %s/stub-calls.log\nexit 97\n' "$c" "$SP/r2v-stubs3" > "$SP/r2v-stubs3/$c"; chmod +x "$SP/r2v-stubs3/$c"
done
: > "$SP/r2v-stubs3/stub-calls.log"
mkdir -p "$S/.pre/data"; for f in $OUTS; do cp "$S/$f" "$S/.pre/$f"; done
cd "$S" || exit 1
export GIT_CEILING_DIRECTORIES="$SP" PATH="$SP/r2v-stubs3:$PATH"
run() { local name="$1"; shift; touch "$S/.marker"; sleep 1
  unshare -r -n "$@" > "$S/.run-$name.out" 2> "$S/.run-$name.err"; local rc=$?
  local wrote; wrote=$(find . -newer "$S/.marker" -type f ! -name '.run-*' ! -path './.pre/*' ! -name '.marker' | sort | tr '\n' ' ')
  echo "[$name] exit $rc | wrote: $wrote | stderr tail: $(tail -1 "$S/.run-$name.err" | cut -c1-140)"; }
echo "[01] SKIPPED (variant B: .sorry-db left as apply.py builds it)"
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
echo "stub calls:"; cat "$SP/r2v-stubs3/stub-calls.log"; echo "(end stub calls)"
echo "sorry-scan stdout tail:"; tail -6 "$S/.run-01.out"
