/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Analysis.UnboundedOperator.Basic
import Mathlib.Analysis.InnerProductSpace.Dual

/-!
# Adjoint of an Unbounded Operator

This file defines the adjoint of a densely defined unbounded operator on
a Hilbert space and the key notions of symmetric, self-adjoint, and
essentially self-adjoint operators.

## Main definitions

* `PhysProof.UnboundedOperator.adjointDomain` — the domain D(T*) of the adjoint.
* `PhysProof.UnboundedOperator.adjoint` — the adjoint operator T*.
* `PhysProof.UnboundedOperator.IsSymmetric` — T ⊆ T* (symmetric operator).
* `PhysProof.UnboundedOperator.IsSelfAdjoint` — T = T* (self-adjoint operator).
* `PhysProof.UnboundedOperator.IsEssSelfAdjoint` — closure of T is self-adjoint.

## Key results

* `IsSelfAdjoint.isSymmetric` — every self-adjoint operator is symmetric.
* `IsSelfAdjoint.isClosed` — every self-adjoint operator is closed.
* `hellinger_toeplitz` — an everywhere-defined symmetric operator is bounded.

## Important note

The distinction between symmetric and self-adjoint is critical for unbounded
operators. Symmetric means ⟨Tx, y⟩ = ⟨x, Ty⟩ for x, y ∈ D(T), which is
equivalent to T ⊆ T*. Self-adjoint means T = T*, which requires D(T) = D(T*).
Only self-adjoint operators have a spectral decomposition and generate
unitary groups (Stone's theorem).

## References

* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Chapter VIII
* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II, Chapter X
-/

noncomputable section

namespace PhysProof

open InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- The adjoint domain D(T*) of an unbounded operator T.

An element y ∈ H belongs to D(T*) if and only if the map
x ↦ ⟨y, Tx⟩ (defined for x ∈ D(T)) extends to a bounded linear
functional on all of H. By the Riesz representation theorem, this
is equivalent to the existence of z ∈ H such that ⟨y, Tx⟩ = ⟨z, x⟩
for all x ∈ D(T). -/
def adjointDomain : Submodule ℂ H where
  carrier := { y : H | ∃ (z : H), ∀ (x : T.domain),
    @inner ℂ H _ y (T.toFun x) = @inner ℂ H _ z (↑x) }
  add_mem' := by
    intro a b ha hb
    obtain ⟨za, hza⟩ := ha
    obtain ⟨zb, hzb⟩ := hb
    exact ⟨za + zb, fun x => by
      simp only [inner_add_left]
      rw [hza x, hzb x]⟩
  zero_mem' := ⟨0, fun x => by simp [inner_zero_left]⟩
  smul_mem' := by
    intro c y hy
    obtain ⟨z, hz⟩ := hy
    exact ⟨c • z, fun x => by
      simp only [inner_smul_left]
      rw [hz x]⟩

/-- The adjoint operator T* of a densely defined unbounded operator T.

For y ∈ D(T*), T*y is the unique element z ∈ H such that
⟨y, Tx⟩ = ⟨z, x⟩ for all x ∈ D(T). The existence of z is guaranteed
by the definition of D(T*), and uniqueness follows from the density
of D(T). -/
def adjoint : UnboundedOperator H where
  domain := T.adjointDomain
  domain_dense := by
    sorry
    -- SORRY STATUS: D(T*) is dense when T is closable
    -- DIFFICULTY: Hard
    -- STRATEGY: Use the fact that T is densely defined. Note that D(T*)
    --   is always dense when T is closable, but may not be dense in general.
    --   For a densely defined operator, D(T*) is dense iff T is closable.
    -- REFERENCE: Reed & Simon Vol I, Theorem VIII.1
  toFun :=
    -- For y ∈ D(T*), y.property gives ∃ z, ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩
    -- We extract z = T*y via Classical.choose. Uniqueness follows from density.
    { toFun := fun y => y.property.choose
      map_add' := by
        intro a b
        -- T*(a+b) = T*a + T*b follows from:
        -- inner(T*(a+b), x) = inner(a+b, Tx) = inner(a, Tx) + inner(b, Tx)
        --                    = inner(T*a, x) + inner(T*b, x) = inner(T*a + T*b, x)
        -- By density of D(T), T*(a+b) = T*a + T*b
        have ha := a.property.choose_spec
        have hb := b.property.choose_spec
        have hab := (a + b).property.choose_spec
        sorry
        -- SORRY STATUS: Linearity of T* (add)
        -- DIFFICULTY: Medium — need dense extensionality: ⟨z,x⟩ = ⟨w,x⟩ ∀ x∈D(T) dense → z = w
      map_smul' := by
        intro c y
        have hy := y.property.choose_spec
        have hcy := (c • y).property.choose_spec
        sorry }

/-- An unbounded operator T is symmetric if T ⊆ T*, i.e., D(T) ⊆ D(T*)
and ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ D(T).

WARNING: Symmetric does NOT imply self-adjoint for unbounded operators.
The Laplacian on C₀^∞(ℝ) is symmetric but not self-adjoint — it has
many self-adjoint extensions corresponding to different boundary conditions. -/
def IsSymmetric (T : UnboundedOperator H) : Prop :=
  ∀ (x y : T.domain), @inner ℂ H _ (T.toFun x) (↑y) = @inner ℂ H _ (↑x) (T.toFun y)

/-- An unbounded operator T is self-adjoint if T = T*, meaning both
D(T) = D(T*) and Tx = T*x for all x ∈ D(T).

Self-adjointness is strictly stronger than symmetry for unbounded operators.
It is the correct hypothesis for:
- The spectral theorem
- Stone's theorem (generation of unitary groups)
- Functional calculus -/
def IsSelfAdjoint (T : UnboundedOperator H) : Prop :=
  T.IsExtensionOf T.adjoint ∧ T.adjoint.IsExtensionOf T

/-- An unbounded operator T is essentially self-adjoint if its closure
(which exists when T is closable) is self-adjoint.

This is the most useful notion in practice: one defines T on a convenient
dense domain (e.g., C₀^∞) where it is obviously symmetric, and then
shows essential self-adjointness. This implies T has a unique self-adjoint
extension (its closure). -/
def IsEssSelfAdjoint (T : UnboundedOperator H) : Prop :=
  ∃ (T_bar : UnboundedOperator H),
    T_bar.IsClosed ∧
    T_bar.IsExtensionOf T ∧
    (∀ (S : UnboundedOperator H), S.IsClosed → S.IsExtensionOf T →
      S.IsExtensionOf T_bar) ∧
    T_bar.IsSelfAdjoint

/-- Every self-adjoint operator is symmetric. This is the easy direction:
T = T* implies T ⊆ T*. -/
theorem IsSelfAdjoint.isSymmetric {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsSymmetric := by
  -- IsSelfAdjoint means T.IsExtensionOf T.adjoint ∧ T.adjoint.IsExtensionOf T
  -- IsSymmetric means ∀ x y : T.domain, ⟨Tx, y⟩ = ⟨x, Ty⟩
  -- The second component (T.adjoint.IsExtensionOf T) means graph(T) ⊆ graph(T.adjoint)
  -- i.e., for x ∈ D(T), x ∈ D(T*) and T*x = Tx
  -- Then ⟨Tx, y⟩ = ⟨T*x, y⟩ (since Tx = T*x) and by definition of adjoint,
  -- ⟨T*x, y⟩ = ⟨x, Ty⟩ when y ∈ D(T)
  sorry
  -- SORRY STATUS: Mathematically clear but blocked on adjoint definition
  -- DIFFICULTY: Easy once adjoint.toFun is defined (currently sorry)
  -- STRATEGY: Unfold IsSelfAdjoint, use graph inclusion to get T*x = Tx,
  --   then use the defining property of T* to conclude ⟨Tx, y⟩ = ⟨x, Ty⟩.
  -- BLOCKED BY: adjoint.toFun (line 97-105)

/-- Every self-adjoint operator is closed.

Proof sketch: T* is always closed (its graph is the orthogonal complement
of a related set), and T = T* implies T is closed. -/
theorem IsSelfAdjoint.isClosed {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosed := by
  sorry
  -- SORRY STATUS: Standard result
  -- DIFFICULTY: Medium
  -- STRATEGY: The adjoint T* is always a closed operator (the graph of T*
  --   is the orthogonal complement of J(graph(T)) where J(x,y) = (-y,x)).
  --   Since T = T*, T is closed.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.1

/-- **Hellinger-Toeplitz theorem**: An everywhere-defined symmetric operator
on a Hilbert space is automatically bounded (continuous).

This is why unbounded operators in quantum mechanics must have proper
subspaces as domains — if a symmetric operator were defined on all of H,
it would be bounded, contradicting the unboundedness of operators like
position and momentum. -/
theorem hellinger_toeplitz (f : H →ₗ[ℂ] H)
    (hsym : ∀ (x y : H), @inner ℂ H _ (f x) y = @inner ℂ H _ x (f y)) :
    ∃ (C : ℝ), ∀ (x : H), ‖f x‖ ≤ C * ‖x‖ := by
  sorry
  -- SORRY STATUS: Classical theorem, proof by closed graph theorem
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: The graph of f is closed: if (xₙ, f(xₙ)) → (x, y), then
  --   ⟨y, z⟩ = lim ⟨f(xₙ), z⟩ = lim ⟨xₙ, f(z)⟩ = ⟨x, f(z)⟩ = ⟨f(x), z⟩,
  --   so y = f(x). By the closed graph theorem, f is bounded.
  -- REFERENCE: Reed & Simon Vol I, Theorem III.12

/-- The adjoint of an adjoint contains the original operator when T is
closable: T ⊆ T** for any closable T. -/
theorem le_adjoint_adjoint {T : UnboundedOperator H}
    (hT : T.IsClosable) : T.IsExtensionOf T.adjoint.adjoint := by
  sorry
  -- SORRY STATUS: Standard result
  -- DIFFICULTY: Medium
  -- STRATEGY: For x ∈ D(T), y ∈ D(T*): ⟨T*y, x⟩ = ⟨y, Tx⟩, so x ∈ D(T**)
  --   and T**x = Tx.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.1

end UnboundedOperator

end PhysProof
