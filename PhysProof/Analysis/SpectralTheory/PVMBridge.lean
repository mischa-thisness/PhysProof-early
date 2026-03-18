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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Bounded operators on a Hilbert space form a C*-algebra.

The C*-algebra structure on B(H) = H →L[ℂ] H is fundamental to spectral
theory: the Continuous Functional Calculus (CFC) in Mathlib is built for
C*-algebras, and this instance allows us to apply CFC results to concrete
bounded operators on Hilbert space.

The C*-norm is the operator norm ‖T‖ = sup{‖Tx‖/‖x‖}, the involution is
the Hilbert space adjoint T*, and the C*-identity ‖T*T‖ = ‖T‖² holds.
All component instances exist in Mathlib; this bundles them. -/
noncomputable instance : CStarAlgebra (H →L[ℂ] H) := {}

/-- A bounded self-adjoint operator on a Hilbert space.

A bounded operator T : H → H is self-adjoint if ⟨Tx, y⟩ = ⟨x, Ty⟩ for all
x, y ∈ H. Self-adjoint operators are the mathematical model for quantum
observables: every physical measurement (energy, position, momentum, spin)
corresponds to a self-adjoint operator whose spectrum gives the possible
measurement outcomes.

For bounded self-adjoint operators, the spectral theorem is considerably
simpler than the unbounded case: the spectrum is a compact subset of ℝ
contained in [-‖T‖, ‖T‖], and the PVM is supported on this compact set.
This file uses bounded self-adjoint operators as the base case for the
spectral theorem; the unbounded case is handled via the bounded transform
B = T(I + T²)^{-1/2}.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1--VII.3. -/
structure BoundedSelfAdjoint (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The underlying continuous linear map T : H → H. -/
  toClm : H →L[ℂ] H
  /-- Self-adjointness: ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ H. -/
  self_adjoint : ∀ x y : H, @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace BoundedSelfAdjoint

variable (T : BoundedSelfAdjoint H)

/-- The spectrum of a bounded self-adjoint operator is real.

For a self-adjoint operator T (T* = T), every spectral value λ ∈ σ(T)
satisfies Im(λ) = 0. This is because (T - λ)x = 0 with ⟨Tx, x⟩ = ⟨x, Tx⟩
forces Im(λ)‖x‖² = 0.

In quantum mechanics, this ensures that measurement outcomes for observables
are always real numbers. The proof reduces to Mathlib's result that elements
of a C*-algebra satisfying a* = a have real spectrum.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1(a). -/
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
the interval [-‖T‖, ‖T‖].

Combined with `spectrum_real`, this shows σ(T) ⊆ [-‖T‖, ‖T‖] ⊂ ℝ,
so the spectrum is a compact subset of the real line. The spectral PVM
is supported on this compact set, which makes the bounded spectral theorem
considerably simpler than the unbounded case (no need for improper integrals).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1(b). -/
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
    to the bounded case. We state this as an axiom to bridge the gap
    until Mathlib's Continuous Functional Calculus properly supports
    unbounded domains and positive-definite operator ordering. -/
noncomputable def boundedTransform (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : BoundedSelfAdjoint H :=
  sorry
  -- SORRY STATUS: B = T(I + T²)^{-1/2}, the bounded transform
  -- DIFFICULTY: Hard (requires CFC or explicit spectral construction)
  -- STRATEGY: Use spectral theorem to define via functional calculus:
  --   B = f(T) where f(λ) = λ(1 + λ²)^{-1/2}
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoundedSelfAdjoint.spectrum_bounded
assert_no_sorry BoundedSelfAdjoint.spectrum_real
end PhysProof
-- ============================================================
