import PhysProof.Algebra.LieGroup.E8GeckCompactExponential
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.FDeriv
import Mathlib.LinearAlgebra.Projection

/-!
# A local complement slice for the actual compact E8 automorphisms

The linear bracket defect has precisely the actual derivations as its kernel.
A genuine complementary subspace has a quantitative defect bound; the exact
quadratic bracket equation therefore excludes small complementary motions.
The ambient inverse function theorem then supplies local exponential coverage.
No assertion about all automorphisms being connected, or group simplicity, is made.
-/

noncomputable section
namespace PhysProof.E8GeckCompactLocalSlice
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open scoped Topology

abbrev Operator := Space →L[ℝ] Space
abbrev Bilinear := Space →L[ℝ] Space →L[ℝ] Space

local instance : NormedAlgebra ℚ Operator := NormedAlgebra.restrictScalars ℚ ℝ _

/-- The linear part of the actual bracket-preserving equation at the identity. -/
def defect : Operator →L[ℝ] Bilinear := LinearMap.toContinuousLinearMap {
  toFun T :=
    (ContinuousLinearMap.compL ℝ Space Space Space T).comp continuousBracket -
      continuousBracket.comp T -
      ((ContinuousLinearMap.compL ℝ Space Space Space).flip T).comp continuousBracket
  map_add' T S := by
    ext x y
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.compL_apply, ContinuousLinearMap.flip_apply,
      ContinuousLinearMap.add_apply, map_add]
    abel
  map_smul' c T := by
    ext x y
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.compL_apply, ContinuousLinearMap.flip_apply,
      ContinuousLinearMap.smul_apply, map_smul, RingHom.id_apply, smul_sub] }

@[simp] theorem defect_apply (T : Operator) (x y : Space) :
    defect T x y = T ⁅x, y⁆ - ⁅T x, y⁆ - ⁅x, T y⁆ := rfl

/-- The genuine linear kernel, before choosing any complement. -/
def kernel : Submodule ℝ Operator := LinearMap.ker defect.toLinearMap

theorem mem_kernel_iff (T : Operator) : T ∈ kernel ↔
    ∀ x y, T ⁅x, y⁆ = ⁅x, T y⁆ + ⁅T x, y⁆ := by
  change defect T = 0 ↔ _
  constructor
  · intro h x y
    have he := congrArg (fun b : Bilinear => b x y) h
    simp only [defect_apply, ContinuousLinearMap.zero_apply] at he
    exact sub_eq_iff_eq_add.mp (sub_eq_zero.mp he)
  · intro h
    ext x y
    simp only [defect_apply, ContinuousLinearMap.zero_apply]
    rw [h]
    abel

theorem continuousOperator_mem_kernel (D : Derivation) : continuousOperator D ∈ kernel :=
  (mem_kernel_iff _).mpr D.apply_lie_eq_add

/-- A point of the actual kernel, with its derivation structure recovered from the equation. -/
def kernelDerivation (X : kernel) : Derivation where
  toLinearMap := (X : Operator).toLinearMap
  leibniz' x y := by
    change (X : Operator) ⁅x, y⁆ = ⁅x, (X : Operator) y⁆ - ⁅y, (X : Operator) x⁆
    rw [(mem_kernel_iff _).mp X.property, sub_eq_add_neg, lie_skew]

@[simp] theorem continuousOperator_kernelDerivation (X : kernel) :
    continuousOperator (kernelDerivation X) = X := rfl

theorem kernel_eq_derivation_image (T : Operator) :
    T ∈ kernel ↔ ∃ D : Derivation, continuousOperator D = T := by
  constructor
  · intro h
    exact ⟨kernelDerivation ⟨T,h⟩, rfl⟩
  · rintro ⟨D,rfl⟩
    exact continuousOperator_mem_kernel D

/-- The exact nonlinear remainder of the bracket-preserving equation. -/
def quadratic (T : Operator) : Bilinear :=
  ((continuousBracket.comp T).flip.comp T).flip

@[simp] theorem quadratic_apply (T : Operator) (x y : Space) :
    quadratic T x y = ⁅T x, T y⁆ := rfl

