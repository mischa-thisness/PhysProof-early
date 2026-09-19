# refuted-debt-detector — implementation progress (s905, 2026-09-18)

Unit: prop-2026-08-12-012 (report-form detector) + prop-2026-08-12-014 (code parts
of the challenger's final_plan). Approval: queue record prop-2026-09-19-001.
Worktree: `.claude/worktrees/wf_2dd87230-c6f-3` (off main 587b1c88b). Nothing committed.
Diff: `META/expired-l2-impl-s905/refuted-debt-detector.diff` (the new file is
included via `git add -N`; the diff reverse-applies to the worktree and
forward-applies cleanly to pristine HEAD, checked with `patch --dry-run`).

STATUS: DONE (code + tests). Makefile lines NOT applied (off-limits); they are below.

## Files

| File | Change |
|---|---|
| `scripts/detect-refuted-called-debt.py` | NEW. prop-012 report-form detector + `--self-test`, `--gate`, `--mirrors`, `--json`, `--out` |
| `scripts/axiom-closure-census.py` | Lean query prints the module on PURE_NAME rows; `parse_query_output` (pure function); additive `module_totals`; cache miss on a census lacking it; `--self-test` gains (d) live sum invariants + (h1-h10) hermetic fixtures |
| `scripts/_warrant_lib.py` | additive `module_contamination()`; existing functions untouched |
| `scripts/detect-warrant-empty.py` | mtime freshness + STALE banner; by-module fraction table / `by_module` key; census-based registry-consistency advisory; new self-test fixtures |
| `scripts/audit-selftest-coverage.py` | `detect-warrant-empty` added to DETECTORS |
| `docs/RIGOR-DETECTORS.md` | "eleven" -> "twelve" at :325; short s905 section at the end |

Not touched: Makefile, `_warrant_lib` existing functions, `rigor-summary.py`,
INTEGRITY_CHECKS, any Lean file, any tracked data file. prop-014 step 1 (data refresh) SKIPPED as instructed.

## Makefile lines to apply by hand (with the diff)

prop-012, beside `warrant-empty-selftest` (Makefile:1250):

```make
# refuted-debt-prose (s905, prop-2026-08-12-012): prose calling a KERNEL-REFUTED
# axiom (.refuted-axioms.json, live + retired) "Mathlib debt". Report-form only;
# NOT in INTEGRITY_CHECKS until 3 clean runs (then a refuted-debt-prose-gate on --gate).
refuted-debt-prose: ; @python3 scripts/detect-refuted-called-debt.py
refuted-debt-prose-selftest: ; @python3 scripts/detect-refuted-called-debt.py --self-test
```

and extend the .PHONY at Makefile:1259 to
`.PHONY: warrant-empty warrant-empty-selftest statement-audit refuted-debt-prose refuted-debt-prose-selftest`.

prop-014 wiring:
- `rigor` (Makefile:1455-1470): new LAST line after `unrealized-clause`:
  `	@$(MAKE) --no-print-directory warrant-empty`
- `rigor-selftest` (Makefile:1515-1519): the loop list ends
  `detect-unrealized-clause detect-warrant-empty; do \`

COUPLING. The `audit-selftest-coverage.py` hunk and the `docs/RIGOR-DETECTORS.md` hunk
("runs all twelve", "now the LAST step of make rigor") presuppose the two
prop-014 Makefile lines. Land them in the same commit, or drop those two hunks.
Side effect to expect: `make rigor` will now rewrite the tracked
`.warrant-empty-report.json`, as `make warrant-empty` already does.

## Verification

- py_compile: all six touched scripts OK.
- `detect-refuted-called-debt.py --self-test`: 30 checks PASS (fixture registry +
  in-memory files through the production `scan_text`; runtime no-suppression mutant;
  must-error on empty, nameless, unparseable and missing registries; real-registry
  guard (7 names) and real-tree guard).
- `detect-warrant-empty.py --self-test`: 20 checks PASS (8 pre-existing + 12 new).
- `axiom-closure-census.py --self-test` (real Lean run, scratch mirror): PASS with
  (b), (c), (d) and h1-h10; (d) holds on the live census: 417 modules, sums
  pure 18905 and scanned 19650.
- Census invariance (plan step 2 VERIFY): HEAD and new scripts, both run `--force`
  against the same oleans in scratch mirrors. With {generated, module_totals} removed
  the census JSON is IDENTICAL, and the `.axiom-closure-pure.json` sidecar is identical
  (format unchanged). `module_totals` adds about 38 KB to the tracked census.
- classify-proof-kind input unchanged: `actionable_short_names` and `carrier_map`
  from HEAD and new `_warrant_lib` agree exactly on the fresh census and the tracked census.
- Live `detect-warrant-empty` (scratch mirrors; the worktree's tracked report untouched):
  - fresh census: 11 carriers / 9 actionable / headline 4 (= META/road-001-census-s905 expectation);
    by module PVMIntegration 9/221 = 0.041; advisory 0 stale members / 0 candidates.
  - tracked census (2026-09-09): NEW script prints the STALE banner + "denominator
    unavailable"; the HEAD script on the same file prints NO banner and reports 45/12 as
    current. That is the s905 instrument finding, reproduced and fixed.
  - pure sidecar absent: "CANNOT TELL — .axiom-closure-pure.json absent".
- Coverage audit (trace): the unrun analysis lines in both detectors are I/O and printing
  only (`run`, `_load_pure_names`, `_tree_lean_max_mtime`, `_utc`, `_print_table`,
  `mirror_markdown_files`), all exercised by the live runs above.
- Known limitation: mtime-equality freshness is content-blind. A fresh clone or a `touch`
  reads STALE even when content is identical, which errs in the safe direction and matches
  the census's own cache key.

## Mutants: 42 of 44 caught (scratch copies, one fresh mirror per mutant; unmutated controls green)

W1-W5 (_warrant_lib: drop sort, count-sort, denominator=1, artifacts in numerator,
fabricated denominator), D1-D13 (freshness x4, `_hypothesis`/`_general`/`_axiom` strip,
`_refuted` suffix, single-pass strip, self-carrier requirement, registered exclusion,
stale-member off, cannot-tell hidden), C1 (REAL Lean run: query drops the PURE_NAME
module column -> "(d) sum(module pure) 0 != pure 18905"), C2-C6 (parser books to '?',
cache ignores module_totals, each of the three invariants dropped), N1 (the plan's
hand-planted regression: suppression alternation deleted), N2 (+-2 window suppression),
N3-N18 (name boundary, loosened debt regex, line join, leader strip, dedupe, quote
removed, any-vs-all quote, retired[] dropped, zero-name fails open, gate never / gate
counts unnamed, window 3, both mirror filters, double-count guard, unnamed suppression):
all CAUGHT.
Not caught, by design: C7 (drop the live (d) invariants) survives on a consistent live
census. The C1+C7 composite also survives, which shows that (d) is what catches C1: (d)
is a real-subject check that fires on corrupted live data.

## First run of the new detector, read against source (new_detector_first_run)

NAMED: 19 line-hits (22 name-hits) in 10 files, 16 unsuppressed. This is exactly the challenger's count.
- 16 TP, 0 FP: BoundedBorelIntegration 9, 615, 1302; ClampedIntegral 18, 78, 495
  (retired member); DiagonalFunctionalCalculus 46, 96; DiagonalRepresents 60;
  PVMIntegration 3664, 5885; PVMIntegrationAxiomAudit 146; RiemannHypothesis 258, 765;
  Util/AssertNotAxiom 104 (retired); WickRotation 1236 (minor).
- 3 suppressed, all correct TNs: AntiunitaryFunctionalCalculus 47 (marker), PVMIntegration 3701
  (marker), WickRotation 1734 (quoted).
UNNAMED: 13 hits in 6 files: 13 TP, 0 FP (each calls the refuted pair "both PVM
(-integration) (Mathlib-)debt axioms"): BoundedTransformLift 1386, 1439;
ClampedIntegral 96-97, 637, 763, 854; DiagonalRepresents 91; PVMIntegrationAxiomAudit
244-245; SpectralGeneralCaseAudit 396; RiemannHypothesis 788, 809, 837, 1037.
Two differences from the challenger's list, both checked against source: DiagonalRepresents:91 is an additional TP they missed
("carries NO PVM Mathlib-debt axiom at all"; line 90 of the same block says
"kernel-refuted"); and the split in PVMIntegrationAxiomAudit is at 244-245, not 245-246.
FALSE NEGATIVES (a probe over 199 unreported "debt" lines; the relevant ones read by hand):
- "debt axiom" phrases whose referent is named more than 2 lines away: PVMIntegration 3042, WickRotation 1288, 1693.
- bare "debt" (outside the vocabulary regex by design): BoundedBorelIntegration 35, 619;
  Util/AxiomCarriers 450 (also stale: it lists deleted axioms); RiemannHypothesis 503.
All seven belong on COMMIT 2's hand-rewrite list.
MIRRORS (--mirrors): stratification entries for weighted_stepFun (live) and
integralBounded_indicatorBdd_tendsto_axiom (retired: the DELETED axiom is still listed
at level 2, so `.axiom-stratification.json` is stale too), and the
`.mathlib-contributions.json` drafted-PR entry: 3 TP. docs/STRATEGY.md:36 is
SUPPRESSED by an unrelated "warrant-empty" token in the AUTO-STATE headline on the
same paragraph-long line, which makes it a mirror FN. The same-line rule is coarse on
one-line markdown paragraphs. Also missed (no debt vocabulary): docs/YANG-MILLS-CONSTRUCTION.md:100 and
docs/PILLAR-COMPLETION-CRITERIA.md:76,160.

## Pre-existing finding (not caused by this change)

`make axiom-census-selftest` is RED on the current main tree under the HEAD script too:
check (a) says `.kernel-sorry-db` (generated 12:42 today) lists bisectLimit_is_eigenvalue
and bisectNth_converges_to_ith as sorry-poisoned, while the fresh census has both as
pure-kernel. `.kernel-sorry-db` predates the tree and needs regenerating.

## Left for the orchestrator (not done here, by scope)

1. Apply the Makefile lines above (prop-012 + prop-014 wiring).
2. prop-014 step 1: the data refresh (`make axiom-carriers-force`, `make warrant-empty`, a
   named commit). It moves the public warrant_empty count 12 -> 4 at the next classify run.
3. prop-012 step 5: file the gated follow-up proposal for the non-Lean mirrors:
   scripts/axiom-stratification.py:359-361, .axiom-stratification.json (including the
   deleted integralBounded entry), .mathlib-contributions.json, docs/STRATEGY.md:36,
   docs/YANG-MILLS-CONSTRUCTION.md:100, docs/PILLAR-COMPLETION-CRITERIA.md:76,160,
   Papers/yang-mills/index.html.
4. prop-012 COMMIT 2 (Lean comment edits after road-001 U6): the 16 named TP + 13 unnamed
   TP + 7 FN lines above.
5. The commit message should name prop-2026-08-12-014 as superseded in its closure half by
   .refuted-axioms.json + detect-warrant-empty.py (s887/s888). The new script's docstring says so already.
