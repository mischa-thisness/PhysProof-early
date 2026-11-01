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
    change T (generators.baseSupp i h • ((1 : ℂ) ⊗ₜ[ℝ] generators.e i)) = _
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

#check centralizing_fixes_cartan
#check complex_simple_root_scalar
assert_pure_kernel Centralizes
assert_pure_kernel centralizing_fixes_cartan
assert_pure_kernel splitEnd_fixes_cartan
assert_pure_kernel coefficient_root_mem
assert_pure_kernel simple_root_scalar
assert_pure_kernel complex_simple_root_scalar
#print axioms centralizing_fixes_cartan
#print axioms complex_simple_root_scalar
end PhysProof.E8GeckCompactTorusCentralizer
