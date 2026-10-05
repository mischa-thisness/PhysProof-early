# R2-verify — exact corrections to R2/REGENERATE.md

Author: Claude Fable (Linux seat), verifier of unit R2. Written 2026-10-05 (local, -0600).
Basis: `../regen_control_run.out`, `../regen_control_diff.out`, `../sorry-scan-alone-on-THEIRS2.out`,
`../regen_rehearsal_run.out`, `../regen_rehearsal_diff.out`, `../regen_rehearsal_run_B.out`,
`../regen_rehearsal_diff_B.out`, `../regen_static_scan.out` (all MEASURED in a sandbox outside every
worktree, no network, git/curl/lake/lean stubbed and never called).

## F1 (MAJOR) — delete row 1. `bash scripts/sorry-scan.sh` must NOT be run alone before the merge commit

Replace the whole row `| 1 | .sorry-db | bash scripts/sorry-scan.sh | …` by nothing, renumber, and change
"22 stores" to "21 stores" in the title line, in §1 and in the post-check sentence. Add to §3
("Deliberately NOT on the list") this row:

| `.sorry-db` | `scripts/sorry-scan.sh` | The scan alone is not a regeneration of this file. MEASURED twice in a sandbox: on the Mac tree 39e63df19 with its own committed `.sorry-db`, and on a copy of the merged tree with apply.py's merged `.sorry-db`: the scan removes `proof_kind` from 39 records (all 32 `permanent` and all 7 `open`), changes `stats.done` 649 -> 663 and drops `stats.done_source` and `stats.done_scanner_raw`. Those fields belong to `classify-proof-kind.py`, which the close-out runs after the scan and which needs the census of a built tree. `scripts/sorry-db-guard.sh` says the same in its header ("NEVER the scan alone, which strips the 26 permanent-by-design proof_kind tags"). apply.py's merged `.sorry-db` stays as built (history intact, `stats.done` 649, nodes[] and `line` numbers of the Mac tree) until the session-917 close-out runs scan + classifier. |

Replace the paragraph "Expected values worth checking after #1 and #14 …" by:

> Expected value after the stratification row: `.axiom-stratification.json` `stats.total_axioms` 147
> (MEASURED in the rehearsal on a copy of the merged tree, 2026-10-05 ~09:10 MDT; it must be re-read after
> the real run because the Lean tree may still change).

Replace the paragraph "Order dependence with apply.py: …" by:

> Order: run apply.py FIRST and stage its outputs, then this list. Eleven rows read `.sorry-db`
> (conditional-form, conclusion-defeq, degenerate-witness, stratification, dependency-matrix, sketches,
> statement-validation, triage, mathlib-gaps, effort-summary, experiment-benchmark); they read apply.py's
> merged file. MEASURED: their outputs are identical with and without a preceding scan
> (`regen_rehearsal_diff_B.out`, last block), except `.construction-tautology-report.json`, which is not
> reproducible run to run (181 `stats.interface_lemma_examples[].owner` values differed between two runs on
> the same input; it does not read `.sorry-db`).
> If apply.py is run again after this list (for example because `--verify-snapshot` reported a changed
> input), run it with `--only-built` (fix/apply.guards.patch); without that flag it writes THEIRS2's blobs back
> over all 21 regenerated files.

In TABLE.tsv, row `.sorry-db`, last column: replace "EXCEPTION LIST (REGENERATE.md #1)" by
"NOT on the exception list (the scan alone strips classifier-owned fields; REGENERATE.md §3)".

## F2 (minor) — evidence the list did not state; add to §1 after the paragraph "Evidence level, stated plainly"

> Three generators execute a second script at import: `detect-conclusion-defeq-axiom.py:77-80`,
> `axiom-stratification.py:46-50` and `axiom-dependency-matrix.py:42-46` load
> `scripts/detect-kernel-trust-extension.py` through `importlib` (`exec_module`). Its module level is
> imports, constants and compiled regexes; its only write (`.kernel-trust-report.json`, line 1266) and its
> CLI are inside `main()`, which the `__name__` guard at line 1379 keeps from running (R2-verify, read by
> AST: `regen_static_scan.out`). `scan-references.py` imports `plg_lib.py`. None of the six loaded modules
> (`_lean_decl_re`, `_ledger_lists`, `_atomic_json`, `_sorry_classify`, `plg_lib`,
> `detect-kernel-trust-extension`) starts a process, opens a connection or writes a file at import.
> `scripts/_ledger_lists.py` exists only on the Linux line (absent at 39e63df19).

## F3 (minor) — files written beyond the 21 stores; replace the "After running:" sentence by

> Files a run creates besides the 21 stores (MEASURED): `scripts/__pycache__/` with six `.pyc` files
> (`_lean_decl_re`, `_ledger_lists`, `_atomic_json`, `_sorry_classify`, `plg_lib`,
> `detect-kernel-trust-extension`); the directory does not exist in the merge worktree today and is
> gitignored (`.gitignore:52`). Set `PYTHONDONTWRITEBYTECODE=1` to avoid it. Nothing else.
> Check after running (the worktree is mid-merge, so `git status --porcelain` lists hundreds of staged
> paths and cannot show what the run changed): with apply.py's outputs staged beforehand,
> `GIT_OPTIONAL_LOCKS=0 git -C /home/mischa/projects/.physproof-merge-s913 diff --name-only`
> (working tree against index) must list exactly the 21 paths, or fewer when a store came out unchanged.

## F4 (minor) — wording of §0 and of TABLE.tsv's rule text for the REGENERABLE class

"THEIRS2's blob = the Mac line's published session-916 close-out value; it describes the Mac tree at
39e63df19" is not true of every file. MEASURED: regenerated on the 39e63df19 tree with 39e63df19's own
scripts, four committed files come out different beyond timestamps —
`.construction-tautology-report.json` (`stats.proof_decls_scanned` 8611 committed, 8643 regenerated),
`.degenerate-witness-report.json` (`stats.files_scanned` 448 / 449), `.dimensional-consistency-report.json`
(448 / 449), `.totalised-operator-axiom-report.json` (`total_axioms` 151 / 149). For nine REGENERABLE paths
the THEIRS2 blob equals the CODEX blob (tip of 2026-09-28) and for two it equals BASE (TABLE.tsv column 3).
Replace the sentence by: "THEIRS2's blob = what the Mac line last committed for this path (for some paths
older than its session-916 close-out); it does not describe the merged tree."

## F5 (minor) — a sentence that is wrong about the mechanism

"If #1 is run, the two `blocks` values apply.py took from the main checkout … are re-derived from the
merged Lean headers anyway": `sorry-scan.sh` keeps an existing non-empty `blocks` (lines 467-474 preserve
it, line 813 derives it only `if not entry.get('blocks')`). The values are right for the merged tree
because the merged `BorelGradeUnbounded.lean` header reads `blockedBy: borel_grade_calculus,
spectral_measure_uniqueness` (MEASURED in the worktree, line 7), not because a scan would recompute them.
With row 1 deleted the sentence goes too.
