import PhysProof.Algebra.LieGroup.OctonionImaginaryAction
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.LinearAlgebra.Eigenspace.Triangularizable

/-!
# An invariant quaternion subalgebra for every octonion automorphism

For an automorphism fixing I, left multiplication by I supplies a complex
structure on the complement of 1,I. Explicit complex coordinates give a genuine
complex linear action on three-space. A nonzero complex eigenvector determines
an invariant real plane. After normalization, an actual automorphism fixing I
sends that plane to the J,K plane. Combining this with the fixed imaginary
direction theorem proves that every automorphism has a conjugate preserving the
standard quaternion subalgebra setwise. No simplicity or invariant-subalgebra
premise is assumed.
-/

noncomputable section
open scoped Quaternion

namespace PhysProof.Octonion

abbrev ComplexCoordinates := Fin 3 → ℂ

set_option backward.isDefEq.respectTransparency false in
/-- The complement of 1,I has complex coordinates (b+ic,d+ie,f-ig). -/
def complexEmbed : ComplexCoordinates →ₗ[ℝ] Space where
  toFun z := (⟨0, 0, (z 0).re, (z 0).im⟩,
    ⟨(z 1).re, (z 1).im, (z 2).re, -(z 2).im⟩)
  map_add' z w := by
    ext <;> simp
    ring
  map_smul' r z := by ext <;> simp

set_option backward.isDefEq.respectTransparency false in
def complexProject : Space →ₗ[ℝ] ComplexCoordinates where
  toFun x := ![⟨x.1.imJ, x.1.imK⟩, ⟨x.2.re, x.2.imI⟩, ⟨x.2.imJ, -x.2.imK⟩]
  map_add' x y := by
    funext i
    fin_cases i <;> apply Complex.ext <;> simp
    ring
  map_smul' r x := by
    funext i
    fin_cases i <;> apply Complex.ext <;> simp

@[simp] theorem complexEmbed_re (z : ComplexCoordinates) : (complexEmbed z).1.re = 0 := rfl
@[simp] theorem complexEmbed_imI (z : ComplexCoordinates) : (complexEmbed z).1.imI = 0 := rfl

@[simp] theorem complexProject_embed (z : ComplexCoordinates) :
    complexProject (complexEmbed z) = z := by
  ext i
  fin_cases i <;> simp [complexProject, complexEmbed]

theorem complexEmbed_project (x : Space) (hr : x.1.re = 0) (hi : x.1.imI = 0) :
    complexEmbed (complexProject x) = x := by
  ext <;> simp [complexEmbed, complexProject, hr, hi]

/-- Complex scalar multiplication is real scaling plus left multiplication by I. -/
theorem complexEmbed_smul (c : ℂ) (z : ComplexCoordinates) :
    complexEmbed (c • z) = c.re • complexEmbed z + c.im • mul axisI (complexEmbed z) := by
  ext <;> simp [complexEmbed, mul, axisI, Complex.mul_re, Complex.mul_im] <;> ring

theorem complexProject_smul_I (c : ℂ) (x : Space) :
    complexProject (c.re • x + c.im • mul axisI x) = c • complexProject x := by
  funext i
  fin_cases i <;> apply Complex.ext <;>
    simp [complexProject, mul, axisI, Complex.mul_re, Complex.mul_im] <;> ring

/-- An actual automorphism fixing I acts complex linearly on its six-dimensional
orthogonal complement. The proof uses multiplication preservation. -/
def fixIComplexAction (g : Aut) (hg : equiv g axisI = axisI) :
    Module.End ℂ ComplexCoordinates where
  toFun z := complexProject (equiv g (complexEmbed z))
  map_add' z w := by simp
  map_smul' c z := by
    change complexProject (equiv g (complexEmbed (c • z))) =
      c • complexProject (equiv g (complexEmbed z))
    calc
      _ = complexProject (c.re • equiv g (complexEmbed z) +
          c.im • mul axisI (equiv g (complexEmbed z))) := by
        rw [complexEmbed_smul, map_add, map_smul, map_smul, equiv_mul, hg]
      _ = _ := complexProject_smul_I c _

theorem complexEmbed_fixIAction (g : Aut) (hg : equiv g axisI = axisI)
    (z : ComplexCoordinates) :
    complexEmbed (fixIComplexAction g hg z) = equiv g (complexEmbed z) := by
  apply complexEmbed_project
  · simp
  · rw [equiv_imI_of_fixI g hg]
    rfl

