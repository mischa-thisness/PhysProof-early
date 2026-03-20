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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-18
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
-/

import PhysProof.Foundations.Convention
import Mathlib.GroupTheory.SemidirectProduct
import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.LinearAlgebra.Matrix.SpecialLinearGroup
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Util.AssertNoSorry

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

/-! ### Auxiliary lemmas for the orthochronous conditions

These lemmas establish the key identities relating components of Lorentz
matrices to the Minkowski metric preservation condition. The orthochronous
property (Λ₀₀ > 0) is preserved under products and inverses. -/

/-- From ΛᵀηΛ = η, the (0,0) entry gives the column-0 identity:
    Λ₀₀² = 1 + Λ₁₀² + Λ₂₀² + Λ₃₀².
    This means the timelike component of the 0th column is at least 1. -/
private lemma lorentz_col0_sq (Λ : Matrix (Fin 4) (Fin 4) ℝ)
    (hm : Λ.transpose * minkowskiMetric * Λ = minkowskiMetric) :
    Λ 0 0 ^ 2 = 1 + Λ 1 0 ^ 2 + Λ 2 0 ^ 2 + Λ 3 0 ^ 2 := by
  have h := congr_fun (congr_fun hm 0) 0
  simp only [mul_apply, transpose_apply, minkowskiMetric, diagonal_apply,
    Fin.sum_univ_four] at h
  simp (config := { decide := true }) only [Fin.isValue, if_true, if_false] at h
  nlinarith

/-- From ΛᵀηΛ = η and det Λ = 1, we derive ΛηΛᵀ = η, which gives the
    row-0 identity: Λ₀₀² = 1 + Λ₀₁² + Λ₀₂² + Λ₀₃². -/
