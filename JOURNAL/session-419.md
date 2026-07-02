# Session 419 — 2026-05-07

## Goal

Iter-23/24 of the SignedRiesz construction: close the **existence** side
of the headline `signed_riesz_representation` theorem, the
Cybenko-friendly corollary `signed_riesz_nonzero_measure`, and — within
the same loop iteration — the **uniqueness** side that the project's
heartbeat 154 had labeled "iter-23 capstone." Heartbeat 154 carried
iters 7–22 of the SignedRiesz arc; the cone, the posPart/negPart
decomposition, the extension to `C(K, ℝ)`, and the integral pairings
are in. What remained was the final assembly into the headline ∃!
plus its non-zero-measure corollary.

## What we landed

Two iterations, three new sorry-free theorems, one private helper,
~140 LOC total in `PhysProof/Analysis/Measure/SignedRiesz.lean`.
Five Mathlib imports added. The 18-session SignedRiesz construction
(sessions 408–419, iters 7–24) is now **fully sorry-free**.

### iter-23 (commit `2d0d13b3`)

1. **`integral_sub_measure_swap` (private helper, ~15 LOC)**:
   For finite measures `μ, ν` and integrable `f`,
   `∫ f d(μ - ν) - ∫ f d(ν - μ) = ∫ f dμ - ∫ f dν`.
   Proof — the measure identity `(μ - ν) + ν = μ + (ν - μ)`
   holds via `Measure.toSignedMeasure_eq_toSignedMeasure_iff` +
   `Measure.sub_toSignedMeasure_eq_toSignedMeasure_sub` + the
   `sub_eq_sub_iff_add_eq_add` rearrangement on signed measures;
   then `MeasureTheory.integral_add_measure` gives the integral
   identity by linearity, and `linarith` closes.

2. **`signed_riesz_representation_exists` (existence, ~25 LOC)**:
   For `φ : C(K, ℝ) →L[ℝ] ℝ` and `f : C(K, ℝ)`,
   `φ f = ∫ f d((signedRieszMeasure φ).toJordanDecomposition.posPart)
        - ∫ f d(... .negPart)`.
   Proof — decompose `φ f` via `phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM`
   (s416 iter-19); convert each part to integrals via
   `signedRiesz{Pos,Neg}Measure_integral` (s418 iter-22); identify
   the canonical Jordan parts as `(μ⁺ - μ⁻, μ⁻ - μ⁺)` (Mathlib's
   `Measure.toJordanDecomposition_toSignedMeasure_sub`); close via
   `integral_sub_measure_swap`.

3. **`signed_riesz_nonzero_measure` (corollary, ~7 LOC)**:
   The Cybenko-friendly corollary stated as a "scaffolding stub,
   body is `simp` once representation lands." Closed by instantiating
   `μ = signedRieszMeasure φ`, using `signed_riesz_representation_exists`
   for the integral identity, and proving `μ ≠ 0` by contradiction:
   if `μ = 0`, every integral collapses to zero (via `simp` with
   the non-`@[simp]` `SignedMeasure.toJordanDecomposition_zero`
   supplied explicitly), forcing `φ f = 0` for all `f`, contradicting
   `hφ : φ ≠ 0` after `ContinuousLinearMap.zero_apply`.

### iter-24 (commit `624d9eac`)

4. **`signed_riesz_representation` (headline ∃!, ~70 LOC)**:
   Closed the uniqueness side that iter-23 had deferred. Required
   adding `[TopologicalSpace.PseudoMetrizableSpace K]` to the
   theorem's hypotheses — under PseudoMetrizable + CompactSpace +
   BorelSpace, Mathlib's `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure`
   makes every finite measure auto-Regular, which unlocks
   `Measure.ext_of_integral_eq_on_compactlySupported`. Proof shape:
   1. `hμ' + signed_riesz_representation_exists` ⇒
      `∀ f, ∫ f d(μ'.pos) - ∫ f d(μ'.neg) = ∫ f d(SRM.pos) - ∫ f d(SRM.neg)`.
   2. Rearrange to `∫ f d(μ'.pos + SRM.neg) = ∫ f d(μ'.neg + SRM.pos)`
      via `integral_add_measure` + `linarith` (each Jordan part is
      integrable against `C(K, ℝ)` via `BoundedContinuousFunction.integrable`).
   3. C(K, ℝ) → C_c(K, ℝ) bridge via
      `CompactlySupportedContinuousMap.continuousMapEquiv` (the symmetric
      direction); `Measure.ext_of_integral_eq_on_compactlySupported`
      gives `μ'.pos + SRM.neg = μ'.neg + SRM.pos` as a measure equality.
   4. Convert to signed-measure equality via `Measure.toSignedMeasure_add`
      + `sub_eq_sub_iff_add_eq_add` + `Measure.toSignedMeasure_congr`
      with `add_comm` rearrangement.
   5. `SignedMeasure.toSignedMeasure_toJordanDecomposition` closes
      `μ' = signedRieszMeasure φ`.

