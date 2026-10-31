import PhysProof.Physics.QFT.Constructive.WilsonBlockConditionalExpectation

/-!
# L2 projection and variance of actual Wilson block averaging

For a bounded measurable real observable, the actual normalized block heat
bath is the representative of Mathlib's L2 conditional-expectation projection
onto the outside information. Detailed balance, idempotence and stationarity
then give an exact variance decomposition: the lost variance is precisely the
integral of the squared difference between the input and its block average.
Equality holds exactly when these functions agree almost everywhere.

The assertions hold for the actual Wilson law at every real coupling. A
proper block retaining a nonconstant full-action plaquette observable shows
that there is no strict contraction for every observable. Whole-block
averaging kills a genuine open-path mean while its original variance is
positive. This concerns the averaged observable, not a randomly resampled
stationary configuration: a stationary sample update retains the input law.
No uniform strict factor, mixing, spectral-gap or continuum claim is made.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockL2

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusNondegenerate WilsonOpenPathSelection
open WilsonBlockResampling WilsonBlockConditionalExpectation
open scoped MeasureTheory

variable {N : ℕ} {E : Type*} [Fintype E]

/-- Bounded measurable observables genuinely belong to L2 of the actual Wilson law. -/
theorem memLp_two_of_bound (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ}
    (hbound : ∀ U, |F U| ≤ M) : MemLp F 2 (wilsonGibbs P β) := by
  letI := wilsonGibbs_isProbability (N := N) P β
  exact MemLp.of_bound hF.aestronglyMeasurable M
    (Filter.Eventually.of_forall fun U => by simpa only [Real.norm_eq_abs] using hbound U)

