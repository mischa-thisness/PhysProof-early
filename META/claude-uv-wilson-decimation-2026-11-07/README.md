# claude-uv-wilson-decimation-2026-11-07: exact decimation bricks for the Wilson law

Worker: Claude (claude/claude-uv-wilson-decimation-2026-11-07), base
`ef1273f8925a327a336a40fbf26621847334c5a2`. Spec:
`PhysProof-scratch/claude-loop-2026-11-07/specs/claude-uv-wilson-decimation-2026-11-07.md`.
I followed the adversarial review's revised units U1' and U3'.

## What landed

Two new modules. Neither has a `sorry`, a new axiom or a `native_decide`.
All 48 new public declarations have axiom closure `[propext, Classical.choice, Quot.sound]`;
`build-receipt.json` holds the `#print axioms` output. Since the fix round
(see below), every one of the 50 declarations in the two files (35 in
`WilsonBlockLink`, 15 in `WilsonDecimationRG`; 48 public, 2 private helpers,
theorems and defs alike) has an in-file `assert_pure_kernel` guard. Since
round 2 (see the end of this file), each of the 43 theorems (29 in
`WilsonBlockLink`, 14 in `WilsonDecimationRG`, private helpers included) and
the def `blockEffAction` also carries `assert_no_sorry`; before round 2 only
12 headlines did. At `da58c7549` the `assert_pure_kernel` coverage was not complete:
`dblZ_intCast` and the seven defs had no `assert_pure_kernel` (their closure
was pure, checked by `#print axioms`), although this README said every public
theorem had one. No existing declaration was edited.

### U1': `PhysProof/Physics/QFT/Constructive/WilsonDecimationRG.lean` (namespace `PhysProof.WilsonDecimationRG`)

| line | declaration | plain statement |
|---|---|---|
| 90 | `blockEffAction P B β U` | `-log fiberZ`: the block links are integrated out against product Haar with the actual Wilson weight, and the outside links are held fixed |
| 94 | `measurable_blockEffAction` | it is measurable |
| 100 | `blockEffAction_replace` | bookkeeping: it depends only on the retained links (from `fiberZ_replace`) |
| 107 | `exp_neg_blockEffAction` | bookkeeping: `exp(-S_eff) = fiberZ` |
| 113 | `blockEffAction_empty` | bookkeeping: an empty block gives `β·S` (the identity step) |
| 122 | `blockEffAction_univ` | bookkeeping: the full block gives the constant `-log Z` |
| 133 | `blockEffAction_zero_coupling` | bookkeeping: at `β = 0` it is identically `0` for every block |
| 152 | `integral_mul_fiberZ` | **marginal exactness**: `∫ F·fiberZ dHaar = ∫ F·exp(-βS) dHaar` for every bounded measurable `F` of the retained links (Fubini, `measurePreserving_swapBlock`, `integral_map`) |
| 201 | `integral_fiberZ` | the `F = 1` case: `∫ fiberZ dHaar = Z` |
| 214 | `integral_wilsonGibbs_eq_effective` | `∫ F dμ_β = Z⁻¹ ∫ exp(-S_eff)·F dHaar` for such `F` |
| 232 | `const_mutant_normalizes` | mutant, first half: the constant `-log Z` passes normalization |
| 266 | `const_mutant_fails_exactness` | mutant, second half (must fail): the origin plaquette observable depends only on links outside `retainedBlock` (so it is admissible for that block), and the constant `-log Z` fails marginal exactness on `torusPlaquettes 4 4` for it, at every `β > 0` |
| 292 | `retained_blockEffAction_nonconstant` | non-degeneracy: for `β > 0` the effective action on `torusPlaquettes 4 4` with the proper block `retainedBlock` is not constant |

There are also two private helpers (`integrable_of_abs_le` at line 140 and
`origin_haar_zero_wilson_pos` at line 241), four `example` instances and the
`#check` lines.

### U3': `PhysProof/Physics/QFT/Constructive/WilsonBlockLink.lean` (namespace `PhysProof.WilsonBlockLink`)

