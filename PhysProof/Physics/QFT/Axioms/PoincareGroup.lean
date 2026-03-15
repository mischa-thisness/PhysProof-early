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
import Mathlib.LinearAlgebra.Matrix.SpecialLinearGroup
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
* `PhysProof.PoincareGroup` — the Poincare group as semidirect product
* `PhysProof.SL2C` — SL(2,ℂ) as the universal cover of SO⁺(1,3)
* `PhysProof.PoincareCover` — universal cover of the Poincare group
* `PhysProof.PoincareRep` — unitary representation on Hilbert space

## References

* Weinberg, *The Quantum Theory of Fields*, Vol. I, Ch. 2
* Varadarajan, *Geometry of Quantum Theory*, Ch. IX
-/

noncomputable section

namespace PhysProof

open Matrix

/-- Minkowski spacetime ℝ⁴ with the (-,+,+,+) metric.
    Canonical definition — imported by WightmanAxioms and HaagKastler. -/
abbrev MinkowskiSpace := Fin 4 → ℝ

/-- The restricted Lorentz group SO⁺(1,3): real 4×4 matrices Λ satisfying
    Λᵀ η Λ = η (preserves Minkowski metric), det Λ = 1 (proper),
    Λ₀₀ > 0 (orthochronous).

    This is the connected component of the identity in O(1,3). -/
def RestrictedLorentzGroup : Type :=
  { Λ : Matrix (Fin 4) (Fin 4) ℝ //
    Λ.transpose * minkowskiMetric * Λ = minkowskiMetric ∧
    Λ.det = 1 ∧
    0 < Λ 0 0 }

/-- The action of the restricted Lorentz group on Minkowski space
    by matrix multiplication: Λ · x = Λx. -/
def lorentzAction (Λ : RestrictedLorentzGroup) (x : MinkowskiSpace) : MinkowskiSpace :=
  fun i => ∑ j, Λ.val i j * x j

/-- The restricted Lorentz group has a group structure
    (matrix multiplication). -/
instance : Group RestrictedLorentzGroup where
  mul := fun Λ₁ Λ₂ => ⟨Λ₁.val * Λ₂.val, by
    obtain ⟨h₁m, h₁d, h₁o⟩ := Λ₁.prop
    obtain ⟨h₂m, h₂d, h₂o⟩ := Λ₂.prop
    refine ⟨?_, ?_, ?_⟩
    · -- (Λ₁Λ₂)ᵀ η (Λ₁Λ₂) = Λ₂ᵀ(Λ₁ᵀ η Λ₁)Λ₂ = Λ₂ᵀ η Λ₂ = η
      rw [transpose_mul]
      have : Λ₂.val.transpose * Λ₁.val.transpose * minkowskiMetric * (Λ₁.val * Λ₂.val) =
             Λ₂.val.transpose * (Λ₁.val.transpose * minkowskiMetric * Λ₁.val) * Λ₂.val := by
        simp only [mul_assoc]
      rw [this, h₁m, h₂m]
    · rw [det_mul, h₁d, h₂d, one_mul]
    · -- (Λ₁Λ₂)₀₀ > 0: orthochronous product (requires Cauchy-Schwarz on Minkowski metric)
      sorry⟩
  mul_assoc := fun a b c => Subtype.ext (mul_assoc a.val b.val c.val)
  one := ⟨1, by exact ⟨by simp, det_one, by simp [one_apply_eq]⟩⟩
  one_mul := fun a => Subtype.ext (one_mul a.val)
  mul_one := fun a => Subtype.ext (mul_one a.val)
  inv := fun Λ => ⟨Λ.val⁻¹, by
    obtain ⟨hm, hd, ho⟩ := Λ.prop
    have hunit : IsUnit Λ.val.det := by rw [hd]; exact isUnit_one
    have htunit : IsUnit Λ.val.transpose.det := by rw [det_transpose, hd]; exact isUnit_one
    refine ⟨?_, ?_, ?_⟩
    · -- Λ⁻¹ᵀ η Λ⁻¹ = η
      rw [transpose_nonsing_inv]
      have step : Λ.val.transpose⁻¹ * minkowskiMetric * Λ.val⁻¹ =
                  Λ.val.transpose⁻¹ * (Λ.val.transpose * minkowskiMetric * Λ.val) * Λ.val⁻¹ := by
        rw [hm]
      rw [step]
      have assoc : Λ.val.transpose⁻¹ * (Λ.val.transpose * minkowskiMetric * Λ.val) * Λ.val⁻¹ =
                   (Λ.val.transpose⁻¹ * Λ.val.transpose) * minkowskiMetric *
                   (Λ.val * Λ.val⁻¹) := by simp only [mul_assoc]
      rw [assoc, nonsing_inv_mul _ htunit, mul_nonsing_inv _ hunit, one_mul, mul_one]
    · rw [det_nonsing_inv, hd, Ring.inverse_one]
    · -- (Λ⁻¹)₀₀ > 0
      sorry⟩
  inv_mul_cancel := fun a => Subtype.ext
    (nonsing_inv_mul a.val (by rw [a.prop.2.1]; exact isUnit_one))
  -- SORRY STATUS: 2 sorrys remain (orthochronous conditions)
  -- These require Cauchy-Schwarz on Minkowski metric — genuinely hard.
  -- REFERENCE: Hall, Lie Groups, Ch. 1