/-- The complex eigenvector gives a nonzero actual octonion in an invariant
real plane spanned by v and I*v. -/
theorem exists_fixI_eigenvector (g : Aut) (hg : equiv g axisI = axisI) :
    ∃ v : Space, ∃ c : ℂ, v ≠ 0 ∧ v.1.re = 0 ∧ v.1.imI = 0 ∧
      equiv g v = c.re • v + c.im • mul axisI v := by
  obtain ⟨c, hc⟩ := (fixIComplexAction g hg).exists_eigenvalue
  obtain ⟨z, hz⟩ := hc.exists_hasEigenvector
  refine ⟨complexEmbed z, c, ?_, rfl, rfl, ?_⟩
  · intro h
    apply hz.2
    have hh := congrArg complexProject h
    simpa using hh
  · rw [← complexEmbed_fixIAction g hg z, hz.apply_eq_smul, complexEmbed_smul]

theorem normSq_smul (r : ℝ) (x : Space) : normSq (r • x) = r ^ 2 * normSq x := by
  simp [normSq, Quaternion.normSq_smul]
  ring

/-- Normalization preserves both the eigenplane and its perpendicularity to 1,I. -/
theorem exists_fixI_unit_eigenvector (g : Aut) (hg : equiv g axisI = axisI) :
    ∃ v : Space, ∃ c : ℂ, v.1.re = 0 ∧ v.1.imI = 0 ∧ normSq v = 1 ∧
      equiv g v = c.re • v + c.im • mul axisI v := by
  obtain ⟨v, c, hv, hr, hi, he⟩ := exists_fixI_eigenvector g hg
  let r := Real.sqrt (normSq v)
  have hrpos : 0 < r := Real.sqrt_pos.mpr
    (lt_of_le_of_ne (normSq_nonneg v) (Ne.symm (mt (normSq_eq_zero v).mp hv)))
  have hr2 : r ^ 2 = normSq v := Real.sq_sqrt (normSq_nonneg v)
  refine ⟨r⁻¹ • v, c, by simp [hr], by simp [hi], ?_, ?_⟩
  · rw [normSq_smul, ← hr2]
    field_simp
  · rw [map_smul, he, smul_add, mul_smul]
    simp only [smul_smul]
    congr 1 <;> congr 1 <;> ring

/-- Images of I and J in the first quaternion summand force preservation of
that whole summand, by multiplication and real linearity. -/
theorem quaternion_preserved_of_axes (g : Aut)
    (hi : (equiv g axisI).2 = 0) (hj : (equiv g axisJ).2 = 0) :
    ∀ a : Quaternion ℝ, (equiv g (a, 0)).2 = 0 := by
  let k : Space := (⟨0, 0, 0, 1⟩, 0)
  have hik : mul axisI axisJ = k := by ext <;> norm_num [axisI, axisJ, k, mul]
  have hk : (equiv g k).2 = 0 := by
    rw [← hik, equiv_mul]
    simp [mul, hi, hj]
  intro a
  have ha : (a, (0 : Quaternion ℝ)) =
      a.re • one + a.imI • axisI + a.imJ • axisJ + a.imK • k := by
    ext <;> simp [one, axisI, axisJ, k]
  rw [ha, map_add, map_add, map_add, map_smul, map_smul, map_smul, map_smul,
    equiv_one]
  simp [hi, hj, hk, one]

/-- A preserved quaternion summand is preserved setwise: its induced injective
real linear endomorphism is surjective in finite dimension. -/
theorem quaternion_preservation_iff (g : Aut)
    (hg : ∀ a : Quaternion ℝ, (equiv g (a, 0)).2 = 0) (x : Space) :
    (equiv g x).2 = 0 ↔ x.2 = 0 := by
  let f : Quaternion ℝ →ₗ[ℝ] Quaternion ℝ :=
    (LinearMap.fst ℝ (Quaternion ℝ) (Quaternion ℝ)).comp
      ((equiv g).toLinearMap.comp (LinearMap.inl ℝ (Quaternion ℝ) (Quaternion ℝ)))
  have hf : Function.Injective f := by
    intro a b h
    have hh : equiv g (a, 0) = equiv g (b, 0) :=
      Prod.ext h (by rw [hg a, hg b])
    exact congrArg Prod.fst ((equiv g).injective hh)
  constructor
  · intro hx
    obtain ⟨a, ha⟩ := LinearMap.surjective_of_injective hf (equiv g x).1
    have h : equiv g (a, 0) = equiv g x := Prod.ext ha (by rw [hg a, hx])
    have hh := congrArg Prod.snd ((equiv g).injective h)
    exact hh.symm
  · intro hx
    have h : x = (x.1, (0 : Quaternion ℝ)) := Prod.ext rfl hx
    rw [h]
    exact hg x.1