## What we did NOT prove

Nothing in scope — the SignedRiesz arc is closed.

The headline added a hypothesis (`[PseudoMetrizableSpace K]`); this
is the standard precondition for the textbook signed Riesz theorem
in its uniqueness form. Every concrete physics `K` we care about
(compact subsets of ℝⁿ, manifolds, ...) is metrizable, so this is
not a meaningful restriction. The headline was intentionally left
with `[PseudoMetrizableSpace K]` rather than the stronger
`[MetrizableSpace K]` to maximize compatibility (T2 + Pseudo
gives full metrization, but pseudo alone gives the auto-Regular
instance and that is all we need).

## Calibration

Iter-23 prediction: existence + nonzero corollary in ~50–100 LOC.
Actual: ~50 LOC for existence + ~7 for nonzero. Right ballpark.

Iter-24 prediction (after iter-23 surfaced the regularity obstacle):
~50–100 LOC under added hypothesis. Actual: ~70 LOC. Right
ballpark again. The `add_comm` mismatch on the toSignedMeasure
chain (h_meas_eq has `μ'.neg + SRM.pos`; the goal needs
`SRM.pos + μ'.neg`) cost ~5 minutes of debugging — the fix is a
one-line `(h_meas_eq.trans (add_comm _ _))` chain.

The cognitive win: noticing that iter-23's regularity obstacle
admits a clean fix via a single hypothesis addition, rather than
via the much bigger `RegularSignedMeasure` scaffolding I had
considered first. Mathlib's
`Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure` is exactly
the right shape — `[CompactSpace K]` already gives σ-compact, the
finite measures are auto-locally-finite, so a single
`[PseudoMetrizableSpace K]` hypothesis activates the chain.

## Session audit

- `lake build`: clean (8533 jobs, full project).
- 0 errors. 0 sorry warnings on `SignedRiesz.lean`.
- Net done count: 783 → 786 (+3 genuine: existence + uniqueness +
  nonzero corollary; the helper is private and not tracked).
- Open count: 5 → 3 (0 attackable + 3 permanent paper-§8 admissions).
- The project's only remaining open sorrys are the three intentional
  permanent admissions (`is_implies_ought_gap`, `predicate_extension_gap`,
  `vagueness_ontological_gap` from `HonestGaps.lean` / paper §8).