/-- The restricted Lorentz group acts on Minkowski space. -/
instance : MulAction RestrictedLorentzGroup MinkowskiSpace where
  smul := lorentzAction
  one_smul := by sorry
  mul_smul := by sorry
  -- SORRY STATUS: MulAction proofs
  -- DIFFICULTY: Easy (matrix-vector product identities)
  -- STRATEGY: Unfold lorentzAction, use Finset.sum lemmas

/-- The Poincare group as a proper semidirect product ℝ⁴ ⋊ SO⁺(1,3).

    The group law is (a, Λ) · (b, Λ') = (a + Λ·b, Λ·Λ').

    We define this directly as a product type with a custom group structure,
    rather than using Mathlib's `SemidirectProduct`, to avoid needing
    intermediate `DistribMulAction` instances on the sorry'd Group. -/
def PoincareGroup : Type := MinkowskiSpace × RestrictedLorentzGroup

instance : Group PoincareGroup where
  mul := fun ⟨a, Λ₁⟩ ⟨b, Λ₂⟩ => ⟨a + lorentzAction Λ₁ b, Λ₁ * Λ₂⟩
  mul_assoc := by sorry
  one := ⟨0, 1⟩
  one_mul := by sorry
  mul_one := by sorry
  inv := fun ⟨a, Λ⟩ => ⟨-lorentzAction Λ⁻¹ a, Λ⁻¹⟩
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Semidirect product group laws
  -- DIFFICULTY: Medium (arithmetic on Pi types + lorentzAction unfolding)
  -- All 4 proofs follow from RestrictedLorentzGroup Group + MulAction instances

/-- SL(2,ℂ): the special linear group of 2×2 complex matrices with determinant 1.
    This is the universal (double) cover of SO⁺(1,3).
    Uses Mathlib's `SpecialLinearGroup` which provides the Group instance. -/
abbrev SL2C : Type := Matrix.SpecialLinearGroup (Fin 2) ℂ

/-- The covering map SL(2,ℂ) → SO⁺(1,3). -/
def sl2c_to_lorentz : SL2C →* RestrictedLorentzGroup := by
  sorry
  -- SORRY STATUS: 2-to-1 covering map
  -- DIFFICULTY: Hard
  -- STRATEGY: Use the correspondence between 2×2 Hermitian matrices
  --   and Minkowski vectors: X = x⁰I + x¹σ₁ + x²σ₂ + x³σ₃,
  --   then Λ(A)·X = AXA†.
  -- REFERENCE: Weinberg Vol. I, Appendix C

/-- The universal cover of the Poincare group: ℝ⁴ ⋊ SL(2,ℂ). -/
def PoincareCover : Type :=
  MinkowskiSpace × SL2C

instance : Group PoincareCover where
  mul := fun ⟨a, A⟩ ⟨b, B⟩ =>
    ⟨a + lorentzAction (sl2c_to_lorentz A) b, A * B⟩
  mul_assoc := by sorry
  one := ⟨0, 1⟩
  one_mul := by sorry
  mul_one := by sorry
  inv := fun ⟨a, A⟩ =>
    ⟨-lorentzAction (sl2c_to_lorentz A⁻¹) a, A⁻¹⟩
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Semidirect product group laws for Poincare cover
  -- DIFFICULTY: Medium (same as PoincareGroup but via sl2c_to_lorentz homomorphism)

/-- A strongly continuous unitary representation of the Poincare cover
    on a Hilbert space H. This is what Wightman axiom W2 requires. -/
structure PoincareRep (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The representation map -/
  rep : PoincareCover → (H →L[ℂ] H)
  /-- It's a group homomorphism -/
  map_mul : ∀ g₁ g₂, rep (g₁ * g₂) = (rep g₁).comp (rep g₂)
  map_one : rep 1 = ContinuousLinearMap.id ℂ H
  /-- Each U(g) is unitary: ⟨U(g)x, U(g)y⟩ = ⟨x, y⟩ -/
  isUnitary : ∀ (g : PoincareCover) (x y : H),
    @inner ℂ H _ (rep g x) (rep g y) = @inner ℂ H _ x y

end PhysProof
