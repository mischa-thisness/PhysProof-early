/- @dashboard
id: pvm_bridge
label: PVM Bridge
phase: 1
difficulty: very-hard
blocks: spectral_measure
blockedBy: spectrum
milestone: true
desc: Bridge between Mathlib CFC and projection-valued measures for the unbounded spectral theorem
relevance: Mathlib has CFC for C*-algebras but NOT projection-valued measures. This builds PVMs directly and shows CFC-compatible bounded operators admit a PVM, creating the base case for the unbounded spectral theorem via bounded transform.
diffRationale: 500-1500 lines estimated. Must build PVM infrastructure from scratch (no Mathlib support), then connect to CFC. PR #36520 (compact self-adjoint spectral theorem) opened March 2026 may help.
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Mathlib PR #36520: Compact self-adjoint spectral theorem | https://github.com/leanprover-community/mathlib4/pull/36520 | mathlib
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace

/-!
# PVM Bridge: Connecting CFC to Projection-Valued Measures

This file bridges the gap between Mathlib's Continuous Functional Calculus
(CFC) for C*-algebras and the projection-valued measures (PVMs) needed
for the spectral theorem for unbounded self-adjoint operators.

## Main definitions

* `PhysProof.BoundedSelfAdjoint` — bounded self-adjoint operators
* `PhysProof.spectralPVM` — PVM for a bounded self-adjoint operator
* `PhysProof.bounded_spectral_theorem` — T = ∫ λ dE(λ) for bounded T

## Strategy

The unbounded spectral theorem (in SpectralTheorem.lean) uses the
bounded transform: for self-adjoint T, define B = T(I + T²)^{-1/2},
which is a bounded self-adjoint operator with ‖B‖ ≤ 1. Apply THIS
file's bounded spectral theorem to B, then lift back to T.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. VII
* Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Ch. 4-5
-/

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

/-- The bounded transform: for self-adjoint T, the operator
    B = T(I + T²)^{-1/2} is a bounded self-adjoint operator
    with ‖B‖ ≤ 1.

    This is the key tool for reducing the unbounded spectral theorem
    to the bounded case. -/
def boundedTransform (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    BoundedSelfAdjoint H := by
  sorry
  -- SORRY STATUS: Bounded transform B = T(I + T²)^{-1/2}
  -- DIFFICULTY: Hard
  -- STRATEGY: (I + T²) is positive self-adjoint, so (I + T²)^{-1/2}
  --   exists by the bounded spectral theorem. B = T ∘ (I + T²)^{-1/2}
  --   is bounded because ‖Bx‖² = ⟨x, T²(I+T²)^{-1}x⟩ ≤ ‖x‖².
  -- REFERENCE: Schmüdgen, Unbounded Self-adjoint Operators, Prop. 10.3

end PhysProof