/-- For an automorphism fixing I, normalization of a complex eigenline can
also fix I while making the standard quaternion summand invariant. -/
theorem exists_fixI_conjugate_preserves_quaternion (g : Aut)
    (hg : equiv g axisI = axisI) :
    ∃ b : Aut, equiv b axisI = axisI ∧ equiv (b * g * b⁻¹) axisI = axisI ∧
      ∀ x : Space, (equiv (b * g * b⁻¹) x).2 = 0 ↔ x.2 = 0 := by
  obtain ⟨v, c, hr, hi, hn, he⟩ := exists_fixI_unit_eigenvector g hg
  obtain ⟨b, _, hbi, hbv⟩ := exists_fixI_map_to_J v hr hi hn
  have hbi' : equiv b⁻¹ axisI = axisI := by
    rw [← hbi, equiv_inv_apply]
    exact hbi.symm
  have hbv' : equiv b⁻¹ axisJ = v := by rw [← hbv, equiv_inv_apply]
  have hI : equiv (b * g * b⁻¹) axisI = axisI := by
    rw [equiv_mul_apply, equiv_mul_apply, hbi', hg, hbi]
  have hJ : (equiv (b * g * b⁻¹) axisJ).2 = 0 := by
    rw [equiv_mul_apply, equiv_mul_apply, hbv', he, map_add, map_smul,
      map_smul, equiv_mul, hbi, hbv]
    simp [axisJ, axisI, mul]
  refine ⟨b, hbi, hI, ?_⟩
  exact quaternion_preservation_iff _
    (quaternion_preserved_of_axes _ (by rw [hI]; rfl) hJ)

/-- Every actual octonion automorphism has a conjugate fixing I and preserving
the standard quaternion subalgebra setwise. There is no invariant-H premise. -/
theorem exists_conjugate_preserves_quaternion (g : Aut) :
    ∃ a : Aut, equiv (a * g * a⁻¹) axisI = axisI ∧
      ∀ x : Space, (equiv (a * g * a⁻¹) x).2 = 0 ↔ x.2 = 0 := by
  obtain ⟨a, ha⟩ := exists_conjugate_fix_axisI g
  obtain ⟨b, _, hb, hH⟩ := exists_fixI_conjugate_preserves_quaternion (a * g * a⁻¹) ha
  have h : (b * a) * g * (b * a)⁻¹ = b * (a * g * a⁻¹) * b⁻¹ := by group
  refine ⟨b * a, ?_, ?_⟩
  · rw [h]
    exact hb
  · rw [h]
    exact hH

#check fixIComplexAction
#check exists_fixI_unit_eigenvector
#check exists_conjugate_preserves_quaternion

example : complexEmbed ![0, 0, Complex.I] = ((0 : Quaternion ℝ), ⟨0, 0, 0, -1⟩) := by
  ext <;> norm_num [complexEmbed] <;> rfl

example (z : ComplexCoordinates) : fixIComplexAction 1 rfl z = z :=
  complexProject_embed z

example : (equiv quaternionExchangeAut axisJ).2 ≠ 0 := by
  intro h
  have hh := congrArg (fun q : Quaternion ℝ => q.re) h
  norm_num [axisJ] at hh

example : ∃ a : Aut, equiv (a * quaternionExchangeAut * a⁻¹) axisI = axisI ∧
    ∀ x : Space, (equiv (a * quaternionExchangeAut * a⁻¹) x).2 = 0 ↔ x.2 = 0 :=
  exists_conjugate_preserves_quaternion _

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.fixIComplexAction
assert_pure_kernel PhysProof.Octonion.exists_fixI_eigenvector
assert_pure_kernel PhysProof.Octonion.exists_fixI_unit_eigenvector
assert_pure_kernel PhysProof.Octonion.quaternion_preservation_iff
assert_pure_kernel PhysProof.Octonion.exists_fixI_conjugate_preserves_quaternion
assert_pure_kernel PhysProof.Octonion.exists_conjugate_preserves_quaternion
#print axioms PhysProof.Octonion.exists_fixI_unit_eigenvector
#print axioms PhysProof.Octonion.exists_conjugate_preserves_quaternion
