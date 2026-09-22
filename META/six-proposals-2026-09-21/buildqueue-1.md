# prop-2026-09-20-001 — buildqueue-1

Researched 2026-09-21 (post-s907) by the six-proposal fleet. READ-ONLY research; nothing here was executed.

## Recommendation (researcher, confidence 88)

APPROVE, but as a DELETION, not a restatement and not a bridge. Delete `spectralPVM_exists_axiom` together with its whole carrier chain (`spectralPVM_exists`, `spectralPVM`, `constructSpectralPVM`, and the one surviving downstream theorem `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`), gate the absence with `assert_axiom_retired` in `PhysProof.lean`, and rewrite charter build-queue #1. That last theorem is a refutation artifact whose content is already proved universally and axiom-free by `domain_secondMoment_characterisation_yields_false`, so nothing mathematical is lost. Price: ~191 Lean lines deleted, ~45 added, 6 source files + 1 doc + 2 state files, one full build. Reject "build the bridge": two of its three gaps do not exist and the third is provably unavailable in ZFC.

## Reframe — is the proposal asking the right question?

The proposal asks: "how big is the bridge from `spectral_theoremB` (weak tie, unbounded) to the axiom (strong tie, bounded, all-sets)?" That is the wrong question three times over, and the third time is the one that matters.

(1) It compares against the wrong sibling. The axiom's match is not `spectral_theoremB` but `RMKSpectral.boundedBorelPVM_tie` (s746) — bounded T, strong stepApprox tie, identity symbol, pure kernel, measured this session. Two of the three named gaps are zero.

(2) The remaining gap is not expensive, it is impossible. Borel→all-sets is exactly the extension Banach-Kuratowski forbids under CH. No line estimate is defensible because no construction exists at any size.

(3) THE RIGHT QUESTION: "what does the axiom's last consumer actually need?" — and the answer is NOTHING. The whole chain terminates in `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`, a refutation of an axiom that was itself deleted on 2026-09-07, whose content is already proved for EVERY projection-valued measure, axiom-free and pure-kernel, by `domain_secondMoment_characterisation_yields_false`. The axiom is not load-bearing. It is not even consumed. It is held in the environment solely because a redundant theorem's STATEMENT mentions a term defined from it.

That is a category the project does not currently detect. `make warrant-empty` reads 0 and is right to: it joins only on kernel-refuted axioms. `make axiom-discharge` does not fire: the body is not the axiom. The pattern here is subject-only carriage — an axiom whose entire live footprint is the subject term of a statement proved elsewhere without it. If you approve one thing beyond the deletion, make it a detector for that: "for each axiom, is every reportable carrier either the axiom itself or a declaration whose PROOF never uses it?" It is a cheap query on top of the existing `sweepCarriersMatching` infrastructure in PhysProof/Util/AxiomCarriers.lean, and this axiom would have surfaced the moment the s902 deletion landed — two weeks and three sessions ago, in a session whose notes said in plain words that the retention reason had gone weak and then retained it anyway.

## Adversarial verdict: **SOUND_WITH_CORRECTIONS** (confidence 90)

APPROVE THE DELETION — and it is a soundness repair, not a tidy-up.

The axiom is false under ZFC+CH by the tree's own argument (the `ProjectionValuedMeasure` structure quantifies `proj_inter` and `proj_iUnion_disjoint` over arbitrary sets, so Banach-Kuratowski applies), and nothing consumes it. Its entire live footprint is five carriers, re-measured this session with `#axiom_carriers_matching` over a probe importing the whole library: 778,701 declarations scanned, 1 axiom matched, 5 reportable carriers — the axiom, `spectralPVM_exists`, `spectralPVM`, `constructSpectralPVM`, and `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`. That last one is a refutation of an axiom deleted on 2026-09-07 whose content is already proved for EVERY PVM assignment, pure-kernel, by `domain_secondMoment_characterisation_yields_false`. Nothing mathematical is lost.

EXECUTE THEIR PLAN WITH FIVE AMENDMENTS:

1. ALSO delete `assert_no_sorry spectralPVM_exists` at PVMBridge.lean:2503 (between the s797 and s799 comment blocks). Without this the build fails.