/-- Actual block averaging agrees a.e. with the bundled L2 orthogonal projection. -/
theorem heatBath_ae_eq_condExpL2 (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    heatBath P B β F =ᵐ[wilsonGibbs P β]
      condExpL2 ℝ ℝ (outsideSigma_le B) ((memLp_two_of_bound P β hF hbound).toLp F) := by
  letI := wilsonGibbs_isProbability (N := N) P β
  exact (heatBath_ae_eq_condExp P B β hF hM hbound).trans
    ((memLp_two_of_bound P β hF hbound).condExpL2_ae_eq_condExp
      (𝕜 := ℝ) (outsideSigma_le B)).symm

/-- Idempotence and detailed balance identify the actual mixed second moment. -/
theorem integral_mul_heatBath_eq_sq (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    (∫ U, F U * heatBath P B β F U ∂wilsonGibbs P β) =
      ∫ U, (heatBath P B β F U) ^ 2 ∂wilsonGibbs P β := by
  have hd := detailed_balance P B β (measurable_heatBath P B β hF) hF hM hM
    (abs_heatBath_le P B β hbound) hbound
  simp_rw [heatBath_idempotent] at hd
  simpa only [pow_two] using hd.symm

/-- The covariance with a block average is exactly the variance of that average. -/
theorem covariance_heatBath_eq_variance (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    covariance F (heatBath P B β F) (wilsonGibbs P β) =
      variance (heatBath P B β F) (wilsonGibbs P β) := by
  letI := wilsonGibbs_isProbability (N := N) P β
  have hF2 := memLp_two_of_bound P β hF hbound
  have hK2 := memLp_two_of_bound P β (measurable_heatBath P B β hF)
    (abs_heatBath_le P B β hbound)
  rw [covariance_eq_sub hF2 hK2, variance_eq_sub hK2]
  change (∫ U, F U * heatBath P B β F U ∂wilsonGibbs P β) -
    (∫ U, F U ∂wilsonGibbs P β) * (∫ U, heatBath P B β F U ∂wilsonGibbs P β) =
      (∫ U, (heatBath P B β F U) ^ 2 ∂wilsonGibbs P β) -
        (∫ U, heatBath P B β F U ∂wilsonGibbs P β) ^ 2
  rw [integral_mul_heatBath_eq_sq P B β hF hM hbound,
    stationary P B β hF hM hbound, pow_two]

/-- The squared residual has a genuine finite integral. -/
theorem integrable_residual_sq (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ}
    (hbound : ∀ U, |F U| ≤ M) :
    Integrable (fun U => (F U - heatBath P B β F U) ^ 2) (wilsonGibbs P β) :=
  ((memLp_two_of_bound P β hF hbound).sub
    (memLp_two_of_bound P β (measurable_heatBath P B β hF)
      (abs_heatBath_le P B β hbound))).integrable_sq

/-- Lost variance is precisely the mean squared difference from the block average. -/
theorem variance_decomposition (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    variance F (wilsonGibbs P β) = variance (heatBath P B β F) (wilsonGibbs P β) +
      ∫ U, (F U - heatBath P B β F U) ^ 2 ∂wilsonGibbs P β := by
  letI := wilsonGibbs_isProbability (N := N) P β
  have hF2 := memLp_two_of_bound P β hF hbound
  have hK2 := memLp_two_of_bound P β (measurable_heatBath P B β hF)
    (abs_heatBath_le P B β hbound)
  have hzero : (∫ U, (F U - heatBath P B β F U) ∂wilsonGibbs P β) = 0 := by
    rw [integral_sub (hF2.integrable one_le_two) (hK2.integrable one_le_two),
      stationary P B β hF hM hbound, sub_self]
  have hr := variance_of_integral_eq_zero
    (hF.sub (measurable_heatBath P B β hF)).aemeasurable hzero
  have hv := variance_fun_sub hF2 hK2
  rw [covariance_heatBath_eq_variance P B β hF hM hbound] at hv
  change variance (fun U => F U - heatBath P B β F U) (wilsonGibbs P β) =
    ∫ U, (F U - heatBath P B β F U) ^ 2 ∂wilsonGibbs P β at hr
  linarith

/-- Conditional averaging cannot increase the actual Wilson variance. -/
theorem variance_heatBath_le (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    variance (heatBath P B β F) (wilsonGibbs P β) ≤ variance F (wilsonGibbs P β) := by
  rw [variance_decomposition P B β hF hM hbound]
  exact le_add_of_nonneg_right (integral_nonneg fun _ => sq_nonneg _)

/-- Equality in variance contraction holds exactly for observables already fixed a.e. -/
theorem variance_heatBath_eq_iff (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    variance (heatBath P B β F) (wilsonGibbs P β) = variance F (wilsonGibbs P β) ↔
      F =ᵐ[wilsonGibbs P β] heatBath P B β F := by
  constructor
  · intro hv
    have hz : (∫ U, (F U - heatBath P B β F U) ^ 2 ∂wilsonGibbs P β) = 0 := by
      linarith [variance_decomposition P B β hF hM hbound]
    have ha := (integral_eq_zero_iff_of_nonneg (fun U => sq_nonneg (F U - heatBath P B β F U))
      (integrable_residual_sq P B β hF hbound)).mp hz
    filter_upwards [ha] with U hU
    simpa only [Pi.zero_apply, sq_eq_zero_iff, sub_eq_zero] using hU
  · intro h
    exact variance_congr h.symm

/-! ## Actual controls on the averaging operation -/

/-- An empty block leaves every observable, and hence its variance, unchanged. -/
theorem variance_heatBath_empty (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (F : ConfigSpace N E → ℝ) :
    variance (heatBath P ∅ β F) (wilsonGibbs P β) = variance F (wilsonGibbs P β) := by
  have h : heatBath P ∅ β F = F := funext (heatBath_empty P β F)
  rw [h]

/-- Whole-block averaging is constant and therefore has zero variance. -/
theorem variance_heatBath_univ (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (F : ConfigSpace N E → ℝ) :
    variance (heatBath P Finset.univ β F) (wilsonGibbs P β) = 0 := by
  letI := wilsonGibbs_isProbability (N := N) P β
  have h : heatBath P Finset.univ β F = fun _ => ∫ U, F U ∂wilsonGibbs P β :=
    funext (heatBath_univ P β F)
  rw [h, variance_eq_integral measurable_const.aemeasurable]
  simp

/-- A proper displaced block retains positive full-action variance, at every real coupling. -/
theorem proper_block_retains_variance (β : ℝ) :
    variance (heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) β) =
        variance fourOriginObservable (wilsonGibbs (torusPlaquettes 4 4) β) ∧
    0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) β) := by
  have h : heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable =
      fourOriginObservable := funext (heatBath_retains_origin β)
  exact ⟨congrArg (fun F => variance F (wilsonGibbs (torusPlaquettes 4 4) β)) h,
    (retained_origin_condExp β).2⟩

/-- A real full-action open-path observable fluctuates, but its whole-block average is zero. -/
theorem killed_openPath_variance :
    0 < variance (loopObservable (N := 2) controlPath)
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) ∧
    (∀ U : ConfigSpace 2 (Edge 4 4),
      heatBath (torusPlaquettes 4 4) Finset.univ (1 / 320)
        (loopObservable controlPath) U = 0) ∧
    variance (heatBath (torusPlaquettes 4 4) Finset.univ (1 / 320)
      (loopObservable (N := 2) controlPath))
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) = 0 :=
  ⟨control_openPath.2.1, fun U => (whole_block_openPath U).1,
    variance_heatBath_univ _ _ _⟩

example : 0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock 0 fourOriginObservable)
    (wilsonGibbs (torusPlaquettes 4 4) 0) := (proper_block_retains_variance 0).2

example : 0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock (-1) fourOriginObservable)
    (wilsonGibbs (torusPlaquettes 4 4) (-1)) := (proper_block_retains_variance (-1)).2

example : variance (heatBath (torusPlaquettes 4 4) Finset.univ (1 / 320)
    (loopObservable (N := 2) controlPath))
    (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) = 0 := killed_openPath_variance.2.2

#check @heatBath_ae_eq_condExpL2
#check @variance_decomposition
#check @variance_heatBath_le
#check @variance_heatBath_eq_iff
#check @proper_block_retains_variance
#check @killed_openPath_variance

assert_no_sorry heatBath_ae_eq_condExpL2
assert_no_sorry variance_decomposition
assert_no_sorry variance_heatBath_le
assert_no_sorry variance_heatBath_eq_iff
assert_no_sorry proper_block_retains_variance
assert_no_sorry killed_openPath_variance
assert_pure_kernel memLp_two_of_bound
assert_pure_kernel heatBath_ae_eq_condExpL2
assert_pure_kernel integral_mul_heatBath_eq_sq
assert_pure_kernel covariance_heatBath_eq_variance
assert_pure_kernel integrable_residual_sq
assert_pure_kernel variance_decomposition
assert_pure_kernel variance_heatBath_le
assert_pure_kernel variance_heatBath_eq_iff
assert_pure_kernel variance_heatBath_empty
assert_pure_kernel variance_heatBath_univ
assert_pure_kernel proper_block_retains_variance
assert_pure_kernel killed_openPath_variance
#print axioms heatBath_ae_eq_condExpL2
#print axioms variance_decomposition
#print axioms variance_heatBath_eq_iff
#print axioms killed_openPath_variance

end PhysProof.WilsonBlockL2
