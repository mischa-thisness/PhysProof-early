# refute-retire-RET-07 findings

## F1 (info, REASONED via git show + python): RET-07 evidence on the census REPRODUCES
- `git show b17079352:.axiom-closure-census.json` and `git show fa82c1040:.axiom-closure-census.json`
  (current HEAD, a heartbeat commit touching no Lean) are byte-equivalent on the relevant fields:
  generated 2026-09-26T01:23:51Z, lean_max_mtime 1790385563 (=2026-09-26T01:19Z), scanned 20635,
  impure_count 739; `PhysProof.stones_theorem_bijection_nontrivial_axiom` present under BOTH
  `impure` (axioms=[itself]) and `carriers` (carriers=[itself, PhysProof.stones_theorem_unconditional]).
- Working-tree copy: generated 2026-09-29T16:44:14Z (mtime 10:44:14 -0600), lean_max_mtime
  1790699656 (=16:34:16Z), scanned 20765, impure_count 737; same two entries present.
- Commit b17079352 time: 2026-09-29T11:33:29-06:00 (=17:33Z). StonesTheorem.lean working-tree mtime
  11:28:07 -0600. So both the committed and the working-tree census predate the landing. CONFIRMED.

## F2 (info, REASONED): RET-07 evidence on the stratification REPRODUCES, with one line-number precision error
- `.axiom-stratification.json` @ b17079352 and @ fa82c1040: generated 2026-09-26T01:21:51Z, stats.total_axioms 149,
  axioms[] entry {name: stones_theorem_bijection_nontrivial_axiom, line: **2950**, level 2, level_name "Mathlib Debt",
  reason "Listed in PhysProof.Axioms.mathlibDebtItems"}; 43 trust_scores nodes carry it in axioms_in_closure; 44 mentions.
- Working-tree copy: generated 2026-09-29T17:00:04Z (mtime 11:00:04 -0600 < commit 11:33), total_axioms 148,
  entry line **2987**, 43 nodes, 44 mentions.
- Names in this file are BARE (no `PhysProof.` prefix); a fully-qualified grep reads 0 — RET-07's counts are of the bare name.
- Precision: RET-07 says "at the old line 2987" for the HEAD copy; the HEAD copy says line 2950 (the axiom's line in the
  2026-09-26 tree, verified: `git show 5299f11f7:…StonesTheorem.lean | sed -n 2950p` = `axiom stones_theorem_bijection_nontrivial_axiom`).
  2987 is the line in 4ca183f9f (verified) and in the working-tree copy. Not a substantive error.

## F3 (info, REASONED): the suggested fix's targets exist and do what the fix says
- Makefile:1491 `axiom-carriers: python3 scripts/axiom-closure-census.py --summary`; Makefile:920 `stratification:` → `python3 scripts/axiom-stratification.py`.
- Census cache rule (`cache_usable`): reused only if cached lean_max_mtime == live tree max mtime (|Δ|<1e-6). Live = 1790702887.79
  (17:28:07Z, StonesTheorem.lean) vs cached 1790699656.24 → `cache_usable` = False, so plain `make axiom-carriers` regenerates (no --force needed).
- `scripts/end-session.sh:396` runs axiom-stratification.py and `:445` runs axiom-closure-census.py → `make end` regenerates both. CONFIRMED.

## F4 (info, REASONED — python re-run, output redirected): stratification regeneration reproduces RET-07 exactly
`ret07_regen_redirected.py … strat` (imports scripts/axiom-stratification.py via importlib, monkeypatches OUTPUT to the
scratchpad; the script's only write site is line 739 `open(OUTPUT,'w')`; `__main__` guard present): total_axioms **147**,
bare-name mentions **0**, trust_scores nodes carrying it **0**. Tracked `.axiom-stratification.json` mtime before/after
identical (11:00:04.322675063 -0600). 148 → 147 = exactly the Stone entry dropped.

## F5 (info, KERNEL-CHECKED via live collectAxioms sweep, rc=0, output redirected): census regeneration drops the Stone name entirely
`ret07_regen_redirected.py … census` (CENSUS_PATH and PURE_PATH monkeypatched to the scratchpad; `--force --timeout 280`;
runs `lake env lean` on the script's own collectAxioms query, lock-free): rc 0 in 99 s; generated 2026-09-29T17:49:30Z,
scanned 20883, impure_count 736; `PhysProof.stones_theorem_bijection_nontrivial_axiom` in impure: False, in carriers: False,
any mention: 0; `PhysProof.stones_theorem_unconditional` in impure: False; BOTH names present in pure_names. Tracked
`.axiom-closure-census.json` / `.axiom-closure-pure.json` mtimes unchanged (10:44:14 -0600). `.axiom-closure-pure.json` is
gitignored (.gitignore:89), so it is not a "tracked" stale file; the census is.

## F6 (low, REASONED): the suggested fix is correct but INCOMPLETE — a third tracked report carries the same stale reading and `make end` does not regenerate it
`.genuine-closure-report.json` (tracked; working tree generated 2026-09-29T16:44:59Z, HEAD copy 2026-08-17) still has
findings[81] = {full_name PhysProof.stones_theorem_unconditional, StonesTheorem.lean:3343, axioms
[PhysProof.stones_theorem_bijection_nontrivial_axiom], buckets [project-axiom], level 2} and an `axiom_hits` key for the Stone
name (3 mentions). Only scripts/genuine-closure-check.py writes it (consumed by scripts/compose-briefing.py); end-session.sh
runs the stratification (:396), the census (:445), classify-proof-kind (:447), trust-factor (:449), trust-weighted (:480) but
NOT genuine-closure-check. `make genuine-closure-check` (Makefile:1494) runs the census first and then the check, so it
self-refreshes. Corrected fix: `make axiom-carriers && make stratification && make genuine-closure-check` (or `make end` PLUS
`make genuine-closure-check`).

## F7 (info, REASONED): the fix's rationale "before any detector consumes the cached census" is slightly overstated for the two detectors the retire lens named
- `make genuine-closure-check` regenerates the census before reading it (Makefile:1494 chains axiom-closure-census.py --summary).
- `scripts/detect-warrant-empty.py` reads the cached census but (docstring :27-38, `census_freshness` :97) prints a STALE banner and
  records `census_fresh=false` when lean_max_mtime ≠ tree mtime; and it reports carriers of REFUTED axioms only — the Stone name has
  0 mentions in `.refuted-axioms.json`, so it would never name it. Its working-tree report: census_fresh True (at 16:44, when the
  census matched the tree), Stone mentions 0.
- The consumer that reads the tracked census file directly with no freshness check is scripts/push-dashboard.sh:592 (dashboard
  carrier numbers). classify-proof-kind.py:68 reads it for the warrant_empty bucket (refuted axioms only; Stone not refuted).
- `--force` is NOT needed: `cache_usable(cached, live)` = False (cached 1790699656.24 vs live 1790702887.79), so plain
  `make axiom-carriers` re-runs the sweep.

## VERDICT: RET-07 NOT refuted. Severity low stands. Claim reproduces on both files at b17079352, at current HEAD fa82c1040
(heartbeat commit, no Lean), and in the working tree; regeneration drops the name (F4 python, F5 collectAxioms). Corrections:
HEAD stratification line is 2950 not 2987 (2987 is the working-tree copy / 4ca183f9f); names in the stratification are bare;
fix should add `make genuine-closure-check` for the third stale tracked report; no --force needed.