2. ALSO repair `scripts/detect-allsets-quantification.py`, in the same commit: keep `spectralPVM_exists_axiom` in `KNOWN_LEGACY` as a dormant entry (the file's own s797 precedent for `spectral_theorem_axiom`), re-point the `detector_ok` axiom half at a still-declared subject, and unmask Makefile:1451 by dropping the grep pipe or adding `set -o pipefail`. Otherwise `make integrity` reports green on a blind check.

3. In SpectralGeneralCaseAudit.lean, DELETE the 29 now-vacuous string pins rather than annotating them, and add one `assert_uses_axiom_matching` on a live axiom so the file's remaining 48 already-vacuous pins are guarded. `assert_axiom_retired` in PhysProof.lean (their step 5, correct and essential) is the replacement instrument — I confirmed it fails today and resolves the mangled private name.

4. The cost figures are 4 signature-registry entries (add line 19204), 4 direct PVMBridge importers (PhysProof.lean:166), and two `.sorry-db` `done` records that become orphans. The `.refuted-axioms.json` edit is optional housekeeping — `_warrant_lib.py` reads `refutation_decls` only from the empty `axioms[]` array, never from `retired[]`.

5. DO NOT TAKE THEIR CHARTER ADVICE. Layer 1 closure is not achieved — `nelson_analytic_vector_ess_self_adjoint_axiom` (AnalyticVector.lean:239) and `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean:2950) are live Layer-1 axioms, and the charter's own Layer 1 section carries a ~360 LOC Nelson retirement plan. Keep Layer 1 closure at build-queue #1 and re-point its TEXT at what actually remains. And fix the worse defect neither the proposal nor the recommendation named: docs/YANG-MILLS-CONSTRUCTION.md:100-104 still tells a future session that `weighted_stepFun_L2_convergence` is a short proof away, when it was kernel-refuted and the axiom retired at s906.

COMMIT ORDER: their step 1 (move the ZFC essay to the tombstone, commit alone) is right and should stay first. Then the Lean deletions + the 2503 pin + the `assert_axiom_retired` line + the pin cleanup, full build. Then the detector repair. Then MathLibDebt (their orphaned-block finding at 1058 / 1059-1069 / 1070-1079 / 1080 reproduces exactly and is a real s905 regression). Charter separately.

### Claims the verifier REFUTED

- BUILD-BREAKER THEY MISSED. Their deletion list covers PVMBridge.lean 451-594 only, but `assert_no_sorry spectralPVM_exists` sits at PVMBridge.lean:2503 — 1,900 lines below the deleted block, at the file's pin tail. It is an IDENT-form pin on a declaration in the deletion set, so it cannot resolve after the edit. Executing their plan verbatim fails the build in PVMBridge.lean itself. Verified by reading 2490-2508. Their claim 'Nothing outside those 3 modules references any deleted name — measured by the 778701-declaration carrier sweep and by grep' is true but irrelevant: the carrier sweep cannot see command-level pins, and their grep missed one inside a module they had already opened.
- SILENT GATE BLINDING THEY MISSED — the most serious finding. `scripts/detect-allsets-quantification.py` is a member of `INTEGRITY_CHECKS` (Makefile:387, target `allsets-lint`). At line 465 its self-validation is `detector_ok = "ProjectionValuedMeasure" in ks and "spectralPVM_exists_axiom" in ka` — this axiom IS half the detector's positive control. I ran the detector read-only: `.allsets-quantification-report.json` currently reads `"positive_controls_present": true` (I reverted the timestamp-only write; tree clean). After the deletion that flips to false and `main()` returns 2. But Makefile:1451 is `@python3 scripts/detect-allsets-quantification.py | grep -E 'ALL-SETS|known|triaged|NEW findings'` — the pipe masks the exit code, and the warning line the script prints (`!! POSITIVE CONTROLS MISSING — detector broke, do not trust the empty NEW list`) matches none of those four patterns, so grep filters it out. Net: `make integrity` keeps passing, the operator never sees the warning, and one of the 48 checks goes blind. This is exactly the project's own named defect class (memory: `gates_that_cannot_fail`, `a_gate_audits_its_scanner`) reintroduced by a cleanup meant to improve honesty. Their cost list does not mention this file.
- '22 surviving string pins' is wrong — measured 29. Parsed SpectralGeneralCaseAudit.lean: 77 `assert_not_axiom_matching` commands total, of which 29 name this axiom (24 as `PhysProof.spectralPVM_exists_axiom`, 5 bare). Worse, the file has exactly ONE `assert_uses_axiom_matching` positive control — `spectralPVM uses "PhysProof.spectralPVM_exists_axiom"` at 116-117 — the line being deleted. The other 48 pins are already vacuous (23 on `spectral_theorem_axiom`, deleted s797; 23 on `integralBounded_indicatorBdd_tendsto_axiom`, deleted s905; 2 on `constructSpectralPVM_domain_scalarMeasure_axiom`, deleted s902). So after this deletion the file carries 77 string pins, ALL vacuous, and ZERO positive controls — in direct violation of the doctrine written in AssertNotAxiom.lean:112-116 ('ALWAYS pair a block of these with one assert_uses_axiom_matching positive-control line'). Their proposed 6-line note does not fix that.
- 'PVMBridge.lean has only THREE direct importers' is wrong — four. `PhysProof.lean:166` is `import PhysProof.Analysis.SpectralTheory.PVMBridge`. Harmless to the plan (the root rebuilds anyway) but it is a stated measurement that does not reproduce.
- '.signature-registry regenerates (3 entries drop: 6020, 6028, 19340)' is wrong — four. They missed line 19204, `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean::constructSpectralPVM`.
- '`scripts/_warrant_lib.py` reads this field' is wrong. `_warrant_lib.py:33` and `:45` read `refutation_decls` only from `registry["axioms"]`, which is EMPTY. The `constructSpectralPVM_domain_scalarMeasure_axiom` entry lives under `registry["retired"]`, which `_warrant_lib.py` never touches. Editing `.refuted-axioms.json` is honest housekeeping, not a functional dependency — and nothing breaks if it is skipped.
- `.sorry-db` is absent from their cost list. It holds two `status: done` records for declarations in the deletion set — `theorem spectralPVM_exists` (PVMBridge.lean:580) and `def spectralPVM` (PVMBridge.lean:592). Deleting orphans both; the project already reports '+1 orphaned DB record(s)'. Their 'WHAT MUST BE RE-PROVED: nothing' is true, but the public Done tally moves and they did not say so.
- 'That is the axiom's statement verbatim' overstates. `#check` this session: `RMKSpectral.boundedBorelPVM_tie : ∀ (T : BoundedSelfAdjoint H) [Nontrivial H], ∃ E, ∀ x, Tendsto (fun n => (E.stepApprox (fun t => ↑t) n) x) atTop (nhds (T.toClm x))`. The axiom has NO `[Nontrivial H]`, and `E : BorelPVM H` so `E.stepApprox` is a different function on a different type. Accurate phrasing: same shape one grade down, PLUS a nontriviality hypothesis. Verdict unaffected.
- 'The axiom is satisfiable, not merely unrefuted' is loose reasoning that UNDERSELLS their own case. The axiom is a ∀-statement over (H, T); exhibiting a witness at T = 0 says nothing about its satisfiability. The tree's own metatheoretic argument (PVMBridge.lean:502-519, and confirmed against the structure: `ProjectionValuedMeasure` at SpectralMeasure.lean quantifies `proj_inter` over ARBITRARY sets and `proj_iUnion_disjoint` over arbitrary countable families of arbitrary sets, so Banach-Kuratowski has the hypotheses it needs) says the axiom is FALSE under ZFC+CH. The library therefore currently declares an axiom inconsistent with a standard extension of ZFC. That is a P0-class soundness item by the project's own s797 precedent, not a tidy-up — a stronger argument for APPROVE than the one they made.
- '188 distinct axiom names' does not reproduce. My grep (`^\s*(private|protected)?\s*axiom\s+` over PhysProof/ + PhysProof.lean) gives 195. I do not vouch for 195 either (docstring lines beginning 'axiom ' are counted); the point is that their own report contains an unreproducible carried tally in the very paragraph warning about the stratification's 149. Neither 149, 188 nor 195 should be quoted.
- THE CHARTER ADVICE IS WRONG, AND IT IS THE FLATTERING PART. They write 'Every item [build-queue #1] names is DONE' and propose demoting Layer 1 in favour of the sharp-constant port or Layer 6. Layer 1 closure is NOT achieved: `nelson_analytic_vector_ess_self_adjoint_axiom` is live at AnalyticVector.lean:239 and `stones_theorem_bijection_nontrivial_axiom` at StonesTheorem.lean:2950 — both Layer 1 by the charter's own §Layer 1, which lists Stone's theorem and Nelson's theorem under 'Provides'/'What we will build' and carries a written 5-step ~360 LOC Nelson retirement plan at lines 108-120. Demoting Layer 1 on their advice would bury two live Layer-1 axioms with an existing plan.

### Options the researcher missed

- DELETE THE 29 VACUOUS PINS INSTEAD OF ANNOTATING THEM — and re-establish a control for the remaining 48. After this deletion SpectralGeneralCaseAudit.lean has 77 string pins and zero positive controls. The strictly stronger move, and the one PhysProof.lean:659-662 already models for the two s906 retirements, is: delete the 29 pins on the retired axiom, add `assert_axiom_retired` for it in PhysProof.lean, and add one `assert_uses_axiom_matching` on a still-live axiom (e.g. `stones_theorem_bijection_nontrivial_axiom`) so the 48 remaining pins are not unguarded. Their 6-line 'these are vacuous by design' note is the weaker of the two options the file itself already demonstrates.
- REPAIR THE ALL-SETS DETECTOR IN THE SAME COMMIT. The file already models the right pattern: `spectral_theorem_axiom` (deleted s797) is KEPT in `KNOWN_LEGACY` as a dormant entry 'so a re-introduction under the same name is flagged as known-legacy'. Do the same here, AND re-point `detector_ok` (line 465), AND unmask the exit code at Makefile:1451 (drop the pipe, or `set -o pipefail`). Without the third of those, the fix is invisible: the warning is filtered before it reaches the operator.
- FIX THE CHARTER BULLET THAT IS ACTIVELY WRONG, NOT JUST THE HEADING. docs/YANG-MILLS-CONSTRUCTION.md:100-104 still lists `weighted_stepFun_L2_convergence` (`PVMIntegration.lean:1927`) as Layer-1 work with 'The proof is short once the dominating function is named; the open question is which dominating function the surrounding code invariably hands us.' That statement is KERNEL-REFUTED (`weighted_stepFun_L2_convergence_general_yields_false`; the refutation now occupies PVMIntegration.lean:1900-1922) and the axiom was retired s906 with `assert_axiom_retired` at PhysProof.lean:659-660. The charter is presently instructing a future session to go prove a false lemma. That is a strictly worse defect than the mis-priced heading and neither the proposal nor the recommendation names it.
- THE LEGACY-KEEP PRECEDENT (the verifier's check 4) DOES NOT APPLY, and the recommendation should have said why rather than just dismissing option (a). The all-sets/Borel split keeps a legacy STRUCTURE (`ProjectionValuedMeasure`) that has live, honest instances — atomic/diagonal PVMs genuinely do extend to all sets, which is why `diagPVM` was never touched. It does not keep a legacy AXIOM asserting an existence that is false under CH. Structure: fine. Existence claim over it: not. So there is no LEGACY tier for this object, and deletion is the only honest disposition.
- PRICE THE 'SUBJECT-ONLY CARRIAGE' DETECTOR BEFORE APPROVING IT. Their reframe proposes a new detector on `sweepCarriersMatching`. It is a good idea, but note that a first run of a new detector measures the detector (memory: `new_detector_first_run`), and the tree has just shown that a detector keyed on a specific axiom name goes blind when that axiom is deleted. Any such detector needs its positive control designed to survive retirements — which is the very failure the allsets lint is about to exhibit. Approve it as a separate proposal with a negated control, not as a rider on this one.

### Executability

NO — it does not compile as written. Two defects, one hard and one silent.

HARD: `assert_no_sorry spectralPVM_exists` at PVMBridge.lean:2503 is an ident-form pin on a deleted declaration, outside every range in their file list. The build fails in PVMBridge.lean. One extra line deletion fixes it.

SILENT: `scripts/detect-allsets-quantification.py:465` uses this axiom as half its own positive control. Post-deletion `positive_controls_present` flips to false and the script returns 2, but Makefile:1451 pipes it through `grep -E 'ALL-SETS|known|triaged|NEW findings'`, which both masks the exit code and filters out the `!! POSITIVE CONTROLS MISSING` line. `make integrity` stays green while one of its 48 checks goes blind, and the operator sees nothing. Verified by reading the script's exit path and by running it read-only (it currently reports `positive_controls_present: true`; I reverted its timestamp-only write — `git status` on that file is clean).

EVERYTHING ELSE CHECKS OUT. All four deletion ranges are accurate to the line: PVMBridge 451 (`/-- **Mathlib debt axiom`) to 594 (`(spectralPVM_exists T).choose`); SpectralTheorem 335-346 and 950-984; SpectralGeneralCaseAudit 116-117 and 296. The complete break set is those four plus 2503 — the carrier sweep is exhaustive for TERM-level references (a statement mentioning `spectralPVM` necessarily carries the axiom, as the refutation artifact demonstrates), so only command-level pins can hide, and I enumerated them by grep.

The `assert_axiom_retired` gate is load-bearing — I ran the negated control. `assert_axiom_retired \"PhysProof.spectralPVM_exists_axiom\"` from a probe importing PhysProof FAILS today, resolving `_private.PhysProof.Analysis.SpectralTheory.PVMBridge.0.PhysProof.spectralPVM_exists_axiom`. This is the single strongest item in their report and it holds.

Nothing needs re-proving. `domain_secondMoment_characterisation_yields_false` is pure kernel (probed) and its `#check` differs from the deleted theorem's ONLY in carrying `pushforwardPVM (E T hsa)` where the deleted one carries `constructSpectralPVM T hsa`; since `constructSpectralPVM T hsa := pushforwardPVM (spectralPVM (boundedTransform T hsa))` (SpectralTheorem.lean:344-346), the deleted theorem is the delta-instance at `E := fun T hsa => spectralPVM (boundedTransform T hsa)`. `pushforwardPVM` and `pushforward_secondMoment_set_eq_univ` both survive (grep: 313, 346, 1016 and 908, 948, 982, 1022 respectively). Confirmed.

### Claims in the proposal that are STALE

- THE PROPOSAL'S OWN 'HONEST CAVEAT' IS WRONG — and it is the part the proposal flagged as unmeasured. It says: 'spectral_theoremB's tie is RepresentsBW (weak-operator) over UNBOUNDED operators; the axiom's tie is strong stepApprox convergence over BOUNDED ones … bridging weak-tie-unbounded to strong-tie-bounded is real work whose size I have NOT measured.' The comparison target is the wrong sibling. `RMKSpectral.boundedBorelPVM_tie` (RMKSpectralConstruction.lean:3397, s746) is over BOUNDED self-adjoint T with the STRONG stepApprox tie on the identity symbol — the axiom's statement verbatim, one grade down, pure kernel (probed this session). Two of the three named gaps are ZERO. The third (Borel→all-sets) is not expensive, it is provably unavailable in ZFC. The 'bridge' the proposal asks me to size is both unnecessary and unbuildable.
- THE PROPOSAL QUOTES ONLY ONE OF TWO PRICE TAGS, AND MISSES THE LARGER. It quotes PVMBridge.lean:11 ('500-1500 lines estimated'). The AXIOM REGISTRY carries a different, bigger, also-stale price at PhysProof/Axioms/MathLibDebt.lean:1070-1079: '~1.5-3 k LOC for spectral_theoremB + ~500-800 to migrate the spectralPVM consumers + ~600-1000 for product multiplicativity + ~400-700 for continuity-from-below' — 3.0-5.5 k LOC total. The 1.5-3 k component is for `spectral_theoremB`, which has been PROVED since s781. So the registry price is stale by the same argument the proposal makes, only larger.
- THAT REGISTRY COMMENT BLOCK IS NOW ORPHANED — a documentation defect introduced by s905. MathLibDebt.lean:1058 is the entry `"spectralPVM_exists_axiom",`; its explanatory block sits at 1070-1079. In between, s905 inserted two REMOVED-entry notes for `tendsto_product_tfc_axiom` and `integralBounded_indicatorBdd_tendsto_axiom` (lines 1059-1069). The block is indented 6 spaces like every other per-entry block and now reads as belonging to `cameron_martin_withDensity_axiom` (line 1080). Anyone pricing this axiom from the registry will either miss the price or attach it to the wrong axiom.
- THE AXIOM'S OWN DOCSTRING IS STALE ABOUT THE CONSTRUCTION. PVMBridge.lean:490-499 says the PVM construction 'either via Riesz-Markov … or directly via spectral projections is a 500+ line formalization effort — charter build-queue work.' It landed s742-s746: `spectralBorelPVM` (RMKSpectralConstruction.lean:2495, every field a theorem) and `boundedBorelPVM_tie` (line 3397). The same file's §10.10 and Stage-1 certificate notes (lines 2457-2470, 3742-3756) already say this explicitly.
- PVMBridge.lean:11's diffRationale still cites 'PR #36520 (compact self-adjoint spectral theorem) opened March 2026 may help.' Under the s397 Yang-Mills construction charter Mathlib is a peer, not an upstream — and the in-house construction already exists. The line should go.
- THE AUDIT FILE HAS ALREADY PARTLY SELF-CORRECTED, which is evidence the retention reason has been decaying for two weeks. SpectralGeneralCaseAudit.lean:110-114: 'the last link of that chain is gone — the terminal axiom was deleted as FALSE … what changed is the REASON the axiom is retained, which is now weaker than this note recorded.' PVMBridge.lean:540-554 says the same and ends 'Do not read the sentence above as still current on its own.' Nobody acted on either note.
- CHARTER BUILD-QUEUE #1 (docs/YANG-MILLS-CONSTRUCTION.md:606-608) reads 'Layer 1 closure — finish the unbounded-operator spectral theorem and the named PVM convergence lemmas.' The unbounded spectral theorem is `spectral_theoremB`, proved pure-kernel since s781; the named PVM convergence lemmas were the `weighted_stepFun_L2_convergence` / `integralBounded_indicatorBdd_tendsto` pair, both retired by s906 and gated by `assert_axiom_retired` at PhysProof.lean:659,661. Every named item under priority #1 is DONE. The proposal is right that the heading should not stand — it understates by saying it is merely 'misleading as written'.

### Cost

DELETIONS (~191 Lean lines):
 • PhysProof/Analysis/SpectralTheory/PVMBridge.lean 451-594 (144 lines) — the axiom docstring, `spectralPVM_exists_axiom`, `spectralPVM_exists`, `spectralPVM`.
 • PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean 335-346 (12 lines) — `constructSpectralPVM` + docstring.
 • PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean 950-984 (35 lines) — `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false` + docstring + `assert_no_sorry`.
 • PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean 116-117 and 296 (3 lines) — the two ident-form pins that cannot resolve after deletion.

ADDITIONS (~45 lines):
 • PVMBridge.lean: extend the existing s797 TOMBSTONE (596-635) to carry the ZFC-independence essay that currently lives in the axiom docstring — this is the only content genuinely at risk (~25 lines condensed, or move it verbatim into META/ and cite).
 • SpectralTheorem.lean: ~10-line tombstone where the specialized refutation was, pointing at `domain_secondMoment_characterisation_yields_false` as the strictly stronger pure-kernel successor.
 • PhysProof.lean: +2 lines, `assert_axiom_retired "PhysProof.spectralPVM_exists_axiom"` beside the two s906 lines at 659-662. This is the build-gated replacement for the deleted `#axiom_carriers` pin.
 • SpectralGeneralCaseAudit.lean: ~6-line note that the 22 surviving string pins on this axiom are now vacuous by design (same wording the file already uses for `spectral_theorem_axiom` at 119-128).

EDITS (no new math):
 • MathLibDebt.lean: remove `"spectralPVM_exists_axiom",` (1058); convert the orphaned block 1070-1079 into a REMOVED note and re-home it so it no longer reads as belonging to `cameron_martin_withDensity_axiom`.
 • PVMBridge.lean:11 diffRationale — rewrite (drop the 500-1500 price and the Mathlib PR line).
 • docs/YANG-MILLS-CONSTRUCTION.md:606-608 — rewrite build-queue #1. Every item it names is done; the honest replacement is the next actual Layer-1 gap (my read: the sharp-constant port, ~340 lines, named in s907's journal), or promote Layer 6 / the D1 Osterwalder-Seiler ladder to #1.
 • .refuted-axioms.json — drop `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false` from the `refutation_decls` of the `constructSpectralPVM_domain_scalarMeasure_axiom` entry (it will no longer be a declaration; `domain_secondMoment_characterisation_yields_false` remains and is the stronger one). `scripts/_warrant_lib.py` reads this field.
 • .signature-registry regenerates (3 entries drop: 6020, 6028, 19340).

WHAT MUST BE RE-PROVED: nothing. Every surviving theorem in the chain is already pure kernel.
WHAT BREAKS: one full build is required (PVMBridge has 3 direct importers but sits deep; s907 measured 8755 jobs). Nothing outside those 3 modules references any deleted name — measured by the 778701-declaration carrier sweep and by grep.
AXIOM COUNT: 149 → 148 per `.axiom-stratification.json` (generated 2026-09-20T18:40Z; I did not re-run the generator, it writes state). `PhysProof/Analysis/SpectralTheory/` becomes axiom-free.
GATING: correctly filed as level 2 and waiting. DIRECTIVES s837's blanket L2 exempts "anything that changes a Lean *statement*", and a deletion is a statement change. This needs your yes.

### Risks

- The ~114-line ZFC-independence essay in the axiom docstring (PVMBridge.lean:451-564) is the one thing with real value in the deletion set, and it is NOT formalized anywhere — it is metatheoretic prose. If it is deleted rather than moved, the project loses the written argument for why two spectral grades exist. MITIGATION: move it verbatim into the s797 tombstone or into META/ before deleting, and make that a gate on the commit, not a good intention.
- The 22 surviving `assert_not_axiom_matching … "PhysProof.spectralPVM_exists_axiom"` string pins in SpectralGeneralCaseAudit.lean become vacuously green. The file's own header warns this is the string form's failure mode ('a rename of the target axiom makes these pins silently vacuous'). The `assert_axiom_retired` line in PhysProof.lean is the honest replacement, but if it is forgotten, 22 green lines will be measuring nothing. This is the single most likely way to get this wrong.
- I did not run `lake build` (forbidden by the task). My claim that nothing else breaks rests on a live 778701-declaration carrier sweep plus grep, not on a compile. A `simp` lemma or an `open` I did not anticipate could surface. Low probability, non-zero.
- The axiom is ZFC-INDEPENDENT, not kernel-refuted. The warrant for deletion is weaker than the s840 `horizontalLift_ode_*` case (where False was derivable) and weaker than the s902 case (single-axiom kernel refutation). If you want the trust base to shed only demonstrably-false axioms, this one does not qualify on those terms. It qualifies on the s797 P0 grounds — the grade is condemned, the flagship was moved, and this axiom was left behind.
- If build-queue #1 is rewritten in the same commit, the charter's priority order changes without a separate decision. That is a scope creep risk. It can be split: delete the axiom now, and file the charter rewrite as its own one-line item.
- The MathLibDebt orphaned-comment defect I found means the registry price has been silently mis-attached since s905. If the same insertion pattern was used for the other two s905 removals, other entries may be similarly detached. I checked only this one.

### What would change the recommendation

- A live consumer of `spectralPVM` or `constructSpectralPVM` that my sweep missed — e.g. one introduced in a module not reachable from `import PhysProof`. Test: `#axiom_carriers_matching "PhysProof.spectralPVM_exists_axiom"` from the root after a full build; if it reports more than the 5 I measured, my pricing is wrong.
- A reason the SPECIALIZED refutation artifact carries information the universal one does not. I claim it is a delta-reduction instance. If `constructSpectralPVM T hsa` is not definitionally `pushforwardPVM (spectralPVM (boundedTransform T hsa))` — e.g. if an `@[irreducible]` or a structure-eta subtlety blocks it — the specialized theorem is not recoverable and deleting it loses a claim. Test: prove the specialized statement by `exact domain_secondMoment_characterisation_yields_false (fun T hsa => spectralPVM (boundedTransform T hsa)) h T₀ hsa₀ hproper` inside the module. I could not run this from outside because both names are `private`.
- A stated intention to USE an all-sets `ProjectionValuedMeasure` for a bounded self-adjoint operator in future Yang-Mills work. If some road still plans to go through the all-sets grade, deleting the only route to one is a real loss — though the right response would then be to fix that road, since the object provably cannot be constructed in ZFC.
- Evidence that the ZFC-independence argument in the docstring is itself wrong — specifically, that the stepApprox tie alone does NOT force E to be the spectral measure (it constrains only the first moment of each μ_x directly). The docstring's 'witness uniqueness (remark, not formalized)' paragraph is the load-bearing step and it is explicitly not formalized. If that step fails, the axiom might be satisfiable at all-sets grade after all, and the whole two-grade architecture rests on an unchecked remark. That would be a much bigger finding than this proposal, and it would point at KEEPING the axiom while someone checks.
- A decision that vacuous string pins are acceptable collateral. If you would rather not add the `assert_axiom_retired` line, I would argue for keeping the ident-form pin and therefore the axiom — a vacuous 22-line certificate is worse than an honest axiom.

### Measured this session

- `spectral_theoremB` is at PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean:1810 and is PURE KERNEL. Kernel-checked this session: `lake env lean` on a probe importing SpectralUniqueness gave `'PhysProof.BoundedTransformLift.spectral_theoremB' depends on axioms: [propext, Classical.choice, Quot.sound]`. Same for `spectral_existsBW` and `spectral_uniqueBW`. Proposal claim (1) CONFIRMED.
- `spectralPVM_exists_axiom` is at PhysProof/Analysis/SpectralTheory/PVMBridge.lean:565, `private axiom`, over `BoundedSelfAdjoint H`, concluding `∃ E : ProjectionValuedMeasure H, ∀ x, Tendsto (fun n => E.stepApprox (fun t => (t:ℂ)) n x) atTop (nhds (T.toClm x))` — the ALL-SETS grade. Proposal claim (2) CONFIRMED at source.
- CARRIERS RE-MEASURED LIVE, not from the cached census. `#axiom_carriers_matching "PhysProof.spectralPVM_exists_axiom"` on a probe importing the whole library: scanned 778701 declarations, matched 1 axiom, reported exactly 5 carriers — `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`, `spectralPVM`, `spectralPVM_exists`, the axiom itself, `constructSpectralPVM`. Proposal claim (3) (3 real carriers) CONFIRMED.
- THE CRUX, ANSWERED: `PhysProof.RMKSpectral.boundedBorelPVM_tie` (PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean:3397, s746) is PURE KERNEL — `#print axioms` gives exactly `[propext, Classical.choice, Quot.sound]` — and `#check` prints its type as `∀ (T : BoundedSelfAdjoint H) [Nontrivial H], ∃ E, ∀ x, Tendsto (fun n => E.stepApprox (fun t => ↑t) n x) atTop (nhds (T.toClm x))`. That is the axiom's statement verbatim, over BOUNDED T, with the STRONG stepApprox tie, one grade down (BorelPVM).
- The two `stepApprox` definitions are the same formula. SpectralMeasure.lean:429 (all-sets) and BorelPVM.lean:918 (Borel) both sum over `Finset.range (2*n*2^n)` with `val = (-n*N+k)/N` and cells `Ico val (val+1/N)` — window [-n,n), mesh 2^-n. BorelPVM's only difference is that it carries `measurableSet_Ico`. So `boundedBorelPVM_tie` and the axiom differ in the PVM grade and in nothing else.
- The single surviving downstream consumer, `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false` (SpectralTheorem.lean:970-984), does NOT use the axiom's content. Its proof body is `refine hproper ?_; rw [h T₀ hsa₀]; exact pushforward_secondMoment_set_eq_univ (spectralPVM (boundedTransform T₀ hsa₀))` — and `pushforward_secondMoment_set_eq_univ` (line 908) holds for EVERY PVM. It carries the axiom only because its STATEMENT names `constructSpectralPVM`.
- Its content is already proved universally and axiom-free. `domain_secondMoment_characterisation_yields_false` (SpectralTheorem.lean:1006-1023) quantifies over `E : ∀ T, T.IsSelfAdjoint → ProjectionValuedMeasure H` and is PURE KERNEL by probe this session. It is `assert_no_sorry` + `assert_pure_kernel` gated at lines 1025-1026.
- `constructSpectralPVM` (SpectralTheorem.lean:344-346) is literally `pushforwardPVM (spectralPVM (boundedTransform T hsa))`, so the specialized theorem is a delta-reduction instance of the universal one. The universal theorem's own docstring says so: "Instantiating `E := fun T hsa => spectralPVM (boundedTransform T hsa)` recovers the theorem above."
- `pushforwardPVM` (SpectralTheorem.lean:313) and `pushforward_secondMoment_set_eq_univ` (line 908) SURVIVE the deletion — the universal refutation uses both in its statement and proof. Grep for both names returns only lines 313, 908, 948, 982, 998, 1022.
- There is no Borel→all-sets direction in the tree. `grep` for `toBorelPVM` finds only `ProjectionValuedMeasure.toBorelPVM` (BorelPVM.lean:1156) — the RESTRICTION direction. No `BorelPVM → ProjectionValuedMeasure` map exists.
- `spectralPVM_exists_axiom` is the ONLY axiom in `PhysProof/Analysis/SpectralTheory/`. From `.axiom-stratification.json` (generated 2026-09-20T18:40:27Z, 149 axioms listed): the only other Analysis-tree spectral axioms are `nelson_analytic_vector_ess_self_adjoint_axiom` (AnalyticVector.lean) and `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean).
- PVMBridge.lean has only THREE direct importers: SpectralTheorem.lean, SpectralGeneralCaseAudit.lean, RMKSpectralConstruction.lean (`grep -rl 'import PhysProof.Analysis.SpectralTheory.PVMBridge'`).
- The ident-form audit pins that BREAK on deletion are exactly two: SpectralGeneralCaseAudit.lean:116 `assert_uses_axiom_matching spectralPVM uses …` and :296 `#print axioms spectralPVM`. The other 22 `assert_not_axiom_matching … "PhysProof.spectralPVM_exists_axiom"` lines are STRING pins and go vacuously green — the file itself documents this precedent for `spectral_theorem_axiom` at lines 119-128.
- `assert_axiom_retired` exists and is the right gate (PhysProof/Util/AxiomCarriers.lean:596; used at PhysProof.lean:659,661 for the two s906 retirements, with a documented negated control in META/sturm-interlace-s906/).
- The census I did NOT trust: `.axiom-closure-census.json` is dated 2026-09-19T22:38Z and FIVE .lean files are newer than it (MathLibDebt, AxiomCarriers, BorelGradeCalculus, FiniteDimSpectral, SturmCount). Its carrier list happened to agree with my live sweep, but it was stale by construction.
- `.refuted-axioms.json` `axioms[]` is EMPTY — `spectralPVM_exists_axiom` is NOT kernel-refuted. It appears only in the prose and `refutation_decls` of the `retired` entry for `constructSpectralPVM_domain_scalarMeasure_axiom`.

### Full reasoning

## 1. The chain, as it actually stands today

Measured live this session with the project's own instrument, against the whole library (778 701 declarations scanned):

    spectralPVM_exists_axiom            PVMBridge.lean:565   private axiom, all-sets grade
      └─ spectralPVM_exists             PVMBridge.lean:580   body = the axiom
          └─ spectralPVM                PVMBridge.lean:592   = (spectralPVM_exists T).choose
              └─ constructSpectralPVM   SpectralTheorem.lean:344
                  └─ constructSpectralPVM_domain_scalarMeasure_axiom_yields_false
                                        SpectralTheorem.lean:970

Five carriers, three of them real, exactly as the proposal says. What the proposal did not do — and what decides the question — is read the last one.

That theorem's proof is three tactics:

    refine hproper ?_
    rw [h T₀ hsa₀]
    exact pushforward_secondMoment_set_eq_univ (spectralPVM (boundedTransform T₀ hsa₀))

`pushforward_secondMoment_set_eq_univ` (line 908) holds for EVERY projection-valued measure. The proof never touches the axiom's content. The axiom rides along only because the theorem's hypothesis mentions `constructSpectralPVM T hsa`, and `constructSpectralPVM` is defined from `spectralPVM`, which is an `Exists.choose` on the axiom.

And sixteen lines further down, the same file already proves the general case:

    theorem domain_secondMoment_characterisation_yields_false
      (E : ∀ (T : UnboundedOperator H), T.IsSelfAdjoint → ProjectionValuedMeasure H) … : False

quantified over every PVM assignment, `assert_pure_kernel`-gated, probed pure kernel by me this session. Its own docstring says the specialized theorem is recovered by instantiation. So the specialized theorem is an instance of a theorem the file already has, and the axiom exists in the environment to make that instance writable.

## 2. Why "build the bridge" is off the table

The proposal names three gaps and calls the size unmeasured. Measured:

 • weak→strong: ZERO. `boundedBorelPVM_tie` is the strong stepApprox tie.
 • unbounded→bounded: ZERO. `boundedBorelPVM_tie` is stated over `BoundedSelfAdjoint H`.
 • Borel→all-sets: NOT EXPENSIVE — UNAVAILABLE. This is the Banach-Kuratowski step. No `BorelPVM → ProjectionValuedMeasure` map exists in the tree and none can be built in ZFC.

RMKSpectralConstruction.lean has been saying this since s746, at line 3747: "the Borel-grade analogue of `spectralPVM_exists_axiom` is a theorem (`boundedBorelPVM_tie`). The axiom itself is not discharged … Supersession, not discharge."

The proposal's caveat was written in good faith against `spectral_theoremB` because that is the theorem the session had just been reading. It picked the flagship instead of the exact-shape sibling. That is worth saying out loud because it is the proposal's only genuinely wrong claim, and it is the one the proposal itself flagged as the risky part.

## 3. Step 4 of the brief: is the axiom refutable?

No, and the proposal does not understate the problem. The task asked whether `stepApprox` is a broken mechanism for the identity symbol given s906's atom result. It is not:

 • `stepApprox` samples a window [-n, n) at mesh 2^-n. For n > ‖T‖ the cells cover the spectrum and the sum is a genuine Riemann sum; the error is O(2^-n).
 • s906's `stepApprox_limit_ne_pvm_on_atom` fails for the INDICATOR of {1/3} — a discontinuous symbol. Its companion `stepApprox_tendsto_atom_of_continuous` gets the SAME atom right for any continuous symbol. The identity is continuous.
 • Decisively: `boundedBorelPVM_tie` PROVES this exact tie one grade down. A broken mechanism could not be proved.

The axiom is also satisfiable at scalar operators (T = 0, E = Dirac at 0 gives `stepApprox = 0 • I = 0 = T`), so it is not refutable by any single instantiation. Its defect is existential and metatheoretic: at continuous spectrum, under CH, no witness exists. That argument lives in the axiom's own docstring at PVMBridge.lean:502-519 and is NOT formalized.

One caution I want on the record: the load-bearing step of that argument is the "witness uniqueness (remark, not formalized)" paragraph at lines 479-487 — the claim that the stepApprox tie pins E down to the spectral measure. If that remark is wrong, the axiom might be satisfiable after all and the two-grade architecture rests on an unchecked sentence. I did not verify it. It would not change the deletion recommendation (the axiom is unconsumed either way) but it is the single most interesting unverified thing in this neighbourhood.

## 4. Why deletion beats restatement

Option (a) in the proposal — restate the consumers over the Borel grade — would mean redefining `spectralPVM` as `(boundedBorelPVM_tie T).choose`, redefining `constructSpectralPVM` as a `BorelPVM` pushforward, and restating the refutation artifact over the new object. That is maybe 40-60 lines and it is honest. But it preserves a theorem that is already redundant, and it reintroduces the `Exists.choose` idiom on a theorem that has a named constructed witness (`spectralBorelPVM`) — a step backwards. The refutation artifact is not worth porting.

Deletion is strictly cleaner and the precedent is yours from 2026-09-07. `.refuted-axioms.json` records the deletion of this chain's next link up with the note: "Cost zero headline: all three carriers were in-module and two were refutation artifacts." Same shape, one link down.

## 5. What I would do in the executing session, in order

1. Move the ZFC-independence essay (PVMBridge.lean:451-564) into the existing s797 tombstone, and verify it reads standalone. Commit that ALONE first, so the prose is safe before anything is deleted.
2. Delete SpectralTheorem.lean 950-984 with a tombstone naming `domain_secondMoment_characterisation_yields_false`; delete 335-346.
3. Delete PVMBridge.lean 451-594.
4. Delete SpectralGeneralCaseAudit.lean 116-117 and 296; add the vacuity note.
5. Add `assert_axiom_retired "PhysProof.spectralPVM_exists_axiom"` to PhysProof.lean beside 659-662. This is the step that must not be skipped — without it, 22 string pins go silently vacuous.
6. Full build.
7. MathLibDebt.lean: remove the entry AND repair the orphaned comment block (1070-1079) that s905 detached from it.
8. `.refuted-axioms.json`: drop the deleted decl from `refutation_decls`.
9. Charter build-queue #1 — separate commit, separate decision if you prefer.

## 6. The thing I would most want you to take from this

The axiom did not survive because anyone argued for it. It survived because the note explaining why it survived kept getting weaker without anyone acting. PVMBridge.lean:552-554, written 2026-09-07: "That is a weaker warrant for keeping it than the s797 grep recorded … Do not read the sentence above as still current on its own." SpectralGeneralCaseAudit.lean:112-114 says the same. Both notes are honest, both are two weeks old, both were read and neither was acted on. The repair for that is not a better note — it is the subject-only-carriage detector in the reframe field, which would have failed the build the day the s902 deletion landed.
