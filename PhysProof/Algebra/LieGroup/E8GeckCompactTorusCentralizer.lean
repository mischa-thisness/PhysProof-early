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
open scoped TensorProduct Topology Matrix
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
    rw [forward_element (1 : ℂ) 0 (h : Algebra) skewAlgebra.zero_mem
      (cartan_dagger_fixed h.property)]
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
    LinearMap.smul_apply, Module.End.one_apply, sub_eq_zero] using! hp⟩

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
  simp only [tmul_sub, neg_tmul, tmul_add]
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
  have hfe : ⁅generators.f i,generators.e i⁆ = -generators.h i := by
    rw [← lie_skew (generators.f i) (generators.e i), (generators.sl2 i).lie_e_f]
  simp only [sub_lie, lie_add, lie_self, add_zero, hfe, (generators.sl2 i).lie_e_f]
  module

/-- Every displayed compact root-plane bracket is nonzero. -/
theorem plane_bracket_ne_zero (i : base.support) :
    ⁅compactSkewGenerator i, compactSymmetricGenerator i⁆ ≠ 0 := by
  rw [plane_bracket]
  apply smul_ne_zero (by norm_num : (2 : ℝ) ≠ 0)
  intro h
  have hh : generators.h' i = 0 := embedding_injective (by simpa only [map_zero] using h)
  exact (generators.sl2 i).h_ne_zero (congrArg Subtype.val hh)

/-- The actual alternating bracket detects the oriented area of a root-plane action. -/
theorem rotated_bracket (x y : Compact) (c s : ℝ) :
    ⁅c • x + s • y, c • y - s • x⁆ = (c*c+s*s) • ⁅x,y⁆ := by
  have hyx : ⁅y,x⁆ = -⁅x,y⁆ := (lie_skew y x).symm
  simp only [lie_sub, add_lie, smul_lie, lie_smul, lie_self, hyx, smul_zero,
    smul_neg]
  module

/-- Cartan fixation and bracket preservation force the simple-root scalar onto the unit circle. -/
theorem root_scalar_norm (f : Compact →ₗ⁅ℝ⁆ Compact)
    (hf : ∀ h : Cartan, f (embedding h) = embedding h) (i : base.support) (z : ℂ)
    (hz : splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) = z ⊗ₜ[ℝ] generators.e i) :
    ‖z‖ = 1 := by
  obtain ⟨hX, hY⟩ := root_scalar_axes f i z hz
  have hb : f ⁅compactSkewGenerator i,compactSymmetricGenerator i⁆ =
      ⁅compactSkewGenerator i,compactSymmetricGenerator i⁆ := by
    rw [plane_bracket, map_smul, hf]
  have ha := f.map_lie (x := compactSkewGenerator i) (y := compactSymmetricGenerator i)
  rw [hb, hX, hY, rotated_bracket] at ha
  have hs : z.re*z.re + z.im*z.im = 1 :=
    smul_left_injective ℝ (plane_bracket_ne_zero i) (by simpa only [one_smul] using ha.symm)
  rw [Complex.norm_def, Complex.normSq_apply, hs, Real.sqrt_one]

/-- Each centralizing element has an actual phase on every actual simple-root plane. -/
theorem centralizing_phases (g : IdentityAut) (hg : Centralizes g) :
    ∃ t : base.support → ℝ, ∀ i,
      compactAction g (compactSkewGenerator i) =
        Real.cos (t i) • compactSkewGenerator i + Real.sin (t i) • compactSymmetricGenerator i ∧
      compactAction g (compactSymmetricGenerator i) =
        Real.cos (t i) • compactSymmetricGenerator i - Real.sin (t i) • compactSkewGenerator i := by
  have hf := centralizing_fixes_cartan g hg
  have hT := splitEnd_fixes_cartan (compactAction g).toLieHom hf
  choose z hz using complex_simple_root_scalar _ hT
  have hn (i) : ‖z i‖ = 1 := root_scalar_norm _ hf i (z i) (hz i)
  refine ⟨fun i => (z i).arg, fun i => ?_⟩
  have hc : Real.cos (z i).arg = (z i).re := by
    simpa only [hn, one_mul] using (Complex.norm_mul_cos_arg (z i))
  have hs : Real.sin (z i).arg = (z i).im := by
    simpa only [hn, one_mul] using (Complex.norm_mul_sin_arg (z i))
  rw [hc, hs]
  exact root_scalar_axes _ i (z i) (hz i)

/-- The determinant-one Cartan matrix also has the actual right inverse. -/
theorem real_right_inverse :
    E8CartanGeometry.cartan * CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ) = 1 := by
  change (CartanMatrix.E₈.map (Int.castRingHom ℝ)) *
    (CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ)) = 1
  rw [← Matrix.map_mul, Matrix.mul_adjugate, E8CartanGeometry.integer_det, one_smul,
    Matrix.map_one _ (map_zero _) (map_one _)]

/-- Every prescribed family of eight root angles comes from actual coroot coordinates. -/
theorem angle_surjective (t : base.support → ℝ) :
    ∃ a : Fin 8 → ℝ, ∀ i, angle a i = t i := by
  refine ⟨CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ) *ᵥ (fun j => t (baseIndex j)), ?_⟩
  intro i
  obtain ⟨j, rfl⟩ := baseIndex_bijective.surjective i
  rw [angle_matrix, Matrix.mulVec_mulVec, real_right_inverse, Matrix.one_mulVec]

