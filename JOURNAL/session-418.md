# Session 418 — 2026-05-06

## Goal

Iter-22: integral pairing for `μ⁺` and `μ⁻`. Connect our extension
`bddPosPartExt φ` and `bddNegPartExtCLM φ` to the Lebesgue integral
against `signedRieszPosMeasure φ` and `signedRieszNegMeasure φ`
respectively, using Mathlib's `RealRMK.integral_rieszMeasure`.

## What we landed

One commit (`c2a3ac45`), 2 sorry-free lemmas, ~10 LOC:

1. **`signedRieszPosMeasure_integral`**:
   ```
   ∫ x, f x ∂(signedRieszPosMeasure φ) = bddPosPartExt φ f
   ```
   Proof: `unfold` the measure, `convert` against
   `RealRMK.integral_rieszMeasure (bddPosPartExtPLMcs φ)
   (continuousMapEquiv f) using 2`. The `using 2` depth + the
   compact-K equivalence for `C(K, ℝ) ≃ C_c(K, ℝ)` close
   definitionally — `f` and its `C_c` wrapping integrate to the
   same value.

2. **`signedRieszNegMeasure_integral`**: the dual, same proof shape.

## What we did NOT prove

- **`signed_riesz_representation`** itself. The headline theorem
  remains sorry'd. The remaining gap:
  ```
  φ f = ∫ x, f x ∂(μ.toJordanDecomposition.posPart)
          - ∫ x, f x ∂(μ.toJordanDecomposition.negPart)
  ```
  for `μ = signedRieszMeasure φ`. The integrals here are against the
  *canonical Jordan decomposition* of `signedRieszMeasure φ`, which
  is the unique mutually-singular pair. Our construction
  `(signedRieszPosMeasure φ, signedRieszNegMeasure φ)` may not be
  mutually singular as defined (they could be brought to the
  canonical form by subtracting a common positive part). Two paths
  forward:

  **Path A — prove mutual singularity.** Show that the supports of
  `μ⁺` and `μ⁻` are disjoint (up to null sets). Standard analysis
  argument: there's a Borel set `P` (the "positive set" for φ)
  such that `μ⁺(P^c) = 0` and `μ⁻(P) = 0`. Construction goes
  through the Hahn decomposition of the underlying signed measure,
  applied to our bddPosPart-via-sup construction.

  **Path B — bridge through the abstract signed-measure integral.**
  Mathlib has signed-measure integration that splits over Jordan
  parts: `∫ f ds = ∫ f d(toJordan.pos) - ∫ f d(toJordan.neg)`.
  Combined with linearity over signed-measure subtraction, this
  could route around the mutual-singularity question:
  `(μ⁺.toSigned - μ⁻.toSigned).integral f = ∫ f dμ⁺ - ∫ f dμ⁻`.
  Then: `∫ f d(toJordan.pos) - ∫ f d(toJordan.neg) = ∫ f dμ⁺ -
  ∫ f dμ⁻ = bddPosPartExt φ f - bddNegPartExtCLM φ f = φ f`.

- **Uniqueness for `signed_riesz_representation`**: standard
  separation argument (any two signed measures with the same
  integrals against `C(K, ℝ)` coincide).

## Calibration

Predicted: ~50-80 LOC for integral pairing. Actual: ~10 LOC (5 LOC
each for two lemmas). Mathlib's `RealRMK.integral_rieszMeasure` was
exactly the right shape; the `convert ... using 2` tactic absorbed
the type-coercion bookkeeping.

The session's biggest win was reading Mathlib carefully — the
finiteness instance from iter-21 and the `integral_rieszMeasure`
direct application from iter-22 both reduced to one-liners after
the upstream API was understood.

## Session audit

- `lake build`: clean (2470 jobs, ~1.7s incremental).
- 0 errors. 0 new linter warnings.
- Net effect on done count: +2 genuine.

## Literature

- Mathlib v4.30:
  - `Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real:344`:
    `theorem integral_rieszMeasure (f : C_c(X, ℝ)) :
    ∫ x, f x ∂(rieszMeasure Λ) = Λ f`. Used directly via `convert`.
  - `Mathlib.Topology.ContinuousMap.CompactlySupported:121`:
    `def continuousMapEquiv [CompactSpace α] : C(α, β) ≃ C_c(α, β)`.
    Used as the lift from `C(K, ℝ)` to `C_c(K, ℝ)`.

## In plain language
Picture a scoring machine that takes a curve — say the height profile of a stretch of ground — and hands back a single number. Earlier sessions built two such scorers by hand, a positive one and a negative one. This session proves that each hand-built scorer is secretly just a weighted tally: sprinkle a fixed layer of sand (the measure) across the ground, at every spot multiply the height of the curve by how much sand sits there, then add it all up. The two lemmas certify that the hand-built score and this sand-weighted sum always land on exactly the same number.
Analogy confidence: 80/100

## Open questions

- **The Jordan-decomposition reconciliation.** This is the remaining
  structural barrier between the integral pairing (in hand) and the
  headline theorem (still sorry'd). The standard textbook construction
  (Folland §7.3 step 4) shows mutual singularity by exhibiting a
  Hahn decomposition of the signed measure structurally aligned
  with the φ⁺/φ⁻ supports. In Lean, this likely requires either:

  - Constructing the positive/negative sets explicitly via the
    `bddPosPartSet`-as-supremum machinery.
  - Or routing through Mathlib's signed-measure integration linearity
    (Path B above), which avoids the mutual singularity question
    entirely by using the abstract `s.integral` API.

  Path B is probably faster (~50-100 LOC) and closes the existence
  half. Path A is more structurally informative (~150-300 LOC) but
  reveals the geometric content.

- **Uniqueness.** A separate concern. The standard argument: if
  `μ₁` and `μ₂` both satisfy the integral identity, then `μ₁ - μ₂`
  has zero integral against every `f ∈ C(K, ℝ)`. By Riesz uniqueness
  applied to each Jordan part (or by density of `C(K, ℝ)` in
  appropriate function spaces), `μ₁ = μ₂`. Estimated ~50-80 LOC.

## Strategic carry-forward

1. **Iter-23: existence half of `signed_riesz_representation`.**
   Either Path A or Path B above. Estimated ~100-150 LOC.

2. **Iter-24: uniqueness half.** ~50-80 LOC.

3. **Iter-25: close `signed_riesz_nonzero_measure`.** ~10 LOC.

4. **Then**: retire
   `multivariate_continuous_to_shallow_relu_uat_axiom` (the Cybenko
   1989 universal approximation axiom that the SignedRiesz
   construction was named for in iter-2's audit).

5. **Total arc summary so far.** 16 iterations from iter-7 (parked
   on candidate set) to iter-22 (integral pairing). ~50+ sorry-free
   declarations, ~700 LOC of in-house signed Riesz mathematics.
   The structural construction is complete; what remains is
   theorem-statement reconciliation and uniqueness — both
   Mathlib-API-navigation-flavored work suited to a fresh attention
   cycle.
