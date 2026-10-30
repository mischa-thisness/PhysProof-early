import PhysProof.Physics.QFT.Constructive.WilsonOSTransferKernel
import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteBounds
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.SimpleFuncDenseLp
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Positive

/-!
# The interacting glued Wilson kernel on complex L²

This module constructs the integral operator of the raw Wilson weight on the
four-dimensional side-four torus. Its measure is normalized product Haar on
`HalfConfig`; its kernel is `exp (-β S(glue X Y))`, without partition-function
normalization. It is a contraction at nonnegative coupling. This is a bounded
operator on genuine almost-everywhere equivalence classes, not the legacy
all-functions `SpatialLatticeHilbert`. No physical time-evolution or spectral-gap
identification is asserted.
-/

noncomputable section
set_option autoImplicit false
set_option maxRecDepth 10000

namespace PhysProof.WilsonTransferL2

open MeasureTheory WilsonConfiguration WilsonGibbs WilsonPlaquetteGraph
open WilsonLinkReflection WilsonLinkHaar WilsonOSTransferKernel
open scoped ENNReal ComplexConjugate InnerProductSpace

variable {N : ℕ} (ν : Fin 4)

/-- Complex L² of the half-link configurations with normalized product Haar measure. -/
abbrev State (N : ℕ) (ν : Fin 4) := Lp ℂ 2 (halfMeasure N ν)

/-- The unnormalized interacting Wilson kernel in doubled reflection coordinates. -/
def kernel (β : ℝ) (X Y : HalfConfig N ν) : ℝ :=
  Real.exp (-β * wilsonGibbsAction (torusPlaquettes 4 4) (glue ν X Y))

/-- Continuity in both half configurations. -/
theorem continuous_kernel (β : ℝ) :
    Continuous (fun p : HalfConfig N ν × HalfConfig N ν => kernel ν β p.1 p.2) := by
  have hR : Continuous (fun r : ℝ => Real.exp (-β * r)) := by fun_prop
  have hD := hR.comp (continuous_wilsonGibbsAction (N := N) (torusPlaquettes 4 4))
  exact hD.comp (continuous_glue (N := N) ν)

/-- Wilson's nonnegative plaquette action bounds the raw kernel by one. -/
theorem kernel_le_one {β : ℝ} (hβ : 0 ≤ β) (X Y : HalfConfig N ν) :
    kernel ν β X Y ≤ 1 := by
  apply Real.exp_le_one_iff.mpr
  exact mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hβ)
    (wilsonGibbsAction_nonneg _ _)

/-- The kernel is strictly positive at every finite configuration. -/
theorem kernel_pos (β : ℝ) (X Y : HalfConfig N ν) : 0 < kernel ν β X Y :=
  Real.exp_pos _

/-- Complex norm bound used for domination and the operator estimate. -/
theorem norm_kernel_le_one {β : ℝ} (hβ : 0 ≤ β) (X Y : HalfConfig N ν) :
    ‖(kernel ν β X Y : ℂ)‖ ≤ 1 := by
  simpa only [Complex.norm_real, Real.norm_eq_abs,
    abs_of_pos (kernel_pos ν β X Y)] using kernel_le_one ν hβ X Y

/-- Each row of the Wilson kernel belongs to complex L². -/
theorem row_memLp {β : ℝ} (hβ : 0 ≤ β) (X : HalfConfig N ν) :
    MemLp (fun Y => (kernel ν β X Y : ℂ)) 2 (halfMeasure N ν) :=
  MemLp.of_bound
    (Complex.continuous_ofReal.comp ((continuous_kernel ν β).comp
      (continuous_const.prodMk continuous_id))).aestronglyMeasurable 1
    (Filter.Eventually.of_forall (norm_kernel_le_one ν hβ X))

/-- A kernel row as an almost-everywhere equivalence class. -/
def row {β : ℝ} (hβ : 0 ≤ β) (X : HalfConfig N ν) : State N ν :=
  (row_memLp ν hβ X).toLp (fun Y => (kernel ν β X Y : ℂ))

