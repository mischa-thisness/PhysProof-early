# verify-integration findings (INTEGRATION AND DOC SURFACES lens)

## F1 (OK) Diff shape and merge cleanliness
- Branch 149d27f23 is based on e4326b763; main is at 4e6acc2be (5 commits ahead). `git diff --name-only e4326b763 main` touches NO file under PhysProof/ or PhysProof.lean (only META/, hooks, scripts/meta-review.py, Makefile, Nature, activity logs).
- `git merge-tree --write-tree main 149d27f23` -> MERGE_TREE_CLEAN.
- `git status --short -- PhysProof.lean PhysProof/ Papers/` on main working tree: empty (no uncommitted edits to collide with).
- Branch diffstat: exactly 7 files: PhysProof.lean (+61), DiagonalEnergy.lean (new, 231), DiagonalEntropy.lean (+104), ObjectivityBound.lean (+9/-4), RegionCapacity.lean (new, 912), BekensteinBound.lean (+6/-1), DirichletBox.lean (new, 357). Matches the expected shape.

## F2 (OK) DiagonalEntropy.lean existing declarations untouched
- `git diff e4326b763 149d27f23 -- .../DiagonalEntropy.lean | grep '^-' | grep -v '^---'` -> no output: zero removed lines.
- Additions: 1 docstring bullet in the module header, 5 new theorems (casBroadcastH_arakiLieb/_cap/_ne/_minSufficientFraction/_redundancy) INSERTED between Part IV (after casBroadcastH_plateau) and Part V (not appended at EOF -- cosmetic, no semantic effect), 5 #check, 5 assert_no_sorry, 4 assert_pure_kernel.
- Minor: casBroadcastH_minSufficientFraction gets assert_no_sorry but NOT assert_pure_kernel in DiagonalEntropy.lean (the other 4 get both). Checked below whether the build agent's axioms probe covers it.

## F3 (BLOCKER-for-integrity / FIX) DirichletBox.lean adds a 51st nuclear `import Mathlib` -> `make imports` gate goes RED on merge
- PhysProof/Physics/Quantum/DirichletBox.lean:82 `import Mathlib` (whole-library import).
- `.imports-baseline` (s856 ratchet, prop-2026-08-19-004): "nuclear_files": 50, "allowed to stand, forbidden to grow".
- Command, from inside the worktree: `bash scripts/check-imports.sh --gate` ->
  `imports GATE: RED — 51 files with 'import Mathlib' vs baseline 50.` ... `PhysProof/Physics/Quantum/DirichletBox.lean` ... exit=1
- Same command on main: `imports GATE: green — 50 nuclear imports, at baseline.` exit=0
- `imports` is in Makefile:387 INTEGRITY_CHECKS, so `make integrity` goes red after merge.
- The build agent's report does not mention this gate (it ran detectors and lake build only).
- Fix: narrow DirichletBox's import to the specific Mathlib modules it uses (HasDerivAt / Real.sin/cos / pi / Int). The s858 precedent narrowed ClassicalBroadcast/BroadcastCircuit the same way. Do not raise the baseline.

## F4 (OK) No existing signature changed (signature-registry scratch diff)
- Scratch copy at probes/verify-integration-sigreg/: `git archive e4326b763 PhysProof` -> `python3 scripts/signature-registry.py --snapshot` -> base.registry (10624 sigs); `git archive 149d27f23 PhysProof` -> --snapshot -> branch.registry (10696 sigs). The script's `--summary` on the branch tree said: "Signatures: 10696 tracked, no drift detected".
- Python diff over file::name keys: ADDED 72 (the 72 names reported), REMOVED 0, hash/signature/kind CHANGED 0, and 40 line-number-only moves (DiagonalEntropy 16, ObjectivityBound 15, BekensteinBound 9).
- objectivity_geometrically_bounded: the hash is equal base vs branch. The hBek comment edit sits INSIDE the binder list, and normalize_sig strips `--` comments per line, so the statement text is byte-identical after normalization.

## F5 (OK) Name collisions: none, tree-wide or Mathlib
- probes/verify-integration-collide.sh greps every short name of the 72 new declarations as a declaration (theorem/lemma/def/abbrev/structure/class/instance/inductive/axiom/opaque, any namespace prefix) across PhysProof/**/*.lean + PhysProof.lean, excluding the three new files. The only hits were the 5 new casBroadcastH_* themselves in DiagonalEntropy.lean (self-hits). No other module declares any of these short names.
- The same grep over .lake/packages/mathlib/Mathlib for the generic ones (sin_deriv2, const_of_hasDerivAt_zero, sinMode, energyExp, diagRealOp, sum_diag_weights, diagonal_weight, sum_floor, H_le_gibbs, gibbsTwo, log_two_le_pi_sq, Resonator, SingleRail, DualRail, occupationHam, chordSingle, diluteDist): 0 hits.
- Full-name collisions are also excluded by the green full `lake build` of the root PhysProof.lean in the worktree, and main's 5 post-base commits touch no .lean under PhysProof/.
- Hygiene nit: `PhysProof.sin_deriv2`, `PhysProof.const_of_hasDerivAt_zero` and `PhysProof.sinMode` sit in the ROOT PhysProof namespace (DirichletBox.lean:88 `namespace PhysProof`) with generic names. That is not a collision today, but any future file that does `open PhysProof` inherits them unqualified.

