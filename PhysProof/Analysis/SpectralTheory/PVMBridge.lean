/- @dashboard
id: pvm_bridge
label: PVM Bridge
phase: 1
difficulty: very-hard
blocks: spectral_thm
blockedBy: spectral_measure
milestone: true
desc: Bridge between Mathlib CFC and projection-valued measures for the unbounded spectral theorem
relevance: Mathlib has CFC for C*-algebras but NOT projection-valued measures. This builds PVMs directly and shows CFC-compatible bounded operators admit a PVM, creating the base case for the unbounded spectral theorem via bounded transform.
diffRationale: 3 sorrys (spectralPVM, bounded_spectral_theorem, boundedTransform). 500-1500 lines estimated. Must build PVM infrastructure from scratch (no Mathlib support), then connect to CFC. PR #36520 (compact self-adjoint spectral theorem) opened March 2026 may help.
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Continuous functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Continuous_functional_calculus | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Mathlib PR #36520: Compact self-adjoint spectral theorem | https://github.com/leanprover-community/mathlib4/pull/36520 | mathlib
  - Mathlib: CFC | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html | mathlib
  - Mathlib: ContinuousLinearMap.adjoint | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Adjoint.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Schmudgen, Unbounded Self-adjoint Operators | https://doi.org/10.1007/978-94-007-4753-1 | book
---
# PVM Bridge: Connecting CFC to Projection-Valued Measures

This file bridges the gap between Mathlib's Continuous Functional Calculus
(CFC) for C*-algebras and the projection-valued measures (PVMs) needed
for the spectral theorem for unbounded self-adjoint operators.

## Main definitions

* `PhysProof.BoundedSelfAdjoint` -- bounded self-adjoint operators
* `PhysProof.spectralPVM` -- PVM for a bounded self-adjoint operator
* `PhysProof.bounded_spectral_theorem` -- T = integral lambda dE(lambda) for bounded T
* `PhysProof.boundedTransform` -- B = T(I + T^2)^{-1/2}, reduces unbounded to bounded

## Connection to Yang-Mills

The spectral theorem is the mathematical foundation of the mass gap: the
Hamiltonian H of a QFT is a self-adjoint operator, and the mass gap is
the infimum of its positive spectrum. The PVM E gives H = integral lambda dE(lambda),
and the mass gap Delta > 0 means E((0, Delta)) = 0. This file provides
the bounded base case; the unbounded spectral theorem (SpectralTheorem.lean)
lifts it via the bounded transform to handle physical Hamiltonians.

## Strategy

The unbounded spectral theorem (in SpectralTheorem.lean) uses the
bounded transform: for self-adjoint T, define B = T(I + T^2)^{-1/2},
which is a bounded self-adjoint operator with norm(B) <= 1. Apply THIS
file's bounded spectral theorem to B, then lift back to T.

## References

* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. VII](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
* [Schmudgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Ch. 4-5](https://doi.org/10.1007/978-94-007-4753-1)
* [Mathlib CFC documentation](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html)
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace

noncomputable section

namespace PhysProof

open MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Bounded operators on a Hilbert space form a C*-algebra.
    All component instances exist in Mathlib; this bundles them. -/
noncomputable instance : CStarAlgebra (H →L[ℂ] H) := {}

/-- A bounded self-adjoint operator on a Hilbert space. -/
structure BoundedSelfAdjoint (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  toClm : H →L[ℂ] H
  self_adjoint : ∀ x y : H, @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace BoundedSelfAdjoint

variable (T : BoundedSelfAdjoint H)

/-- The spectrum of a bounded self-adjoint operator is real.
    Proof: self-adjointness in the inner product sense implies `IsSelfAdjoint`
    (star = adjoint = self), then apply Mathlib's C*-algebra spectral result. -/
theorem spectrum_real : ∀ z ∈ spectrum ℂ T.toClm, z.im = 0 := by
  have hsa : IsSelfAdjoint T.toClm := by
    change star T.toClm = T.toClm
    ext x
    apply @ext_inner_right ℂ H
    intro y
    simp only [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
    exact (T.self_adjoint x y).symm
  intro z hz
  exact hsa.im_eq_zero_of_mem_spectrum hz

/-- The spectrum of a bounded self-adjoint operator is contained in
    [-‖T‖, ‖T‖]. -/
theorem spectrum_bounded [Nontrivial H] : ∀ z ∈ spectrum ℂ T.toClm,
    ‖z‖ ≤ ‖T.toClm‖ := by
  intro z hz
  exact spectrum.norm_le_norm_of_mem hz

end BoundedSelfAdjoint

/-- The spectral PVM for a bounded self-adjoint operator.

    Given a bounded self-adjoint T, there exists a unique PVM E on ℝ
    supported on σ(T) ⊆ [-‖T‖, ‖T‖] such that T = ∫ λ dE(λ). -/
def spectralPVM (T : BoundedSelfAdjoint H) :
    ProjectionValuedMeasure H := by
  sorry
  -- SORRY STATUS: PVM for bounded self-adjoint operator
  -- DIFFICULTY: Very hard (500+ lines in textbooks)
  -- STRATEGY: Two approaches:
  --   1. Riesz-Markov: For each x,y, f ↦ ⟨x, f(T)y⟩ is a complex measure,
  --      giving μ_{x,y}. Then E(S)x = ∫ 1_S dμ_{x,x}.
  --   2. Direct construction: Build E from spectral projections
  --      E((-∞, λ]) using strong limits of polynomial approximations
  --      to the indicator function.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

/-- The bounded spectral theorem: T = ∫ λ dE(λ).
    For bounded self-adjoint T, the spectral PVM satisfies
    ⟨x, Ty⟩ = ∫ λ d⟨x, E(λ)y⟩ for all x, y ∈ H. -/
theorem bounded_spectral_theorem (T : BoundedSelfAdjoint H) :
    ∀ (x y : H), @inner ℂ H _ x (T.toClm y) =
      (spectralPVM T).scalarMeasure x y (Set.univ) := by
  sorry
  -- SORRY STATUS: Bounded spectral theorem
  -- DIFFICULTY: Very hard
  -- STRATEGY: Follows from construction of spectralPVM.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

/-- The bounded transform: for self-adjoint T, the operator
    B = T(I + T²)^{-1/2} is a bounded self-adjoint operator
    with ‖B‖ ≤ 1.

    This is the key tool for reducing the unbounded spectral theorem
    to the bounded case. -/
def boundedTransform (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    BoundedSelfAdjoint H := by
  -- Step 1: i is in the resolvent set (spectrum is real, i.im = 1 ≠ 0)
  have hi_res : Complex.I ∈ T.resolventSet := by
    by_contra h
    have him : Complex.I.im = 0 := UnboundedOperator.spectrum_real hsa h
    simp at him
  -- Step 2: -i is in the resolvent set ((-i).im = -1 ≠ 0)
  have hni_res : (-Complex.I) ∈ T.resolventSet := by
    by_contra h
    have him : (-Complex.I).im = 0 := UnboundedOperator.spectrum_real hsa h
    simp at him
  -- Step 3: C = R(-i) ∘ R(i) : H →L[ℂ] H serves as (I + T²)⁻¹
  -- Since (T - i)(T + i) = T² + I, we have R(i) ∘ R(-i) = (T² + I)⁻¹
  set C : H →L[ℂ] H :=
    (T.resolvent (-Complex.I) hni_res).comp (T.resolvent Complex.I hi_res)
  -- Step 4: C is self-adjoint (R(z)* = R(z̄), so C* = R(i)* ∘ R(-i)* = R(-i) ∘ R(i) = C)
  have hC_sa : IsSelfAdjoint C := by
    sorry
    -- SORRY STATUS: Self-adjointness of resolvent composition
    -- DIFFICULTY: Medium
    -- STRATEGY: Use R(z)* = R(z̄) for self-adjoint T (from (T-z)* = T-z̄),
    --   then R(i)* = R(-i) and R(-i)* = R(i), giving C* = C
    -- REFERENCE: Reed & Simon Vol. I, Thm VI.5
  -- Step 5: C is positive (⟨x, Cx⟩ = ‖R(i)x‖² ≥ 0)
  have hC_pos : ∀ x : H, 0 ≤ (inner (𝕜 := ℂ) x (C x)).re := by
    sorry
    -- SORRY STATUS: Positivity of resolvent composition
    -- DIFFICULTY: Medium
    -- STRATEGY: ⟨x, Cx⟩ = ⟨x, R(-i)(R(i)x)⟩ = ⟨R(-i)*x, R(i)x⟩ = ⟨R(i)x, R(i)x⟩ = ‖R(i)x‖² ≥ 0
    --   using R(-i)* = R(i)
    -- REFERENCE: Reed & Simon Vol. I, Thm VI.5
  -- Step 6: Apply CFC to compute C^{1/2}, compose with T to get B
  -- B = T ∘ C^{1/2} is bounded with ‖B‖ ≤ 1 and self-adjoint
  exact sorry
  -- SORRY STATUS: CFC application + bounded transform construction
  -- DIFFICULTY: Hard
  -- STRATEGY: C is positive self-adjoint bounded operator, so CFC.rpow with
  --   exponent 1/2 gives C^{1/2}. Then B = T ∘ C^{1/2} is bounded because
  --   ‖Bx‖² = ⟨C^{1/2}x, T²C^{1/2}x⟩ = ⟨C^{1/2}x, (I - C⁻¹·C)C^{1/2}x⟩ ≤ ‖x‖²
  -- REFERENCE: Schmüdgen, Unbounded Self-adjoint Operators, Prop. 10.3

end PhysProof