/-- Kernel rows have L² norm at most one, since Haar is a probability measure. -/
theorem norm_row_le_one {β : ℝ} (hβ : 0 ≤ β) (X : HalfConfig N ν) :
    ‖row ν hβ X‖ ≤ 1 := by
  have hb : ∀ᵐ Y ∂halfMeasure N ν, ‖row ν hβ X Y‖ ≤ (1 : ℝ) := by
    filter_upwards [(row_memLp ν hβ X).coeFn_toLp] with Y hY
    change row ν hβ X Y = (kernel ν β X Y : ℂ) at hY
    rw [hY]
    exact norm_kernel_le_one ν hβ X Y
  simpa [measureUnivNNReal] using Lp.norm_le_of_ae_bound (by norm_num : (0 : ℝ) ≤ 1) hb

/-- Canonical continuous representative of the integral operator applied to an L² state. -/
def applyFn {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) (X : HalfConfig N ν) : ℂ :=
  ⟪row ν hβ X, f⟫_ℂ

/-- The L² inner-product construction agrees with the actual Wilson integral. -/
theorem applyFn_eq_integral {β : ℝ} (hβ : 0 ≤ β) (f : State N ν)
    (X : HalfConfig N ν) :
    applyFn ν hβ f X = ∫ Y, (kernel ν β X Y : ℂ) * f Y ∂halfMeasure N ν := by
  unfold applyFn
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [(row_memLp ν hβ X).coeFn_toLp] with Y hY
  change row ν hβ X Y = (kernel ν β X Y : ℂ) at hY
  rw [hY, RCLike.inner_apply']
  simp

/-- Pointwise Cauchy–Schwarz bound for the integral representative. -/
theorem norm_applyFn_le {β : ℝ} (hβ : 0 ≤ β) (f : State N ν)
    (X : HalfConfig N ν) : ‖applyFn ν hβ f X‖ ≤ ‖f‖ := by
  exact (norm_inner_le_norm _ _).trans
    ((mul_le_mul_of_nonneg_right (norm_row_le_one ν hβ X) (norm_nonneg f)).trans_eq
      (one_mul _))

/-- Every L² state is integrable for the normalized finite Haar measure. -/
theorem state_integrable (f : State N ν) : Integrable f (halfMeasure N ν) :=
  MemLp.integrable (by norm_num) (Lp.memLp f)

/-- The integral representative is continuous, even for an arbitrary L² input. -/
theorem continuous_applyFn {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    Continuous (applyFn ν hβ f) := by
  change Continuous (fun X => applyFn ν hβ f X)
  simp_rw [applyFn_eq_integral]
  apply continuous_of_dominated (bound := fun Y => ‖f Y‖)
  · intro X
    exact (Complex.continuous_ofReal.comp ((continuous_kernel ν β).comp
      (continuous_const.prodMk continuous_id))).aestronglyMeasurable.mul
        (Lp.aestronglyMeasurable f)
  · intro X
    exact Filter.Eventually.of_forall fun Y => by
      rw [norm_mul]
      exact (mul_le_mul_of_nonneg_right (norm_kernel_le_one ν hβ X Y)
        (norm_nonneg _)).trans_eq (one_mul _)
  · exact (state_integrable ν f).norm
  · exact Filter.Eventually.of_forall fun Y =>
      (Complex.continuous_ofReal.comp ((continuous_kernel ν β).comp
        (continuous_id.prodMk continuous_const))).mul continuous_const

/-- The output representative has finite L² norm. -/
theorem applyFn_memLp {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    MemLp (applyFn ν hβ f) 2 (halfMeasure N ν) :=
  MemLp.of_bound (continuous_applyFn ν hβ f).aestronglyMeasurable ‖f‖
    (Filter.Eventually.of_forall (norm_applyFn_le ν hβ f))

/-- The Wilson integral, bundled as a complex linear map on actual L² classes. -/
def transferLinear {β : ℝ} (hβ : 0 ≤ β) : State N ν →ₗ[ℂ] State N ν where
  toFun f := (applyFn_memLp ν hβ f).toLp (applyFn ν hβ f)
  map_add' f g := by
    apply Lp.ext
    filter_upwards [(applyFn_memLp ν hβ (f + g)).coeFn_toLp,
      (applyFn_memLp ν hβ f).coeFn_toLp,
      (applyFn_memLp ν hβ g).coeFn_toLp,
      Lp.coeFn_add ((applyFn_memLp ν hβ f).toLp (applyFn ν hβ f))
        ((applyFn_memLp ν hβ g).toLp (applyFn ν hβ g))] with X hfg hf hg hadd
    rw [hfg, hadd, Pi.add_apply, hf, hg]
    exact inner_add_right _ _ _
  map_smul' c f := by
    apply Lp.ext
    filter_upwards [(applyFn_memLp ν hβ (c • f)).coeFn_toLp,
      (applyFn_memLp ν hβ f).coeFn_toLp,
      Lp.coeFn_smul c ((applyFn_memLp ν hβ f).toLp (applyFn ν hβ f))] with X hcf hf hsmul
    simp only [RingHom.id_apply]
    rw [hcf, hsmul, Pi.smul_apply, hf]
    exact inner_smul_right _ _ _

/-- Norm contraction for the complex linear integral map. -/
theorem norm_transferLinear_le {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    ‖transferLinear ν hβ f‖ ≤ ‖f‖ := by
  apply (Lp.norm_le_of_ae_bound (norm_nonneg f) ?_).trans_eq
    (by simp [measureUnivNNReal])
  filter_upwards [(applyFn_memLp ν hβ f).coeFn_toLp] with X hX
  change transferLinear ν hβ f X = applyFn ν hβ f X at hX
  rw [hX]
  exact norm_applyFn_le ν hβ f X

/-- Bounded interacting Wilson glued-kernel operator on complex L². -/
def transfer {β : ℝ} (hβ : 0 ≤ β) : State N ν →L[ℂ] State N ν :=
  (transferLinear ν hβ).mkContinuous 1 (fun f => by
    simpa only [one_mul] using norm_transferLinear_le ν hβ f)

/-- The constructed L² operator has the stated continuous integral representative. -/
theorem transfer_coeFn {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    transfer ν hβ f =ᵐ[halfMeasure N ν] applyFn ν hβ f :=
  (applyFn_memLp ν hβ f).coeFn_toLp

/-- The operator norm is at most one for every nonnegative Wilson coupling. -/
theorem norm_transfer_le_one {β : ℝ} (hβ : 0 ≤ β) : ‖transfer (N := N) ν hβ‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro f
  simpa only [transfer, LinearMap.mkContinuous_apply, one_mul] using
    norm_transferLinear_le ν hβ f

/-- Exchanging both reflected half configurations leaves the Wilson kernel unchanged. -/
theorem kernel_symm (β : ℝ) (X Y : HalfConfig N ν) :
    kernel ν β X Y = kernel ν β Y X := by
  unfold kernel
  simp only [WilsonLinkAction.wilsonAction_split ν, linkReflectConfig_glue,
    WilsonLinkInteraction.positiveAction_glue]
  rw [crossingAction_glue_symm ν X Y]
  rw [add_right_comm (WilsonLinkAction.crossingAction ν (glue ν Y X))]

/-- The kernel pairing is absolutely integrable for all L² input states. -/
theorem integrable_pairing {β : ℝ} (hβ : 0 ≤ β) (f g : State N ν) :
    Integrable (fun p : HalfConfig N ν × HalfConfig N ν =>
      conj (f p.1) * (kernel ν β p.1 p.2 : ℂ) * g p.2)
      ((halfMeasure N ν).prod (halfMeasure N ν)) := by
  apply ((state_integrable ν f).norm.mul_prod (state_integrable ν g).norm).mono'
  · exact ((Lp.aestronglyMeasurable f).comp_fst.star.mul
      (Complex.continuous_ofReal.comp (continuous_kernel ν β)).aestronglyMeasurable).mul
      (Lp.aestronglyMeasurable g).comp_snd
  · exact Filter.Eventually.of_forall fun p => by
      simp only [norm_mul, Complex.norm_conj]
      simpa only [mul_one] using
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left (norm_kernel_le_one ν hβ p.1 p.2)
            (norm_nonneg (f p.1))) (norm_nonneg (g p.2))

/-- The Hilbert-space pairing is exactly the double Wilson integral. -/
theorem inner_transfer_eq_integral {β : ℝ} (hβ : 0 ≤ β) (f g : State N ν) :
    ⟪f, transfer ν hβ g⟫_ℂ =
      ∫ p : HalfConfig N ν × HalfConfig N ν,
        conj (f p.1) * (kernel ν β p.1 p.2 : ℂ) * g p.2
          ∂(halfMeasure N ν).prod (halfMeasure N ν) := by
  rw [L2.inner_def, integral_prod _ (integrable_pairing ν hβ f g)]
  apply integral_congr_ae
  filter_upwards [transfer_coeFn ν hβ g] with X hX
  rw [hX, RCLike.inner_apply', applyFn_eq_integral]
  erw [← integral_const_mul (μ := halfMeasure N ν) (conj (f X))
    (fun Y => (kernel ν β X Y : ℂ) * g Y)]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun Y => (mul_assoc _ _ _).symm

/-- Symmetry is derived from exchanging the two Haar integration variables. -/
theorem transfer_isSymmetric {β : ℝ} (hβ : 0 ≤ β) :
    (transfer (N := N) ν hβ).toLinearMap.IsSymmetric := by
  intro f g
  change ⟪transfer ν hβ f, g⟫_ℂ = ⟪f, transfer ν hβ g⟫_ℂ
  rw [← inner_conj_symm (𝕜 := ℂ) (transfer ν hβ f) g,
    inner_transfer_eq_integral, inner_transfer_eq_integral]
  erw [← integral_conj (μ := (halfMeasure N ν).prod (halfMeasure N ν)) (𝕜 := ℂ)]
  rw [← integral_prod_swap (fun p : HalfConfig N ν × HalfConfig N ν =>
    conj (f p.1) * (kernel ν β p.1 p.2 : ℂ) * g p.2)]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun p => by
    simp only [map_mul, Complex.conj_ofReal, starRingEnd_self_apply, Prod.swap]
    rw [kernel_symm ν β p.1 p.2]
    ring

/-- The bounded Wilson operator is self-adjoint on the entire L² Hilbert space. -/
theorem transfer_isSelfAdjoint {β : ℝ} (hβ : 0 ≤ β) :
    IsSelfAdjoint (transfer (N := N) ν hβ) :=
  ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mpr (transfer_isSymmetric ν hβ)

/-- Positivity extends from bounded measurable states to every genuine L² state. -/
theorem re_inner_transfer_nonneg {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    0 ≤ (⟪f, transfer ν hβ f⟫_ℂ).re := by
  refine (Lp.simpleFunc.denseRange (E := ℂ) (μ := halfMeasure N ν)
    (by norm_num : (2 : ℝ≥0∞) ≠ ∞)).induction_on f ?_ ?_
  · exact isClosed_le continuous_const
      (Complex.continuous_re.comp (continuous_id.inner (transfer ν hβ).continuous))
  · intro s
    let ψ := Lp.simpleFunc.toSimpleFunc s
    obtain ⟨C, hC⟩ := ψ.exists_forall_norm_le
    have hr : WilsonPositivePairing.BoundedMeasurable (fun X => (ψ X).re) :=
      ⟨Complex.measurable_re.comp ψ.measurable,
        ⟨C, fun X => (Complex.abs_re_le_norm _).trans (hC X)⟩⟩
    have hi : WilsonPositivePairing.BoundedMeasurable (fun X => (ψ X).im) :=
      ⟨Complex.measurable_im.comp ψ.measurable,
        ⟨C, fun X => (Complex.abs_im_le_norm _).trans (hC X)⟩⟩
    rw [inner_transfer_eq_integral]
    have hre := Complex.reCLM.integral_comp_comm
      (integrable_pairing ν hβ (s : State N ν) (s : State N ν))
    simp only [Complex.reCLM_apply] at hre
    erw [← hre]
    have hp := wilsonLinkReflectionGram_haar_complex_nonneg ν hβ hr hi
    convert hp using 1
    apply integral_congr_ae
    filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp
      (Lp.simpleFunc.toSimpleFunc_eq_toFun s), Measure.quasiMeasurePreserving_snd.ae_eq_comp
      (Lp.simpleFunc.toSimpleFunc_eq_toFun s)] with p h1 h2
    change ψ p.1 = (s : State N ν) p.1 at h1
    change ψ p.2 = (s : State N ν) p.2 at h2
    simp only [h1, h2, kernel]

/-- The entire L² operator is positive in Mathlib's bounded-operator sense. -/
theorem transfer_isPositive {β : ℝ} (hβ : 0 ≤ β) :
    (transfer (N := N) ν hβ).IsPositive := by
  refine ⟨transfer_isSymmetric ν hβ, ?_⟩
  intro f
  simpa only [ContinuousLinearMap.reApplyInnerSelf_apply, inner_re_symm,
    RCLike.re_eq_complex_re] using
    re_inner_transfer_nonneg ν hβ f

/-- The constant unit state, normalized by probability Haar. -/
def unitState : State N ν := Lp.const 2 (halfMeasure N ν) (1 : ℂ)

/-- The constant unit state has norm exactly one. -/
theorem norm_unitState : ‖unitState (N := N) ν‖ = 1 := by
  unfold unitState
  rw [Lp.norm_const' (μ := halfMeasure N ν) (p := 2) (c := (1 : ℂ))
    (by norm_num) (by norm_num)]
  simp

/-- At zero coupling every kernel row is the same constant unit state. -/
theorem row_zero (X : HalfConfig N ν) :
    row ν (le_refl (0 : ℝ)) X = unitState (N := N) ν := by
  apply Lp.ext
  filter_upwards [(row_memLp ν (le_refl (0 : ℝ)) X).coeFn_toLp,
    (Lp.coeFn_const (μ := halfMeasure N ν) (p := 2) (c := (1 : ℂ)))] with Y hY hu
  change row ν (le_refl (0 : ℝ)) X Y = (kernel ν 0 X Y : ℂ) at hY
  change unitState (N := N) ν Y = 1 at hu
  rw [hY, hu]
  simp [kernel]

/-- Zero coupling gives precisely the rank-one orthogonal projection onto constants. -/
theorem transfer_zero_eq_rankOne : transfer (N := N) ν (le_refl (0 : ℝ)) =
    InnerProductSpace.rankOne ℂ (unitState ν) (unitState ν) := by
  ext1 f
  apply Lp.ext
  filter_upwards [transfer_coeFn ν (le_refl (0 : ℝ)) f,
    Lp.coeFn_smul (⟪unitState ν, f⟫_ℂ) (unitState ν),
    (Lp.coeFn_const (μ := halfMeasure N ν) (p := 2) (c := (1 : ℂ)))] with X hT hs hu
  rw [InnerProductSpace.rankOne_apply, hT, hs, Pi.smul_apply]
  change unitState (N := N) ν X = 1 at hu
  rw [hu]
  simp [applyFn, row_zero]

/-- The zero-coupling operator has norm one, so the contraction estimate is sharp. -/
theorem norm_transfer_zero : ‖transfer (N := N) ν (le_refl (0 : ℝ))‖ = 1 := by
  rw [transfer_zero_eq_rankOne, InnerProductSpace.norm_rankOne, norm_unitState]
  norm_num

/-- The zero-coupling operator is idempotent, as the mean projection must be. -/
theorem transfer_zero_idempotent :
    IsIdempotentElem (transfer (N := N) ν (le_refl (0 : ℝ))) := by
  rw [transfer_zero_eq_rankOne]
  exact InnerProductSpace.isIdempotentElem_rankOne_self (norm_unitState ν)

#check State
#check transfer
#check transfer_isPositive

-- Concrete SU(2) controls instantiate the hypotheses and the probability-space model.
example : ‖transfer (N := 2) (0 : Fin 4) (show 0 ≤ (0 : ℝ) by norm_num)‖ = 1 :=
  norm_transfer_zero (0 : Fin 4)

example : (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num)).IsPositive :=
  transfer_isPositive (0 : Fin 4) (by norm_num)

assert_pure_kernel applyFn_eq_integral
assert_pure_kernel norm_applyFn_le
assert_pure_kernel continuous_applyFn
assert_pure_kernel transfer
assert_pure_kernel transfer_coeFn
assert_pure_kernel norm_transfer_le_one
assert_pure_kernel inner_transfer_eq_integral
assert_pure_kernel transfer_isSelfAdjoint
assert_pure_kernel re_inner_transfer_nonneg
assert_pure_kernel transfer_isPositive
assert_pure_kernel transfer_zero_eq_rankOne
assert_pure_kernel norm_transfer_zero
assert_pure_kernel transfer_zero_idempotent
assert_no_sorry transfer
assert_no_sorry transfer_isPositive
assert_no_sorry inner_transfer_eq_integral

#print axioms transfer
#print axioms norm_transfer_le_one
#print axioms inner_transfer_eq_integral
#print axioms transfer_isSelfAdjoint
#print axioms transfer_isPositive
#print axioms transfer_zero_eq_rankOne
#print axioms norm_transfer_zero
#print axioms transfer_zero_idempotent

end PhysProof.WilsonTransferL2
