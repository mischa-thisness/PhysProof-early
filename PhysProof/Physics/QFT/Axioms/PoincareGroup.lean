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

/- NARRATIVE
The Poincare group ISO(1,3) is the 10-dimensional symmetry group of Minkowski
spacetime, consisting of translations (4 parameters) and Lorentz transformations
(6 parameters: 3 boosts + 3 rotations). Through Wigner's classification (1939),
every elementary particle corresponds to an irreducible unitary representation of
this group, labeled by mass m >= 0 and spin s. The Wightman axioms require a
strongly continuous unitary representation U(a, Lambda) on the Hilbert space,
with the spectral condition (positive energy) stated via the translation generators.
The universal cover uses SL(2,C) rather than SO+(1,3) because half-integer spin
representations require the double cover, connecting to the spin-statistics theorem.
-/

/- PLAIN
This file builds the complete rulebook of rigid motions of spacetime — every way to slide it (translations) and tilt or turn it (Lorentz transformations) without distorting any measuring frame — and proves these moves combine into one consistent group, where order matters like socks before shoes. It also constructs the **double cover** SL(2,C): a finer set of controls that wraps twice around the visible moves, so you must turn it all the way around twice to return to the start. A closing section lays a smooth, continuous path showing that a full spacetime flip can be reached without any jump once the controls are allowed complex settings.
confidence: 70
breaks: The preserved quantity is the indefinite Minkowski metric, not ordinary length, and the file builds the cover map plus one continuous path to minus-I but does not prove the 720-degree spinor topology or construct any actual unitary representation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><circle cx="40" cy="40" r="22" stroke="var(--amber)"/><circle cx="40" cy="40" r="12.5" stroke="var(--text2)"/><polyline points="59,41 62,44 65,41" stroke="var(--amber)"/><line x1="26" y1="30" x2="32" y2="34" stroke="var(--amber)"/><polygon points="46.1,42.2 37.8,46.1 33.9,37.8 42.2,33.9" stroke="var(--green)"/><line x1="38" y1="42" x2="28" y2="52" stroke="var(--green)"/><polyline points="31.5,51.5 28,52 30,55" stroke="var(--green)"/><path d="M40 27.5 C58 31, 58 49, 40 52.5" stroke="var(--green)" stroke-width="2.4"/><circle cx="40" cy="27.5" r="2.4" fill="var(--green)" stroke="var(--green)"/><circle cx="40" cy="52.5" r="2.4" stroke="var(--text2)"/></svg>
-/

