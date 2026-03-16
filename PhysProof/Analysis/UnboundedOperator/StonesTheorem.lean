/- @dashboard
id: stones_thm
label: Stone's Theorem
phase: 1
difficulty: hard
blocks: schrodinger, ovd
blockedBy: spectral_thm
milestone: true
desc: Bijection between self-adjoint operators and strongly continuous unitary groups: U(t) = e^{-iHt}
relevance: Stone's theorem is the mathematical reason quantum mechanics works: self-adjoint Hamiltonians generate unitary time evolution. For Yang-Mills, the Hamiltonian generates the QFT dynamics, and the mass gap controls the decay rate of correlations.
diffRationale: Forward direction uses the spectral theorem to define e^{itA} = ∫ e^{itλ} dE(λ). Reverse direction requires showing the generator of a unitary group is self-adjoint, which needs Garding vectors and graph closure arguments. 4 open sorrys remain (generator domain_dense, forward, reverse, full bijection).
ref: Reed & Simon Vol. I, Thm VIII.7
url: https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups
links:
  - Stone's theorem on one-parameter unitary groups (Wikipedia) | https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups | wiki
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - C0-semigroup (Wikipedia) | https://en.wikipedia.org/wiki/C0-semigroup | wiki
  - Mathlib: ContinuousFunctionalCalculus | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/ContinuousFunction/FunctionalCalculus.html | mathlib
  - nLab: Stone theorem | https://ncatlab.org/nlab/show/Stone+theorem | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# Stone's Theorem: Self-Adjoint Operators and Unitary Groups

This file states Stone's theorem, which establishes a bijective
correspondence between self-adjoint operators on a Hilbert space and
strongly continuous one-parameter unitary groups.

## Main definitions

* `PhysProof.UnitaryOp` — a unitary operator preserving inner products.
* `PhysProof.StronglyContUnitaryGroup` — a strongly continuous
  one-parameter unitary group U(t) with U(0) = I, U(s+t) = U(s)U(t).
* `PhysProof.StronglyContUnitaryGroup.generator` — the infinitesimal
  generator A where Ax = lim_{t->0} (U(t)x - x)/(it).

## Main results

* `PhysProof.stones_theorem_forward` — every self-adjoint A generates
  a unitary group U(t) = e^{itA}.
* `PhysProof.stones_theorem_reverse` — every strongly continuous unitary
  group has a self-adjoint generator.
* `PhysProof.stones_theorem` — the full bijective correspondence.

## Physics context

Stone's theorem is the mathematical foundation of quantum dynamics:
- The Hamiltonian H (energy observable) is a self-adjoint operator
- Time evolution is given by U(t) = e^{-iHt} (Schrodinger picture)
- Stone's theorem guarantees this is a valid unitary evolution
- Conversely, any unitary evolution comes from a Hamiltonian

The theorem also underlies:
- Symmetries in QM (e.g., translations <-> momentum, rotations <-> angular momentum)
- Noether's theorem in the quantum setting
- The relationship between observables and symmetry generators

## Connection to Yang-Mills

Stone's theorem connects the Yang-Mills Hamiltonian (a self-adjoint operator
whose spectrum encodes the mass gap) to unitary time evolution of the quantum
field theory. The mass gap Δ > 0 directly controls the decay rate of
correlations: ‖U(t)ψ - ψ_vac⟨ψ_vac, ψ⟩‖ decays like e^{-Δ|t|}, which is
the physical manifestation of massive particles.

## References

* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Thm VIII.7-8](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
* [Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Ch. 6](https://doi.org/10.1007/978-94-007-4753-1)
-/

import PhysProof.Analysis.UnboundedOperator.SpectralTheorem

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A unitary operator on a Hilbert space: a bounded linear map U
satisfying U*U = I and UU* = I (equivalently, U preserves inner products
and is surjective). -/
structure UnitaryOp (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The unitary operator as a continuous linear map -/
  toClm : H →L[ℂ] H
  /-- U preserves inner products -/
  inner_preserving : ∀ (x y : H), @inner ℂ H _ (toClm x) (toClm y) = @inner ℂ H _ x y
  /-- U is surjective -/
  surjective : Function.Surjective toClm

namespace UnitaryOp

/-- The identity is unitary. -/
def one : UnitaryOp H where
  toClm := ContinuousLinearMap.id ℂ H
  inner_preserving := by intro x y; simp
  surjective := Function.surjective_id

/-- Composition of unitary operators is unitary. -/
def comp (U V : UnitaryOp H) : UnitaryOp H where
  toClm := U.toClm.comp V.toClm
  inner_preserving := by
    intro x y
    simp only [ContinuousLinearMap.comp_apply]
    rw [U.inner_preserving, V.inner_preserving]
  surjective := U.surjective.comp V.surjective

end UnitaryOp

/-- A strongly continuous one-parameter unitary group is a homomorphism
U : ℝ → U(H) from the additive group of reals to unitary operators,
which is continuous in the strong operator topology.

This means:
1. U(0) = I
2. U(s + t) = U(s) U(t) for all s, t ∈ ℝ
3. For each x ∈ H, the map t ↦ U(t)x is continuous ℝ → H -/
structure StronglyContUnitaryGroup (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The one-parameter family of unitary operators -/
  U : ℝ → UnitaryOp H
  /-- U(0) = I -/
  map_zero : U 0 = UnitaryOp.one
  /-- Group homomorphism property: U(s + t) = U(s) ∘ U(t) -/
  map_add : ∀ (s t : ℝ), (U (s + t)).toClm = ((U s).toClm).comp (U t).toClm
  /-- Strong continuity: for each x, t ↦ U(t)x is continuous -/
  strong_continuity : ∀ (x : H), Continuous (fun t => (U t).toClm x)

namespace StronglyContUnitaryGroup

variable (G : StronglyContUnitaryGroup H)

/-- The generator of a strongly continuous unitary group.

The generator A is defined by:
  D(A) = {x ∈ H | lim_{t→0} (U(t)x - x)/(it) exists}
  Ax = lim_{t→0} (U(t)x - x)/(it)

Stone's theorem shows that A is self-adjoint. -/
def generator : UnboundedOperator H where
  domain := {
    carrier := { x : H | ∃ (y : H), Filter.Tendsto
        (fun (t : ℝ) => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y) }
    add_mem' := by
      intro x₁ x₂ ⟨y₁, hy₁⟩ ⟨y₂, hy₂⟩
      refine ⟨y₁ + y₂, ?_⟩
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (x₁ + x₂) - (x₁ + x₂))
          = ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x₁ - x₁)
          + ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x₂ - x₂) := by
        intro t
        rw [(G.U t).toClm.map_add x₁ x₂,
            show (G.U t).toClm x₁ + (G.U t).toClm x₂ - (x₁ + x₂)
                = ((G.U t).toClm x₁ - x₁) + ((G.U t).toClm x₂ - x₂) from by abel,
            smul_add]
      simp_rw [heq]
      exact Filter.Tendsto.add hy₁ hy₂
    zero_mem' := by
      refine ⟨0, ?_⟩
      simp only [ContinuousLinearMap.map_zero, sub_zero, smul_zero]
      exact tendsto_const_nhds
    smul_mem' := by
      intro c x ⟨y, hy⟩
      refine ⟨c • y, ?_⟩
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (c • x) - c • x)
          = c • (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x)) := by
        intro t
        rw [(G.U t).toClm.map_smul c x, ← smul_sub, smul_comm]
      simp_rw [heq]
      exact Filter.Tendsto.const_smul hy c
  }
  domain_dense := by
    sorry
    -- SORRY STATUS: Domain of generator is dense
    -- DIFFICULTY: hard
    -- STRATEGY: Use Garding vectors: for f in C_c^infty(R), the vector
    --   x_f = integral of f(t) U(t)x dt lies in D(A). These vectors are dense
    --   because choosing f as an approximate identity gives x_f -> x.
    -- REFERENCE: Reed & Simon Vol I, Theorem VIII.8 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
  toFun := {
    toFun := fun x => x.property.choose
    map_add' := fun x₁ x₂ => by
      have h1 := x₁.property.choose_spec
      have h2 := x₂.property.choose_spec
      have h12 := (x₁ + x₂).property.choose_spec
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑(x₁ + x₂) : H) - ↑(x₁ + x₂))
          = ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x₁ : H) - ↑x₁)
          + ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x₂ : H) - ↑x₂) := by
        intro t
        simp only [Submodule.coe_add]
        rw [(G.U t).toClm.map_add (↑x₁ : H) (↑x₂ : H),
            show (G.U t).toClm (↑x₁ : H) + (G.U t).toClm (↑x₂ : H) - (↑x₁ + ↑x₂)
                = ((G.U t).toClm (↑x₁ : H) - ↑x₁) + ((G.U t).toClm (↑x₂ : H) - ↑x₂)
                from by abel,
            smul_add]
      have hsum : Filter.Tendsto
          (fun t : ℝ => ((↑t : ℂ) * Complex.I)⁻¹ •
            ((G.U t).toClm (↑(x₁ + x₂) : H) - ↑(x₁ + x₂)))
          (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
          (nhds (x₁.property.choose + x₂.property.choose)) := by
        simp_rw [heq]
        exact Filter.Tendsto.add h1 h2
      exact tendsto_nhds_unique h12 hsum
    map_smul' := fun c x => by
      have hx := x.property.choose_spec
      have hcx := (c • x).property.choose_spec
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑(c • x) : H) - ↑(c • x))
          = c • (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x : H) - ↑x)) := by
        intro t
        simp only [Submodule.coe_smul]
        rw [(G.U t).toClm.map_smul c (↑x : H), ← smul_sub, smul_comm]
      have hsmul : Filter.Tendsto
          (fun t : ℝ => ((↑t : ℂ) * Complex.I)⁻¹ •
            ((G.U t).toClm (↑(c • x) : H) - ↑(c • x)))
          (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
          (nhds (c • x.property.choose)) := by
        simp_rw [heq]
        exact Filter.Tendsto.const_smul hx c
      exact tendsto_nhds_unique hcx hsmul
  }