## F6 (OK) Import cycles: none possible
- The new modules are imported only by PhysProof.lean (lines 219, 343, 344) and by RegionCapacity.lean (DiagonalEnergy, DirichletBox). DirichletBox imports only Mathlib + AssertNoSorry + AssertPureKernel. DiagonalEnergy imports DiagonalEntropy. RegionCapacity imports ObjectivityBound, DiagonalEntropy, DiagonalEnergy, CrossEntropyKL, DirichletBox. No upstream module imports any new module, so no cycle is possible; the green full build confirms it.
- ObjectivityBound's docstring names RegionCapacity (downstream) in prose only, not as an import. That is fine.
- Foundations/QuantumDarwinism -> Physics/Quantum import direction already has 4 precedents (ObjectivityBound->BekensteinBound, DensityOperator->HilbertSpaceQM, ...). architecture-layers checked separately below.

## F7 (OK, apart from F3) The other integrity gates show no delta from the branch
- Ran probes/verify-integration-gates.sh on `git archive` copies of the base (e4326b763) and the branch (149d27f23) in the session scratchpad. Outputs are in probes/verify-integration-gates.{base,branch}.out and were diffed.
- Identical verdicts base vs branch: architecture-layers GATE green ("15 upward edge(s), all registered debt", unchanged); orphan-check 447/447 reachable (444/444 base); admission-tags OK; phantom-params 0 NEW (235 structures vs 231); nolint-audit "No new suppressions"; name-claim 16 (0 high); name-existence 134 critical in BOTH, so no new broken referents; dashboard-yaml-lint 447/447 valid, 0 errors, same 9 warnings; module-header report-only, and the new files are PRESENT_LATE like 295 others; docstring-kind-lint 0; sorry-docs GATE green.
- construction-tautology gate exits 1 on BOTH base and branch (303 findings, identical), so that red predates this branch.
- The ONLY verdict flip is `check-imports.sh --gate`: green at 50 -> RED at 51 (F3).

## F3-addendum (fix verified cheap) DirichletBox compiles with three narrow imports
- Probe probes/verify-integration-narrow.lean is a byte copy of DirichletBox.lean with `import Mathlib` replaced by
  `import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic` / `...Trigonometric.Deriv` / `import Mathlib.Analysis.Calculus.MeanValue`.
- Run from the worktree with `timeout 300 lake env lean -DmaxHeartbeats=500000 <probe>`: rc=0 and 0 error lines (.out). The in-file assert_no_sorry/assert_pure_kernel guards passed too.
- A first try without Trigonometric.Basic failed with `Unknown constant Real.pi` etc., so that import is needed.
- Downstream is safe: RegionCapacity also imports ObjectivityBound.lean, which carries its own nuclear `import Mathlib` (already in the 50-file registered debt), so narrowing DirichletBox removes nothing from RegionCapacity's environment.

## F8 (OK + NIT) The ObjectivityBound hBek comment and the BekensteinBound narrative edit are accurate, with one qualifier missing
- Diff: ObjectivityBound.lean +9/-4, all inside the `--` comment in objectivity_geometrically_bounded's binder list. BekensteinBound.lean +6/-1, all inside the /- NARRATIVE -/ prose. The signature hash is unchanged (F4).
- Claims checked:
  (a) "each fragment on its own Dirichlet segment ℓ ≤ 2R" — matches RegionCapacity.lean:166-172 `structure Resonator` field `hℓR : ℓ ≤ 2 * R`. OK.
  (b) "E the computed excitation energy" — matches singleRailEnergy/dualRailEnergy (:249, :268), which are sums of energyExp. OK.
  (c) "dualRail_objectivity / singleRail_objectivity are this theorem's first instantiations" — both bodies apply `objectivity_geometrically_bounded` directly (RegionCapacity.lean:438 `refine objectivity_geometrically_bounded ...`, :467). `git grep objectivity_geometrically_bounded e4326b763` shows the only prior use as ObjectivityBound.lean:386, inside the GENERIC forwarder objectivity_finite_in_bounded_region, which passes its own hBek binder through. That is not a concrete instantiation, so "first instantiations" holds. OK.
  (d) "bekenstein_constrains_causet_size (a causal-set cardinality bound) is a different claim" — matches CausalSet.lean:318-350 (`opaque BekensteinConstrainsCausetSize : Prop`, docstring: card C ≤ exp(2πRE)). OK.
  (e) BekensteinBound: "landauerBekensteinConsistent itself remains uninstantiated there too" — `grep -rn landauerBekensteinConsistent PhysProof` finds only BekensteinBound.lean:156, 161, 315 (def), 350. OK.
