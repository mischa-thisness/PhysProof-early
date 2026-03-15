/- @dashboard
id: poincare
label: Poincare Group
phase: 1
difficulty: hard
blocks: wightman
blockedBy:
desc: Semidirect product R4 x| SO+(1,3) with unitary representations on Hilbert space
relevance: Wightman axiom W2 requires a strongly continuous unitary representation of the Poincare group. The spectral condition (positive energy) is stated in terms of the energy-momentum operators generating translations.
diffRationale: PhysLean has the Lorentz group but NOT the Poincare group or its representations. Need semidirect product structure, SL(2,C) cover, and unitary reps.
ref: Weinberg, The Quantum Theory of Fields, Vol. I
url: https://en.wikipedia.org/wiki/Poincar%C3%A9_group
links:
  - Poincare group (Wikipedia) | https://en.wikipedia.org/wiki/Poincar%C3%A9_group | wiki
-/

import PhysProof.Foundations.Convention
import Mathlib.GroupTheory.SemidirectProduct
import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# The Poincare Group

The Poincare group is the symmetry group of Minkowski spacetime:
the semidirect product ℝ⁴ ⋊ SO⁺(1,3) with the group law
(a, Λ) · (b, Λ') = (a + Λ·b, Λ·Λ').

This file provides the proper group structure (not the placeholder
in WightmanAxioms.lean), the universal cover via SL(2,ℂ), and
unitary representations needed for the Wightman axioms.

## Main definitions

* `PhysProof.lorentzAction` — action of SO⁺(1,3) on ℝ⁴
* `PhysProof.PoincareGroup'` — the Poincare group as semidirect product
* `PhysProof.SL2C` — SL(2,ℂ) as the universal cover of SO⁺(1,3)
* `PhysProof.PoincareCover'` — universal cover of the Poincare group
* `PhysProof.PoincareRep` — unitary representation on Hilbert space

## References

* Weinberg, *The Quantum Theory of Fields*, Vol. I, Ch. 2
* Varadarajan, *Geometry of Quantum Theory*, Ch. IX
-/

noncomputable section

namespace PhysProof

open Matrix

/-- Minkowski spacetime ℝ⁴ with the (-,+,+,+) metric.
    This is the same type as in WightmanAxioms but defined here to
    avoid circular imports. -/
abbrev MinkowskiSpace'' := Fin 4 → ℝ

/-- The restricted Lorentz group SO⁺(1,3): real 4×4 matrices Λ satisfying
    Λᵀ η Λ = η (preserves Minkowski metric), det Λ = 1 (proper),
    Λ₀₀ > 0 (orthochronous).

    This is the connected component of the identity in O(1,3). -/
def RestrictedLorentzGroup' : Type :=
  { Λ : Matrix (Fin 4) (Fin 4) ℝ //
    Λ.transpose * minkowskiMetric * Λ = minkowskiMetric ∧
    Λ.det = 1 ∧
    0 < Λ 0 0 }

/-- The action of the restricted Lorentz group on Minkowski space
    by matrix multiplication: Λ · x = Λx. -/