end StronglyContUnitaryGroup

/-- **Stone's Theorem (Forward Direction).**

Every self-adjoint operator A generates a strongly continuous
one-parameter unitary group U(t) = e^{itA}, defined via the
spectral theorem as U(t) = ∫ e^{itλ} dE(λ). -/
theorem stones_theorem_forward (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint)
    (E : SpectralMeasure A hsa) :
    ∃ (G : StronglyContUnitaryGroup H),
      -- The generator of G equals A (same domain and action)
      G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator := by
  sorry
  -- SORRY STATUS: Forward direction of Stone's theorem
  -- DIFFICULTY: hard
  -- STRATEGY:
  --   1. Define U(t) = ∫ e^{itλ} dE(λ) using the PVM functional calculus
  --   2. Show each U(t) is unitary: U(t)*U(t) = ∫ |e^{itλ}|^2 dE(λ) = I
  --   3. Show the group property: U(s+t) = U(s)U(t) using multiplicativity
  --   4. Show strong continuity: ‖U(t)x - x‖^2 = ∫ |e^{itλ} - 1|^2 d⟨x,E(λ)x⟩ -> 0
  --   5. Show the generator of U is A (by differentiation under the integral)
  -- NOTE: G.generator has sorry'd domain_dense, so the IsExtensionOf statement is
  --   well-typed but unprovable until generator.domain_dense is filled in.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.7 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
  -- ESTIMATED EFFORT: 2-3 weeks

/-- **Stone's Theorem (Reverse Direction).**

The generator of any strongly continuous one-parameter unitary group
is a self-adjoint operator. -/
theorem stones_theorem_reverse (G : StronglyContUnitaryGroup H) :
    (StronglyContUnitaryGroup.generator G).IsSelfAdjoint := by
  sorry
  -- SORRY STATUS: Reverse direction of Stone's theorem
  -- DIFFICULTY: hard
  -- STRATEGY:
  --   1. Show the generator A is symmetric: easy from ⟨U(t)x, y⟩ = ⟨x, U(-t)y⟩
  --   2. Show Ran(A ± iI) = H: for any y, x_± = ∓i ∫_0^{±∞} e^{∓t} U(t)y dt
  --      solves (A ± i)x_± = y
  --   3. By the deficiency index theorem (Ran(A ± iI) = H implies n_± = 0),
  --      A is self-adjoint
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.8 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)

/-- **Stone's Theorem (Full Bijection).**

There is a bijective correspondence between:
(1) Self-adjoint operators on H (possibly unbounded)
(2) Strongly continuous one-parameter unitary groups on H

given by A ↦ (t ↦ e^{itA}) with inverse G ↦ generator(G). -/
theorem stones_theorem :
    ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
           StronglyContUnitaryGroup H), True := by
  sorry
  -- SORRY STATUS: Full Stone's theorem as an equivalence
  -- DIFFICULTY: very-hard
  -- STRATEGY: Combine forward and reverse, prove they are mutual inverses.
  --   The hard part is showing that e^{itA} has generator exactly A (not just
  --   some extension of A), and that the generator of a group generates back
  --   that same group. Uses uniqueness of self-adjoint extensions.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.7-8 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
  -- ESTIMATED EFFORT: 3-6 weeks total with forward and reverse
  -- ESTIMATED EFFORT: 3-6 weeks total with forward and reverse

end PhysProof