- NIT: both texts list `hBek_singleRail` next to `hBek_dualRail` as "DERIVED" without saying that hBek_singleRail takes the regime hypothesis `hreg : H p ≤ Real.pi ^ 2 * p.prob 1` (RegionCapacity.lean:351-353), and that single-rail objectivity FAILS outside it (singleRail_dilute_breaks). Suggested wording: "(`hBek_dualRail`, unconditional; `hBek_singleRail`, in the regime H p ≤ π²·p₁)". In the same spirit, hBek_dualRail concludes at L = log 2 (≥ H p), not at a general L.
- INFO: the old comment linked hBek to the causet axiom ("names the same missing infrastructure"). The new one says "different claim". CausalRecords.lean:44-49 and paper non-claim 3 (index.html:383-388) still say the causet axiom names the same missing region glue as hBek's GENERAL form. That is compatible, since the new comment keeps "General region-embedding glue is still not built", so no contradiction.

## F9 (OK) The root guards are in PhysProof.lean, in the root environment
- The diff puts the block at PhysProof.lean:782-838 (20 assert_no_sorry + 20 assert_pure_kernel), after every import and before `#lint` at :850, at top level: no namespace/section wraps it (`grep -nE '^(namespace|end|section)' PhysProof.lean` prints nothing).
- The leaf files keep their own guards as well (DirichletBox:338-356, DiagonalEnergy:213-230, RegionCapacity:867-911, DiagonalEntropy +5/+4).
- full_build2.out: `[8756/8758] Built ...RegionCapacity`, `[8757/8758] Built PhysProof (27s)`, 0 `error:` lines, "Build completed successfully (8758 jobs)". Olean mtimes (RegionCapacity.olean 18:56:30, PhysProof.olean 18:56:57) are later than the source mtimes (18:56:12, 18:55:37). The worktree `git status` is clean, and commit 149d27f23 is at 18:57:21. So the guards that passed are the committed ones.
- NIT: casBroadcastH_minSufficientFraction has assert_no_sorry but no assert_pure_kernel anywhere. It is covered transitively, because casBroadcastH_redundancy, which is pinned, uses it.

## F10 (OK) Papers/, dashboard/, docs/, data/, README, ROADMAP and CLAUDE.md are untouched
- `git diff --stat e4326b763 149d27f23 -- Papers dashboard docs data README.md ROADMAP.md CLAUDE.md` -> empty.
- The new @dashboard YAML ids resolve: dirichlet_box, qd_diagonal_energy, qd_region_capacity, and every blockedBy target (qd_objectivity_bound, qd_diagonal_entropy, bekenstein_bound, cross_entropy_kl, qd_density_operator) each maps to exactly one file. dashboard-yaml-lint reports 0 errors (F7).
- No line-number or #L citations into the three edited files exist in papers, dashboard or data (grep empty). The only such hit is an old reports/lei-audit shard that cites ObjectivitySharpness, which is not edited.

## F11 Prose that goes stale on merge (grep over the tree, excluding .lake/.git/node_modules/worktrees)
- The exact old phrases "tree does not yet build" / "names the same missing infrastructure" appear ONLY in main's pre-merge ObjectivityBound.lean:352-355, which the branch fixes, and in META/s911-region-capacity/PLAN.md, a historical plan. No generated data (atlas, sorry-db, dashboard) carries a copy of the old comment text.
- STALE ON MERGE:
  1. CLAUDE.md:323 Next Priority #1 "Land the region-capacity witness (META/s911-region-capacity/PLAN.md ...) Keep the confinement inequality a named premise unless a Dirichlet-spectrum theorem can supply it" becomes DONE. This is AUTO-STATE, regenerated by `make end` from the journal's next steps, so the s912 journal must not carry it forward.
- STILL TRUE, but silent about the new witness (candidates for the next revision; not false):
  2. Papers/objectivity-geometry/index.html:383-388 non-claim 3 ("hBek ... whose general form is the same missing glue ...") and its mirror dashboard/src/assets/objectivity-geometry-paper.js. The plan already flagged these.
  3. ObjectivityBound.lean:48-50 non-claim 3 ("composition premises (hAL, hcap, hBek) are explicit ... deferred infrastructure made visible"). This is true: hBek is still a binder, and the general glue is still deferred.
  4. CausalRecords.lean:44-49 (causet axiom "names the same missing region-(R,E) glue the continuum bound's hBek premise makes explicit"). True.
- HISTORICAL, dated, leave as is: heartbeats.md:94 (s911: "The objectivity theorem has had a premise nobody could discharge"); heartbeats are prepend-monotonic. .strategy-index.json:44118 (s911 dispatch record). JOURNAL/*, META/*.
- A broader regex for no-instance / unwitnessed / undischarged wording within 120 chars of objectivity/hBek/confinement, over every surface outside META/JOURNAL, matched only heartbeats.md:94.
