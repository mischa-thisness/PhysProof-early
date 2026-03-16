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
  - Representation theory of the Poincare group (Wikipedia) | https://en.wikipedia.org/wiki/Representation_theory_of_the_Poincar%C3%A9_group | wiki
  - Wigner's classification (Wikipedia) | https://en.wikipedia.org/wiki/Wigner%27s_classification | wiki
  - Lorentz group (Wikipedia) | https://en.wikipedia.org/wiki/Lorentz_group | wiki
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Haag, Local Quantum Physics | https://doi.org/10.1007/978-3-642-61458-3 | paper
  - SemidirectProduct (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/GroupTheory/SemidirectProduct.html | mathlib
  - SpecialLinearGroup (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/SpecialLinearGroup.html | mathlib
  - ContinuousLinearMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/Basic.html | mathlib
---
# The Poincare Group

The Poincare group ISO(1,3) is the symmetry group of Minkowski spacetime:
the 10-dimensional group of isometries preserving the Minkowski metric
eta = diag(-1,+1,+1,+1). It is the semidirect product R^4 x| SO+(1,3)
with group law (a, Lambda) * (b, Lambda') = (a + Lambda*b, Lambda*Lambda').

In quantum field theory, the Poincare group plays a foundational role through
Wigner's classification (1939): every elementary particle corresponds to an
irreducible unitary representation of the Poincare group, labelled by mass
m >= 0 and spin s (or helicity for massless particles). The Wightman axiom W2
requires a strongly continuous unitary representation U(a, Lambda) on the
Hilbert space of states.

The restricted Lorentz group SO+(1,3) (proper orthochronous transformations)
is not simply connected -- its fundamental group is Z/2. The universal cover
is SL(2,C), the group of 2x2 complex matrices with determinant 1. The
covering map SL(2,C) -> SO+(1,3) is 2-to-1 and corresponds to the spin-
statistics connection: integer-spin representations factor through SO+(1,3),
while half-integer-spin representations require the double cover SL(2,C).

## Main definitions

* `PhysProof.MinkowskiSpace` -- R^4 with (-,+,+,+) metric
* `PhysProof.RestrictedLorentzGroup` -- SO+(1,3) as a matrix group
* `PhysProof.lorentzAction` -- action of SO+(1,3) on R^4
* `PhysProof.PoincareGroup` -- the Poincare group as semidirect product
* `PhysProof.SL2C` -- SL(2,C) as the universal cover of SO+(1,3)
* `PhysProof.PoincareCover` -- universal cover R^4 x| SL(2,C)
* `PhysProof.PoincareRep` -- unitary representation on Hilbert space

## References

* [Weinberg, *The Quantum Theory of Fields*](https://doi.org/10.1017/CBO9781139644167), Vol. I, Ch. 2
* Varadarajan, *Geometry of Quantum Theory*, Ch. IX
* [Streater & Wightman, *PCT, Spin and Statistics*](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
-/

import PhysProof.Foundations.Convention
import Mathlib.GroupTheory.SemidirectProduct
import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.LinearAlgebra.Matrix.SpecialLinearGroup
import Mathlib.Analysis.InnerProductSpace.Basic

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
  Λ.val.mulVec x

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

@[simp] theorem RestrictedLorentzGroup.mul_val (a b : RestrictedLorentzGroup) :
    (a * b).val = a.val * b.val := rfl
@[simp] theorem RestrictedLorentzGroup.one_val :
    (1 : RestrictedLorentzGroup).val = 1 := rfl
@[simp] theorem RestrictedLorentzGroup.inv_val (a : RestrictedLorentzGroup) :
    (a⁻¹).val = a.val⁻¹ := rfl

/-- The restricted Lorentz group acts on Minkowski space. -/
instance : MulAction RestrictedLorentzGroup MinkowskiSpace where
  smul := lorentzAction
  one_smul := fun x => by
    show lorentzAction 1 x = x
    exact one_mulVec x
  mul_smul := fun a b x => by
    show lorentzAction (a * b) x = lorentzAction a (lorentzAction b x)
    exact (mulVec_mulVec x a.val b.val).symm

/-- The Poincare group as a proper semidirect product ℝ⁴ ⋊ SO⁺(1,3). -/
def PoincareGroup : Type := MinkowskiSpace × RestrictedLorentzGroup

instance : Group PoincareGroup where
  mul := fun ⟨a, Λ₁⟩ ⟨b, Λ₂⟩ => ⟨a + lorentzAction Λ₁ b, Λ₁ * Λ₂⟩
  mul_assoc := fun ⟨a, Λ₁⟩ ⟨b, Λ₂⟩ ⟨c, Λ₃⟩ => by
    show (⟨a + lorentzAction Λ₁ b + lorentzAction (Λ₁ * Λ₂) c, Λ₁ * Λ₂ * Λ₃⟩ : PoincareGroup) =
         ⟨a + lorentzAction Λ₁ (b + lorentzAction Λ₂ c), Λ₁ * (Λ₂ * Λ₃)⟩
    congr 1
    · simp only [lorentzAction, RestrictedLorentzGroup.mul_val, mulVec_add,
                  ← mulVec_mulVec, add_assoc]
    · exact mul_assoc Λ₁ Λ₂ Λ₃
  one := ⟨0, 1⟩
  one_mul := fun ⟨a, Λ⟩ => by
    show (⟨0 + lorentzAction 1 a, 1 * Λ⟩ : PoincareGroup) = ⟨a, Λ⟩
    congr 1
    · simp [lorentzAction, RestrictedLorentzGroup.one_val, one_mulVec]
    · exact one_mul Λ
  mul_one := fun ⟨a, Λ⟩ => by
    show (⟨a + lorentzAction Λ 0, Λ * 1⟩ : PoincareGroup) = ⟨a, Λ⟩
    congr 1
    · simp [lorentzAction, mulVec_zero]
    · exact mul_one Λ
  inv := fun ⟨a, Λ⟩ => ⟨-lorentzAction Λ⁻¹ a, Λ⁻¹⟩
  inv_mul_cancel := fun ⟨a, Λ⟩ => by
    show (⟨-lorentzAction Λ⁻¹ a + lorentzAction Λ⁻¹ a, Λ⁻¹ * Λ⟩ : PoincareGroup) = ⟨0, 1⟩
    congr 1
    · simp
    · exact inv_mul_cancel Λ

/-- SL(2,ℂ): the special linear group of 2×2 complex matrices with determinant 1.
    This is the universal (double) cover of SO⁺(1,3).
    Uses Mathlib's `SpecialLinearGroup` which provides the Group instance. -/
abbrev SL2C : Type := Matrix.SpecialLinearGroup (Fin 2) ℂ

/-- The covering map SL(2,ℂ) → SO⁺(1,3). -/
def sl2c_to_lorentz : SL2C →* RestrictedLorentzGroup := by
  sorry
  -- SORRY STATUS: 2-to-1 covering map SL(2,C) -> SO+(1,3)
  -- DIFFICULTY: hard
  -- STRATEGY: Use the correspondence between 2x2 Hermitian matrices
  --   and Minkowski vectors: X = x^0 I + x^1 sigma_1 + x^2 sigma_2 + x^3 sigma_3,
  --   then Lambda(A) * X = A X A^dagger. The map A -> Lambda(A) is a
  --   surjective group homomorphism with kernel {+I, -I}.
  -- REFERENCE: Weinberg, The Quantum Theory of Fields, Vol. I, Appendix C

/-- The universal cover of the Poincare group: ℝ⁴ ⋊ SL(2,ℂ). -/
def PoincareCover : Type :=
  MinkowskiSpace × SL2C

instance : Group PoincareCover where
  mul := fun ⟨a, A⟩ ⟨b, B⟩ =>
    ⟨a + lorentzAction (sl2c_to_lorentz A) b, A * B⟩
  mul_assoc := fun ⟨a, A⟩ ⟨b, B⟩ ⟨c, C⟩ => by
    show (⟨a + lorentzAction (sl2c_to_lorentz A) b +
           lorentzAction (sl2c_to_lorentz (A * B)) c, A * B * C⟩ : PoincareCover) =
         ⟨a + lorentzAction (sl2c_to_lorentz A) (b + lorentzAction (sl2c_to_lorentz B) c),
          A * (B * C)⟩
    congr 1
    · simp only [lorentzAction, map_mul, RestrictedLorentzGroup.mul_val,
                  mulVec_add, ← mulVec_mulVec, add_assoc]
    · exact mul_assoc A B C
  one := ⟨0, 1⟩
  one_mul := fun ⟨a, A⟩ => by
    show (⟨0 + lorentzAction (sl2c_to_lorentz 1) a, 1 * A⟩ : PoincareCover) = ⟨a, A⟩
    congr 1
    · simp [lorentzAction, map_one, RestrictedLorentzGroup.one_val, one_mulVec]
    · exact one_mul A
  mul_one := fun ⟨a, A⟩ => by
    show (⟨a + lorentzAction (sl2c_to_lorentz A) 0, A * 1⟩ : PoincareCover) = ⟨a, A⟩
    congr 1
    · simp [lorentzAction, mulVec_zero]
    · exact mul_one A
  inv := fun ⟨a, A⟩ =>
    ⟨-lorentzAction (sl2c_to_lorentz A⁻¹) a, A⁻¹⟩
  inv_mul_cancel := fun ⟨a, A⟩ => by
    show (⟨-lorentzAction (sl2c_to_lorentz A⁻¹) a +
           lorentzAction (sl2c_to_lorentz A⁻¹) a, A⁻¹ * A⟩ : PoincareCover) = ⟨0, 1⟩
    congr 1
    · simp
    · exact inv_mul_cancel A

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
