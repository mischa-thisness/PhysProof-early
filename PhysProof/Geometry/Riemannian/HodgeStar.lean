/- @dashboard
id: hodge
label: Hodge Star
phase: 2
difficulty: medium
blocks: ym_action
blockedBy:
desc: Hodge dual maps k-forms to (n-k)-forms using the metric; needed for Yang-Mills action
relevance: The Hodge star is essential for the Yang-Mills action: S[A] = int Tr(F ^ *F). Without it, the Yang-Mills equations d_A *F = 0 cannot be formulated.
diffRationale: Mathlib4 has exterior algebras with wedge products and grading, inner product spaces, and Riemannian manifolds, but NO Hodge star operator.
ref: Nakahara, Ch. 7.9
url: https://en.wikipedia.org/wiki/Hodge_star_operator
links:
  - Hodge star operator (Wikipedia) | https://en.wikipedia.org/wiki/Hodge_star_operator | wiki
-/

import Mathlib.LinearAlgebra.ExteriorAlgebra.Basic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank

/-!
# The Hodge Star Operator

The Hodge star operator ⋆ on an oriented n-dimensional inner product space
maps k-forms to (n-k)-forms: ⋆ : Λᵏ(V*) → Λⁿ⁻ᵏ(V*).

It is defined by the relation α ∧ ⋆β = ⟨α, β⟩ vol for all k-forms α, β,
where vol is the volume form and ⟨·,·⟩ is the induced inner product on forms.

## Main definitions

* `PhysProof.hodgeStar` — the Hodge star operator on exterior powers
* `PhysProof.hodgeStar_hodgeStar` — ⋆⋆ = (-1)^{k(n-k)} on k-forms
* `PhysProof.codifferential` — δ = (-1)^k ⋆ d ⋆, the formal adjoint of d

## Physics context

The Yang-Mills action is S[A] = (1/4g²) ∫ Tr(F ∧ ⋆F) where F is the
curvature 2-form. The Yang-Mills equation is d_A ⋆F = 0. In 4 dimensions,
⋆ maps 2-forms to 2-forms (self-duality), which is central to instantons.

## References

* Nakahara, *Geometry, Topology and Physics*, Ch. 7.9
* Warner, *Foundations of Differentiable Manifolds and Lie Groups*, Ch. 4
-/

noncomputable section

namespace PhysProof

variable {n : ℕ} {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The Hodge star operator on an n-dimensional oriented real inner product space.

    For a k-form ω ∈ Λᵏ(V*), the Hodge dual ⋆ω ∈ Λⁿ⁻ᵏ(V*) is defined
    by the relation α ∧ ⋆β = ⟨α, β⟩ vol for all k-forms α, β. -/
def hodgeStar (n : ℕ) (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] (hdim : Module.finrank ℝ V = n)
    (vol : ExteriorAlgebra ℝ V) :
    ExteriorAlgebra ℝ V →ₗ[ℝ] ExteriorAlgebra ℝ V := by
  sorry
  -- SORRY STATUS: Hodge star as linear map on exterior algebra
  -- DIFFICULTY: Hard
  -- STRATEGY: Use the inner product on V to define an inner product on
  --   exterior powers, then define ⋆ω as the unique form satisfying
  --   α ∧ ⋆ω = ⟨α, ω⟩ vol via Riesz representation.
  -- REFERENCE: Warner, Ch. 4, Thm 4.2

/-- The Hodge star is an involution up to sign:
    ⋆⋆ω = (-1)^{k(n-k)} ω for ω ∈ Λᵏ(V*). -/
theorem hodgeStar_hodgeStar (n : ℕ) (V : Type*) [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = n)
    (vol : ExteriorAlgebra ℝ V) (k : ℕ) (ω : ExteriorAlgebra ℝ V) :
    hodgeStar n V hdim vol (hodgeStar n V hdim vol ω) =
      (-1 : ℝ) ^ (k * (n - k)) • ω := by
  sorry
  -- SORRY STATUS: ⋆² = (-1)^{k(n-k)}
  -- DIFFICULTY: Medium
  -- STRATEGY: Direct computation using the defining property of ⋆.
  -- REFERENCE: Nakahara, Eq. (7.171)

/-- In 4 dimensions with Euclidean signature, ⋆² = 1 on 2-forms.
    This is the self-duality condition central to instantons.

    For k=2, n=4: (-1)^{k(n-k)} = (-1)^{2*2} = 1. -/
theorem hodgeStar_squared_2forms_4d (V : Type*) [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = 4)
    (vol : ExteriorAlgebra ℝ V)
    (ω : ExteriorAlgebra ℝ V) :
    hodgeStar 4 V hdim vol (hodgeStar 4 V hdim vol ω) = ω := by
  sorry
  -- SORRY STATUS: ⋆² = 1 on 2-forms in 4D
  -- DIFFICULTY: Easy (special case of hodgeStar_hodgeStar)
  -- STRATEGY: k=2, n=4, so (-1)^{2·2} = 1.

/-- The codifferential δ = (-1)^{nk+n+1} ⋆ d ⋆ is the formal adjoint
    of the exterior derivative with respect to the L² inner product. -/
def codifferential (n : ℕ) (V : Type*) [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = n)
    (vol : ExteriorAlgebra ℝ V)
    (d : ExteriorAlgebra ℝ V →ₗ[ℝ] ExteriorAlgebra ℝ V) :
    ExteriorAlgebra ℝ V →ₗ[ℝ] ExteriorAlgebra ℝ V := by
  sorry
  -- SORRY STATUS: Codifferential
  -- DIFFICULTY: Medium
  -- STRATEGY: δ = (-1)^{nk+n+1} ⋆ d ⋆, direct composition.

end PhysProof