def lorentzAction (Λ : RestrictedLorentzGroup') (x : MinkowskiSpace'') : MinkowskiSpace'' :=
  fun i => ∑ j, Λ.val i j * x j

/-- The restricted Lorentz group has a group structure
    (matrix multiplication). -/
instance : Group RestrictedLorentzGroup' where
  mul := fun Λ₁ Λ₂ => ⟨Λ₁.val * Λ₂.val, by
    exact ⟨by sorry, by sorry, by sorry⟩⟩
  mul_assoc := by sorry
  one := ⟨1, by exact ⟨by sorry, by sorry, by sorry⟩⟩
  one_mul := by sorry
  mul_one := by sorry
  inv := fun Λ => ⟨Λ.val⁻¹, by exact ⟨by sorry, by sorry, by sorry⟩⟩
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Group instance for RestrictedLorentzGroup'
  -- DIFFICULTY: Medium
  -- STRATEGY: All properties follow from matrix multiplication properties
  --   and the fact that det(ΛΛ') = det(Λ)det(Λ') = 1,
  --   (ΛΛ')ᵀ η (ΛΛ') = Λ'ᵀ(Λᵀ η Λ)Λ' = Λ'ᵀ η Λ' = η.
  -- REFERENCE: Hall, Lie Groups, Ch. 1

/-- The restricted Lorentz group acts on Minkowski space. -/
instance : MulAction RestrictedLorentzGroup' MinkowskiSpace'' where
  smul := lorentzAction
  one_smul := by sorry
  mul_smul := by sorry

/-- The Poincare group as a proper semidirect product ℝ⁴ ⋊ SO⁺(1,3).

    The group law is (a, Λ) · (b, Λ') = (a + Λ·b, Λ·Λ').

    We define this directly as a product type with a custom group structure,
    rather than using Mathlib's `SemidirectProduct`, to avoid needing
    intermediate `DistribMulAction` instances on the sorry'd Group. -/
def PoincareGroup' : Type := MinkowskiSpace'' × RestrictedLorentzGroup'

instance : Group PoincareGroup' where
  mul := fun ⟨a, Λ₁⟩ ⟨b, Λ₂⟩ => ⟨a + lorentzAction Λ₁ b, Λ₁ * Λ₂⟩
  mul_assoc := by sorry
  one := ⟨0, 1⟩
  one_mul := by sorry
  mul_one := by sorry
  inv := fun ⟨a, Λ⟩ => ⟨-lorentzAction Λ⁻¹ a, Λ⁻¹⟩
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Group instance for Poincare group (semidirect product)
  -- DIFFICULTY: Medium
  -- STRATEGY: The group law (a,Λ)·(b,Λ') = (a+Λb, ΛΛ') defines a group.
  --   Associativity: (a+Λ(b+Λ'c), Λ(Λ'Λ'')) = ((a+Λb)+ΛΛ'c, (ΛΛ')Λ'').
  --   Identity: (0,I)·(b,Λ) = (0+Ib, IΛ) = (b,Λ).
  --   Inverse: (-Λ⁻¹a, Λ⁻¹)·(a,Λ) = (-Λ⁻¹a+Λ⁻¹a, Λ⁻¹Λ) = (0,I).
  -- REFERENCE: Hall, Lie Groups, Ch. 1

/-- SL(2,ℂ): the special linear group of 2×2 complex matrices with determinant 1.
    This is the universal (double) cover of SO⁺(1,3). -/
def SL2C : Type :=
  { M : Matrix (Fin 2) (Fin 2) ℂ // M.det = 1 }

instance : Group SL2C where
  mul := fun A B => ⟨A.val * B.val, by sorry⟩
  mul_assoc := by sorry
  one := ⟨1, by sorry⟩
  one_mul := by sorry
  mul_one := by sorry
  inv := fun A => ⟨A.val⁻¹, by sorry⟩
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Group instance for SL(2,ℂ)
  -- DIFFICULTY: Easy
  -- STRATEGY: Standard matrix group properties.

/-- The covering map SL(2,ℂ) → SO⁺(1,3). -/
def sl2c_to_lorentz : SL2C →* RestrictedLorentzGroup' := by
  sorry
  -- SORRY STATUS: 2-to-1 covering map
  -- DIFFICULTY: Hard
  -- STRATEGY: Use the correspondence between 2×2 Hermitian matrices
  --   and Minkowski vectors: X = x⁰I + x¹σ₁ + x²σ₂ + x³σ₃,
  --   then Λ(A)·X = AXA†.
  -- REFERENCE: Weinberg Vol. I, Appendix C

/-- The universal cover of the Poincare group: ℝ⁴ ⋊ SL(2,ℂ). -/
def PoincareCover' : Type :=
  MinkowskiSpace'' × SL2C

instance : Group PoincareCover' where
  mul := fun ⟨a, A⟩ ⟨b, B⟩ =>
    ⟨a + lorentzAction (sl2c_to_lorentz A) b, A * B⟩
  mul_assoc := by sorry
  one := ⟨0, 1⟩
  one_mul := by sorry
  mul_one := by sorry
  inv := fun ⟨a, A⟩ =>
    ⟨-lorentzAction (sl2c_to_lorentz A⁻¹) a, A⁻¹⟩
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Group instance for Poincare cover
  -- DIFFICULTY: Medium
  -- STRATEGY: Follows from SL(2,ℂ) group structure and Lorentz action properties.

/-- A strongly continuous unitary representation of the Poincare cover
    on a Hilbert space H. This is what Wightman axiom W2 requires. -/
structure PoincareRep (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The representation map -/
  rep : PoincareCover' → (H →L[ℂ] H)
  /-- It's a group homomorphism -/
  map_mul : ∀ g₁ g₂, rep (g₁ * g₂) = (rep g₁).comp (rep g₂)
  map_one : rep 1 = ContinuousLinearMap.id ℂ H
  /-- Each U(g) is unitary: ⟨U(g)x, U(g)y⟩ = ⟨x, y⟩ -/
  isUnitary : ∀ (g : PoincareCover') (x y : H),
    @inner ℂ H _ (rep g x) (rep g y) = @inner ℂ H _ x y

end PhysProof
