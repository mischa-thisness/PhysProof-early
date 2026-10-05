# R2 — REGENERATE.md: the exception list (regenerable stores that MAY be rebuilt in the merge worktree before the merge commit)

Author: Claude Fable (Linux seat), unit R2. Written 2026-10-05 (local, -0600).
**Nothing in this file was run by this unit.** The orchestrator runs these after ALL resolutions are applied (they read the merged Lean tree and each other's outputs).

Legend: MEASURED = I ran the quoted grep / read the quoted lines in `/home/mischa/projects/.physproof-merge-s913/scripts/`. INFERRED = from docstrings or from what the grep did not find.

## 0. Default for every REGENERABLE file (54 paths, TABLE.tsv)

apply.py puts THEIRS2's blob (`39e63df19`) at the path. That blob is the Mac line's published session-916 close-out value: **it describes the Mac tree at its close-out, not the merged tree.** The main checkout's dirty copy is not taken (it is a session-start snapshot of 2026-09-29 10:16-10:21, older than the two axiom-retiring commits; `regen_audit.out` lists, per file, every value it holds that neither BASE nor THEIRS2 holds — all scan-derived). Every one of them is rewritten on this machine at the session-917 close-out (`make end`) or the next `make session`; TABLE.tsv column 6 names the generator per file.

## 1. How the exception list was chosen

A generator is on the list only if all of these hold:

1. zero matches (MEASURED) for the pattern
   `subprocess|os\.system|os\.popen|Popen|urllib|requests|http\.client|socket|curl|wget|emit|\blake\b|wrangler|rev-parse|git-common-dir|\bgit |\bssh\b|\bscp\b|rsync|\bnc\b`
   in its file — apart from the comment/docstring hits quoted in the table. So it starts no process, opens no connection, and cannot reach `scripts/emit.sh`;
2. it resolves the project root from its own location or the current directory, not through git (MEASURED: `PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))` or `LEAN_DIR="PhysProof"` relative to cwd) — so run from the worktree it reads and writes the worktree;
3. its inputs are tracked files that exist after the resolutions are applied, and none of its inputs is a build-derived store that is itself stale (this removed `detect-witness-depth.py`, which reads `.proof-kind-summary.json`, and `axiom-contagion.py`, which reads `.kernel-sorry-db`).

Evidence level, stated plainly: for `sorry-scan.sh`, `audit-scan.sh` and `signature-registry.py` I read the head, the history-carrying section and the write section; for the other generators the evidence is the zero-match grep, the root-resolution line, the write site and the lifecycle's own invocation line. **I did not read every line of the 21 generators.** Imported helper modules (`_lean_decl_re`, `_ledger_lists`, `_atomic_json`, `_sorry_classify`) were not opened. The unit that runs these should read each before running it (hard rule 2).

A first, looser scan (pattern also containing `http[s]?://`) hit once each in `scan-references.py` and `extract-experiment-benchmark.py`; the strict pattern above (which has `urllib|requests|http\.client|socket|curl|wget`) hits neither, so those were URL strings, INFERRED — I did not open the two lines.

All commands: `cd /home/mischa/projects/.physproof-merge-s913` first (several write to a cwd-relative path). None takes a network or lake step. Exit status of a detector may be non-zero when it has findings; that is not a failure to write.

## 2. The list, in dependency order

| # | file written | exact command | reads (grep of the script for state-file names; INFERRED complete) | pattern hits (MEASURED) | write site (MEASURED) |
|---|---|---|---|---|---|
| 1 | `.sorry-db` | `bash scripts/sorry-scan.sh` | `PhysProof/**/*.lean`, the existing `.sorry-db` (history carried over: "if field in old and old[field]: entry[field] = old[field]", sorry-scan.sh ~476) | 2, both comments: `21:# lake-build.sh). The pre-commit hook and the session loop both run scans;` and `146:  # REGRESSION" branch cannot be reached. Invisible in git because` | `886: json.dump(db, f, indent=2)` / `887: os.replace(tmp_file, db_file)`; takes `.sorry-db.lock` (flock, gitignored), may leave `.sorry-db.bak` (gitignored) |
| 2 | `.references-db` | `python3 scripts/scan-references.py` | `PhysProof/**/*.lean` @dashboard blocks | 0 | `228: json.dump(db, f, indent=2)` / `229: os.replace(tmp_file, db_file)` (cwd-relative) |
| 3 | `.audit-db` | `bash scripts/audit-scan.sh` | `PhysProof/**/*.lean` @audit tags | 0 | `349: json.dump(db, f, indent=2)` / `350: os.replace(tmp_file, db_file)` |
| 4 | `.axiom-discharge-report.json` | `python3 scripts/detect-axiom-discharge.py` | Lean tree | 0 | `285: with open(REPORT_PATH, "w")` (skipped only when `--root` is given: `249: skip_report_write = args.root is not None`) |
| 5 | `.conditional-form-report.json` | `python3 scripts/detect-conditional-form.py` | Lean tree, `.sorry-db`, `.conditional-form-allowlist.json` | 0 | `707: with open(REPORT_PATH, "w")` (same `--root` rule, line 634) |
| 6 | `.exfalso-vacuous-report.json` | `python3 scripts/detect-exfalso-vacuous.py` | Lean tree | 0 | `214` (same rule, line 187) |
| 7 | `.unused-hypothesis-report.json` | `python3 scripts/detect-unused-hypothesis.py` | Lean tree | 0 | `433` (same rule, line 407) |
| 8 | `.conclusion-defeq-report.json` | `python3 scripts/detect-conclusion-defeq-axiom.py` | Lean tree, `.sorry-db`, `.axiom-discharge-report.json` (so after #4) | 0 | `492: with open(REPORT, "w", encoding="utf-8")` |
| 9 | `.construction-tautology-report.json` | `python3 scripts/detect-construction-tautology.py` | Lean tree | 0 | `1473` (`if not corpus_mode`) |
| 10 | `.degenerate-witness-report.json` | `python3 scripts/detect-degenerate-witness.py` | Lean tree, `.sorry-db`, `.refused-escapes.json` | 0 | `764` (`if not corpus_mode`) |
| 11 | `.dimensional-consistency-report.json` | `python3 scripts/detect-dimensional-inconsistency.py` | Lean tree | 0 | `1376` (`if not corpus_mode`) |
| 12 | `.totalised-operator-axiom-report.json` | `python3 scripts/detect-totalised-operator-axiom.py` | Lean tree | 0 | `345` (same `--root` rule, line 300) |
| 13 | `.allsets-quantification-report.json` | `python3 scripts/detect-allsets-quantification.py` | Lean tree | 0 | `498: REPORT.write_text(json.dumps(report, indent=2))` |
| 14 | `.axiom-stratification.json` | `python3 scripts/axiom-stratification.py` | Lean tree (`Axioms/`), `.sorry-db` (after #1), `.contagion-db` (NOT regenerated here: THEIRS2's blob), `.refuted-axioms.json` | 0 | `740: json.dump(output, f, indent=2, ensure_ascii=False)` |
| 15 | `.axiom-dependency-matrix.json` | `python3 scripts/axiom-dependency-matrix.py` | Lean tree, `.sorry-db`, `.contagion-db` (THEIRS2's blob); imports `yaml` (present here: 6.0.3) | 0 | `1192: with open(outpath, "w")` (the non-`--json` branch) |
| 16 | `.module-import-graph.json` | `python3 scripts/export-module-import-graph.py` | `PhysProof/**/*.lean` import lines | 3, all the English verb in the docstring: `6:and emits a dependency-graph JSON…`, `18:## What it emits`, `31:Not emitted (deliberately…` | `290: with open(args.output, "w")` (`if not args.no_write`) |
| 17 | `.sketch-db.json` | `python3 scripts/extract-sketches.py --json > /dev/null` (the close-out's invocation, end-session.sh:397) | Lean tree, `.sorry-db` | 0 | `248: json.dump(report, f, indent=2)` |
| 18 | `.statement-validation.json` | `python3 scripts/validate-statements.py` | `.sorry-db`, Lean tree | 0 | `456`; prints `Saved to …` |
| 19 | `.triage-report.json` | `python3 scripts/triage-statements.py --json > /dev/null` (end-session's invocation) | `.sorry-db`, `.contagion-db` (THEIRS2's blob) | 0 | via `_atomic_json.write_json` |
| 20 | `.mathlib-gaps.json` | `python3 scripts/mathlib-gaps.py --json > /dev/null` (start-session's invocation) | `.sorry-db`, Lean tree | 0 | `419`; prints `Saved to …` |
| 21 | `.effort-summary.json` | `python3 scripts/effort-check.py --write-json .effort-summary.json` (end-session.sh:405) | `.sorry-db` (attempt history) | 0 | `631: with open(out_path, "w")` |
| 22 | `data/experiment-benchmark.json` | `python3 scripts/extract-experiment-benchmark.py` | Lean tree @dashboard blocks, `.sorry-db`; imports `yaml` | 0 | `432: json.dump(benchmark, f, indent=2)` |

After running: `git -C /home/mischa/projects/.physproof-merge-s913 status --porcelain` must show only these 22 paths changed by the run (plus gitignored `.sorry-db.lock` / `.sorry-db.bak`); anything else means a generator wrote more than its row says — stop and restore.

Expected values worth checking after #1 and #14 (from fleet-1 S1, MEASURED there, not re-measured here): `.sorry-db` stats open 7, permanent 32, done 649, 864 records; `.axiom-stratification.json` total 147 axioms. apply.py's own check holds on the pre-regeneration pair: last `.proof-metrics-db` entry `theorems_with_sorry` 39 == `stats.open + stats.permanent`.

Order dependence with apply.py: run apply.py FIRST. #1 carries `sorrys[]` history from the `.sorry-db` it finds; that must be apply.py's merged file. If #1 is run, the two `blocks` values apply.py took from the main checkout and the `borel_grade_unbounded` node text are re-derived from the merged Lean headers anyway.

## 3. Deliberately NOT on the list

| file | generator | why not now |
|---|---|---|
| `.signature-registry`, `.signature-drift.json` | `scripts/signature-registry.py` (pattern hits 0) | The registry is the drift BASELINE: every run overwrites it (`write_json(REGISTRY_FILE, {'generated': …, 'signatures': current_sigs})`, after line 527). Re-running it in the worktree would silently reset the baseline and erase the comparison "Mac tree at 916 vs merged tree". Fleet-1 S1 prepared a non-writing comparison (`understand/S1/sigcheck-merged.sh`). First real run: `make session` for 917. |
| `.contagion-db`, `.contagion-heatmap.json`, `.priority-ranking.json` | `axiom-contagion.py`, `contagion-priority.py` | read `.kernel-sorry-db`, which is build-derived (THEIRS2's copy carries a Mac `lean_max_mtime`). |
| `.witness-depth-report.json` | `detect-witness-depth.py` | reads `.proof-kind-summary.json` (census-derived). Its 4 "net" hits are the identifier `depth_curly`, not network code. |
| `.axiom-closure-census.json`, `.kernel-sorry-db`, `.genuine-closure-report.json`, `.warrant-empty-report.json`, `.proof-kind-summary.json`, `.proof-kind-summary.prev.json`, `.trust-factors.json`, `.trust-factors.prev.json`, `.trust-weighted.json`, `.honesty-self-test.json`, `.kernel-trust-report.json`, `.name-existence-report.json`, `.name-claim-report.json`, `.rigor-suite.json` | census / classifier chain | need oleans of the merged tree (`lake env lean`), or spawn subprocesses, or mention emit/lake in ways I did not read through. Close-out. |
| `.temporal-state.json`, `.governance-state.json`, `.blocker-reverify-report.json`, `.calibration-delta.json`, `.directive-audit.json`, `.emission-analytics.json`, `.plg-confidence.json`, `.strategy-index.json`, `.sorry-db.prev-briefing`, `.briefing-section-manifest.json` | session-lifecycle snapshots | describe a session moment (date, budget, commits in 24 h, the previous briefing), not the tree; several reference emit or git. Written by `make session` / `make end` on this machine. |
| `.progress-observatory.json`, `.session-continuity.json` | `build-progress-observatory.py`, `build-session-continuity.py` | both embed `git rev-parse HEAD` (`_session_continuity.py:327`), which before the merge commit is not the merged revision. `.session-continuity.json` must be rebuilt if another unit adds `JOURNAL/continuity` records; per fleet-2 X1b only `make deploy` rebuilds it and `make end` publishes the tracked copy as-is — an open risk for the unit that owns continuity records, not resolved here. |
| `.modesty-audit-report.json` | `detect-modesty-drift.py` | unchanged by either line (THEIRS2 == BASE); main's dirty copy stays in place at landing. |