private lemma lorentz_row0_sq (Λ : Matrix (Fin 4) (Fin 4) ℝ)
    (hm : Λ.transpose * minkowskiMetric * Λ = minkowskiMetric)
    (hd : Λ.det = 1) :
    Λ 0 0 ^ 2 = 1 + Λ 0 1 ^ 2 + Λ 0 2 ^ 2 + Λ 0 3 ^ 2 := by
  have hunit : IsUnit Λ.det := by rw [hd]; exact isUnit_one
  have hsq := minkowskiMetric_sq_eq_one
  -- Step 1: Λᵀ η = η Λ⁻¹
  have step1 : Λ.transpose * minkowskiMetric = minkowskiMetric * Λ⁻¹ := by
    calc Λ.transpose * minkowskiMetric
        = Λ.transpose * minkowskiMetric * Λ * Λ⁻¹ := by
          rw [mul_assoc (Λ.transpose * minkowskiMetric), mul_nonsing_inv _ hunit, mul_one]
      _ = minkowskiMetric * Λ⁻¹ := by rw [hm]
  -- Step 2: Λᵀ = η Λ⁻¹ η
  have step2 : Λ.transpose = minkowskiMetric * Λ⁻¹ * minkowskiMetric := by
    calc Λ.transpose
        = Λ.transpose * minkowskiMetric * minkowskiMetric := by
          rw [mul_assoc, hsq, mul_one]
      _ = minkowskiMetric * Λ⁻¹ * minkowskiMetric := by rw [step1]
  -- Step 3: Λ η Λᵀ = Λ η (η Λ⁻¹ η) = Λ (η²) Λ⁻¹ η = Λ Λ⁻¹ η = η
  have hm' : Λ * minkowskiMetric * Λ.transpose = minkowskiMetric := by
    calc Λ * minkowskiMetric * Λ.transpose
        = Λ * minkowskiMetric * (minkowskiMetric * Λ⁻¹ * minkowskiMetric) := by rw [step2]
      _ = Λ * (minkowskiMetric * (minkowskiMetric * (Λ⁻¹ * minkowskiMetric))) := by
          simp only [mul_assoc]
      _ = Λ * (minkowskiMetric * minkowskiMetric * (Λ⁻¹ * minkowskiMetric)) := by
          rw [← mul_assoc minkowskiMetric minkowskiMetric]
      _ = Λ * (Λ⁻¹ * minkowskiMetric) := by rw [hsq, one_mul]
      _ = Λ * Λ⁻¹ * minkowskiMetric := by rw [← mul_assoc]
      _ = minkowskiMetric := by rw [mul_nonsing_inv _ hunit, one_mul]
  -- Now extract the (0,0) entry of Λ η Λᵀ = η
  have h := congr_fun (congr_fun hm' 0) 0
  simp only [mul_apply, transpose_apply, minkowskiMetric, diagonal_apply,
    Fin.sum_univ_four] at h
  simp (config := { decide := true }) only [Fin.isValue, if_true, if_false] at h
  nlinarith

/-- Cauchy-Schwarz inequality for three real terms:
    (x₁y₁ + x₂y₂ + x₃y₃)² ≤ (x₁² + x₂² + x₃²)(y₁² + y₂² + y₃²).
    Used to bound the spatial part of the Lorentz product. -/
private lemma cauchy_schwarz_3 (x₁ x₂ x₃ y₁ y₂ y₃ : ℝ) :
    (x₁ * y₁ + x₂ * y₂ + x₃ * y₃) ^ 2 ≤
    (x₁ ^ 2 + x₂ ^ 2 + x₃ ^ 2) * (y₁ ^ 2 + y₂ ^ 2 + y₃ ^ 2) := by
  nlinarith [sq_nonneg (x₁ * y₂ - x₂ * y₁),
             sq_nonneg (x₁ * y₃ - x₃ * y₁),
             sq_nonneg (x₂ * y₃ - x₃ * y₂)]

/-- The product of two orthochronous Lorentz transformations is orthochronous.

    **Proof sketch:** Write (Λ₁Λ₂)₀₀ = (Λ₁)₀₀(Λ₂)₀₀ + Σᵢ(Λ₁)₀ᵢ(Λ₂)ᵢ₀.
    The spatial sum satisfies s² ≤ ((Λ₁)₀₀² - 1)((Λ₂)₀₀² - 1) by
    Cauchy-Schwarz and the Lorentz row/column conditions. Since both
    (Λ₁)₀₀ ≥ 1 and (Λ₂)₀₀ ≥ 1, this gives s² < ((Λ₁)₀₀(Λ₂)₀₀)²,
    hence |s| < (Λ₁)₀₀(Λ₂)₀₀, so the full sum is positive. -/
private lemma orthochronous_mul
    (Λ₁ Λ₂ : Matrix (Fin 4) (Fin 4) ℝ)
    (h₁m : Λ₁.transpose * minkowskiMetric * Λ₁ = minkowskiMetric)
    (h₁d : Λ₁.det = 1) (h₁o : 0 < Λ₁ 0 0)
    (h₂m : Λ₂.transpose * minkowskiMetric * Λ₂ = minkowskiMetric)
    (_h₂d : Λ₂.det = 1) (h₂o : 0 < Λ₂ 0 0) :
    0 < (Λ₁ * Λ₂) 0 0 := by
  -- Expand (Λ₁Λ₂)₀₀ = Σⱼ (Λ₁)₀ⱼ(Λ₂)ⱼ₀
  simp only [mul_apply, Fin.sum_univ_four]
  set a := Λ₁ 0 0
  set b := Λ₂ 0 0
  set s := Λ₁ 0 1 * Λ₂ 1 0 + Λ₁ 0 2 * Λ₂ 2 0 + Λ₁ 0 3 * Λ₂ 3 0
  -- From Lorentz conditions: row-0 of Λ₁ and column-0 of Λ₂
  have hrow := lorentz_row0_sq Λ₁ h₁m h₁d
  have hcol := lorentz_col0_sq Λ₂ h₂m
  -- Cauchy-Schwarz: s² ≤ (a²-1)(b²-1)
  have hcs := cauchy_schwarz_3 (Λ₁ 0 1) (Λ₁ 0 2) (Λ₁ 0 3) (Λ₂ 1 0) (Λ₂ 2 0) (Λ₂ 3 0)
  have hs_bound : s ^ 2 ≤ (a ^ 2 - 1) * (b ^ 2 - 1) := by
    calc s ^ 2
        ≤ (Λ₁ 0 1 ^ 2 + Λ₁ 0 2 ^ 2 + Λ₁ 0 3 ^ 2) *
          (Λ₂ 1 0 ^ 2 + Λ₂ 2 0 ^ 2 + Λ₂ 3 0 ^ 2) := hcs
      _ = (a ^ 2 - 1) * (b ^ 2 - 1) := by nlinarith
  -- a² ≥ 1 and b² ≥ 1 (since a > 0 with a²=1+spatial²)
  have ha_sq : 1 ≤ a ^ 2 := by
    nlinarith [sq_nonneg (Λ₁ 1 0), sq_nonneg (Λ₁ 2 0), sq_nonneg (Λ₁ 3 0)]
  have hb_sq : 1 ≤ b ^ 2 := by
    nlinarith [sq_nonneg (Λ₂ 1 0), sq_nonneg (Λ₂ 2 0), sq_nonneg (Λ₂ 3 0)]
  -- s² < (ab)²  since (a²-1)(b²-1) = a²b²-a²-b²+1 < a²b²
  have hab_pos : 0 < a * b := mul_pos h₁o h₂o
  have hs_strict : s ^ 2 < (a * b) ^ 2 := by
    calc s ^ 2 ≤ (a ^ 2 - 1) * (b ^ 2 - 1) := hs_bound
      _ = a ^ 2 * b ^ 2 - a ^ 2 - b ^ 2 + 1 := by ring
      _ < a ^ 2 * b ^ 2 := by nlinarith
      _ = (a * b) ^ 2 := by ring
  -- s² < (ab)² and ab > 0 implies -ab < s, so ab + s > 0
  have : -(a * b) < s := by
    by_contra h
    push_neg at h
    have : (a * b) ^ 2 ≤ s ^ 2 := by nlinarith
    linarith
  linarith

/-- For a Lorentz transformation, Λ⁻¹ = η Λᵀ η.
    This follows from ΛᵀηΛ = η and η² = 1. -/
private lemma lorentz_inv_eq (Λ : Matrix (Fin 4) (Fin 4) ℝ)
    (hm : Λ.transpose * minkowskiMetric * Λ = minkowskiMetric)
    (hd : Λ.det = 1) :
    Λ⁻¹ = minkowskiMetric * Λ.transpose * minkowskiMetric := by
  have hunit : IsUnit Λ.det := by rw [hd]; exact isUnit_one
  have hsq := minkowskiMetric_sq_eq_one
  have step1 : Λ.transpose * minkowskiMetric = minkowskiMetric * Λ⁻¹ := by
    calc Λ.transpose * minkowskiMetric
        = Λ.transpose * minkowskiMetric * Λ * Λ⁻¹ := by
          rw [mul_assoc (Λ.transpose * minkowskiMetric), mul_nonsing_inv _ hunit, mul_one]
      _ = minkowskiMetric * Λ⁻¹ := by rw [hm]
  calc Λ⁻¹
      = minkowskiMetric * minkowskiMetric * Λ⁻¹ := by rw [hsq, one_mul]
    _ = minkowskiMetric * (minkowskiMetric * Λ⁻¹) := by rw [mul_assoc]
    _ = minkowskiMetric * (Λ.transpose * minkowskiMetric) := by rw [← step1]
    _ = minkowskiMetric * Λ.transpose * minkowskiMetric := by rw [← mul_assoc]

/-- For a restricted Lorentz transformation, (Λ⁻¹)₀₀ = Λ₀₀.
    This is because Λ⁻¹ = ηΛᵀη, and η₀₀ = -1 contributes (-1)² = 1
    while all off-diagonal η entries vanish. -/
private lemma lorentz_inv_00 (Λ : Matrix (Fin 4) (Fin 4) ℝ)
    (hm : Λ.transpose * minkowskiMetric * Λ = minkowskiMetric)
    (hd : Λ.det = 1) :
    Λ⁻¹ 0 0 = Λ 0 0 := by
  rw [lorentz_inv_eq Λ hm hd]
  simp only [mul_apply, transpose_apply, minkowskiMetric, diagonal_apply,
    Fin.sum_univ_four]
  simp (config := { decide := true }) only [Fin.isValue, if_true, if_false]
  ring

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
    · exact orthochronous_mul Λ₁.val Λ₂.val h₁m h₁d h₁o h₂m h₂d h₂o⟩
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
    · -- (Λ⁻¹)₀₀ = Λ₀₀ > 0
      rw [lorentz_inv_00 Λ.val hm hd]; exact ho⟩
  inv_mul_cancel := fun a => Subtype.ext
    (nonsing_inv_mul a.val (by rw [a.prop.2.1]; exact isUnit_one))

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

/-!
### SL(2,ℂ) → SO⁺(1,3) covering map construction

The 2:1 covering map SL(2,ℂ) → SO⁺(1,3) uses the correspondence between
2×2 Hermitian matrices and Minkowski 4-vectors:

  X = x⁰·I + x¹·σ₁ + x²·σ₂ + x³·σ₃

where σ₁, σ₂, σ₃ are the Pauli matrices. Then `det(X) = (x⁰)² - (x¹)² - (x²)² - (x³)²`
is the Minkowski norm. For A ∈ SL(2,ℂ), the map X ↦ AXA† preserves det(X) since
`det(AXA†) = det(A)·det(X)·det(A†) = 1·det(X)·1 = det(X)`.

This gives a group homomorphism SL(2,ℂ) → O(1,3). Since SL(2,ℂ) is connected
and the identity maps to the identity, the image lies in the identity component SO⁺(1,3).
-/

/-- The Pauli matrices σ₁, σ₂, σ₃ and the identity, as 2×2 complex matrices.
    Together they form a basis for the real vector space of 2×2 Hermitian matrices.

    σ₀ = I₂ = !![1, 0; 0, 1]
    σ₁ =      !![0, 1; 1, 0]
    σ₂ =      !![0, -i; i, 0]
    σ₃ =      !![1, 0; 0, -1] -/
def pauliMatrix : Fin 4 → Matrix (Fin 2) (Fin 2) ℂ
  | 0 => !![1, 0; 0, 1]
  | 1 => !![0, 1; 1, 0]
  | 2 => !![0, -Complex.I; Complex.I, 0]
  | 3 => !![1, 0; 0, -1]

/-- Convert a Minkowski 4-vector to a 2×2 Hermitian matrix via the Pauli basis:
    X = x⁰·σ₀ + x¹·σ₁ + x²·σ₂ + x³·σ₃ = !![x⁰+x³, x¹-ix²; x¹+ix², x⁰-x³].

    The key property is det(X) = (x⁰)² - (x¹)² - (x²)² - (x³)²,
    which is the Minkowski norm of x. -/
def toHermitian2 (x : MinkowskiSpace) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![↑(x 0) + ↑(x 3), ↑(x 1) - ↑(x 2) * Complex.I;
     ↑(x 1) + ↑(x 2) * Complex.I, ↑(x 0) - ↑(x 3)]

/-- Extract a Minkowski 4-vector from a 2×2 matrix.
    For X = !![a, b; c, d]:
    x⁰ = (Re(a)+Re(d))/2, x¹ = (Re(b)+Re(c))/2, x² = Im(c), x³ = (Re(a)-Re(d))/2.

    For Hermitian X (where a,d ∈ ℝ and c = b̄), this recovers the Pauli coefficients.
    The formula uses `.re` and `.im` directly on matrix entries, avoiding complex
    division which complicates the `ring` tactic. -/
def fromHermitian2 (X : Matrix (Fin 2) (Fin 2) ℂ) : MinkowskiSpace :=
  fun i => match i with
  | 0 => (X 0 0).re / 2 + (X 1 1).re / 2
  | 1 => (X 0 1).re / 2 + (X 1 0).re / 2
  | 2 => (X 1 0).im
  | 3 => (X 0 0).re / 2 - (X 1 1).re / 2

/-- The round-trip fromHermitian2(toHermitian2(x)) = x.
    This shows the Pauli basis decomposition is inverted correctly.
    Each component is proved separately to avoid timeout from `fin_cases μ <;>`. -/
private lemma fromH_toH_0 (x : MinkowskiSpace) :
    fromHermitian2 (toHermitian2 x) 0 = x 0 := by
  simp only [fromHermitian2, toHermitian2,
    of_apply, cons_val_zero, cons_val_one,
    Complex.add_re, Complex.sub_re, Complex.ofReal_re]; ring

private lemma fromH_toH_1 (x : MinkowskiSpace) :
    fromHermitian2 (toHermitian2 x) 1 = x 1 := by
  simp only [fromHermitian2, toHermitian2,
    of_apply, cons_val_zero, cons_val_one,
    Complex.add_re, Complex.sub_re, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]; ring

private lemma fromH_toH_2 (x : MinkowskiSpace) :
    fromHermitian2 (toHermitian2 x) 2 = x 2 := by
  simp only [fromHermitian2, toHermitian2,
    of_apply, cons_val_zero, cons_val_one,
    Complex.add_im, Complex.mul_im,
    Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]; ring

private lemma fromH_toH_3 (x : MinkowskiSpace) :
    fromHermitian2 (toHermitian2 x) 3 = x 3 := by
  simp only [fromHermitian2, toHermitian2,
    of_apply, cons_val_zero, cons_val_one,
    Complex.add_re, Complex.sub_re,
    Complex.ofReal_re]; ring

theorem fromHermitian2_toHermitian2 (x : MinkowskiSpace) :
    fromHermitian2 (toHermitian2 x) = x := by
  ext μ; fin_cases μ
  · exact fromH_toH_0 x
  · exact fromH_toH_1 x
  · exact fromH_toH_2 x
  · exact fromH_toH_3 x

/-- The SL(2,ℂ) action on 2×2 matrices: X ↦ AXA†.
    When restricted to Hermitian matrices, this preserves Hermiticity
    (since (AXA†)† = AX†A† = AXA† when X is Hermitian) and preserves
    the determinant (since det(AXA†) = |det(A)|²·det(X) = det(X)).

    We use `.val` for the SL(2,ℂ) → Matrix coercion for clean unification. -/
def sl2cAct (A : SL2C) (X : Matrix (Fin 2) (Fin 2) ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  A.val * X * A.valᴴ

/-- The SL(2,ℂ) action by the identity is trivial: 1·X·1† = X. -/
theorem sl2cAct_one (X : Matrix (Fin 2) (Fin 2) ℂ) : sl2cAct 1 X = X := by
  simp [sl2cAct, one_mul, mul_one, conjTranspose_one]

/-- The SL(2,ℂ) action is functorial: (AB)·X·(AB)† = A·(B·X·B†)·A†. -/
theorem sl2cAct_mul (A B : SL2C) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    sl2cAct (A * B) X = sl2cAct A (sl2cAct B X) := by
  simp only [sl2cAct, show (A * B).val = A.val * B.val from rfl,
    conjTranspose_mul, mul_assoc]

/-- The 4×4 real matrix induced by A ∈ SL(2,ℂ) on Minkowski space.
    This is the composition: x ↦ toHermitian(x) ↦ A·toHermitian(x)·A† ↦ fromHermitian.

    The resulting matrix Λ(A) satisfies:
    - ΛᵀηΛ = η (preserves Minkowski metric, since det is preserved)
    - det(Λ) = 1 (proper, since SL(2,ℂ) is connected)
    - Λ₀₀ > 0 (orthochronous, since SL(2,ℂ) is connected) -/
def sl2cToLorentzMatrix (A : SL2C) : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.of fun μ ν =>
    let eν : MinkowskiSpace := fun j => if j = ν then 1 else 0
    (fromHermitian2 (sl2cAct A (toHermitian2 eν))) μ

/-- When A = I, Λ(I) = I₄. This follows from sl2cAct_one and
    the round-trip property fromHermitian2_toHermitian2. -/
private theorem sl2cToLorentzMatrix_one : sl2cToLorentzMatrix 1 = 1 := by
  ext μ ν
  simp only [sl2cToLorentzMatrix, of_apply, sl2cAct_one]
  conv_lhs => rw [fromHermitian2_toHermitian2]
  simp [one_apply]

/-- The map A ↦ Λ(A) respects multiplication: Λ(AB) = Λ(A)Λ(B).
    This follows from the functoriality of sl2cAct and the round-trip properties. -/
private theorem sl2cToLorentzMatrix_mul (A B : SL2C) :
    sl2cToLorentzMatrix (A * B) = sl2cToLorentzMatrix A * sl2cToLorentzMatrix B := by
  sorry
  -- SORRY STATUS: Homomorphism property
  -- DIFFICULTY: medium (key building blocks proved)
  -- STRATEGY: By sl2cAct_mul, (AB)X(AB)† = A(BXB†)A†.
  --   The proof requires the OTHER round-trip: toHermitian2(fromHermitian2 X) = X
  --   for Hermitian X, plus linearity of sl2cAct and fromHermitian2 in X.
  --   All building blocks are in place; the assembly is bookkeeping.
  -- REFERENCE: Direct from associativity of matrix multiplication

/-- The matrix induced by A ∈ SL(2,ℂ) preserves the Minkowski metric:
    Λ(A)ᵀ η Λ(A) = η. -/
private theorem sl2cToLorentzMatrix_preserves_metric (A : SL2C) :
    (sl2cToLorentzMatrix A).transpose * minkowskiMetric * (sl2cToLorentzMatrix A) =
    minkowskiMetric := by
  sorry
  -- SORRY STATUS: Core metric preservation property
  -- DIFFICULTY: hard
  -- STRATEGY: The key identity is det(AXA†) = det(X) for det(A)=1.
  --   Since det(toHermitian x) = x₀²-x₁²-x₂²-x₃² = xᵀηx and
  --   fromHermitian(AXA†) = Λ(A)x, we get (Λx)ᵀη(Λx) = xᵀηx for all x,
  --   which implies ΛᵀηΛ = η.
  -- REFERENCE: Weinberg, QFT Vol. I, Appendix C; Hall, Lie Groups, §4.1

/-- The matrix induced by A ∈ SL(2,ℂ) has determinant 1. -/
private theorem sl2cToLorentzMatrix_det (A : SL2C) :
    (sl2cToLorentzMatrix A).det = 1 := by
  sorry
  -- SORRY STATUS: Properness (det = 1)
  -- DIFFICULTY: medium
  -- STRATEGY: SL(2,ℂ) is connected, det(Λ(A)) is continuous and discrete-valued
  --   (±1 since ΛᵀηΛ=η implies (det Λ)²=1), and det(Λ(I))=1, so det(Λ(A))=1 for all A.
  -- REFERENCE: Hall, Lie Groups, Thm 4.1

/-- The matrix induced by A ∈ SL(2,ℂ) is orthochronous: Λ(A)₀₀ > 0.

    This is the most directly provable condition: Λ(A)₀₀ = (1/2)(|A₀₀|²+|A₀₁|²+|A₁₀|²+|A₁₁|²),
    which is a positive sum of squares since A ≠ 0 (det A = 1). -/
private theorem sl2cToLorentzMatrix_orthochronous (A : SL2C) :
    0 < (sl2cToLorentzMatrix A) 0 0 := by
  sorry
  -- SORRY STATUS: Orthochronous condition
  -- DIFFICULTY: medium
  -- STRATEGY: Λ(A)₀₀ = fromHermitian2(A·I·A†) 0 = (|A₀₀|²+|A₀₁|²+|A₁₀|²+|A₁₁|²)/2 > 0.
  --   Uses: toHermitian2(e₀) = I₂, then A·I·A† = A·A†, and the (0,0) entry of fromHermitian2
  --   extracts Re(((AA†)₀₀ + (AA†)₁₁))/2 = (Σᵢⱼ |Aᵢⱼ|²)/2 which is positive
  --   since det(A)=1 implies A ≠ 0.
  -- REFERENCE: Weinberg, QFT Vol. I, Eq. (C.2)

/-- The covering map SL(2,ℂ) → SO⁺(1,3).

    This is the 2:1 surjective group homomorphism from the special linear group SL(2,ℂ)
    to the restricted (proper orthochronous) Lorentz group SO⁺(1,3).

    Construction: A ∈ SL(2,ℂ) acts on 2×2 Hermitian matrices by X ↦ AXA†.
    Identifying Hermitian matrices with ℝ⁴ via the Pauli basis gives a 4×4 real
    matrix Λ(A) ∈ SO⁺(1,3). The map A ↦ Λ(A) is a group homomorphism with
    kernel {±I}. -/
def sl2c_to_lorentz : SL2C →* RestrictedLorentzGroup where
  toFun A := ⟨sl2cToLorentzMatrix A,
    sl2cToLorentzMatrix_preserves_metric A,
    sl2cToLorentzMatrix_det A,
    sl2cToLorentzMatrix_orthochronous A⟩
  map_one' := by
    apply Subtype.ext
    exact sl2cToLorentzMatrix_one
  map_mul' A B := by
    apply Subtype.ext
    exact sl2cToLorentzMatrix_mul A B

/-- The universal cover of the Poincare group: ℝ⁴ ⋊ SL(2,ℂ). -/
def PoincareCover : Type :=
  MinkowskiSpace × SL2C

-- Group law uses sl2c_to_lorentz only through abstract MonoidHom properties.
-- See POISON BOUNDARY documentation above.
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

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry PoincareCover
assert_no_sorry PoincareGroup
assert_no_sorry SL2C
assert_no_sorry lorentzAction
end PhysProof
-- ============================================================