| line | declaration | plain statement |
|---|---|---|
| 95 | `dblZ m : ZMod m →+ ZMod (2m)` | the DOUBLING map `k ↦ 2k` (`ZMod.lift` of `zmultiplesHom 2`). No halving map is used |
| 103, 106 | `dblZ_intCast`, `dblZ_one` | `dblZ k = k•2`, and `dblZ 1 = 2` |
| 111, 115 | `fineParity`, `fineParity_dblZ` | parity `ZMod (2m) →+* ZMod 2`; doubled points are even |
| 122 | `dblZ_injective` | doubling is injective |
| 134, 136 | `dblSite`, `dblSite_injective` | coarse site `x` maps to fine site `2x`, injectively |
| 142, 151 | `dblSite_shift`, `shift_shift_dblSite` | one coarse step is two fine steps |
| 164, 168 | `fineLink`, `fineParity_shift_self` | `inl` gives `(2x, μ)` and `inr` gives `(2x+μ̂, μ)` |
| 174 | `fineLink_injective` | distinct coarse links use disjoint fine links (proved by parity), for every `m` including `m = 0` (no `[NeZero m]` binder) |
| 199, 202, 205 | `blockLink`, `continuous_blockLink`, `measurable_blockLink` | `U'(x,μ) = U(2x,μ)·U(2x+μ̂,μ)` |
| 213 | `measurePreserving_restrict_injective` | restricting a product probability measure along an injection preserves it |
| 232, 240 | `measurePreserving_mul_pair`, `measurePreserving_mulPairs` | the product of independent Haar links is Haar (Mathlib's `measurePreserving_prod_mul`; no hand-made pushforward lemma) |
| 252 | `measurePreserving_blockLink` | product Haar on side `2m` maps to product Haar on side `m` |
| 264 | `blockLink_siteGauge` | `blockLink (g·U) = (g ∘ dblSite)·blockLink U` for every fine gauge `g` |
| 275 | `blockLink_plaquette` | **geometry pin**: the coarse 1×1 plaquette of the blocked links is the fine 2×2 rectangle at `2x` |
| 288, 294 | `blockLink_plaqHolonomy`, `loopObservable_blockLink` | the same pin in `plaqTuple` and observable form |
| 302 | `wilsonGibbsAction_blockLink` | the coarse Wilson action of the blocked links is the sum of the fine 2×2 loop actions |
| 319, 322 | `effMeasure β`, `effMeasure_isProbability` | the exact blocked law: the pushforward of `wilsonGibbs (torusPlaquettes d (2m)) β` under `blockLink`; a probability measure |
| 332 | `effMeasure_ac` | `effMeasure β ≪` coarse product Haar, so the blocked law has a density (a.e. positivity of that density, which `-log` of it would need, is not proved) |
| 345 | `effMeasure_gauge` | coarse gauge invariance for every `g'`, via `Function.extend dblSite g' 1` |
| 359 | `effMeasure_zero` | at `β = 0` the blocked law is coarse Haar (the degenerate model) |
| 365 | `integral_effMeasure_plaquette` | the coarse plaquette mean of the blocked law is the fine `W(2,2)` at `2x` |
| 377 | `measurePreserving_firstHalf` | control (i): keeping only the first half-link is ALSO Haar-preserving, so measure preservation does not pin the geometry |
| 386 | `effMeasure_plaquette_pos` | for SU(2), `μ ≠ ν` and `β > 0`, the coarse plaquette mean of the blocked law is `> 0` (`wilsonW_even_box_pos`); this holds for every coarse side `m ≥ 1` |
| 396 | `haar_plaquette_zero` | under coarse Haar, for SU(2), `μ ≠ ν` and `m > 1`, the same mean is `0` (`wilsonW_haar_zero_of_ne`) |
| 406 | `effMeasure_ne_haar` | control (ii), a mutant that must fail: the blocked SU(2) law is NOT coarse Haar for `β > 0`, `μ ≠ ν` and `m > 1` (`m = 1` is left open in the kernel. There the coarse torus has one site, so the coarse plaquette is the commutator of two links; an out-of-kernel Schur-orthogonality computation, not checked in Lean, gives its Haar mean as 1/4) |

There are also four `example` instances, among them the 4D side 4 → side 2
blocking at `β = 1` (`effMeasure ≠ Haar`), and the `#check` lines.

## Controls

- **Non-vacuity.** The marginal exactness identity is stated for all
  bounded measurable retained-link observables, not only `F = 1`. Both of its
  non-degeneracy instances are on the full 4D SU(2) side-4 torus at `β > 0`.
  Neither instance is the degenerate `B = ∅` step or the `β = 0` model.
  `blockLink` is checked on the 4D side 4 → side 2 torus, which is not the
  degenerate model.
- **Mutants that must fail, proved false in the kernel.**
  `const_mutant_fails_exactness` shows that the constant effective action
  passes normalization (`const_mutant_normalizes`) but fails exactness. Since
  the fix round its statement also carries the admissibility conjunct
  `DependsOn fourOriginObservable (retainedBlock : Set (Edge 4 4))ᶜ`, so the
  kernel statement itself names the proper block.
  `effMeasure_ne_haar` shows that "the blocked law is just Haar" is false.
- **A passing mutant, which shows a test's limit.** `measurePreserving_firstHalf`
  passes measure preservation with the wrong geometry. The load-bearing
  geometry lemma is therefore `blockLink_plaquette`, not measure preservation
  or covariance.
- **Proof-script mutant** (weaker evidence). In
  `runs/.../mutant_plaquette_one_one.lean` the fine 2×2 rectangle is replaced
  by the fine 1×1 plaquette, and the same tactic script fails (exit 1). This
  only shows that the script does not close arbitrary loop identities. It does
  not prove the mutated statement false.
- **A control I priced and dropped (not written in Lean).** A must-fail control for the
  `firstHalf` map on the plaquette (its pushforward plaquette mean is an
  open-path expectation) would need a center-gauge argument at the site
  `2x+μ̂`. That argument breaks for `m = 1`, where `2ν̂ = 0`. Pricing it at
  60 to 80 lines, I did not do it.

## What this does NOT prove

- U1' works on one edge set. It has no coarse lattice, no rescaling, no
  coupling and no flow. Despite the module name, it is not an RG step. It
  equals the `S_eff` of the `RGStep` docstring only for the trivial blocking
  "restrict to retained links". The non-constancy control may come from the
  bare action on plaquettes outside the block, so it does not show that new
  interactions are generated.
- U3' is an exact single-path decimation map. It is not Bałaban's averaging
  map. No locality, polymer expansion or volume-uniform bound on the
  effective density is claimed, and decimated measures can be non-Gibbsian.
  It defines no matching, effective coupling, step function or iteration.
- The two modules do not connect. Bridge U1b (decimate onto the coarse-axis
  links, use midpoint gauge invariance to factor through `blockLink`, then
  push Haar forward) is not attempted.
- Outside the kernel, as the module docstring records: in tree-level
  perturbation theory, single-level matching of the coarse plaquette against
  the fine blocked 2×2 loop gives a geometric flow, `g'² ≈ (c₂₂/c₁₁) g²`.
  That flow is not a `CouplingRecursion`, so this is not the intended
  downstream use.

## The related open target, and why this does not close it

`uv_stability` (`RenormalizationGroup.lean:403`, sorry at :411, DO NOT CLOSE
at :412) is untouched, and so is `RenormalizationGroup.lean`
(`git diff ef1273f89 -- RenormalizationGroup.lean` is empty).
As triaged, `uv_stability` is degenerate: its conclusion is equivalent to
True, and its strict-decrease sign is opposite to asymptotic freedom under
coarse-graining. The bricks here are defined objects that an effective-action-form or
multi-level MCRG restatement could build on; the scalar single-level form
would use `blockLink` but not `blockEffAction`, and a Bałaban-form
restatement needs a different (averaging) map that neither module supplies.
They define no coupling and no flow, so they neither prove, refute nor bear
on the truth of `uv_stability` or on its sign.
Choosing the restatement form (effective-action form, multi-level MCRG, or
single-level scalar matching) is Mischa's decision, and this work does not
presuppose it. The open count is unchanged.

## Integrator requests

1. Root imports for `PhysProof.lean`. A natural place is after
   `WilsonBlockConditionalExpectation` (PhysProof.lean:641):
   ```
   import PhysProof.Physics.QFT.Constructive.WilsonDecimationRG
   import PhysProof.Physics.QFT.Constructive.WilsonBlockLink
   ```
   I built both modules standalone through the wrapper. I did NOT run the
   full-project build: there is no root import yet, and the main checkout
   belongs to the integrator.
2. Glossary coverage (`scripts/check-glossary-coverage.py` raises
   `new-module-review` for both paths). Add both modules to `module_inventory`
   and the coverage map in `dashboard/src/data/glossary-coverage.json`.
   Candidate existing terms: `renormalization-group`, `heat-bath`,
   `gibbs-measure`, `wilson-plaquette`, `lattice-gauge`, `gauge-theory`.
   A new entry for "decimation / block-link map" may be warranted. Its scope
   should state: exact, not Bałaban, no flow.
3. Naming. The adversarial review asked that U1' not carry "RG" in its file
   name (suggested `WilsonBlockEffectiveAction.lean`). The claimed path fixed
   the name `WilsonDecimationRG.lean`, so the module docstring states the
   boundary instead. A rename before integration is welcome, but it needs a
   new claim.
4. Record follow-ups, not edited here (spec "stale prose"):
   - the BalabanStructuralPackage "IF... THEN" docstring;
   - the "Hard (~200 lines)" DIFFICULTY note;
   - the `.sorry-db` strategy/blocked_by fields for `uv_stability`;
   - the memory note `project_uv_stability_statement_bug`;
   - attempts s959/s979, which cite a nonexistent `blockSpinOperator` (the
     module defines `blockOperator`).
5. `.sorry-db`. On commit, the pre-commit `sorry-db-guard.sh` raised a
   WARN-level drift notice (projected hash `6e7751d1 → 5b158b5a`). The commit
   still went through, with hooks on. I did not refresh `.sorry-db`: it is not
   a claimed path, and the guard says refreshing is close-out work (scan plus
   classifier). Neither new file contains a `sorry` token, so the drift cannot
   come from a new open sorry. Re-measured in the fix round (commands in
   `detectors.txt`): `scripts/sorry-scan.sh` run in scratch, with
   `SORRY_DB_IN` the committed `.sorry-db` (identical at base and HEAD) and
   `SORRY_DB_OUT` under the run directory, over the base `PhysProof/` tree and
   over the same tree plus the two new files. Both runs report 9 open, 9 sorry
   tokens, 664 done and 627 dashboard nodes, and both give normalized hash
   `5b158b5a`, against `6e7751d1` for the committed `.sorry-db`. The base was
   already drifting; this branch contributes no drift.
6. `make integrity` expectation. `scripts/check-architecture-layers.py --gate`
   exits 1 in this worktree, with exactly two upward edges:
   `PhysProof.Axioms.MathLibDebt -> PhysProof.Analysis.MargolusLevitinBound`
   and `-> PhysProof.Analysis.OrthogonalizingSpectralEvolution`
   (`MathLibDebt.lean:179-180`, unchanged from base `ef1273f89`). The gate
   output names neither new module. The gate is red whatever this branch does.
7. Decision input for Mischa (no action needed for these bricks): the
   restatement form for `uv_stability` and the count presentation (decision
   d2671882). The flow-direction finding stands: any restatement must flow by
   the inverse (bare-coupling) map, or reverse the sign, and must index steps
   by torus size.

## Fix round (after review of `da58c7549`)

Two adversarial reviewers found three blocking defects. All three are fixed
in a new commit on top of `da58c7549` (no amend).

1. `WilsonDecimationRG` module docstring. It claimed that "the first half of
   any position-space renormalization-group step is a decimation". That is
   false as a general claim: Bałaban's averaging map, majority-rule maps and
   smeared block-spin kernels keep no fine variables. It now says "One simple
   kind of position-space RG step begins with a decimation" and names those
   other kinds. The boundary paragraph now says that "RG" in the module name
   refers only to decimation, one kind of RG step, and that the module does
   not construct an RG step.
2. This README overclaimed the bricks' relevance to `uv_stability`. The
   sentence now matches the spec review: `blockEffAction` is not on the path
   of the scalar single-level form, and a Bałaban-form restatement needs an
   averaging map that neither module supplies.
3. Guards. `assert_pure_kernel dblZ_intCast` was missing. It is added, and so
   are guards for the seven defs and the two private helpers. Every
   declaration in both files now carries one (the count check is in
   `detectors.txt`).

Non-blocking review notes also taken:
- `fineLink_injective` dropped its unused `[NeZero m]` binder (the proof is
  unchanged; the build `#check` shows `∀ {d m : ℕ}, Function.Injective fineLink`).
- `const_mutant_fails_exactness` gained the `DependsOn ... retainedBlock`
  conjunct, so the statement names its block.
- The `effMeasure_ac` docstring says "density", not "effective action": absolute
  continuity gives a Radon-Nikodym density, and `-log` of it would need a.e.
  positivity, which is not proved.
- The Swendsen citation is softened to "a blocking of the kind iterated in
  MCRG matching". The docstring now notes that Swendsen's 1979 paper treated
  spin systems, and that gauge MCRG blockings usually add staples to the link
  product. The `WilsonBlockLink` opening no longer calls the map "the
  simplest position-space RG map", and the `effMeasure` docstring no longer
  calls it "an exact decimation RG law".
- Correction to the `da58c7549` commit message (it cannot be amended without
  rewriting history). It says "Coarse Haar gives 0, so the blocked law is not
  Haar" and omits the hypotheses. The correct statement is: for `μ ≠ ν` and
  coarse side `m > 1`, coarse Haar gives 0. At `m = 1` the coarse plaquette is a
  commutator, and the reviewer computed its Haar mean as 1/4 by Schur
  orthogonality. That computation is not in the kernel, and `effMeasure_ne_haar`
  leaves `m = 1` open. The new commit message records this correction.

Not changed: the imports that are already pulled in transitively
(`WilsonBlockLink.lean:5,6,7,10`, `WilsonDecimationRG.lean:7`). The spec asked
for them, and no gate checks for them.

## Round 2 (2026-11-06, one new commit on top of `5b60f8012`)

No statement changed. One proof script and the two guard lists changed.

1. **A foreign equation lemma is no longer realized.** At `5b60f8012`,
   `integral_mul_fiberZ` rewrote with `rw [configPairMeasure, ...]` at
   `WilsonDecimationRG.lean:179` and `:194`. That made this module realize
   `PhysProof.WilsonGibbs.configPairMeasure.eq_1`, an equation lemma in the
   namespace of the module that defines `configPairMeasure`
   (`WilsonActivatedTwoCopy.lean:169`). A probe that lists, for each new
   module, every constant it adds outside its own namespace printed exactly
   that one name for `WilsonDecimationRG` (19 constants) and none for
   `WilsonBlockLink` (55 constants). Both lines now read
   `unfold configPairMeasure; rw [integral_prod _ ...]`. This is the form
   already used at `:173` and at `WilsonBlockResampling.lean:279`. For a
   non-recursive global definition, `unfold` is identical to `delta`
   (toolchain `Init/Tactics.lean:871`). After the rebuild the same probe
   prints no foreign constant for either module (18 and 55 constants).
   Line numbers are unchanged, so the tables above still hold.
2. **The `m = 1` row is reworded.** The `effMeasure_ne_haar` row no longer
   states the `m = 1` Haar mean as a fact. It says that `m = 1` is left open
   in the kernel, and that the value 1/4 comes from an out-of-kernel
   Schur-orthogonality computation. (Sketch, not checked in Lean: for SU(2),
   `∫ B X B⁻¹ dB = (tr X / 2)·1`, so `∫∫ tr(A B A⁻¹ B⁻¹) = ∫ |tr A|²/2 = 1/2`,
   and `loopObservable` carries the factor `1/N = 1/2`.)
3. **`assert_no_sorry` on each theorem.** The spec (section 9, "Guards")
   asks for `assert_no_sorry` and `assert_pure_kernel` on each theorem.
   Before this round only 12 headlines had `assert_no_sorry`. I added 32
   lines (8 in `WilsonDecimationRG`, 24 in `WilsonBlockLink`), so every one
   of the 43 theorems now carries both guards, and the def `blockEffAction`
   keeps its `assert_no_sorry` (44 `assert_no_sorry` lines in all). These
   lines add no new evidence. `assert_pure_kernel`
   (`PhysProof/Util/AssertPureKernel.lean:68-76`) allows only `propext`,
   `Classical.choice` and `Quot.sound`, so it already fails on `sorryAx`.
   Mathlib's `assert_no_sorry` (`Mathlib/Util/AssertNoSorry.lean`) checks
   `sorryAx` alone.

Re-measured after the final edit (commands, exits and log paths are in
`build-receipt.json` and `detectors.txt`):
- Both wrapper builds succeed: `WilsonDecimationRG` rebuilt (5.6s),
  `WilsonBlockLink` rebuilt (15s). Neither log has a warning or error
  naming either file.
- All 48 public declarations still have `#print axioms` closure
  `[propext, Classical.choice, Quot.sound]`, the same as in the fix round.
- Guard coverage: 50/50 declarations carry `assert_pure_kernel`, and 43/43
  theorems carry `assert_no_sorry`.
- The four source-scanning detectors exit 0, and no output line or report
  entry names either new module.
- The proof-script mutant still fails (exit 1).

Not done in this round:
- No full-project build. That stays with the integrator, after the root
  imports (integrator request 1) are added.
- The `da58c7549` commit message is not corrected in history: no amend and
  no rebase. The correction stands in the fix-round section above.