- Build time: ~2.6s incremental on SignedRiesz.lean.
- The retirement plan named in `MathLibDebt.lean` for
  `multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989)
  has its measure-theoretic prerequisite **discharged**.

## Literature

- **Mathlib references used (five new files imported):**
  - `Mathlib.MeasureTheory.VectorMeasure.Decomposition.JordanSub:117`
    `toJordanDecomposition_toSignedMeasure_sub`.
    `(μ.toSignedMeasure - ν.toSignedMeasure).toJordanDecomposition =
    jordanDecompositionOfToSignedMeasureSub μ ν`.
  - `Mathlib.MeasureTheory.VectorMeasure.Decomposition.JordanSub:68`
    `sub_toSignedMeasure_eq_toSignedMeasure_sub`.
  - `Mathlib.MeasureTheory.Integral.BoundedContinuousFunction:93`
    `BoundedContinuousFunction.integrable`.
  - `Mathlib.MeasureTheory.Measure.Sub:48` `Measure.sub_le`.
  - `Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan:416`
    `SignedMeasure.toJordanDecomposition_zero`.
  - `Mathlib.MeasureTheory.Measure.Regular:1161`
    `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure`. The
    keystone instance for iter-24: under PseudoMetrizable +
    SigmaCompact + Borel + LocallyFinite, every measure is Regular.
  - `Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real:411`
    `Measure.ext_of_integral_eq_on_compactlySupported`. Two Regular
    measures with the same C_c integrals are equal.

- **Folland, *Real Analysis*, 2nd ed., §7.3.** Steps 1, 4, and 5
  of the canonical signed Riesz proof are all discharged. Step 5
  (uniqueness via separation) closed by routing through Mathlib's
  C_c-on-compactly-supported uniqueness lemma.

- **Rudin, *Functional Analysis*, 2nd ed., §6.** The signed
  measure formulation is parallel; uniqueness in Rudin §6.19
  matches the construction's regular-measure restriction.

## In plain language
Picture a black-box scoring machine sitting over a map: hand it any smoothly-varying overlay (a temperature chart across the region) and it returns a single number. This session proved that every such machine is secretly nothing more than a fixed weighting chart painted on the map — bright zones that add and shaded debt-zones that subtract — and its score is just each overlay value multiplied by the local weight and summed across the whole region (bright total minus debt total). It also proved the weighting chart is the only one that fits: no two different charts can ever produce the same score on every possible overlay, so the scoring rule and its weighting chart are two names for one and the same object.
Analogy confidence: 80/100

## Open questions

- **Cybenko application: when do we plug `signed_riesz_nonzero_measure`
  into the universal approximation proof?** That is the
  charter-Layer-3 follow-up. Probably the next session if the
  loop budget permits — `multivariate_continuous_to_shallow_relu_uat_axiom`
  in `MathLibDebt.lean` is now downstream-blocked only by the
  ReLU discriminatory property (`CybenkoLemma1` in the build queue).

- **Should the `[PseudoMetrizableSpace K]` hypothesis propagate
  to `signedRieszMeasure` and friends?** Currently it lives only
  on the headline `signed_riesz_representation`. The construction
  doesn't need it. Keeping it scoped to the uniqueness theorem
  is the minimal-restriction choice.

## Audience

Linear functionals on continuous-function spaces are the bridge
from analysis (where `φ : C(K, ℝ) →L[ℝ] ℝ` is a "test against
some unknown distribution") to measure theory (where the test
result is the integral against a signed measure). The signed
Riesz–Markov–Kakutani representation theorem says this bridge is
EXACT: every bounded linear functional uniquely determines a
finite signed Borel measure (under mild regularity), and vice
versa. For Cybenko's universal approximation theorem, this
matters because: if a non-zero functional vanishes on the closure
of ReLU activations, signed Riesz turns the functional into a
non-zero signed measure, and the discriminatory property of ReLU
demolishes the corresponding measure. So the representation
theorem is the link from Hahn–Banach (which produces the
functional) to ReLU's discriminatory power (which demolishes the
measure). Today closes both halves of that link.

## Reference

- File: `PhysProof/Analysis/Measure/SignedRiesz.lean`
  (1132 → 1304 lines, +172).
- Test the full theorem: `lake build PhysProof.Analysis.Measure.SignedRiesz`
  produces 0 sorry warnings.
- Cumulative SignedRiesz arc: iter-7 (s408) through iter-24 (s419),
  ~18 sessions, ~1200 LOC.
  - Cone construction (iters 7–10):
    `bddPosPartSet`, `bddPosPartSet_zero_mem`,
    `bddPosPartSet_nonempty`, `bddPosPartSet_bddAbove`.
  - posPart/negPart decomposition (iters 11–14):
    `bddPosPart`, `bddPosPart_nonneg`, `bddPosPart_le_opNorm_mul_norm`,
    `bddPosPart_mono`, `bddPosPart_smul_nonneg`, `bddPosPart_superadditive`,
    `bddPosPart_subadditive`, `bddPosPart_add`,
    `bddPosPart_decomp_well_defined`, `posPart`, `negPart`.
  - Extension to `C(K, ℝ)` via `bddPosPartExt` (iters 15–18):
    `bddPosPartExt`, `bddPosPartExt_add`, `bddPosPartExt_smul`,
    `bddPosPartExtL`, `bddPosPartExtCLM`, `bddPosPartExtPLM`,
    `bddPosPartExtPLMcs`, `bddNegPartExtCLM`, `bddNegPartExtPLM`,
    `bddNegPartExtPLMcs`.
  - φ = φ⁺ - φ⁻ functional decomposition (iter 19):
    `phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM`.
  - Measures via RealRMK (iters 20–22):
    `signedRieszPosMeasure`, `signedRieszNegMeasure`,
    `signedRieszPosMeasure_isFiniteMeasure`,
    `signedRieszNegMeasure_isFiniteMeasure`, `signedRieszMeasure`,
    `signedRieszPosMeasure_integral`, `signedRieszNegMeasure_integral`.
  - Final assembly (iters 23–24, this session):
    `integral_sub_measure_swap`, `signed_riesz_representation_exists`,
    `signed_riesz_representation`, `signed_riesz_nonzero_measure`.
- Follow-up: `multivariate_continuous_to_shallow_relu_uat_axiom`
  retirement awaits `CybenkoLemma1` (ReLU discriminatory property,
  charter Layer 3 build queue).
