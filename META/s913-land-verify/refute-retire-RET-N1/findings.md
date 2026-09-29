# findings — refute-retire-RET-N1

## F1 (REASONED, measured 2026-09-29 10:58 MDT): the working-tree census has ALREADY been regenerated post-landing
- `.axiom-closure-census.json` working-tree copy: `generated = 2026-09-29T16:44:14Z` (10:44 local), `lean_max_mtime = 1790699656.24` = 2026-09-29 10:34:16 local.
- Both stamps are AFTER `PhysProof/Targets/ItFromBitBridge.lean` mtime (10:31:38) and `BorelGradeUnbounded.lean` mtime (10:32:07).
- `carriers` (dict, 183 keys) contains NO key matching `mathlib_debt_spectralMeasure_vanishes_off_spectrum`.
- `impure` (dict, 737 keys) contains NO key matching `bit_implies_it_unconditional` nor the retired name.
- The finding's cited stamp `2026-09-29T16:18:48Z` is not the current file; the file was regenerated 26 min later. The finding's first sentence ("still list the retired name as a live axiom with carriers") is FALSE against the current tree.

## F2 (REASONED, reproduced): the regeneration was done by the `counts` lens, and the current cache is FRESH
- `META/s913-land-verify/counts/out.axiom-carriers.txt` (mtime 10:44): `axiom-closure-census (fresh): scanned 20765 … 20028 pure-kernel, 737 carry … 183 distinct axioms` — `make axiom-carriers` ran 100.9 s and rewrote the working-tree census + pure sibling.
- counts/findings.md F-C2a records exactly the pre-state RET-N1 describes: `pre (worktree census 2026-09-29T16:18Z, lean_max_mtime 1790388029)` = 2026-09-25 20:00 local. So RET-N1's evidence WAS accurate when written; it was overtaken ~26 min later.
- Read-only call through `importlib` of `scripts/axiom-closure-census.py`: `cur lean_max_mtime 1790699656.24 == census stamp == pure stamp`; `cache_usable: True`, `cache_pair_usable: True`. The tree's newest .lean is `StonesTheorem.lean` (1790699656.24). No regeneration is pending; `make axiom-carriers` at close-out would hit the cache.
- `.axiom-closure-pure.json` `pure_names` (20028) CONTAINS `PhysProof.bit_implies_it_unconditional`, `PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum`, `PhysProof.eq_unbOperatorB_of_spectralMeasure`, `PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet`.

## F3 (REASONED): the HEAD copies are the 2026-09-26 snapshot — that half of RET-N1 is CORRECT
- `git show HEAD:.axiom-closure-census.json`: generated 2026-09-26T01:23:51Z, lean_max_mtime 2026-09-25 19:19:23 local; `carriers['PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum'] = ['PhysProof.bit_implies_it_unconditional', 'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum']`; `impure['PhysProof.bit_implies_it_unconditional'].axioms = [that name]`. Last committed in 93871365e (s912).
- `.axiom-dependency-matrix.json`: generated 2026-09-26T01:22:15Z; `git status` shows it CLEAN (identical to HEAD) — so RET-N1's word "uncommitted" is WRONG for the matrix; it is the committed s912 copy, unchanged. It still lists `{name: PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum, file: ItFromBitBridge.lean, line: 467, level 2 physics, experiments_depending: 19}` and `matrix[name]` has 19 entries. Line 467 was `axiom …` at 45a20ce86; at HEAD the declaration is `theorem …` at line 481 (line 467 is now docstring prose). So the matrix IS stale — that half of RET-N1 is CORRECT.