/- REFERENCES
PAPER: [Weinberg, The Quantum Theory of Fields, Vol 1](https://doi.org/10.1017/CBO9781139644167)
  url: https://doi.org/10.1017/CBO9781139644167
  doi: 10.1017/CBO9781139644167

PAPER: Direct from associativity of matrix multiplication
  url: https://doi.org/10.1080/07468342.2022.1990648
  doi: 10.1080/07468342.2022.1990648

PAPER: Weinberg, QFT Vol. I, Appendix C; Hall, Lie Groups, §4.1
  url: https://doi.org/10.1007/978-0-387-21554-9_1
  doi: 10.1007/978-0-387-21554-9_1

PAPER: Hall, Lie Groups, Thm 4.1
  url: https://doi.org/10.1007/978-0-387-21554-9_1
  doi: 10.1007/978-0-387-21554-9_1
  arxiv: 1303.0936v1
  abstract: Assume that a finite almost simple group with simple socle isomorphic to an exceptional group of Lie type possesses a solvable Hall subgroup. Then there exist four conjugates of the subgroup such that their intersection is trivial.
  open_access: https://arxiv.org/pdf/1303.0936v1

PAPER: Weinberg, QFT Vol. I, Eq. (C.2)
  url: https://doi.org/10.1023/a:1005025424031
  doi: 10.1023/a:1005025424031
  cited_by: 7

PAPER: [Weinberg Vol. I, Appendix C](https://doi.org/10.1017/CBO9781139644167)
  url: https://doi.org/10.1017/CBO9781139644167
  doi: 10.1017/CBO9781139644167
-/

import PhysProof.Foundations.Convention
import Mathlib.GroupTheory.SemidirectProduct
import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.LinearAlgebra.Matrix.SpecialLinearGroup
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open Matrix

/-- Negation in SL(2,ℂ) requires knowing that Fin 2 has even cardinality. -/
instance : Fact (Even (Fintype.card (Fin 2))) := ⟨⟨1, by simp [Fintype.card_fin]⟩⟩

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

/-- The product of two orthochronous Lorentz transformations is orthochronous. -/
private lemma orthochronous_mul
    (Λ₁ Λ₂ : Matrix (Fin 4) (Fin 4) ℝ)
    (h₁m : Λ₁.transpose * minkowskiMetric * Λ₁ = minkowskiMetric)
    (h₁d : Λ₁.det = 1) (h₁o : 0 < Λ₁ 0 0)
    (h₂m : Λ₂.transpose * minkowskiMetric * Λ₂ = minkowskiMetric)
    (_h₂d : Λ₂.det = 1) (h₂o : 0 < Λ₂ 0 0) :
    0 < (Λ₁ * Λ₂) 0 0 := by
  simp only [mul_apply, Fin.sum_univ_four]
  set a := Λ₁ 0 0
  set b := Λ₂ 0 0
  set s := Λ₁ 0 1 * Λ₂ 1 0 + Λ₁ 0 2 * Λ₂ 2 0 + Λ₁ 0 3 * Λ₂ 3 0
  have hrow := lorentz_row0_sq Λ₁ h₁m h₁d
  have hcol := lorentz_col0_sq Λ₂ h₂m
  have hcs := cauchy_schwarz_3 (Λ₁ 0 1) (Λ₁ 0 2) (Λ₁ 0 3) (Λ₂ 1 0) (Λ₂ 2 0) (Λ₂ 3 0)
  have hs_bound : s ^ 2 ≤ (a ^ 2 - 1) * (b ^ 2 - 1) := by
    calc s ^ 2
        ≤ (Λ₁ 0 1 ^ 2 + Λ₁ 0 2 ^ 2 + Λ₁ 0 3 ^ 2) *
          (Λ₂ 1 0 ^ 2 + Λ₂ 2 0 ^ 2 + Λ₂ 3 0 ^ 2) := hcs
      _ = (a ^ 2 - 1) * (b ^ 2 - 1) := by nlinarith
  have ha_sq : 1 ≤ a ^ 2 := by
    nlinarith [sq_nonneg (Λ₁ 1 0), sq_nonneg (Λ₁ 2 0), sq_nonneg (Λ₁ 3 0)]
  have hb_sq : 1 ≤ b ^ 2 := by
    nlinarith [sq_nonneg (Λ₂ 1 0), sq_nonneg (Λ₂ 2 0), sq_nonneg (Λ₂ 3 0)]
  have hab_pos : 0 < a * b := mul_pos h₁o h₂o
  have hs_strict : s ^ 2 < (a * b) ^ 2 := by
    calc s ^ 2 ≤ (a ^ 2 - 1) * (b ^ 2 - 1) := hs_bound
      _ = a ^ 2 * b ^ 2 - a ^ 2 - b ^ 2 + 1 := by ring
      _ < a ^ 2 * b ^ 2 := by nlinarith
      _ = (a * b) ^ 2 := by ring
  have : -(a * b) < s := by
    by_contra h
    push_neg at h
    have : (a * b) ^ 2 ≤ s ^ 2 := by nlinarith
    linarith
  linarith

/-- For a Lorentz transformation, Λ⁻¹ = η Λᵀ η. -/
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

/-- For a restricted Lorentz transformation, (Λ⁻¹)₀₀ = Λ₀₀. -/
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

/-- The Pauli matrices σ₁, σ₂, σ₃ and the identity, as 2×2 complex matrices. -/
def pauliMatrix : Fin 4 → Matrix (Fin 2) (Fin 2) ℂ
  | 0 => !![1, 0; 0, 1]
  | 1 => !![0, 1; 1, 0]
  | 2 => !![0, -Complex.I; Complex.I, 0]
  | 3 => !![1, 0; 0, -1]

/-- Convert a Minkowski 4-vector to a 2×2 Hermitian matrix via the Pauli basis. -/
def toHermitian2 (x : MinkowskiSpace) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![↑(x 0) + ↑(x 3), ↑(x 1) - ↑(x 2) * Complex.I;
     ↑(x 1) + ↑(x 2) * Complex.I, ↑(x 0) - ↑(x 3)]

/-- Extract a Minkowski 4-vector from a 2×2 matrix. -/
def fromHermitian2 (X : Matrix (Fin 2) (Fin 2) ℂ) : MinkowskiSpace :=
  fun i => match i with
  | 0 => (X 0 0).re / 2 + (X 1 1).re / 2
  | 1 => (X 0 1).re / 2 + (X 1 0).re / 2
  | 2 => (X 1 0).im
  | 3 => (X 0 0).re / 2 - (X 1 1).re / 2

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

/-- The SL(2,ℂ) action on 2×2 matrices: X ↦ AXA†. -/
def sl2cAct (A : SL2C) (X : Matrix (Fin 2) (Fin 2) ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  A.val * X * A.valᴴ

theorem sl2cAct_one (X : Matrix (Fin 2) (Fin 2) ℂ) : sl2cAct 1 X = X := by
  simp [sl2cAct, one_mul, mul_one, conjTranspose_one]

theorem sl2cAct_mul (A B : SL2C) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    sl2cAct (A * B) X = sl2cAct A (sl2cAct B X) := by
  simp only [sl2cAct, show (A * B).val = A.val * B.val from rfl,
    conjTranspose_mul, mul_assoc]

/-- The 4×4 real matrix induced by A ∈ SL(2,ℂ) on Minkowski space. -/
def sl2cToLorentzMatrix (A : SL2C) : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.of fun μ ν =>
    let eν : MinkowskiSpace := fun j => if j = ν then 1 else 0
    (fromHermitian2 (sl2cAct A (toHermitian2 eν))) μ

private theorem sl2cToLorentzMatrix_one : sl2cToLorentzMatrix 1 = 1 := by
  ext μ ν
  simp only [sl2cToLorentzMatrix, of_apply, sl2cAct_one]
  conv_lhs => rw [fromHermitian2_toHermitian2]
  simp [one_apply]

-- Linearity lemmas for the covering map proof

private lemma toHermitian2_add (x y : MinkowskiSpace) :
    toHermitian2 (x + y) = toHermitian2 x + toHermitian2 y := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [toHermitian2, of_apply, Complex.ofReal_add, add_mul, mul_add] <;> ring

private lemma toHermitian2_smul (c : ℝ) (x : MinkowskiSpace) :
    toHermitian2 (c • x) = (c : ℂ) • toHermitian2 x := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [toHermitian2, of_apply, Pi.smul_apply, smul_eq_mul,
      Complex.ofReal_mul, Complex.real_smul] <;> ring

private lemma fromHermitian2_add (X Y : Matrix (Fin 2) (Fin 2) ℂ) :
    fromHermitian2 (X + Y) = fromHermitian2 X + fromHermitian2 Y := by
  ext i; fin_cases i <;>
    simp [fromHermitian2, Pi.add_apply, Complex.add_re, Complex.add_im] <;> ring

private lemma fromHermitian2_smul (c : ℝ) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    fromHermitian2 ((c : ℂ) • X) = c • fromHermitian2 X := by
  ext i; fin_cases i <;>
    simp [fromHermitian2, Pi.smul_apply, smul_eq_mul, Matrix.smul_apply,
      Complex.smul_re, Complex.smul_im, Complex.real_smul,
      Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im] <;> ring

private lemma sl2cAct_add (A : SL2C) (X Y : Matrix (Fin 2) (Fin 2) ℂ) :
    sl2cAct A (X + Y) = sl2cAct A X + sl2cAct A Y := by
  simp [sl2cAct, mul_add, add_mul]

private lemma sl2cAct_smul (A : SL2C) (c : ℂ) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    sl2cAct A (c • X) = c • sl2cAct A X := by
  simp only [sl2cAct, Matrix.mul_smul, smul_mul_assoc]

private def basisVec4 (ν : Fin 4) : MinkowskiSpace :=
  fun j => if j = ν then 1 else 0

/-- The other round-trip: `toHermitian2(fromHermitian2(X)) = X` when X is Hermitian. -/
private lemma toHermitian2_fromHermitian2 (X : Matrix (Fin 2) (Fin 2) ℂ)
    (hH : Xᴴ = X) : toHermitian2 (fromHermitian2 X) = X := by
  have h00 : (X 0 0).im = 0 := by
    have := congr_fun (congr_fun hH 0) 0
    simp [conjTranspose_apply, Complex.ext_iff] at this
    linarith
  have h11 : (X 1 1).im = 0 := by
    have := congr_fun (congr_fun hH 1) 1
    simp [conjTranspose_apply, Complex.ext_iff] at this
    linarith
  have h10_re : (X 1 0).re = (X 0 1).re := by
    have := congr_fun (congr_fun hH 0) 1
    simp [conjTranspose_apply, Complex.ext_iff] at this
    linarith [this.1]
  have h10_im : (X 1 0).im = -(X 0 1).im := by
    have := congr_fun (congr_fun hH 0) 1
    simp [conjTranspose_apply, Complex.ext_iff] at this
    linarith
  ext i j; fin_cases i <;> fin_cases j <;>
    simp only [toHermitian2, fromHermitian2, of_apply, cons_val_zero, cons_val_one, head_cons,
      head_fin_const, Fin.isValue] <;>
    apply Complex.ext <;>
    simp [Complex.add_re, Complex.sub_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      Complex.I_re, Complex.I_im, Complex.add_im, Complex.sub_im, Complex.mul_im,
      h00, h11, h10_re, h10_im] <;>
    ring

private lemma sl2cAct_hermitian (A : SL2C) (X : Matrix (Fin 2) (Fin 2) ℂ)
    (hH : Xᴴ = X) : (sl2cAct A X)ᴴ = sl2cAct A X := by
  simp only [sl2cAct, conjTranspose_mul, conjTranspose_conjTranspose,
    ← mul_assoc, hH]

private lemma toHermitian2_hermitian (x : MinkowskiSpace) :
    (toHermitian2 x)ᴴ = toHermitian2 x := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp only [toHermitian2, conjTranspose_apply, of_apply, cons_val_one, head_cons,
      head_fin_const, Fin.isValue, starRingEnd_apply] <;>
    (try rfl) <;>
    apply Complex.ext <;>
    simp [Complex.conj_re, Complex.conj_im, Complex.add_re, Complex.sub_re,
      Complex.add_im, Complex.sub_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im] <;>
    ring

/-- Applying `sl2cToLorentzMatrix A` to a vector equals the composition. -/
private lemma sl2cToLorentzMatrix_mulVec (A : SL2C) (x : MinkowskiSpace) :
    (sl2cToLorentzMatrix A).mulVec x = fromHermitian2 (sl2cAct A (toHermitian2 x)) := by
  ext μ
  simp only [mulVec, dotProduct, sl2cToLorentzMatrix, of_apply, Fin.sum_univ_four]
  have hx : x = fun j => x 0 • basisVec4 0 j + x 1 • basisVec4 1 j +
    x 2 • basisVec4 2 j + x 3 • basisVec4 3 j := by
    ext j; simp only [basisVec4, Pi.smul_apply, smul_eq_mul, Pi.add_apply]
    fin_cases j <;> simp (config := { decide := true }) <;> ring
  conv_rhs => rw [hx]
  change _ = (fromHermitian2 (sl2cAct A (toHermitian2
    (x 0 • basisVec4 0 + x 1 • basisVec4 1 +
     x 2 • basisVec4 2 + x 3 • basisVec4 3)))) μ
  rw [toHermitian2_add, toHermitian2_add, toHermitian2_add,
      toHermitian2_smul, toHermitian2_smul, toHermitian2_smul, toHermitian2_smul,
      sl2cAct_add, sl2cAct_add, sl2cAct_add,
      sl2cAct_smul, sl2cAct_smul, sl2cAct_smul, sl2cAct_smul,
      fromHermitian2_add, fromHermitian2_add, fromHermitian2_add,
      fromHermitian2_smul, fromHermitian2_smul, fromHermitian2_smul, fromHermitian2_smul]
  -- Both sides have the same terms with commutativity differences
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  unfold basisVec4
  ring

private theorem sl2cToLorentzMatrix_mul (A B : SL2C) :
    sl2cToLorentzMatrix (A * B) = sl2cToLorentzMatrix A * sl2cToLorentzMatrix B := by
  have hmv : ∀ x, (sl2cToLorentzMatrix (A * B)).mulVec x =
      ((sl2cToLorentzMatrix A) * (sl2cToLorentzMatrix B)).mulVec x := by
    intro x
    rw [sl2cToLorentzMatrix_mulVec, ← mulVec_mulVec,
        sl2cToLorentzMatrix_mulVec B x, sl2cToLorentzMatrix_mulVec A, sl2cAct_mul]
    rw [toHermitian2_fromHermitian2 _ (sl2cAct_hermitian B _ (toHermitian2_hermitian x))]
  ext μ ν
  have hlhs := congr_fun (hmv (basisVec4 ν)) μ
  simp only [mulVec, dotProduct, Fin.sum_univ_four, mul_apply] at hlhs
  simp only [basisVec4] at hlhs
  simp only [mul_apply, Fin.sum_univ_four]
  fin_cases ν <;>
    simp (config := { decide := true }) only [ite_true, ite_false, mul_one, mul_zero,
      add_zero, zero_add, Fin.isValue, basisVec4] at hlhs <;>
    exact hlhs

/-- The determinant of the Hermitian matrix encoding equals the Minkowski norm. -/
private lemma det_toHermitian2 (x : MinkowskiSpace) :
    (toHermitian2 x).det = ↑(x 0 ^ 2 - x 1 ^ 2 - x 2 ^ 2 - x 3 ^ 2) := by
  simp only [toHermitian2, det_fin_two, of_apply, cons_val_zero, cons_val_one, Fin.isValue]
  push_cast; ring_nf; simp only [Complex.I_sq]; ring

/-- The SL(2,ℂ) action preserves the determinant: det(AXA†) = det(X). -/
private lemma det_sl2cAct (A : SL2C) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    (sl2cAct A X).det = X.det := by
  simp only [sl2cAct]
  rw [det_mul, det_mul, det_conjTranspose]
  have hdet : A.val.det = 1 := A.prop
  simp [hdet]

/-- The Minkowski quadratic form of x as a matrix product. -/
private lemma minkowski_quadratic (x : MinkowskiSpace) :
    dotProduct x (minkowskiMetric.mulVec x) = -(x 0 ^ 2) + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2 := by
  simp only [dotProduct, mulVec, dotProduct, minkowskiMetric, diagonal_apply,
    Fin.sum_univ_four]
  simp (config := { decide := true }) only [Fin.isValue, if_true, if_false]
  ring

/-- The Minkowski quadratic form is preserved by the Lorentz matrix. -/
private lemma sl2c_preserves_quadratic (A : SL2C) (x : MinkowskiSpace) :
    dotProduct ((sl2cToLorentzMatrix A).mulVec x)
      (minkowskiMetric.mulVec ((sl2cToLorentzMatrix A).mulVec x)) =
    dotProduct x (minkowskiMetric.mulVec x) := by
  set Λ := sl2cToLorentzMatrix A
  have hmv : Λ.mulVec x = fromHermitian2 (sl2cAct A (toHermitian2 x)) :=
    sl2cToLorentzMatrix_mulVec A x
  have hH : (sl2cAct A (toHermitian2 x))ᴴ = sl2cAct A (toHermitian2 x) :=
    sl2cAct_hermitian A _ (toHermitian2_hermitian x)
  have hrt : toHermitian2 (fromHermitian2 (sl2cAct A (toHermitian2 x))) =
    sl2cAct A (toHermitian2 x) := toHermitian2_fromHermitian2 _ hH
  rw [minkowski_quadratic, minkowski_quadratic]
  -- det(toHermitian2(Λx)) = (Λx)₀² - (Λx)₁² - (Λx)₂² - (Λx)₃²
  have h1 := det_toHermitian2 (Λ.mulVec x)
  -- det(toHermitian2 x) = x₀² - x₁² - x₂² - x₃²
  have h2 := det_toHermitian2 x
  -- det(toHermitian2(Λx)) = det(AXA†) = det(X) = det(toHermitian2 x)
  -- via: toH(Λx) = toH(fromH(sl2cAct A (toH x))) = sl2cAct A (toH x)
  have h3 : (toHermitian2 (Λ.mulVec x)).det = (toHermitian2 x).det := by
    rw [hmv, hrt]; exact det_sl2cAct A _
  rw [h1, h2] at h3
  have h4 := Complex.ofReal_injective h3
  linarith

/-- Polarization: if a symmetric real matrix M satisfies x^T M x = 0 for all x, then M = 0.
    Uses the standard trick with basis vectors e_i and e_i + e_j. -/
private lemma symmetric_quadratic_zero_imp_zero (M : Matrix (Fin 4) (Fin 4) ℝ)
    (hS : M.transpose = M)
    (hQ : ∀ x : Fin 4 → ℝ, dotProduct x (M.mulVec x) = 0) : M = 0 := by
  ext i j
  by_cases hij : i = j
  · subst hij
    have := hQ (fun k => if k = i then 1 else 0)
    simp only [mulVec, dotProduct, Fin.sum_univ_four, mul_apply] at this
    fin_cases i <;> simp_all (config := { decide := true })
  · have hii := hQ (fun k => if k = i then 1 else 0)
    have hjj := hQ (fun k => if k = j then 1 else 0)
    have hij_sum := hQ (fun k => if k = i then 1 else if k = j then 1 else 0)
    have hMsym : M i j = M j i := by
      have := congr_fun (congr_fun hS i) j
      simp [transpose_apply] at this; exact this.symm
    simp only [mulVec, dotProduct, Fin.sum_univ_four, mul_apply] at hii hjj hij_sum
    fin_cases i <;> fin_cases j <;> simp_all (config := { decide := true }) <;> nlinarith

private theorem sl2cToLorentzMatrix_preserves_metric (A : SL2C) :
    (sl2cToLorentzMatrix A).transpose * minkowskiMetric * (sl2cToLorentzMatrix A) =
    minkowskiMetric := by
  set Λ := sl2cToLorentzMatrix A
  set M := Λ.transpose * minkowskiMetric * Λ - minkowskiMetric with hM_def
  suffices hM : M = 0 by exact sub_eq_zero.mp hM
  apply symmetric_quadratic_zero_imp_zero
  · -- M is symmetric
    ext i j
    have hη := minkowskiMetric_symm
    simp only [hM_def, transpose_apply, sub_apply, mul_apply, Fin.sum_univ_four]
    fin_cases i <;> fin_cases j <;> simp_all (config := { decide := true }) <;> ring
  · -- x^T M x = 0 for all x
    intro x
    simp only [hM_def, sub_mulVec, dotProduct_sub]
    -- x^T(Λ^T η Λ)x = (Λx)^T η (Λx)
    -- First: (Λ^T η Λ) *ᵥ x = Λ^T *ᵥ (η *ᵥ (Λ *ᵥ x))
    have step1 : (Λ.transpose * minkowskiMetric * Λ).mulVec x =
        Λ.transpose.mulVec (minkowskiMetric.mulVec (Λ.mulVec x)) := by
      simp only [mulVec_mulVec, mul_assoc]
    rw [step1]
    -- x^T * (Λ^T *ᵥ y) = (Λ *ᵥ x)^T * y, i.e., x ⬝ (Λ^T *ᵥ y) = (Λ *ᵥ x) ⬝ y
    set y := minkowskiMetric.mulVec (Λ.mulVec x)
    have step2 : dotProduct x (Λ.transpose.mulVec y) =
        dotProduct (Λ.mulVec x) y := by
      rw [dotProduct_mulVec x Λ.transpose y, vecMul_transpose]
    rw [step2]
    linarith [sl2c_preserves_quadratic A x]

/-- det(Λ(A))² = 1 for all A ∈ SL(2,ℂ), from the metric preservation identity. -/
private lemma sl2cToLorentzMatrix_det_sq (A : SL2C) :
    (sl2cToLorentzMatrix A).det ^ 2 = 1 := by
  have h1 := congr_arg Matrix.det (sl2cToLorentzMatrix_preserves_metric A)
  simp only [det_mul, det_transpose] at h1
  have heta : minkowskiMetric.det = -1 := by
    simp only [minkowskiMetric, det_diagonal, Fin.prod_univ_four]
    simp (config := { decide := true }) only [Fin.isValue, if_true, if_false]
    norm_num
  rw [heta] at h1; nlinarith

/-- The SL(2,ℂ) action is invariant under negation: Λ(-A) = Λ(A).
    This follows from (-A)X(-A)† = (-1)²·AXA† = AXA†. -/
private lemma sl2cToLorentzMatrix_neg (A : SL2C) :
    sl2cToLorentzMatrix (-A) = sl2cToLorentzMatrix A := by
  ext μ ν
  simp only [sl2cToLorentzMatrix, of_apply]
  congr 1
  simp only [sl2cAct]
  show (-A).val * _ * (-A).valᴴ = A.val * _ * A.valᴴ
  simp only [SpecialLinearGroup.coe_neg,
    Matrix.neg_mul, Matrix.mul_neg, conjTranspose_neg]
  exact neg_neg _

/-- Cayley-Hamilton for 2×2 SL(2,ℂ) matrices: A² = tr(A)·A - I. -/
private lemma sl2c_cayley_hamilton (A : SL2C) :
    A.val * A.val = (A.val 0 0 + A.val 1 1) • A.val - 1 := by
  have hdet : A.val 0 0 * A.val 1 1 - A.val 0 1 * A.val 1 0 = 1 := by
    have := A.prop; rw [det_fin_two] at this; exact this
  ext i j
  simp only [mul_apply, Fin.sum_univ_two, smul_apply, smul_eq_mul, sub_apply, one_apply]
  fin_cases i <;> fin_cases j <;> simp (config := { decide := true })
  · linear_combination -hdet
  · ring
  · ring
  · linear_combination -hdet

/-- Cayley-Hamilton square root: For A ∈ SL(2,ℂ) with tr(A) + 2 ≠ 0,
    there exists B ∈ SL(2,ℂ) with B * B = A.
    Construction: B = (A + I) / √(tr(A) + 2), using Cayley-Hamilton A² = tr(A)·A - I. -/
private lemma sl2c_has_sqrt_of_trace (A : SL2C)
    (htr : A.val 0 0 + A.val 1 1 + 2 ≠ 0) :
    ∃ B : SL2C, B * B = A := by
  obtain ⟨s, hs⟩ := IsAlgClosed.exists_eq_mul_self (A.val 0 0 + A.val 1 1 + 2)
  have hs_ne : s ≠ 0 := by
    intro h; rw [h, zero_mul] at hs; exact htr hs
  have hBdet : (s⁻¹ • (A.val + 1)).det = 1 := by
    rw [det_smul, Fintype.card_fin, inv_pow, show s ^ 2 = s * s from sq s, ← hs]
    have hdet : A.val 0 0 * A.val 1 1 - A.val 0 1 * A.val 1 0 = 1 := by
      have := A.prop; rw [det_fin_two] at this; exact this
    have hdetAI : (A.val + 1).det = A.val 0 0 + A.val 1 1 + 2 := by
      rw [show A.val + (1 : Matrix (Fin 2) (Fin 2) ℂ) =
          !![A.val 0 0 + 1, A.val 0 1; A.val 1 0, A.val 1 1 + 1] from by
        ext i j; fin_cases i <;> fin_cases j <;> simp [of_apply]]
      simp only [det_fin_two, of_apply, cons_val_zero, cons_val_one]
      linear_combination hdet
    rw [hdetAI, inv_mul_cancel₀ htr]
  refine ⟨⟨s⁻¹ • (A.val + 1), hBdet⟩, ?_⟩
  apply Subtype.ext
  change s⁻¹ • (A.val + 1) * (s⁻¹ • (A.val + 1)) = A.val
  rw [smul_mul_assoc, Matrix.mul_smul, smul_smul]
  rw [show s⁻¹ * s⁻¹ = (s * s)⁻¹ from by field_simp, ← hs]
  have hCH := sl2c_cayley_hamilton A
  have hAI_sq : (A.val + 1) * (A.val + 1) = (A.val 0 0 + A.val 1 1 + 2) • A.val := by
    have expand : (A.val + 1) * (A.val + 1) = A.val * A.val + A.val + A.val + 1 := by
      simp [Matrix.add_mul, Matrix.mul_add]; abel
    rw [expand, hCH, add_smul]
    ext i j; simp only [add_apply, sub_apply, smul_apply, smul_eq_mul, one_apply]; ring
  rw [hAI_sq, smul_smul, inv_mul_cancel₀ htr, one_smul]

/-- For a square B * B, det(Λ(B * B)) = det(Λ(B))² = 1. -/
private lemma sl2cToLorentzMatrix_det_of_sq (B : SL2C) :
    (sl2cToLorentzMatrix (B * B)).det = 1 := by
  rw [sl2cToLorentzMatrix_mul, det_mul]
  have hb := sl2cToLorentzMatrix_det_sq B
  nlinarith [sq_abs (sl2cToLorentzMatrix B).det]

private theorem sl2cToLorentzMatrix_det (A : SL2C) :
    (sl2cToLorentzMatrix A).det = 1 := by
  -- det(Λ(A))² = 1. If tr(A) + 2 ≠ 0, A = B² via Cayley-Hamilton sqrt,
  -- so det(Λ(A)) = det(Λ(B))² = 1. If tr(A) + 2 = 0, use Λ(-A) = Λ(A)
  -- and tr(-A) + 2 ≠ 0 to reduce to the first case.
  by_cases htr : A.val 0 0 + A.val 1 1 + 2 ≠ 0
  · obtain ⟨B, hB⟩ := sl2c_has_sqrt_of_trace A htr
    rw [← hB]; exact sl2cToLorentzMatrix_det_of_sq B
  · push_neg at htr
    have htr_neg : (-A).val 0 0 + (-A).val 1 1 + 2 ≠ 0 := by
      rw [SpecialLinearGroup.coe_neg]; simp only [Matrix.neg_apply]
      intro h
      -- h: -A.val 0 0 + -A.val 1 1 + 2 = 0 and htr: A.val 0 0 + A.val 1 1 + 2 = 0
      -- Adding: 4 = 0, contradiction.
      have : (4 : ℂ) = 0 := by linear_combination h + htr
      norm_num at this
    rw [← sl2cToLorentzMatrix_neg]
    obtain ⟨B, hB⟩ := sl2c_has_sqrt_of_trace (-A) htr_neg
    rw [← hB]; exact sl2cToLorentzMatrix_det_of_sq B

private lemma sl2cToLorentzMatrix_00_eq (A : SL2C) :
    (sl2cToLorentzMatrix A) 0 0 =
    (Complex.normSq (A.val 0 0) + Complex.normSq (A.val 0 1) +
     Complex.normSq (A.val 1 0) + Complex.normSq (A.val 1 1)) / 2 := by
  simp only [sl2cToLorentzMatrix, of_apply, fromHermitian2, toHermitian2, sl2cAct]
  simp (config := { decide := true }) only [ite_true, ite_false, Fin.isValue]
  simp only [Complex.ofReal_one, Complex.ofReal_zero, add_zero, sub_zero,
    zero_mul]
  simp only [mul_apply, conjTranspose_apply, Fin.sum_univ_two,
    of_apply, cons_val_zero, cons_val_one]
  simp only [mul_one, mul_zero, add_zero, zero_add]
  simp only [show (Star.star : ℂ → ℂ) = starRingEnd ℂ from Complex.star_def,
    Complex.mul_conj, Complex.add_re, Complex.ofReal_re]
  ring

private theorem sl2cToLorentzMatrix_orthochronous (A : SL2C) :
    0 < (sl2cToLorentzMatrix A) 0 0 := by
  rw [sl2cToLorentzMatrix_00_eq]
  have hdet : A.val.det = 1 := A.prop
  have hne : A.val ≠ 0 := by
    intro h
    rw [h] at hdet
    simp [det_fin_two] at hdet
  have h1 := Complex.normSq_nonneg (A.val 0 0)
  have h2 := Complex.normSq_nonneg (A.val 0 1)
  have h3 := Complex.normSq_nonneg (A.val 1 0)
  have h4 := Complex.normSq_nonneg (A.val 1 1)
  suffices hpos : 0 < Complex.normSq (A.val 0 0) + Complex.normSq (A.val 0 1) +
      Complex.normSq (A.val 1 0) + Complex.normSq (A.val 1 1) by linarith
  by_contra h_le
  push_neg at h_le
  have hsum : Complex.normSq (A.val 0 0) + Complex.normSq (A.val 0 1) +
      Complex.normSq (A.val 1 0) + Complex.normSq (A.val 1 1) = 0 := by linarith
  have hz00 := Complex.normSq_eq_zero.mp (by linarith : Complex.normSq (A.val 0 0) = 0)
  have hz01 := Complex.normSq_eq_zero.mp (by linarith : Complex.normSq (A.val 0 1) = 0)
  have hz10 := Complex.normSq_eq_zero.mp (by linarith : Complex.normSq (A.val 1 0) = 0)
  have hz11 := Complex.normSq_eq_zero.mp (by linarith : Complex.normSq (A.val 1 1) = 0)
  apply hne
  ext i j; fin_cases i <;> fin_cases j <;> assumption

/-- The covering map SL(2,ℂ) → SO⁺(1,3). -/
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

instance : Group PoincareCover where
  mul := fun ⟨a, A⟩ ⟨b, B⟩ =>
    ⟨a + lorentzAction (sl2c_to_lorentz A) b, A * B⟩
  mul_assoc := fun ⟨a, A⟩ ⟨b, B⟩ ⟨c, C⟩ => by
    change (⟨a + lorentzAction (sl2c_to_lorentz A) b +
           lorentzAction (sl2c_to_lorentz (A * B)) c, A * B * C⟩ : PoincareCover) =
         ⟨a + lorentzAction (sl2c_to_lorentz A) (b + lorentzAction (sl2c_to_lorentz B) c),
          A * (B * C)⟩
    congr 1
    · simp only [lorentzAction, map_mul, RestrictedLorentzGroup.mul_val,
                  mulVec_add, ← mulVec_mulVec, add_assoc]
    · exact mul_assoc A B C
  one := ⟨0, 1⟩
  one_mul := fun ⟨a, A⟩ => by
    change (⟨0 + lorentzAction (sl2c_to_lorentz 1) a, 1 * A⟩ : PoincareCover) = ⟨a, A⟩
    congr 1
    · simp [lorentzAction, map_one, RestrictedLorentzGroup.one_val, one_mulVec]
    · exact one_mul A
  mul_one := fun ⟨a, A⟩ => by
    change (⟨a + lorentzAction (sl2c_to_lorentz A) 0, A * 1⟩ : PoincareCover) = ⟨a, A⟩
    congr 1
    · simp [lorentzAction, mulVec_zero]
    · exact mul_one A
  inv := fun ⟨a, A⟩ =>
    ⟨-lorentzAction (sl2c_to_lorentz A⁻¹) a, A⁻¹⟩
  inv_mul_cancel := fun ⟨a, A⟩ => by
    change (⟨-lorentzAction (sl2c_to_lorentz A⁻¹) a +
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

/-! ## Complexified Lorentz group — `LorentzGroupC` (session 345 Stream D)

The complexified Lorentz group `SO(4, ℂ)` is the group of `4 × 4` complex
matrices preserving the Minkowski metric `η = diag(−1, 1, 1, 1)`:

  `Λ ∈ LorentzGroupC ↔ Λᵀ η_ℂ Λ = η_ℂ`

(Determinant `±1` follows from the metric-preservation condition; here we
take the proper subgroup `det Λ = 1`.)

This complexification is essential to the Jost / Bargmann-Hall-Wightman
analytic-continuation argument used in the CPT theorem (cf.
`PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` Ingredient C).
Crucially:

* `−I_{4×4} ∈ LorentzGroupC` (since `(−I)ᵀ η (−I) = η`),
* and `−I_{4×4}` lies in the *connected component of identity* of
  `LorentzGroupC`, **unlike** the case of `RestrictedLorentzGroup =
  SO^+(3, 1; ℝ)` where `−I` has `Λ₀₀ = −1 < 0` and is therefore
  disconnected from the identity (different orthochronous component).

This connectedness fact (Jost 1957) is what makes the operator-level
CPT theorem follow from the Wightman axioms via complex Lorentz
covariance. -/

/-- The complexified Minkowski metric `η_ℂ = diag(−1, 1, 1, 1)` viewed
    as a `4 × 4` complex matrix. The ℂ-valued analogue of
    `minkowskiMetric` (defined in `Foundations/Convention.lean`).

    By the universal property of `Matrix.diagonal`, this is the unique
    extension of the real Minkowski metric to ℂ. -/
def minkowskiMetricC : Matrix (Fin 4) (Fin 4) ℂ :=
  Matrix.diagonal (fun i => if i = 0 then (-1 : ℂ) else 1)

/-- The complexified Minkowski metric squares to the identity:
    `η_ℂ · η_ℂ = I_4`. (Same as the real case.) -/
theorem minkowskiMetricC_sq_eq_one :
    minkowskiMetricC * minkowskiMetricC = (1 : Matrix (Fin 4) (Fin 4) ℂ) := by
  unfold minkowskiMetricC
  rw [Matrix.diagonal_mul_diagonal]
  ext i j
  by_cases hij : i = j
  · subst hij
    simp [Matrix.diagonal_apply_eq, Matrix.one_apply_eq]
    by_cases h0 : i = 0
    · subst h0; simp
    · simp [h0]
  · simp [Matrix.diagonal_apply_ne _ hij, Matrix.one_apply_ne hij]

/-- The complexified proper Lorentz group `SO(4, ℂ)`: complex `4 × 4`
    matrices `Λ` satisfying `Λᵀ η_ℂ Λ = η_ℂ` and `det Λ = 1`.

    **Note: connectedness.** Unlike `RestrictedLorentzGroup`, no
    orthochronous condition `Λ₀₀ > 0` is imposed because the
    complexification destroys the time-orientation distinction:
    `Λ₀₀` is now complex, with no canonical sign. The complexified
    group `SO(4, ℂ)` is connected (in fact path-connected, as a
    complex Lie group of dimension 6 with simply-connected
    components). The matrix `−I_{4×4}`, which is *not* in the
    identity component of `RestrictedLorentzGroup`, IS in the
    identity component of `LorentzGroupC`. This is the key Jost 1957
    insight: complexifying the Lorentz group makes total spacetime
    reflection a connected element.

    **Reference.** Jost, *Helv. Phys. Acta* 30 (1957) 409-416, Thm 1;
    Streater & Wightman, *PCT, Spin and Statistics*, §2.5. -/
def LorentzGroupC : Type :=
  { Λ : Matrix (Fin 4) (Fin 4) ℂ //
    Λ.transpose * minkowskiMetricC * Λ = minkowskiMetricC ∧ Λ.det = 1 }

/-- The identity matrix is in `LorentzGroupC`. -/
theorem LorentzGroupC.one_mem :
    (1 : Matrix (Fin 4) (Fin 4) ℂ).transpose * minkowskiMetricC * 1 = minkowskiMetricC ∧
    (1 : Matrix (Fin 4) (Fin 4) ℂ).det = 1 := by
  refine ⟨?_, ?_⟩
  · simp
  · exact Matrix.det_one

/-- The matrix `−I_{4×4}` (negation of identity) is in `LorentzGroupC`.

    **Verification.**
    * `(−I)ᵀ η (−I) = (−I)·η·(−I) = (−1)²·η = η`.
    * `det(−I_{4×4}) = (−1)^4 = 1`.

    This shows `−I` is a complex Lorentz transformation, separately
    from the **stronger** topological fact that `−I` is in the
    *connected component* of the identity (see
    `negI_in_identityComponent`). -/
theorem LorentzGroupC.negOne_mem :
    (-1 : Matrix (Fin 4) (Fin 4) ℂ).transpose * minkowskiMetricC * (-1) = minkowskiMetricC ∧
    (-1 : Matrix (Fin 4) (Fin 4) ℂ).det = 1 := by
  refine ⟨?_, ?_⟩
  · -- (−I)ᵀ η (−I) = (−I)·η·(−I) = (-1)²·η = η.
    -- Step-by-step: transpose of -1 is -1; pull negs out; double negation cancels.
    rw [Matrix.transpose_neg, Matrix.transpose_one, Matrix.neg_mul, Matrix.mul_neg,
        one_mul, mul_one]
    exact neg_neg minkowskiMetricC
  · -- det(−I_{4×4}) = (−1)^4 = 1.
    rw [Matrix.det_neg, Matrix.det_one, mul_one, Fintype.card_fin]
    norm_num

/-- The identity element of `LorentzGroupC`. -/
def LorentzGroupC.one : LorentzGroupC :=
  ⟨1, LorentzGroupC.one_mem⟩

/-- The matrix `−I_{4×4}` as an element of `LorentzGroupC`. This is
    the *total spacetime reflection* `(t, x, y, z) ↦ (−t, −x, −y, −z)`,
    which generates CPT in Jost's analytic-continuation argument. -/
def LorentzGroupC.negOne : LorentzGroupC :=
  ⟨-1, LorentzGroupC.negOne_mem⟩

/-! ### Closed-form path from `1` to `−I` in `LorentzGroupC`

The classical Jost-1957 argument exhibits the path via two simultaneous
2-plane rotations: a real rotation in the spatial `(1, 2)`-plane combined
with a *complex* (imaginary-parameter) boost in the time-space `(0, 3)`-plane.

Here we use the algebraically equivalent *closed-form* path

  `γ(t) := cos(tπ) • I + sin(tπ) • A`  (`t ∈ ℝ`)

where `A : Matrix (Fin 4) (Fin 4) ℂ` is the Jost generator defined below.
The key algebraic facts:

* `A² = −I_{4×4}` (so `γ(t)` lies on a `cos+sin`-parameterised circle of
  matrices, mimicking `exp(tπ A) = cos(tπ) I + sin(tπ) A` when `A² = −I`),
* `Aᵀ η + η A = 0` (the generator is η-antisymmetric, so each `γ(t)` is
  in `LorentzGroupC`),
* `γ(0) = I`, `γ(1) = −I` (since `cos 0 = 1`, `sin 0 = 0`, `cos π = −1`,
  `sin π = 0`).

This avoids needing Mathlib's matrix-exponential infrastructure explicitly.
-/

/-- The **Jost generator** `A`: a complex `4 × 4` matrix satisfying
    `A² = −I` and `Aᵀ η + η A = 0`, used to parameterise a continuous path
    from `1` to `−I` in `LorentzGroupC`.

    **Definition** (with η = diag(−1, 1, 1, 1)):
    ```
        ⎡ 0   0   0   i ⎤
    A = ⎢ 0   0  −1   0 ⎥
        ⎢ 0   1   0   0 ⎥
        ⎣ i   0   0   0 ⎦
    ```

    **Algebraic facts.**
    * `A² = diag(i·i, −1, −1, i·i) = diag(−1, −1, −1, −1) = −I`.
    * `Aᵀ η + η A`: a direct entry-wise computation (the (0,3) and (3,0)
      `i` entries pick up opposite signs from η, and the spatial (1,2)
      and (2,1) entries are antisymmetric); the sum is the zero matrix.

    **Reference.** Streater & Wightman, *PCT, Spin and Statistics*, §2.5,
    Lemma on page 12 (the imaginary-boost generator). -/
def jostGenerator : Matrix (Fin 4) (Fin 4) ℂ :=
  !![0, 0, 0, Complex.I;
     0, 0, -1, 0;
     0, 1, 0, 0;
     Complex.I, 0, 0, 0]

/-- **Algebraic identity (1/2):** the Jost generator squares to `−I`.
    `jostGenerator * jostGenerator = -1`. -/
theorem jostGenerator_sq :
    jostGenerator * jostGenerator = (-1 : Matrix (Fin 4) (Fin 4) ℂ) := by
  unfold jostGenerator
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_four, Matrix.cons_val_zero,
          Matrix.cons_val_one, Matrix.cons_val_succ, Matrix.cons_val_fin_one,
          Matrix.head_cons, Matrix.head_fin_const, Complex.I_sq] <;>
    ring

/-- **Algebraic identity (2/2):** the Jost generator is η-antisymmetric:
    `Aᵀ · η + η · A = 0`. This is the structural content that makes
    `cos(tπ) • I + sin(tπ) • A` lie in `LorentzGroupC` for every `t`. -/
theorem jostGenerator_eta_antisymm :
    jostGenerator.transpose * minkowskiMetricC + minkowskiMetricC * jostGenerator =
      (0 : Matrix (Fin 4) (Fin 4) ℂ) := by
  unfold jostGenerator minkowskiMetricC
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_four, Matrix.diagonal_apply,
          Matrix.transpose_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.cons_val_succ, Matrix.cons_val_fin_one,
          Matrix.head_cons, Matrix.head_fin_const] <;>
    ring

/-- The closed-form path `γ(t) = cos(tπ) • I + sin(tπ) • A` from `1`
    (at `t = 0`) to `−I` (at `t = 1`), parameterised by real `t`.
    Each value lies in `LorentzGroupC` (proved separately via
    `jostPath_mem_LorentzGroupC` once the metric-preservation
    calculation is established). -/
noncomputable def jostPath (t : ℝ) : Matrix (Fin 4) (Fin 4) ℂ :=
  (Real.cos (t * Real.pi) : ℂ) • (1 : Matrix (Fin 4) (Fin 4) ℂ) +
    (Real.sin (t * Real.pi) : ℂ) • jostGenerator

/-- At `t = 0`, the Jost path is the identity `I`. -/
theorem jostPath_zero :
    jostPath 0 = (1 : Matrix (Fin 4) (Fin 4) ℂ) := by
  unfold jostPath
  simp

/-- At `t = 1`, the Jost path is `−I`. -/
theorem jostPath_one :
    jostPath 1 = (-1 : Matrix (Fin 4) (Fin 4) ℂ) := by
  unfold jostPath
  -- cos π = -1, sin π = 0
  rw [one_mul, Real.cos_pi, Real.sin_pi]
  simp

/-- The Jost path is continuous in the real parameter `t`. -/
theorem jostPath_continuous : Continuous jostPath := by
  unfold jostPath
  refine Continuous.add ?_ ?_
  · refine Continuous.smul ?_ continuous_const
    refine Complex.continuous_ofReal.comp ?_
    exact Real.continuous_cos.comp (continuous_id.mul continuous_const)
  · refine Continuous.smul ?_ continuous_const
    refine Complex.continuous_ofReal.comp ?_
    exact Real.continuous_sin.comp (continuous_id.mul continuous_const)

/-- Algebraic helper for `jostPath_metric_preserve`: from
    `Aᵀ·η + η·A = 0` and `A·A = -1`, deduce `Aᵀ·η·A = η`. -/
private lemma jost_aux_AtηA (A η : Matrix (Fin 4) (Fin 4) ℂ)
    (hanti : A.transpose * η + η * A = 0)
    (hsq : A * A = (-1 : Matrix (Fin 4) (Fin 4) ℂ)) :
    A.transpose * η * A = η := by
  -- Step 1: from Aᵀη + ηA = 0, get Aᵀη = -ηA via additive group manipulation.
  have hAtη : A.transpose * η = -(η * A) := by
    have h := hanti
    -- Subtract η·A from both sides of `Aᵀ·η + η·A = 0`.
    have := congrArg (· - η * A) h
    simp at this
    exact this
  -- Step 2: substitute and use A·A = -1.
  have h2 : A.transpose * η * A = -(η * A * A) := by
    rw [hAtη]; rw [Matrix.neg_mul]
  rw [h2, Matrix.mul_assoc, hsq, Matrix.mul_neg, Matrix.mul_one]
  exact neg_neg η

/-- The algebraic core of `jostPath_metric_preserve`. Given two
    `4 × 4` complex matrices `A`, `η`, and complex scalars `c`, `s`,
    if (i) `c * c + s * s = 1`, (ii) `Aᵀ·η + η·A = 0`, (iii) `Aᵀ·η·A = η`,
    then `(c•I + s•Aᵀ)·η·(c•I + s•A) = η`. -/
private lemma jost_aux_bilinear
    (A η : Matrix (Fin 4) (Fin 4) ℂ) (c s : ℂ)
    (htrig : c * c + s * s = 1)
    (hanti : A.transpose * η + η * A = 0)
    (hAtηA : A.transpose * η * A = η) :
    (c • (1 : Matrix (Fin 4) (Fin 4) ℂ) + s • A.transpose) * η *
      (c • (1 : Matrix (Fin 4) (Fin 4) ℂ) + s • A) = η := by
  -- Use the four product simplifications as separate `have` lemmas.
  -- Term (1): (c•I)·η·(c•I) = c·c • η
  have h1 : (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) * η * (c • (1 : Matrix (Fin 4) (Fin 4) ℂ))
            = (c * c) • η := by
    simp only [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one,
               smul_smul]
  -- Term (2): (c•I)·η·(s•A) = c·s • (η · A)
  have h2 : (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) * η * (s • A) = (c * s) • (η * A) := by
    simp only [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one,
               smul_smul]
    rw [mul_comm s c]
  -- Term (3): (s•Aᵀ)·η·(c•I) = s·c • (Aᵀ · η)
  have h3 : (s • A.transpose) * η * (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) =
            (s * c) • (A.transpose * η) := by
    simp only [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one,
               smul_smul]
    rw [mul_comm c s]
  -- Term (4): (s•Aᵀ)·η·(s•A) = s·s • (Aᵀ · η · A) = s·s • η  (using hAtηA)
  have h4 : (s • A.transpose) * η * (s • A) = (s * s) • η := by
    simp only [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
    rw [hAtηA]
  -- Step: distribute the bilinear product into 4 terms.
  have hexpand :
      (c • (1 : Matrix (Fin 4) (Fin 4) ℂ) + s • A.transpose) * η *
        (c • (1 : Matrix (Fin 4) (Fin 4) ℂ) + s • A) =
      (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) * η * (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) +
      (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) * η * (s • A) +
      (s • A.transpose) * η * (c • (1 : Matrix (Fin 4) (Fin 4) ℂ)) +
      (s • A.transpose) * η * (s • A) := by
    rw [Matrix.add_mul, Matrix.mul_add, Matrix.add_mul, Matrix.add_mul]
    abel
  rw [hexpand, h1, h2, h3, h4]
  -- LHS = (c*c)•η + (c*s)•(η·A) + (s*c)•(Aᵀ·η) + (s*s)•η.
  -- Goal: equate to η.
  -- Step: rewrite (s*c) = (c*s).
  rw [show s * c = c * s from mul_comm _ _]
  -- LHS = (c*c)•η + (c*s)•(η·A) + (c*s)•(Aᵀ·η) + (s*s)•η
  -- Group cross terms: (c*s) • (η·A + Aᵀ·η) = (c*s) • 0 = 0 via hanti'.
  have hanti' : η * A + A.transpose * η = (0 : Matrix (Fin 4) (Fin 4) ℂ) := by
    rw [add_comm]; exact hanti
  -- Reassociate to make the cross-term collapse explicit.
  have hregroup :
      (c * c) • η + (c * s) • (η * A) + (c * s) • (A.transpose * η) + (s * s) • η =
      ((c * c) • η + (s * s) • η) + ((c * s) • (η * A) + (c * s) • (A.transpose * η)) := by
    abel
  rw [hregroup]
  rw [show (c * s) • (η * A) + (c * s) • (A.transpose * η) =
         (0 : Matrix (Fin 4) (Fin 4) ℂ) from by rw [← smul_add, hanti', smul_zero]]
  rw [add_zero]
  -- LHS = (c*c)•η + (s*s)•η = (c*c + s*s)•η = 1•η = η.
  rw [← add_smul, htrig, one_smul]

/-- **Membership in `LorentzGroupC`: metric preservation.**

    For every real `t`, `(jostPath t)ᵀ · η · (jostPath t) = η`.

    **Proof sketch.** Expand via bilinearity of `* η *`:
    `(c·I + s·Aᵀ)·η·(c·I + s·A)
       = c²·η + cs·(η·A + Aᵀ·η) + s²·Aᵀ·η·A`.
    The `cs` term is `0` by `jostGenerator_eta_antisymm`. The `s²` term
    is `Aᵀ·η·A = (Aᵀ·η)·A = (−η·A)·A = −η·(A²) = −η·(−I) = η` (using
    `jostGenerator_sq`). So the whole expression is
    `(c² + s²)·η = 1·η = η`.

    **Closed (session 346 Stream D iter 3).** Proved sorry-free via
    matrix-distributivity expansion + the helper `jost_aux_AtηA`
    above + `Real.cos_sq_add_sin_sq`. No new axioms or Mathlib gaps. -/
theorem jostPath_metric_preserve (t : ℝ) :
    (jostPath t).transpose * minkowskiMetricC * jostPath t = minkowskiMetricC := by
  -- Bind shorthand names. `set` rewrites the goal accordingly.
  set c : ℂ := (Real.cos (t * Real.pi) : ℂ) with hc_def
  set s : ℂ := (Real.sin (t * Real.pi) : ℂ) with hs_def
  set A : Matrix (Fin 4) (Fin 4) ℂ := jostGenerator with hA_def
  set η : Matrix (Fin 4) (Fin 4) ℂ := minkowskiMetricC with hη_def
  -- Two structural identities (in terms of the bound names).
  have hanti : A.transpose * η + η * A = (0 : Matrix (Fin 4) (Fin 4) ℂ) :=
    jostGenerator_eta_antisymm
  have hsq : A * A = (-1 : Matrix (Fin 4) (Fin 4) ℂ) := jostGenerator_sq
  have hAtηA : A.transpose * η * A = η := jost_aux_AtηA A η hanti hsq
  -- From hanti, derive Aᵀ·η = -(η·A) directly for cross-term cancellation.
  have hAtη : A.transpose * η = -(η * A) := by
    have := congrArg (· - η * A) hanti
    simp at this
    exact this
  -- Trig identity, lifted to ℂ.
  have htrig : c * c + s * s = (1 : ℂ) := by
    have hreal : Real.cos (t * Real.pi) ^ 2 + Real.sin (t * Real.pi) ^ 2 = 1 :=
      Real.cos_sq_add_sin_sq _
    have h : ((Real.cos (t * Real.pi) : ℂ)) ^ 2 + ((Real.sin (t * Real.pi) : ℂ)) ^ 2 = 1 := by
      exact_mod_cast hreal
    show (Real.cos (t * Real.pi) : ℂ) * (Real.cos (t * Real.pi) : ℂ) +
         (Real.sin (t * Real.pi) : ℂ) * (Real.sin (t * Real.pi) : ℂ) = 1
    have h' : (Real.cos (t * Real.pi) : ℂ) * (Real.cos (t * Real.pi) : ℂ) +
              (Real.sin (t * Real.pi) : ℂ) * (Real.sin (t * Real.pi) : ℂ) =
              ((Real.cos (t * Real.pi) : ℂ)) ^ 2 + ((Real.sin (t * Real.pi) : ℂ)) ^ 2 := by ring
    rw [h']; exact h
  -- Reduce the goal to the form expected by `jost_aux_bilinear`.
  show (jostPath t).transpose * η * jostPath t = η
  have hpath : jostPath t = c • (1 : Matrix (Fin 4) (Fin 4) ℂ) + s • A := rfl
  rw [hpath, Matrix.transpose_add, Matrix.transpose_smul, Matrix.transpose_smul,
      Matrix.transpose_one]
  exact jost_aux_bilinear A η c s htrig hanti hAtηA

/-- The Jost path equals an explicit `4 × 4` complex matrix in
    Mathlib's `!![]` notation. The four nonzero patterns visible
    here are the two `2 × 2` "sub-blocks" of `jostGenerator`:
    a real rotation `((c, -s), (s, c))` on indices `{1, 2}` and an
    imaginary-axis "rotation" `((c, s·i), (s·i, c))` on indices
    `{0, 3}`. Used for `jostPath_det_eq_one` below. -/
private theorem jostPath_eq_explicit (t : ℝ) :
    jostPath t = !![(Real.cos (t * Real.pi) : ℂ), 0, 0,
                       (Real.sin (t * Real.pi) : ℂ) * Complex.I;
                    0, (Real.cos (t * Real.pi) : ℂ),
                       -(Real.sin (t * Real.pi) : ℂ), 0;
                    0, (Real.sin (t * Real.pi) : ℂ),
                       (Real.cos (t * Real.pi) : ℂ), 0;
                    (Real.sin (t * Real.pi) : ℂ) * Complex.I, 0, 0,
                       (Real.cos (t * Real.pi) : ℂ)] := by
  unfold jostPath jostGenerator
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.add_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul,
          Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_succ,
          Matrix.cons_val_fin_one, Matrix.head_cons, Matrix.head_fin_const]

/-- **Determinant of the Jost path is 1 (named referent).**

    For every real `t`, `(jostPath t).det = 1`. The path matrix has
    explicit structure
    ```
        ⎡ c    0  0   s·i ⎤
        ⎢ 0    c  -s  0   ⎥
        ⎢ 0    s  c   0   ⎥
        ⎣ s·i  0  0   c   ⎦
    ```
    with `c = cos(tπ)`, `s = sin(tπ)`.

    **Proof outline.** Substitute the explicit `!![]`-form via
    `jostPath_eq_explicit`. Expand `det` via Laplace along row 0
    (`Matrix.det_succ_row_zero`); only the `(0,0) = c` and
    `(0,3) = s·i` entries contribute. Each cofactor is a 3×3 determinant
    handled by `Matrix.det_fin_three`. After the four-term Laplace +
    9-term `det_fin_three` expansion, the resulting polynomial
    `(c² + s²)·(c² − s²·I²)` is closed via `linear_combination` using
    `htrig : c·c + s·s = 1` and `hI2 : Complex.I^2 = -1`. The combination
    coefficients `(c·c + s·s + 1) · htrig − (s·s · (c·c + s·s)) · hI2`
    expand to `(c² + s²)² − 1 − s²·(c² + s²)·(I² + 1)`, which matches
    `LHS − 1 = (c² + s²)·(c² − s²·I²) − 1`.

    **Closed (session 346 Stream D iter 4).** Sorry-free.
    The Mathlib gap "no `Matrix.det_fin_four`" is sidestepped by the
    direct `Laplace + det_fin_three + linear_combination` chain. -/
theorem jostPath_det_eq_one (t : ℝ) : (jostPath t).det = 1 := by
  -- Substitute the explicit literal-matrix form of `jostPath t`.
  rw [jostPath_eq_explicit]
  -- Bind shorthand `c, s`.
  set c : ℂ := (Real.cos (t * Real.pi) : ℂ) with hc_def
  set s : ℂ := (Real.sin (t * Real.pi) : ℂ) with hs_def
  -- Trig identity, lifted to ℂ (`c·c + s·s = 1`).
  have htrig : c * c + s * s = (1 : ℂ) := by
    have hreal : Real.cos (t * Real.pi) ^ 2 + Real.sin (t * Real.pi) ^ 2 = 1 :=
      Real.cos_sq_add_sin_sq _
    have hC : ((Real.cos (t * Real.pi) : ℂ)) ^ 2 +
              ((Real.sin (t * Real.pi) : ℂ)) ^ 2 = 1 := by exact_mod_cast hreal
    have h' : (Real.cos (t * Real.pi) : ℂ) * (Real.cos (t * Real.pi) : ℂ) +
              (Real.sin (t * Real.pi) : ℂ) * (Real.sin (t * Real.pi) : ℂ) =
              ((Real.cos (t * Real.pi) : ℂ)) ^ 2 +
              ((Real.sin (t * Real.pi) : ℂ)) ^ 2 := by ring
    show (Real.cos (t * Real.pi) : ℂ) * (Real.cos (t * Real.pi) : ℂ) +
         (Real.sin (t * Real.pi) : ℂ) * (Real.sin (t * Real.pi) : ℂ) = 1
    rw [h']; exact hC
  -- `Complex.I^2 = -1`, exposed for `ring`.
  have hI2 : Complex.I ^ 2 = -1 := by rw [sq]; exact Complex.I_mul_I
  -- Compute the 4×4 determinant by Laplace expansion along row 0 +
  -- 3×3 sub-determinants. Only entries `(0,0) = c` and `(0,3) = s·i`
  -- of row 0 contribute. The result is `(c² - s²·I²)(c² + s²) =
  -- (c² + s²)² = 1` after using `htrig` twice (via `linear_combination`).
  rw [Matrix.det_succ_row_zero]
  simp [Fin.sum_univ_four, Matrix.det_fin_three, Matrix.submatrix_apply,
        Fin.succAbove, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_succ, Matrix.cons_val_fin_one, Matrix.head_cons,
        Matrix.head_fin_const]
  -- After `simp`, the goal collapses to:
  -- `c * (c * c * c + s * s * c) + (-1)^3 * (s * Complex.I) * (c * c * (s * Complex.I) + s * s * (s * Complex.I)) = 1`
  -- which is `(c² + s²) · (c² - s²·I²) = 1`. Use `linear_combination`
  -- with the trig identity `htrig` and `hI2 : Complex.I^2 = -1`.
  linear_combination (c * c + s * s + 1) * htrig - (s * s * (c * c + s * s)) * hI2


/-- **Topological connectedness: −I lies in the identity component
    of `LorentzGroupC`.**

    Witnessed by the explicit path `t ↦ jostPath t` for `t ∈ [0, 1]`
    (the existential here uses unrestricted `ℝ`, but the witness is
    the same). At each `t`, `jostPath t` is in `LorentzGroupC` because:

    * `jostPath_metric_preserve t` gives the metric-preservation
      condition (closed sorry-free, iter 3).
    * `jostPath_det_eq_one t` gives the determinant condition
      (closed sorry-free, iter 4 — Strategy γ via Laplace + det_fin_three).

    The boundary values are `jostPath 0 = 1` (`jostPath_zero`) and
    `jostPath 1 = -1` (`jostPath_one`), and the path is continuous
    (`jostPath_continuous`).

    **Logical role.** This is the precise topological referent that
    `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean`'s
    `jost_point_total_reflection_axiom` ultimately reduces to (after
    the `BargmannHallWightmanProperty` input is provided). It is one
    of the four ingredients (C) of the Jost CPT retirement plan. -/
theorem negI_in_identityComponent :
    ∃ (γ : ℝ → LorentzGroupC),
      (γ 0 = LorentzGroupC.one) ∧ (γ 1 = LorentzGroupC.negOne) ∧
      Continuous (fun t => (γ t).val) := by
  -- The candidate path packages `jostPath` into `LorentzGroupC` at each `t`.
  refine ⟨fun t => ⟨jostPath t,
                    jostPath_metric_preserve t,
                    jostPath_det_eq_one t⟩, ?_, ?_, ?_⟩
  · -- γ 0 = LorentzGroupC.one (i.e. underlying matrix is `1`).
    apply Subtype.ext
    show jostPath 0 = (1 : Matrix (Fin 4) (Fin 4) ℂ)
    exact jostPath_zero
  · -- γ 1 = LorentzGroupC.negOne (i.e. underlying matrix is `-1`).
    apply Subtype.ext
    show jostPath 1 = (-1 : Matrix (Fin 4) (Fin 4) ℂ)
    exact jostPath_one
  · -- Continuity of `t ↦ jostPath t`.
    exact jostPath_continuous

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry PoincareCover
assert_no_sorry PoincareGroup
assert_no_sorry SL2C
assert_no_sorry lorentzAction
assert_no_sorry sl2cToLorentzMatrix_det
assert_no_sorry sl2cToLorentzMatrix_mul
assert_no_sorry sl2cToLorentzMatrix_orthochronous
assert_no_sorry sl2cToLorentzMatrix_preserves_metric
assert_no_sorry jostPath_metric_preserve
assert_no_sorry negI_in_identityComponent
end PhysProof
-- ============================================================
