# claude-uv-wilson-decimation-2026-11-07: exact decimation bricks for the Wilson law

Worker: Claude (claude/claude-uv-wilson-decimation-2026-11-07), base
`ef1273f8925a327a336a40fbf26621847334c5a2`. Spec:
`PhysProof-scratch/claude-loop-2026-11-07/specs/claude-uv-wilson-decimation-2026-11-07.md`.
I followed the adversarial review's revised units U1' and U3'.

## What landed

Two new modules. Neither has a `sorry`, a new axiom or a `native_decide`.
All 48 new declarations have axiom closure `[propext, Classical.choice, Quot.sound]`;
`build-receipt.json` holds the `#print axioms` output. Every public theorem
has an in-file `assert_pure_kernel` guard, and the headlines also carry
`assert_no_sorry`. No existing declaration was edited.

### U1': `PhysProof/Physics/QFT/Constructive/WilsonDecimationRG.lean` (namespace `PhysProof.WilsonDecimationRG`)

| line | declaration | plain statement |
|---|---|---|
| 85 | `blockEffAction P B β U` | `-log fiberZ`: the block links are integrated out against product Haar with the actual Wilson weight, and the outside links are held fixed |
| 89 | `measurable_blockEffAction` | it is measurable |
| 95 | `blockEffAction_replace` | bookkeeping: it depends only on the retained links (from `fiberZ_replace`) |
| 102 | `exp_neg_blockEffAction` | bookkeeping: `exp(-S_eff) = fiberZ` |
| 108 | `blockEffAction_empty` | bookkeeping: an empty block gives `β·S` (the identity step) |
| 117 | `blockEffAction_univ` | bookkeeping: the full block gives the constant `-log Z` |
| 128 | `blockEffAction_zero_coupling` | bookkeeping: at `β = 0` it is identically `0` for every block |
| 147 | `integral_mul_fiberZ` | **marginal exactness**: `∫ F·fiberZ dHaar = ∫ F·exp(-βS) dHaar` for every bounded measurable `F` of the retained links (Fubini, `measurePreserving_swapBlock`, `integral_map`) |
| 196 | `integral_fiberZ` | the `F = 1` case: `∫ fiberZ dHaar = Z` |
| 209 | `integral_wilsonGibbs_eq_effective` | `∫ F dμ_β = Z⁻¹ ∫ exp(-S_eff)·F dHaar` for such `F` |
| 227 | `const_mutant_normalizes` | mutant, first half: the constant `-log Z` passes normalization |
| 257 | `const_mutant_fails_exactness` | mutant, second half (must fail): the constant `-log Z` fails marginal exactness on `torusPlaquettes 4 4` for the retained origin plaquette, at every `β > 0` |
| 281 | `retained_blockEffAction_nonconstant` | non-degeneracy: for `β > 0` the effective action on `torusPlaquettes 4 4` with the proper block `retainedBlock` is not constant |

There are also two private helpers (lines 135 and 236), four `example`
instances and the `#check` lines.

### U3': `PhysProof/Physics/QFT/Constructive/WilsonBlockLink.lean` (namespace `PhysProof.WilsonBlockLink`)

| line | declaration | plain statement |
|---|---|---|
| 92 | `dblZ m : ZMod m →+ ZMod (2m)` | the DOUBLING map `k ↦ 2k` (`ZMod.lift` of `zmultiplesHom 2`). No halving map is used |
| 100, 103 | `dblZ_intCast`, `dblZ_one` | `dblZ k = k•2`, and `dblZ 1 = 2` |
| 108, 112 | `fineParity`, `fineParity_dblZ` | parity `ZMod (2m) →+* ZMod 2`; doubled points are even |
| 119 | `dblZ_injective` | doubling is injective |
| 131, 133 | `dblSite`, `dblSite_injective` | coarse site `x` maps to fine site `2x`, injectively |
| 139, 148 | `dblSite_shift`, `shift_shift_dblSite` | one coarse step is two fine steps |
| 161, 165 | `fineLink`, `fineParity_shift_self` | `inl` gives `(2x, μ)` and `inr` gives `(2x+μ̂, μ)` |
| 171 | `fineLink_injective` | distinct coarse links use disjoint fine links (proved by parity) |
| 196, 199, 202 | `blockLink`, `continuous_blockLink`, `measurable_blockLink` | `U'(x,μ) = U(2x,μ)·U(2x+μ̂,μ)` |
| 210 | `measurePreserving_restrict_injective` | restricting a product probability measure along an injection preserves it |
| 229, 237 | `measurePreserving_mul_pair`, `measurePreserving_mulPairs` | the product of independent Haar links is Haar (Mathlib's `measurePreserving_prod_mul`; no hand-made pushforward lemma) |
| 249 | `measurePreserving_blockLink` | product Haar on side `2m` maps to product Haar on side `m` |
| 261 | `blockLink_siteGauge` | `blockLink (g·U) = (g ∘ dblSite)·blockLink U` for every fine gauge `g` |
| 272 | `blockLink_plaquette` | **geometry pin**: the coarse 1×1 plaquette of the blocked links is the fine 2×2 rectangle at `2x` |
| 285, 291 | `blockLink_plaqHolonomy`, `loopObservable_blockLink` | the same pin in `plaqTuple` and observable form |
| 299 | `wilsonGibbsAction_blockLink` | the coarse Wilson action of the blocked links is the sum of the fine 2×2 loop actions |
| 315, 318 | `effMeasure β`, `effMeasure_isProbability` | the exact blocked law: the pushforward of `wilsonGibbs (torusPlaquettes d (2m)) β` under `blockLink`; a probability measure |
| 326 | `effMeasure_ac` | `effMeasure β ≪` coarse product Haar, so an exact effective density exists |
| 339 | `effMeasure_gauge` | coarse gauge invariance for every `g'`, via `Function.extend dblSite g' 1` |
| 353 | `effMeasure_zero` | at `β = 0` the blocked law is coarse Haar (the degenerate model) |
| 359 | `integral_effMeasure_plaquette` | the coarse plaquette mean of the blocked law is the fine `W(2,2)` at `2x` |
| 371 | `measurePreserving_firstHalf` | control (i): keeping only the first half-link is ALSO Haar-preserving, so measure preservation does not pin the geometry |
| 380 | `effMeasure_plaquette_pos` | for SU(2), `μ ≠ ν` and `β > 0`, the coarse plaquette mean of the blocked law is `> 0` (`wilsonW_even_box_pos`) |
| 390 | `haar_plaquette_zero` | under coarse Haar, for SU(2), `μ ≠ ν` and `m > 1`, the same mean is `0` (`wilsonW_haar_zero_of_ne`) |
| 400 | `effMeasure_ne_haar` | control (ii), a mutant that must fail: the blocked SU(2) law is NOT coarse Haar for `β > 0`, `μ ≠ ν` and `m > 1` |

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
  passes normalization (`const_mutant_normalizes`) but fails exactness.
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
coarse-graining. The bricks here are defined objects that any rung-3
restatement would have to name: an exact effective action and an exact
side-2m → side-m blocked law. They define no coupling and no flow, so they
neither prove, refute nor bear on the truth of `uv_stability` or on its sign.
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
   come from a new open sorry. I did not establish whether the base was
   already drifting.
6. Decision input for Mischa (no action needed for these bricks): the
   restatement form for `uv_stability` and the count presentation (decision
   d2671882). The flow-direction finding stands: any restatement must flow by
   the inverse (bare-coupling) map, or reverse the sign, and must index steps
   by torus size.