## F4 (REASONED): the SUGGESTED FIX is already wired into `make end` since s911 — the finding does not say so
- `Makefile:309-310`: `end:` → `bash scripts/end-session.sh`.
- `scripts/end-session.sh:398` regenerates the matrix (`axiom-dependency-matrix.py`); `:445` regenerates the census (`axiom-closure-census.py`) with an s911 comment "refresh the kernel census first (the classifier's sorry_transitive and warrant_empty buckets fail open on a stale one)"; `:447` then runs `classify-proof-kind.py` which computes the warrant_empty bucket from the census (its docstring line 10).
- No consumer of the census runs before line 445 in end-session.sh: the parallel block at 418-440 runs detect-axiom-discharge / detect-exfalso-vacuous / detect-unused-hypothesis, none of which read the census (grep of `axiom-closure-census.json` across scripts/ hits only genuine-closure-check.py, detect-warrant-empty.py, build-proof-atlas.py, push-dashboard.sh, classify-proof-kind.py, and the census script itself).
- `make axiom-carriers` (Makefile:1490) runs ONLY the census script; it does NOT regenerate the matrix — the matrix is `make axiom-matrix` (Makefile:1203). RET-N1's parenthetical "(and the matrix regeneration)" is therefore load-bearing, not decorative.

## F5 (REASONED, reproduced by read-only dry-run): the committed matrix IS stale; regeneration drops exactly the retired name
- `timeout 120 python3 scripts/axiom-dependency-matrix.py --json` (stdout-only path, script lines 1157-1159; no file write, no subprocess/lake) → `matrix_dryrun.json` in this dir, rc=0. `git status` afterwards: only the pre-existing `M .axiom-closure-census.json` (the counts-lens regeneration); no tracked file touched by me.
- old (HEAD, 2026-09-26T01:22:15Z): total_axioms 151, physics 148, covered 61; `name` present in `axioms` and as a `matrix` key (19 experiments).
- new (dry-run 2026-09-29T17:02:14Z): total_axioms 150, physics 147, covered 60; `name` ABSENT from `axioms` and `matrix`. `axioms dropped = [PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum]`, `axioms added = []`.
- So the matrix half of RET-N1 reproduces exactly, and the delta is confined to the retirement.

## F6 (REASONED): residual exposure is the deploy path, not close-out
- `make deploy` → `scripts/deploy-dashboard.sh:860` → `push-dashboard.sh` with `SKIP_BUILD=1`; `push-dashboard.sh:636-640` ships `.axiom-dependency-matrix.json` AS-IS (`intelligence['axiom_matrix']`) and `:592-596` ships the census carriers AS-IS. Neither regenerates (memory: publish_path_measures_nothing).
- `make end` → `end-session.sh`: matrix regen `:398`, census regen `:445`, classifier `:447`, push `:1810` — correct order. So the stale matrix reaches production ONLY if `make deploy`/`push-dashboard.sh` runs before `make end` in this session.

## VERDICT
- refuted = false (partially reproduces), corrected severity = low.
- WRONG in RET-N1: (a) the working-tree census "still lists" the retired name — it was regenerated clean at 16:44Z by the counts lens (`make axiom-carriers`, 100.9 s) and `cache_pair_usable` is now True; (b) the matrix is described as "uncommitted" — it is the CLEAN committed s912 copy; (c) the suggested fix is presented as new, but `make end` has regenerated both files before their consumers since s911 (`end-session.sh:398`, `:445`), and `make axiom-carriers` does not regenerate the matrix at all (that is `make axiom-matrix`, Makefile:1203).
- RIGHT in RET-N1: HEAD copies of both files are the 2026-09-26 snapshot; the matrix (HEAD = working tree) attributes 19 experiments to the retired name at a line (467) that is now docstring prose (declaration is `theorem` at :481); regeneration removes exactly that entry.
- CORRECTED FIX: no extra census run is needed (cache fresh). Let `make end` regenerate the matrix (`end-session.sh:398`); the one thing to avoid is `make deploy` / `scripts/push-dashboard.sh` BEFORE `make end` this session — if a deploy must precede close-out, run `make axiom-matrix` first. Reword the finding: "committed" not "uncommitted" for the matrix; name `make axiom-matrix` rather than "the matrix regeneration".
