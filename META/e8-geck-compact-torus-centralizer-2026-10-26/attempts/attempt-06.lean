import PhysProof.Algebra.LieGroup.E8GeckCompactMaximalTorus

/-!
# The centralizer of the actual compact E8 torus

The Cartan is fixed pointwise by a commuting automorphism. Actual one-dimensional
split root spaces and real coefficient extraction then constrain the simple-root
planes. No global centralizer or classification theorem is assumed.
-/

noncomputable section
namespace PhysProof.E8GeckCompactTorusCentralizer
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRealStructure
open E8GeckRootIdentification E8GeckCompactDual E8GeckCompactAutomorphism
open E8GeckCompactDerivation E8GeckCompactExponential E8GeckCompactCartan
open E8GeckCompactComplexification E8GeckCompactSimplicity
open E8GeckCompactTorus E8GeckCompactMaximalTorus TensorProduct LieModule LieAlgebra
open scoped TensorProduct Topology
local instance : IsTriangularizable ℝ Cartan Algebra := cartan_triangularizable

/-- Commutation with every element of the actual eight-circle subgroup. -/
def Centralizes (g : IdentityAut) : Prop :=
  ∀ t ∈ torusSubgroup, g * t = t * g

/-- A commuting automorphism fixes each actual compact Cartan vector pointwise. -/
theorem centralizing_fixes_cartan (g : IdentityAut) (hg : Centralizes g) (h : Cartan) :
    compactAction g (embedding h) = embedding h := by
  let x := toCompact.symm (embedding h)
  obtain ⟨r, hr, hinj⟩ := local_exp_injective
  let t : ℝ := r / (2 * (‖x‖ + 1))
  have hd : 0 < 2 * (‖x‖ + 1) := by positivity
  have ht : 0 < t := div_pos hr hd
  have hx : ‖t • x‖ < r := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos ht]
    dsimp only [t]
    rw [div_mul_eq_mul_div, div_lt_iff₀ hd]
    nlinarith [norm_nonneg x]
  have he : equiv g.val (t • x) = t • x := by
    apply hinj _ _ (by simpa only [equiv_norm] using hx) hx
    rw [expVector_conjugation, hg _ (coroot_exp_mem h t), mul_inv_cancel_right]
  rw [map_smul] at he
  have hf : equiv g.val x = x := (smul_right_injective Space ht.ne') he
  change toCompact (equiv g.val x) = embedding h
  rw [hf, toCompact.apply_symm_apply]

/-- Fixing the imaginary compact Cartan fixes the split Cartan after complexification. -/
theorem splitEnd_fixes_cartan (f : Compact →ₗ⁅ℝ⁆ Compact)
    (hf : ∀ h : Cartan, f (embedding h) = embedding h) (h : Cartan) :
    splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] (h : Algebra)) = (1 : ℂ) ⊗ₜ[ℝ] (h : Algebra) := by
  have he : lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] embedding h) =
      Complex.I ⊗ₜ[ℝ] (h : Algebra) := by
    change forward ((1 : ℂ) ⊗ₜ[ℝ] element 0 (h : Algebra)
      skewAlgebra.zero_mem (cartan_dagger_fixed h.property)) = _
    rw [forward_element]
    simp only [tmul_zero, zero_add, mul_one]
  have hx := splitEnd_forward f ((1 : ℂ) ⊗ₜ[ℝ] embedding h)
  rw [complexHom_tmul, hf, he] at hx
  have ht : Complex.I ⊗ₜ[ℝ] (h : Algebra) =
      Complex.I • ((1 : ℂ) ⊗ₜ[ℝ] (h : Algebra)) := by
    rw [smul_tmul', smul_eq_mul, mul_one]
  rw [ht, map_smul] at hx
  exact (smul_right_injective SplitComplex Complex.I_ne_zero) hx

-- The named split tensor Lie instance is the actual scalar-extension instance.
set_option backward.isDefEq.respectTransparency false in
/-- A coefficient map sends the actual transformed simple root into its real root space. -/
theorem coefficient_root_mem (T : SplitComplex →ₗ⁅ℂ⁆ SplitComplex)
    (hT : ∀ h : Cartan, T ((1 : ℂ) ⊗ₜ[ℝ] (h : Algebra)) =
      (1 : ℂ) ⊗ₜ[ℝ] (h : Algebra))
    (P : SplitComplex →ₗ[ℝ] Algebra)
    (hP : ∀ h : Algebra, ∀ u, P ⁅(1 : ℂ) ⊗ₜ[ℝ] h,u⁆ = ⁅h,P u⁆)
    (i : base.support) : P (T ((1 : ℂ) ⊗ₜ[ℝ] generators.e i)) ∈
      rootSpace Cartan (generators.baseSupp' i).val := by
  change P (T ((1 : ℂ) ⊗ₜ[ℝ] generators.e i)) ∈
    genWeightSpace Algebra (generators.baseSupp i)
  apply (mem_genWeightSpace _ _ _).mpr
  intro h
  have he : ⁅(1 : ℂ) ⊗ₜ[ℝ] (h : Algebra), T ((1 : ℂ) ⊗ₜ[ℝ] generators.e i)⁆ =
      generators.baseSupp i h • T ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) := by
    rw [← hT h, ← T.map_lie]
    rw [LieAlgebra.ExtendScalars.bracket_tmul, one_mul]
    have hroot : ⁅(h : Algebra), generators.e i⁆ =
        generators.baseSupp i h • generators.e i :=
      (generators.baseSupp_apply_smul_e i h).symm
    rw [hroot]
    rw [tmul_smul]
    exact (T.toLinearMap.restrictScalars ℝ).map_smul _ _
  have hp := congrArg P he
  rw [hP, map_smul] at hp
  exact ⟨1, by simpa only [pow_one, LinearMap.sub_apply, toEnd_apply_apply,
    LinearMap.smul_apply, Module.End.one_apply, sub_eq_zero] using hp⟩

/-- Every vector in an actual simple-root space is a scalar multiple of its nonzero generator. -/
theorem simple_root_scalar (i : base.support) (x : Algebra)
    (hx : x ∈ rootSpace Cartan (generators.baseSupp' i).val) :
    ∃ a : ℝ, x = a • generators.e i := by
  let α := generators.baseSupp' i
  have hm : generators.e i ∈ rootSpace Cartan α.val := by
    change generators.e i ∈ genWeightSpace Algebra (generators.baseSupp i)
    exact (mem_genWeightSpace _ _ _).mpr fun h => ⟨1, by simp⟩
  let v : rootSpace Cartan α.val := ⟨generators.e i, hm⟩
  have hv : v ≠ 0 := by
    intro hz
    exact (generators.sl2 i).e_ne_zero (congrArg Subtype.val hz)
  obtain ⟨a, ha⟩ := (finrank_eq_one_iff_of_nonzero' v hv).mp
    (actual_rootSpace_dimension α) ⟨x, hx⟩
  exact ⟨a, (congrArg Subtype.val ha).symm⟩

set_option backward.isDefEq.respectTransparency false in
/-- The complex scalar on an actual simple root is earned from its two real coefficients. -/
theorem complex_simple_root_scalar (T : SplitComplex →ₗ⁅ℂ⁆ SplitComplex)
    (hT : ∀ h : Cartan, T ((1 : ℂ) ⊗ₜ[ℝ] (h : Algebra)) =
      (1 : ℂ) ⊗ₜ[ℝ] (h : Algebra)) (i : base.support) :
    ∃ z : ℂ, T ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) = z ⊗ₜ[ℝ] generators.e i := by
  obtain ⟨a, ha⟩ := simple_root_scalar i _
    (coefficient_root_mem T hT realPart realPart_lie i)
  obtain ⟨b, hb⟩ := simple_root_scalar i _
    (coefficient_root_mem T hT imagPart imagPart_lie i)
  refine ⟨a + b * Complex.I, ?_⟩
  rw [← real_imag_decomposition (T _), ha, hb, ← smul_tmul, ← smul_tmul, ← add_tmul]
  simp only [Complex.real_smul, mul_one]

/-- Real coefficient extraction on the actual compact complexification. -/
def compactRe : CompactComplex →ₗ[ℝ] Compact :=
  (TensorProduct.lid ℝ Compact).toLinearMap.comp
    (TensorProduct.map Complex.reLm LinearMap.id)

/-- Imaginary coefficient extraction on the actual compact complexification. -/
def compactIm : CompactComplex →ₗ[ℝ] Compact :=
  (TensorProduct.lid ℝ Compact).toLinearMap.comp
    (TensorProduct.map Complex.imLm LinearMap.id)

@[simp] theorem compactRe_tmul (z : ℂ) (x : Compact) :
    compactRe (z ⊗ₜ[ℝ] x) = z.re • x := rfl

@[simp] theorem compactIm_tmul (z : ℂ) (x : Compact) :
    compactIm (z ⊗ₜ[ℝ] x) = z.im • x := rfl

set_option backward.isDefEq.respectTransparency false in
/-- The complex simple-root eigenvector is the actual combination of its two compact axes. -/
theorem simple_root_tensor (i : base.support) :
    lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] compactSkewGenerator i -
      Complex.I ⊗ₜ[ℝ] compactSymmetricGenerator i) =
      (2 : ℂ) ⊗ₜ[ℝ] generators.e i := by
  rw [map_sub, skew_generator_control, symmetric_generator_image, Complex.I_mul_I]
  simp only [tmul_sub, neg_tmul, tmul_add, sub_neg_eq_add]
  rw [show (2 : ℂ) = 1 + 1 by norm_num, add_tmul]
  abel

set_option backward.isDefEq.respectTransparency false in
/-- A split root scalar determines both actual real compact axes. -/
theorem root_scalar_axes (f : Compact →ₗ⁅ℝ⁆ Compact) (i : base.support) (z : ℂ)
    (hz : splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) = z ⊗ₜ[ℝ] generators.e i) :
    f (compactSkewGenerator i) =
      z.re • compactSkewGenerator i + z.im • compactSymmetricGenerator i ∧
    f (compactSymmetricGenerator i) =
      z.re • compactSymmetricGenerator i - z.im • compactSkewGenerator i := by
  have ht : (2 : ℂ) ⊗ₜ[ℝ] generators.e i =
      (2 : ℂ) • ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) := by
    rw [smul_tmul', smul_eq_mul, mul_one]
  have he : complexHom f ((1 : ℂ) ⊗ₜ[ℝ] compactSkewGenerator i -
      Complex.I ⊗ₜ[ℝ] compactSymmetricGenerator i) =
      z • ((1 : ℂ) ⊗ₜ[ℝ] compactSkewGenerator i -
      Complex.I ⊗ₜ[ℝ] compactSymmetricGenerator i) := by
    apply lieEquivalence.injective
    change lieEquivalence _ = lieEquivalence _
    rw [← splitEnd_forward, map_smul, simple_root_tensor, ht, map_smul, hz]
    simp only [smul_tmul', smul_eq_mul, mul_one]
    congr 1
    ring
  rw [map_sub, complexHom_tmul, complexHom_tmul, smul_sub,
    smul_tmul', smul_tmul', smul_eq_mul, smul_eq_mul, mul_one] at he
  have hr := congrArg compactRe he
  have hi := congrArg compactIm he
  simp only [map_sub, compactRe_tmul, Complex.one_re, Complex.I_re,
    Complex.mul_re, Complex.I_im, mul_zero, mul_one, sub_zero,
    zero_sub, one_smul, zero_smul, neg_smul, sub_neg_eq_add] at hr
  simp only [map_sub, compactIm_tmul, Complex.one_im, Complex.I_im,
    Complex.mul_im, Complex.I_re, mul_zero, mul_one, add_zero,
    zero_smul, one_smul, zero_sub] at hi
  exact ⟨hr, by simpa only [neg_neg, neg_sub] using congrArg Neg.neg hi⟩

/-- The area form on every compact simple-root plane is a nonzero actual Cartan bracket. -/
theorem plane_bracket (i : base.support) :
    ⁅compactSkewGenerator i, compactSymmetricGenerator i⁆ =
      (2 : ℝ) • embedding (generators.h' i) := by
  apply Subtype.ext
  change ⁅block (generators.e i - generators.f i) 0,
      block 0 (generators.e i + generators.f i)⁆ =
    (2 : ℝ) • block 0 (generators.h i)
  rw [block_lie, ← block_smul]
  simp only [lie_zero, zero_lie, sub_zero, smul_zero]
  congr 1
  simp only [sub_lie, lie_add, lie_self, zero_add, add_zero,
    lie_skew (generators.f i) (generators.e i), (generators.sl2 i).lie_e_f]
  trace_state
  module

#check centralizing_fixes_cartan
#check complex_simple_root_scalar
assert_pure_kernel Centralizes
assert_pure_kernel centralizing_fixes_cartan
assert_pure_kernel splitEnd_fixes_cartan
assert_pure_kernel coefficient_root_mem
assert_pure_kernel simple_root_scalar
assert_pure_kernel complex_simple_root_scalar
assert_pure_kernel compactRe
assert_pure_kernel compactIm
assert_pure_kernel compactRe_tmul
assert_pure_kernel compactIm_tmul
assert_pure_kernel simple_root_tensor
assert_pure_kernel root_scalar_axes
assert_pure_kernel plane_bracket
#print axioms root_scalar_axes
#print axioms centralizing_fixes_cartan
#print axioms complex_simple_root_scalar
end PhysProof.E8GeckCompactTorusCentralizer