theorem norm_quadratic_le (T : Operator) :
    ‖quadratic T‖ ≤ ‖continuousBracket‖ * ‖T‖ ^ 2 := by
  calc
    ‖quadratic T‖ = ‖(continuousBracket.comp T).flip.comp T‖ :=
      ContinuousLinearMap.opNorm_flip _
    _ ≤ ‖(continuousBracket.comp T).flip‖ * ‖T‖ :=
      ContinuousLinearMap.opNorm_comp_le _ _
    _ = ‖continuousBracket.comp T‖ * ‖T‖ := by rw [ContinuousLinearMap.opNorm_flip]
    _ ≤ (‖continuousBracket‖ * ‖T‖) * ‖T‖ :=
      mul_le_mul_of_nonneg_right (ContinuousLinearMap.opNorm_comp_le _ _) (norm_nonneg _)
    _ = ‖continuousBracket‖ * ‖T‖ ^ 2 := by ring

theorem defect_eq_quadratic_of_preserves (T : Operator)
    (hT : ∀ x y, (1 + T : Operator) ⁅x, y⁆ = ⁅(1 + T : Operator) x, (1 + T : Operator) y⁆) :
    defect T = quadratic T := by
  ext x y
  have h := hT x y
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.one_apply,
    add_lie, lie_add] at h
  simp only [defect_apply, quadratic_apply]
  calc
    T ⁅x, y⁆ - ⁅T x, y⁆ - ⁅x, T y⁆ =
        (⁅x, y⁆ + T ⁅x, y⁆) -
          (⁅x, y⁆ + ⁅x, T y⁆ + (⁅T x, y⁆ + ⁅T x, T y⁆)) + ⁅T x, T y⁆ := by abel
    _ = ⁅T x, T y⁆ := by rw [h]; abel

/-- Choose a complementary subspace; its existence uses only finite-dimensional linear algebra. -/
def complement : Submodule ℝ Operator := Classical.choose kernel.exists_isCompl

theorem isCompl_kernel_complement : IsCompl kernel complement :=
  Classical.choose_spec kernel.exists_isCompl

theorem complement_defect_injective :
    Function.Injective (defect.toLinearMap.comp complement.subtype) := by
  apply LinearMap.ker_eq_bot.mp
  apply eq_bot_iff.mpr
  intro X hX
  have hk : (X : Operator) ∈ kernel := hX
  have hz : (X : Operator) = 0 :=
    Submodule.disjoint_def.mp isCompl_kernel_complement.disjoint _ hk X.property
  exact Subtype.ext hz

/-- The actual complementary defect is bounded below; no spectral estimate is assumed. -/
theorem complement_defect_bound : ∃ c : ℝ, 0 < c ∧
    ∀ T ∈ complement, ‖T‖ ≤ c * ‖defect T‖ := by
  obtain ⟨c,hc,h⟩ := (defect.toLinearMap.comp complement.subtype).injective_iff_antilipschitz.mp
    complement_defect_injective
  refine ⟨c, hc, fun T hT => ?_⟩
  have hb := h.le_mul_dist ⟨T,hT⟩ 0
  simpa only [dist_zero_right, map_zero, LinearMap.comp_apply, Submodule.subtype_apply,
    ContinuousLinearMap.coe_coe, Submodule.coe_norm] using hb