/-- Agreement on the two axes of every simple-root plane determines an actual automorphism. -/
theorem actions_equal_of_planes (g h : IdentityAut)
    (hX : ∀ i, compactAction g (compactSkewGenerator i) =
      compactAction h (compactSkewGenerator i))
    (hY : ∀ i, compactAction g (compactSymmetricGenerator i) =
      compactAction h (compactSymmetricGenerator i)) : g = h := by
  let f : Compact →ₗ⁅ℝ⁆ Compact :=
    (compactAction h).symm.toLieHom.comp (compactAction g).toLieHom
  have hx (i) : f (compactSkewGenerator i) = compactSkewGenerator i := by
    change (compactAction h).symm (compactAction g (compactSkewGenerator i)) = _
    rw [hX, LieEquiv.symm_apply_apply]
  have hy (i) : f (compactSymmetricGenerator i) = compactSymmetricGenerator i := by
    change (compactAction h).symm (compactAction g (compactSymmetricGenerator i)) = _
    rw [hY, LieEquiv.symm_apply_apply]
  apply compactAction_faithful
  intro x
  apply (compactAction h).symm.injective
  change (compactAction h).symm (compactAction g x) =
    (compactAction h).symm (compactAction h x)
  rw [LieEquiv.symm_apply_apply]
  exact determined_by_simple_planes f hx hy x

/-- Every globally commuting automorphism is the actual torus element with those root phases. -/
theorem centralizing_mem_torus (g : IdentityAut) (hg : Centralizes g) : g ∈ torusSubgroup := by
  obtain ⟨t, ht⟩ := centralizing_phases g hg
  obtain ⟨a, ha⟩ := angle_surjective t
  have he : g = cartanExp a := by
    apply actions_equal_of_planes
    · intro i
      rw [(ht i).1, (cartanExp_rotates a i).1, ha]
    · intro i
      rw [(ht i).2, (cartanExp_rotates a i).2, ha]
  exact (mem_torus_iff g).mpr ⟨a, he.symm⟩

/-- Full centralization is exactly membership in the constructed eight-circle subgroup. -/
theorem centralizes_iff_mem (g : IdentityAut) : Centralizes g ↔ g ∈ torusSubgroup :=
  ⟨centralizing_mem_torus g, fun hg _ ht => torus_commutes hg ht⟩

/-- Equality with Mathlib's actual group centralizer, including every connected component. -/
theorem centralizer_eq :
    Subgroup.centralizer (torusSubgroup : Set IdentityAut) = torusSubgroup := by
  ext g
  rw [Subgroup.mem_centralizer_iff, ← centralizes_iff_mem]
  exact ⟨fun h t ht => (h t ht).symm, fun h t ht => (h t ht).symm⟩

/-- No abelian supergroup is larger, even without a connectedness premise. -/
theorem maximal_abelian (H : Subgroup IdentityAut) (hTH : torusSubgroup ≤ H)
    (hcomm : ∀ g ∈ H, ∀ h ∈ H, g * h = h * g) : H = torusSubgroup := by
  apply le_antisymm _ hTH
  intro g hg
  exact centralizing_mem_torus g (fun t ht => hcomm g hg t (hTH ht))

/-- The nontrivial half-turn really belongs to the full centralizer. -/
theorem half_turn_control : Centralizes (cartanExp (Pi.single 2 Real.pi)) ∧
    cartanExp (Pi.single 2 Real.pi) ≠ 1 := by
  refine ⟨(centralizes_iff_mem _).mpr ?_, half_turn_ne_one⟩
  exact (mem_torus_iff _).mpr ⟨_, rfl⟩

/-- A proper actual centralizer gives an actual noncommuting ambient element and torus element. -/
theorem noncentralizing_control :
    ∃ g : IdentityAut, ∃ t ∈ torusSubgroup, g * t ≠ t * g := by
  by_contra! h
  apply torus_ne_top
  apply top_unique
  intro g _
  exact centralizing_mem_torus g (h g)

/-- Any strictly larger subgroup, connected or not, contains an actual noncommuting pair. -/
theorem larger_nonabelian (H : Subgroup IdentityAut) (hTH : torusSubgroup < H) :
    ∃ g ∈ H, ∃ h ∈ H, g * h ≠ h * g := by
  by_contra! hc
  exact hTH.ne (maximal_abelian H hTH.le hc).symm

#check centralizer_eq
#check maximal_abelian
example : Centralizes (cartanExp (Pi.single 2 Real.pi)) := half_turn_control.1
example : Subgroup.centralizer (torusSubgroup : Set IdentityAut) ≠ ⊤ := by
  rw [centralizer_eq]
  exact torus_ne_top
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
assert_pure_kernel plane_bracket_ne_zero
assert_pure_kernel rotated_bracket
assert_pure_kernel root_scalar_norm
assert_pure_kernel centralizing_phases
assert_pure_kernel real_right_inverse
assert_pure_kernel angle_surjective
assert_pure_kernel actions_equal_of_planes
assert_pure_kernel centralizing_mem_torus
assert_pure_kernel centralizes_iff_mem
assert_pure_kernel centralizer_eq
assert_pure_kernel maximal_abelian
assert_pure_kernel half_turn_control
assert_pure_kernel noncentralizing_control
assert_pure_kernel larger_nonabelian
#print axioms centralizer_eq
#print axioms maximal_abelian
#print axioms half_turn_control
#print axioms noncentralizing_control
#print axioms centralizing_phases
#print axioms root_scalar_axes
#print axioms centralizing_fixes_cartan
#print axioms complex_simple_root_scalar
end PhysProof.E8GeckCompactTorusCentralizer
