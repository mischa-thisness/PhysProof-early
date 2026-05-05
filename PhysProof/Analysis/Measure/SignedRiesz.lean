/-
Copyright (c) 2026 Mischa. Apache 2.0.

Authors: Mischa / PhysProof contributors.
-/

import Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real
import Mathlib.MeasureTheory.VectorMeasure.Basic
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Hahn
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan
import Mathlib.Topology.ContinuousMap.Compact

/-!
# Signed Riesz–Markov–Kakutani representation theorem (in-house build)

**Charter Layer 3 (Measure theory on infinite-dim) build target.**

This file is the in-house build named in
`PhysProof/Axioms/MathLibDebt.lean` (s402 iter-2 charter audit) as
the retirement path for `multivariate_continuous_to_shallow_relu_uat_axiom`
(Cybenko 1989 universal approximation theorem).

## What we prove

The signed Riesz–Markov–Kakutani representation theorem: every bounded
linear functional on `C(K, ℝ)` for compact Hausdorff `K` corresponds
to a unique signed Borel measure on `K`. Mathlib v4.30 has the
positive-functional version (`RealRMK.rieszMeasure` in
`Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real`); this file
extends that to the general (signed) case via Hahn–Jordan decomposition.

## Strategy

1. **Hahn-Jordan decomposition of the functional.** A bounded linear
   functional `φ : C(K, ℝ) →L[ℝ] ℝ` has a positive part `φ⁺` and a
   negative part `φ⁻` (both positive linear functionals) such that
   `φ = φ⁺ - φ⁻` and `‖φ‖ = ‖φ⁺‖ + ‖φ⁻‖`. The construction at the
   functional level mirrors the Hahn-Jordan decomposition of a
   signed measure.

2. **Apply positive Riesz to each part.** `φ⁺` and `φ⁻` are positive
   bounded linear functionals on `C(K, ℝ)`; Mathlib's
   `RealRMK.rieszMeasure` gives a finite positive Borel measure for
   each (compact `K` ⇒ every bounded continuous function is
   compactly supported on `K`).

3. **Combine into a signed measure.** Define `μ_φ := μ⁺ - μ⁻` as a
   signed Borel measure. The integral pairing
   `∫ f dμ_φ = φ f` follows from the linearity of integration and the
   Mathlib `integral_rieszMeasure` identity for each component.

## References

* Folland, *Real Analysis*, Wiley 2nd ed., 1999. §7.3 (Riesz
  representation for `C₀(X)*` via signed measures).
* Rudin, *Functional Analysis*, McGraw-Hill 2nd ed., 1991. §6
  (signed measures and the Riesz–Markov–Kakutani theorem).
* Mathlib: `Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real`
  (positive case); `Mathlib.MeasureTheory.VectorMeasure.Decomposition.Hahn`
  (Hahn decomposition).

## Status

**Scaffolding only (s402 iter-6).** This file currently states the
theorem and the decomposition pieces but does not yet prove them.
The proofs land in subsequent iterations. Estimated total LOC: ~400.
-/

namespace PhysProof.SignedRiesz

open MeasureTheory

variable {K : Type*} [TopologicalSpace K] [CompactSpace K] [T2Space K]
  [MeasurableSpace K] [BorelSpace K]

/-- The continuous-functions space `C(K, ℝ)` has a natural normed
    structure (the sup norm) under which it is a Banach space when `K`
    is compact T2. We use Mathlib's `BoundedContinuousFunction` /
    `ContinuousMap` instances directly. -/
example : ContinuousMap K ℝ = C(K, ℝ) := rfl

/-- **Signed Riesz representation theorem (statement only — sorry'd).**

    For any bounded linear functional `φ : C(K, ℝ) →L[ℝ] ℝ` on the
    space of continuous functions on a compact Hausdorff space `K`,
    there exists a unique finite signed Borel measure `μ` on `K` such
    that `φ f = ∫ f dμ` for every `f ∈ C(K, ℝ)`.

    This is the signed analogue of `MeasureTheory.RealRMK.rieszMeasure`
    + `integral_rieszMeasure` for positive linear functionals. The
    proof routes through Hahn-Jordan decomposition of `φ` followed by
    application of the positive Riesz theorem to each component.

    NOTE: Scaffolding stub for s402 iter-6 charter Layer 3 build.
    The proof is the in-house build target (~400 LOC) named in
    `PhysProof/Axioms/MathLibDebt.lean` for retirement of
    `multivariate_continuous_to_shallow_relu_uat_axiom`. -/
theorem signed_riesz_representation
    (φ : C(K, ℝ) →L[ℝ] ℝ) :
    ∃! μ : SignedMeasure K, ∀ f : C(K, ℝ),
      φ f = ∫ x, f x ∂(μ.toJordanDecomposition.posPart)
              - ∫ x, f x ∂(μ.toJordanDecomposition.negPart) := by
  sorry
  -- NOTE: scaffolding. Discharge plan (per Folland §7.3):
  --   1. Construct φ⁺ via Hahn-Jordan-of-functional:
  --      φ⁺(f) := sup { φ(g) : 0 ≤ g ≤ f, g ∈ C(K, ℝ) }
  --      for f ≥ 0; extended to all of C(K, ℝ) by linearity.
  --   2. Define φ⁻ := φ⁺ - φ. Verify φ⁻ is positive.
  --   3. Apply RealRMK.rieszMeasure to φ⁺ ↦ μ⁺ and φ⁻ ↦ μ⁻.
  --   4. Set μ := μ⁺ - μ⁻ as a SignedMeasure (using
  --      JordanDecomposition.toSignedMeasure_sub).
  --   5. Uniqueness: standard separation argument (any two signed
  --      Borel measures with the same integrals against C(K, ℝ)
  --      coincide via Riesz uniqueness applied to positive parts).

/-- **Cybenko-friendly corollary: a non-zero bounded functional on
    `C(K, ℝ)` produces a non-zero signed Borel measure (statement only).**

    This is the form of signed Riesz used in the Cybenko 1989 universal
    approximation proof: if a bounded functional `φ ≠ 0` vanishes on
    the closure of the span of `{σ(w·x + b) : w ∈ ℝⁿ, b ∈ ℝ}` for
    `σ = ReLU`, then by signed Riesz it corresponds to a non-zero
    signed measure `μ`; combined with the ReLU discriminatory property
    (`CybenkoLemma1` to be built), this contradicts the existence of
    such a `φ`, so the closure is all of `C(K, ℝ)`.

    NOTE: Scaffolding stub. The body is `simp` once
    `signed_riesz_representation` lands. -/
theorem signed_riesz_nonzero_measure
    (φ : C(K, ℝ) →L[ℝ] ℝ) (hφ : φ ≠ 0) :
    ∃ μ : SignedMeasure K, μ ≠ 0 ∧
      ∀ f : C(K, ℝ),
        φ f = ∫ x, f x ∂(μ.toJordanDecomposition.posPart)
                - ∫ x, f x ∂(μ.toJordanDecomposition.negPart) := by
  sorry
  -- NOTE: scaffolding. Discharge: apply signed_riesz_representation
  -- to obtain μ; if μ = 0 then both Jordan parts are 0 so φ = 0 by
  -- the integral identity, contradicting hφ.

end PhysProof.SignedRiesz