/-- Exact bracket preservation cannot have a sufficiently small nonzero complement component. -/
theorem complement_rigidity : ∃ r : ℝ, 0 < r ∧ ∀ T ∈ complement, ‖T‖ < r →
    (∀ x y, (1 + T : Operator) ⁅x, y⁆ = ⁅(1 + T : Operator) x, (1 + T : Operator) y⁆) → T = 0 := by
  obtain ⟨c,hc,hbound⟩ := complement_defect_bound
  refine ⟨(c * (‖continuousBracket‖ + 1))⁻¹, inv_pos.mpr (by positivity), ?_⟩
  intro T hT hr hpres
  have hb := hbound T hT
  rw [defect_eq_quadratic_of_preserves T hpres] at hb
  have hq := norm_quadratic_le T
  have hn := norm_nonneg T
  have hcB : 0 < c * (‖continuousBracket‖ + 1) := by positivity
  have hr' : ‖T‖ * (c * (‖continuousBracket‖ + 1)) < 1 :=
    (lt_div_iff₀ hcB).mp (by simpa only [one_div] using hr)
  apply norm_eq_zero.mp
  by_contra hne
  have hp : 0 < ‖T‖ := lt_of_le_of_ne hn (Ne.symm hne)
  have hb' : ‖T‖ ≤ c * (‖continuousBracket‖ * ‖T‖ ^ 2) :=
    hb.trans (mul_le_mul_of_nonneg_left hq hc.le)
  nlinarith [mul_pos hp (sub_pos.mpr hr')]

/-- Continuous projection to the actual derivation kernel. -/
def kernelProjection : Operator →L[ℝ] kernel :=
  LinearMap.toContinuousLinearMap (kernel.linearProjOfIsCompl complement isCompl_kernel_complement)

/-- The same projection as an ambient operator. -/
-- RC2 DEFINITION-BODY RESPELLING (type unchanged; flagged for Mischa's review, 2026-10-30).
-- 4.30 `Submodule.IsCompl.projection hpq` (implicit `{p q}`, 4.30
-- Mathlib/LinearAlgebra/Projection.lean:144,150) became `Submodule.projection p q hpq` with `p q`
-- explicit (RC2 Projection.lean:137); its deprecated alias (:795) keeps `p q` explicit, so the
-- 4.30 text cannot elaborate. The value is the same map in both versions, checked by `rfl`
-- against `p.subtype ∘ₗ (LinearMap.fst ℝ p q ∘ₗ ↑(prodEquivOfIsCompl p q h).symm)`
-- (META/claude-e8-rc2-batch3-2026-10-30/sameness/).
def projectKernel : Operator →L[ℝ] Operator :=
  LinearMap.toContinuousLinearMap (Submodule.projection kernel complement isCompl_kernel_complement)

/-- Continuous projection to the chosen complement. -/
-- RC2 DEFINITION-BODY RESPELLING (type unchanged; flagged for Mischa's review), as for
-- `projectKernel`.
def projectComplement : Operator →L[ℝ] Operator :=
  LinearMap.toContinuousLinearMap
    (Submodule.projection complement kernel isCompl_kernel_complement.symm)

/-- This is a tautology of construction: both maps use the same chosen projection.
The substantive estimates are `complement_defect_bound` and `complement_rigidity`. -/
@[simp] theorem kernelProjection_coe (T : Operator) :
    (kernelProjection T : Operator) = projectKernel T := rfl

theorem projectComplement_mem (T : Operator) : projectComplement T ∈ complement :=
  Submodule.IsCompl.projection_apply_mem isCompl_kernel_complement.symm T

theorem projection_sum (T : Operator) : projectKernel T + projectComplement T = T :=
  Submodule.IsCompl.projection_add_projection_eq_self isCompl_kernel_complement T

/-- The ambient polynomial-complement slice, with a genuine exponential kernel factor. -/
def slice (T : Operator) : Operator :=
  NormedSpace.exp (projectKernel T) * (1 + projectComplement T)

@[simp] theorem slice_zero : slice 0 = 1 := by simp [slice]

/-- Both splitting directions enter: the strict derivative of the ambient slice is the identity. -/
theorem slice_strict_derivative : HasStrictFDerivAt slice
    (ContinuousLinearEquiv.refl ℝ Operator : Operator →L[ℝ] Operator) 0 := by
  have he : HasStrictFDerivAt (fun T => NormedSpace.exp (projectKernel T)) projectKernel 0 := by
    have h0 : HasStrictFDerivAt NormedSpace.exp (1 : Operator →L[ℝ] Operator)
        (projectKernel 0) := by simpa using (@hasStrictFDerivAt_exp_zero ℝ Operator _ _ _ _)
    -- RC2: Lean core `simpa ... using e` now closes at reducible transparency
    -- (Lean/Elab/Tactic/Simpa.lean:121,164-166; Init/Tactics.lean:814-816); 4.30 closed at the
    -- ambient default. `1 ∘SL projectKernel` and `projectKernel` agree only by unfolding.
    -- `using!` is RC2's opt-in for the 4.30 close (Init/Tactics.lean:816).
    simpa using! h0.comp 0 projectKernel.hasStrictFDerivAt
  have hq : HasStrictFDerivAt (fun T => (1 : Operator) + projectComplement T)
      projectComplement 0 := by
    simpa using projectComplement.hasStrictFDerivAt.const_add (1 : Operator)
  -- RC2: Mathlib `convert` now runs `congr!` with `Convert.CheapConfig` (reducible
  -- postTransparency, Mathlib/Tactic/Convert.lean:80-86,119-125), so the side goal
  -- `slice = (fun T => ..) * ..` is no longer closed by `rfl`; `convert!` is RC2's opt-in for the
  -- 4.30 default-transparency close (Convert.ExpensiveConfig, Convert.lean:104-109,182).
  convert! he.mul' hq using 1
  apply ContinuousLinearMap.ext
  intro T
  simpa using (projection_sum T).symm.trans (add_comm _ _)

/-- The genuine ambient open partial homeomorphism supplied by the inverse function theorem. -/
def sliceChart : OpenPartialHomeomorph Operator Operator :=
  slice_strict_derivative.toOpenPartialHomeomorph slice

@[simp] theorem sliceChart_apply (T : Operator) : sliceChart T = slice T := rfl

theorem zero_mem_sliceChart_source : (0 : Operator) ∈ sliceChart.source :=
  slice_strict_derivative.mem_toOpenPartialHomeomorph_source

theorem one_mem_sliceChart_target : (1 : Operator) ∈ sliceChart.target := by
  -- RC2: reducible `simpa` close cannot unfold the def `sliceChart`; `using!` as above.
  simpa using! slice_strict_derivative.image_mem_toOpenPartialHomeomorph_target

/-- The ambient local inverse is a concrete choice from the earned inverse function theorem. -/
def sliceInverse : Operator → Operator :=
  slice_strict_derivative.localInverse slice (ContinuousLinearEquiv.refl ℝ Operator) 0

@[simp] theorem sliceInverse_one : sliceInverse 1 = 0 := by
  -- RC2: reducible `simpa` close cannot unfold the def `sliceInverse`; `using!` as above.
  simpa only [slice_zero] using! slice_strict_derivative.localInverse_apply_image

theorem sliceInverse_strict_derivative : HasStrictFDerivAt sliceInverse
    (ContinuousLinearEquiv.refl ℝ Operator : Operator →L[ℝ] Operator) 1 := by
  -- RC2: reducible `simpa` close cannot unfold the def `sliceInverse`; `using!` as above.
  simpa only [slice_zero, ContinuousLinearEquiv.refl_symm] using!
    slice_strict_derivative.to_localInverse

theorem slice_right_inverse : ∀ᶠ A in 𝓝 (1 : Operator), slice (sliceInverse A) = A := by
  -- RC2: reducible `simpa` close cannot unfold the def `sliceInverse`; `using!` as above.
  simpa only [slice_zero] using! slice_strict_derivative.eventually_right_inverse

theorem slice_exponential_factor (T : Operator) :
    NormedSpace.exp (projectKernel T) = expOperator (kernelDerivation (kernelProjection T)) 1 := by
  simp only [expOperator, one_smul, continuousOperator_kernelDerivation, kernelProjection_coe]

/-- Cancellation uses the actual exponential automorphism, not an assumed matrix logarithm. -/
theorem slice_preserves_implies_complement_preserves (T : Operator)
    (h : ∀ x y, slice T ⁅x, y⁆ = ⁅slice T x, slice T y⁆) :
    ∀ x y, (1 + projectComplement T : Operator) ⁅x, y⁆ =
      ⁅(1 + projectComplement T : Operator) x, (1 + projectComplement T : Operator) y⁆ := by
  intro x y
  apply (equiv (expAut (kernelDerivation (kernelProjection T)) 1)).injective
  change expOperator _ 1 _ = expOperator _ 1 _
  rw [expOperator_lie]
  have hh := h x y
  simpa only [slice, slice_exponential_factor, ContinuousLinearMap.mul_apply] using hh

/-- Near the identity, every actual bracket-preserver has zero complementary coordinate. -/
theorem local_complement_vanishes : ∀ᶠ A in 𝓝 (1 : Operator),
    (∀ x y, A ⁅x, y⁆ = ⁅A x, A y⁆) → projectComplement (sliceInverse A) = 0 := by
  obtain ⟨r,hr,hrigid⟩ := complement_rigidity
  have hsmall : ∀ᶠ A in 𝓝 (1 : Operator), ‖projectComplement (sliceInverse A)‖ < r := by
    have hc := projectComplement.continuous.continuousAt.comp
      sliceInverse_strict_derivative.continuousAt
    have hn := hc.norm.eventually (gt_mem_nhds (show ‖projectComplement (sliceInverse 1)‖ < r by
      simpa using hr))
    exact hn
  filter_upwards [slice_right_inverse, hsmall] with A hA hsmall hpres
  apply hrigid _ (projectComplement_mem _) hsmall
  apply slice_preserves_implies_complement_preserves
  simpa only [hA] using hpres

/-- A continuous local coordinate in the actual derivation kernel. -/
def localGenerator (A : Operator) : kernel := kernelProjection (sliceInverse A)

@[simp] theorem localGenerator_one : localGenerator 1 = 0 := by simp [localGenerator]

theorem localGenerator_continuousAt : ContinuousAt localGenerator (1 : Operator) :=
  kernelProjection.continuous.continuousAt.comp sliceInverse_strict_derivative.continuousAt

/-- All actual bracket-preservers in an ambient neighborhood have the local exponential formula. -/
theorem local_exponential_formula : ∀ᶠ A in 𝓝 (1 : Operator),
    (∀ x y, A ⁅x, y⁆ = ⁅A x, A y⁆) →
      expOperator (kernelDerivation (localGenerator A)) 1 = A := by
  filter_upwards [slice_right_inverse, local_complement_vanishes] with A hA hz hpres
  calc
    expOperator (kernelDerivation (localGenerator A)) 1 =
        NormedSpace.exp (projectKernel (sliceInverse A)) := (slice_exponential_factor _).symm
    _ = slice (sliceInverse A) := by rw [slice, hz hpres, add_zero, mul_one]
    _ = A := hA

/-- The concrete actual automorphism group is locally covered by the earned exponentials. -/
theorem aut_local_exponential : ∀ᶠ g : Aut in 𝓝 1,
    expAut (kernelDerivation (localGenerator (g.val : Operator))) 1 = g := by
  have hc : Continuous (fun g : Aut => (g.val : Operator)) :=
    Units.continuous_val.comp continuous_subtype_val
  have he := (hc.continuousAt (x := (1 : Aut))).eventually local_exponential_formula
  filter_upwards [he] with g hg
  apply Subtype.ext
  apply Units.ext
  exact hg g.property

/-- Kernel coordinates are unchanged by projection. -/
@[simp] theorem kernelProjection_left (X : kernel) : kernelProjection X = X :=
  Submodule.linearProjOfIsCompl_apply_left isCompl_kernel_complement X

@[simp] theorem projectKernel_left (X : kernel) : projectKernel X = X :=
  congrArg Subtype.val (kernelProjection_left X)

@[simp] theorem projectComplement_left (X : kernel) : projectComplement X = 0 :=
  (Submodule.IsCompl.projection_apply_eq_zero_iff isCompl_kernel_complement.symm).mpr X.property

/-- Restricting the ambient slice to the kernel recovers exactly the earned exponential. -/
theorem slice_kernel (X : kernel) : slice X = expOperator (kernelDerivation X) 1 := by
  simp only [slice, projectKernel_left, projectComplement_left, add_zero, mul_one,
    expOperator, one_smul, continuousOperator_kernelDerivation]

/-- The local coordinate is also a left inverse on sufficiently small actual derivations. -/
theorem localGenerator_left_inverse : ∀ᶠ X : kernel in 𝓝 0,
    localGenerator (expOperator (kernelDerivation X) 1) = X := by
  have hc : Continuous (fun X : kernel => (X : Operator)) := continuous_subtype_val
  have he := (hc.continuousAt (x := (0 : kernel))).eventually
    slice_strict_derivative.eventually_left_inverse
  filter_upwards [he] with X hX
  change sliceInverse (slice (X : Operator)) = X at hX
  change kernelProjection (sliceInverse (expOperator (kernelDerivation X) 1)) = X
  rw [← slice_kernel X, hX, kernelProjection_left]

/-- Fixed-time exponential injectivity is local and follows from the earned local inverse. -/
theorem exponential_locally_injective : ∃ U ∈ 𝓝 (0 : kernel),
    Set.InjOn (fun X : kernel => expOperator (kernelDerivation X) 1) U := by
  refine ⟨{X | localGenerator (expOperator (kernelDerivation X) 1) = X},
    localGenerator_left_inverse, ?_⟩
  intro X hX Y hY hXY
  exact hX.symm.trans ((congrArg localGenerator hXY).trans hY)

/-- The identity direction has nonzero bracket defect in this actual nonabelian algebra. -/
theorem defect_identity_control : defect (1 : Operator) = -continuousBracket := by
  ext x y
  simp only [defect_apply, ContinuousLinearMap.one_apply, ContinuousLinearMap.neg_apply]
  change ⁅x, y⁆ - ⁅x, y⁆ - ⁅x, y⁆ = -⁅x, y⁆
  abel

theorem identity_not_kernel_control : (1 : Operator) ∉ kernel := by
  intro h
  obtain ⟨D,hD⟩ := (kernel_eq_derivation_image 1).mp h
  apply identity_not_derivation
  exact ⟨D, congrArg ContinuousLinearMap.toLinearMap hD⟩

/-- The kernel has a genuinely nonzero direction, witnessed by the actual skew/Cartan bracket. -/
theorem nonzero_kernel_control : ∃ X : kernel, X ≠ 0 := by
  let X : kernel := ⟨continuousOperator (innerEquiv skewVector),
    continuousOperator_mem_kernel _⟩
  refine ⟨X, ?_⟩
  intro h
  have he := congrArg (fun Y : kernel => (Y : Operator) cartanVector) h
  change continuousOperator (innerEquiv skewVector) cartanVector = 0 at he
  rw [continuousOperator_apply, innerEquiv_apply] at he
  exact bracket_control he

/-- Bracket preservation alone includes the zero map; the local statement does not globalize. -/
theorem zero_map_control :
    (∀ x y : Space, (0 : Operator) ⁅x, y⁆ = ⁅(0 : Operator) x, (0 : Operator) y⁆) ∧
      ¬ ∃ g : Aut, (g.val : Operator) = 0 := by
  refine ⟨by simp, ?_⟩
  rintro ⟨g,hg⟩
  have hz (x : Space) : equiv g x = 0 := by
    change (g.val : Operator) x = 0
    rw [hg, ContinuousLinearMap.zero_apply]
  have hx : skewVector = 0 := (equiv g).injective ((hz _).trans (map_zero _).symm)
  exact bracket_control (by rw [hx, zero_lie])

#check kernel_eq_derivation_image
#check complement_rigidity
#check sliceChart
#check aut_local_exponential
#check exponential_locally_injective

assert_pure_kernel Operator
assert_pure_kernel Bilinear
assert_pure_kernel defect
assert_pure_kernel defect_apply
assert_pure_kernel kernel
assert_pure_kernel mem_kernel_iff
assert_pure_kernel continuousOperator_mem_kernel
assert_pure_kernel kernelDerivation
assert_pure_kernel continuousOperator_kernelDerivation
assert_pure_kernel kernel_eq_derivation_image
assert_pure_kernel quadratic
assert_pure_kernel quadratic_apply
assert_pure_kernel norm_quadratic_le
assert_pure_kernel defect_eq_quadratic_of_preserves
assert_pure_kernel complement
assert_pure_kernel isCompl_kernel_complement
assert_pure_kernel complement_defect_injective
assert_pure_kernel complement_defect_bound
assert_pure_kernel complement_rigidity
assert_pure_kernel kernelProjection
assert_pure_kernel projectKernel
assert_pure_kernel projectComplement
assert_pure_kernel kernelProjection_coe
assert_pure_kernel projectComplement_mem
assert_pure_kernel projection_sum
assert_pure_kernel slice
assert_pure_kernel slice_zero
assert_pure_kernel slice_strict_derivative
assert_pure_kernel sliceChart
assert_pure_kernel sliceChart_apply
assert_pure_kernel zero_mem_sliceChart_source
assert_pure_kernel one_mem_sliceChart_target
assert_pure_kernel sliceInverse
assert_pure_kernel sliceInverse_one
assert_pure_kernel sliceInverse_strict_derivative
assert_pure_kernel slice_right_inverse
assert_pure_kernel slice_exponential_factor
assert_pure_kernel slice_preserves_implies_complement_preserves
assert_pure_kernel local_complement_vanishes
assert_pure_kernel localGenerator
assert_pure_kernel localGenerator_one
assert_pure_kernel localGenerator_continuousAt
assert_pure_kernel local_exponential_formula
assert_pure_kernel aut_local_exponential
assert_pure_kernel kernelProjection_left
assert_pure_kernel projectKernel_left
assert_pure_kernel projectComplement_left
assert_pure_kernel slice_kernel
assert_pure_kernel localGenerator_left_inverse
assert_pure_kernel exponential_locally_injective
assert_pure_kernel defect_identity_control
assert_pure_kernel identity_not_kernel_control
assert_pure_kernel nonzero_kernel_control
assert_pure_kernel zero_map_control
#print axioms kernel_eq_derivation_image
#print axioms complement_rigidity
#print axioms slice_strict_derivative
#print axioms sliceInverse_strict_derivative
#print axioms aut_local_exponential
#print axioms exponential_locally_injective
#print axioms identity_not_kernel_control
#print axioms nonzero_kernel_control
#print axioms zero_map_control
end PhysProof.E8GeckCompactLocalSlice
