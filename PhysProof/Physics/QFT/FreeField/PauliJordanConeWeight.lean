import PhysProof.Physics.QFT.FreeField.PauliJordanLocalizedEnergy
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.SmoothTransition

/-!
# An actual smooth shrinking-cone weight

The temporal cutoff is an explicit product of smooth transitions. It is one
near the entire interval `[0,T]` and compactly supported in time. The radial
factor uses `(T-t+ε)^2 - ‖x-x₀‖^2`. The speed-one differential inequality holds
only on `[0,T]`, including the cone boundary. No global compact-time monotonicity
or finite-propagation conclusion is assumed.
-/

noncomputable section
open MeasureTheory
open scoped Topology ContDiff RealInnerProductSpace

namespace PhysProof.PauliJordan

/-- A nonnegative compact temporal cutoff, equal to one on `[-1,T+1]`. -/
def coneTimeCutoff (T t : ℝ) : ℝ :=
  Real.smoothTransition (t + 2) * Real.smoothTransition (T + 2 - t)

@[fun_prop] theorem contDiff_coneTimeCutoff (T : ℝ) : ContDiff ℝ ∞ (coneTimeCutoff T) := by
  unfold coneTimeCutoff
  fun_prop

theorem coneTimeCutoff_nonneg (T t : ℝ) : 0 ≤ coneTimeCutoff T t :=
  mul_nonneg (Real.smoothTransition.nonneg _) (Real.smoothTransition.nonneg _)

/-- The cutoff is actually one on an open neighborhood of each interval point. -/
theorem coneTimeCutoff_eventually_one (T t : ℝ) (ht : t ∈ Set.Icc 0 T) :
    coneTimeCutoff T =ᶠ[𝓝 t] fun _ => 1 := by
  filter_upwards [Ioo_mem_nhds (show -1 < t by linarith [ht.1])
    (show t < T + 1 by linarith [ht.2])] with s hs
  rw [coneTimeCutoff, Real.smoothTransition.one_of_one_le (by linarith [hs.1]),
    Real.smoothTransition.one_of_one_le (by linarith [hs.2]), one_mul]

theorem coneTimeCutoff_one (T t : ℝ) (ht : t ∈ Set.Icc 0 T) : coneTimeCutoff T t = 1 :=
  (coneTimeCutoff_eventually_one T t ht).eq_of_nhds

theorem coneTimeCutoff_hasCompactSupport (T : ℝ) : HasCompactSupport (coneTimeCutoff T) := by
  apply HasCompactSupport.of_support_subset_isCompact
    (isCompact_Icc : IsCompact (Set.Icc (-2) (T + 2)))
  intro t ht
  have hp := mul_ne_zero_iff.mp ht
  have hleft : 0 < t + 2 := lt_of_not_ge (fun h => hp.1 (Real.smoothTransition.zero_of_nonpos h))
  have hright : 0 < T + 2 - t :=
    lt_of_not_ge (fun h => hp.2 (Real.smoothTransition.zero_of_nonpos h))
  exact ⟨by linarith, by linarith⟩

/-- Quadratic argument of the radial transition. -/
def coneArgument (T ε : ℝ) (x₀ : Momentum) (z : ClassicalParameter) : ℝ :=
  (T - z.1 + ε) ^ 2 - ‖z.2 - x₀‖ ^ 2

@[fun_prop] theorem contDiff_coneArgument (T ε : ℝ) (x₀ : Momentum) :
    ContDiff ℝ ∞ (coneArgument T ε x₀) := by
  unfold coneArgument
  exact (((contDiff_const.sub contDiff_fst).add contDiff_const).pow 2).sub
    ((contDiff_norm_sq ℝ).comp (contDiff_snd.sub contDiff_const))

/-- The actual compact spacetime weight. -/
def coneWeight (T ε : ℝ) (x₀ : Momentum) (z : ClassicalParameter) : ℝ :=
  coneTimeCutoff T z.1 * Real.smoothTransition (coneArgument T ε x₀ z)

@[fun_prop] theorem contDiff_coneWeight (T ε : ℝ) (x₀ : Momentum) :
    ContDiff ℝ ∞ (coneWeight T ε x₀) := by
  unfold coneWeight
  fun_prop

theorem coneWeight_nonneg (T ε : ℝ) (x₀ : Momentum) (z : ClassicalParameter) :
    0 ≤ coneWeight T ε x₀ z :=
  mul_nonneg (coneTimeCutoff_nonneg _ _) (Real.smoothTransition.nonneg _)

/-- Positivity of the transition argument bounds the spatial radius. -/
theorem coneArgument_radius {T ε t : ℝ} {x₀ x : Momentum}
    (hr : 0 ≤ T - t + ε) (hq : 0 < coneArgument T ε x₀ (t, x)) :
    ‖x - x₀‖ < T - t + ε := by
  have hn := norm_nonneg (x - x₀)
  dsimp [coneArgument] at hq
  nlinarith [hr]

/-- The support lies in an explicit compact time-space rectangle. -/
theorem coneWeight_hasCompactSupport (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε)
    (x₀ : Momentum) : HasCompactSupport (coneWeight T ε x₀) := by
  apply HasCompactSupport.of_support_subset_isCompact
    ((isCompact_Icc : IsCompact (Set.Icc (-2 : ℝ) (T + 2))).prod
      (isCompact_closedBall x₀ (T + ε + 2)))
  intro z hz
  have hp := mul_ne_zero_iff.mp hz
  have hb := mul_ne_zero_iff.mp hp.1
  have htlo : -2 < z.1 := by
    have : 0 < z.1 + 2 :=
      lt_of_not_ge (fun h => hb.1 (Real.smoothTransition.zero_of_nonpos h))
    linarith
  have hthi : z.1 < T + 2 := by
    have : 0 < T + 2 - z.1 :=
      lt_of_not_ge (fun h => hb.2 (Real.smoothTransition.zero_of_nonpos h))
    linarith
  have hq : 0 < coneArgument T ε x₀ z :=
    lt_of_not_ge (fun h => hp.2 (Real.smoothTransition.zero_of_nonpos h))
  refine ⟨⟨htlo.le, hthi.le⟩, ?_⟩
  rw [Metric.mem_closedBall, dist_eq_norm]
  have hlo : -(T + ε + 2) ≤ T - z.1 + ε := by linarith [hT, hε]
  have hhi : T - z.1 + ε ≤ T + ε + 2 := by linarith
  have hs := mul_nonneg (sub_nonneg.mpr hhi) (by linarith : 0 ≤ T + ε + 2 + (T - z.1 + ε))
  have hn := norm_nonneg (z.2 - x₀)
  dsimp [coneArgument] at hq
  nlinarith

/-- Initial spatial topological support is contained in the closed initial ball. -/
theorem coneWeight_initial_tsupport (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε)
    (x₀ : Momentum) :
    tsupport (fun x : Momentum => coneWeight T ε x₀ (0, x)) ⊆
      Metric.closedBall x₀ (T + ε) := by
  apply closure_minimal _ Metric.isClosed_closedBall
  intro x hx
  have hq : 0 < coneArgument T ε x₀ (0, x) :=
    lt_of_not_ge (fun h => (mul_ne_zero_iff.mp hx).2 (Real.smoothTransition.zero_of_nonpos h))
  have hr := coneArgument_radius (show 0 ≤ T - 0 + ε by linarith [hT, hε]) hq
  simpa only [Metric.mem_closedBall, dist_eq_norm, sub_zero] using hr.le

/-- The actual weight is strictly positive at the cone tip. -/
theorem coneWeight_tip_pos (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε) (x₀ : Momentum) :
    0 < coneWeight T ε x₀ (T, x₀) := by
  rw [coneWeight, coneTimeCutoff_one T T ⟨hT, le_rfl⟩, one_mul]
  apply Real.smoothTransition.pos_of_pos
  simp only [coneArgument, sub_self, zero_add, norm_zero, zero_pow (by decide : 2 ≠ 0), sub_zero]
  exact sq_pos_of_pos hε

/-- The transition derivative is zero on the closed zero side, including its boundary. -/
theorem smoothTransition_deriv_zero_of_nonpos {a : ℝ} (ha : a ≤ 0) :
    deriv Real.smoothTransition a = 0 := by
  have hm : IsLocalMin Real.smoothTransition a := Filter.Eventually.of_forall fun b => by
    rw [Real.smoothTransition.zero_of_nonpos ha]
    exact Real.smoothTransition.nonneg b
  exact hm.deriv_eq_zero

/-- Actual directional derivative of the quadratic radial argument. -/
theorem jointDerivative_coneArgument (T ε : ℝ) (x₀ : Momentum) (v z : ClassicalParameter) :
    jointDerivative (coneArgument T ε x₀) v z =
      -2 * (T - z.1 + ε) * v.1 - 2 * ⟪z.2 - x₀, v.2⟫ := by
  have hfst : HasFDerivAt (fun y : ClassicalParameter => y.1)
      (ContinuousLinearMap.fst ℝ ℝ Momentum) z := hasFDerivAt_fst
  have hsnd : HasFDerivAt (fun y : ClassicalParameter => y.2)
      (ContinuousLinearMap.snd ℝ ℝ Momentum) z := hasFDerivAt_snd
  have ht := (((hasFDerivAt_const T z).sub hfst).add_const ε).pow 2
  have hx := (hsnd.sub_const x₀).norm_sq
  have hd : HasFDerivAt (coneArgument T ε x₀) _ z :=
    (ht.sub hx).congr_of_eventuallyEq (Filter.Eventually.of_forall fun _ => rfl)
  unfold jointDerivative
  rw [hd.fderiv]
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.smul_apply,
    ContinuousLinearMap.comp_apply, ContinuousLinearMap.neg_apply,
    ContinuousLinearMap.coe_fst', ContinuousLinearMap.coe_snd', Pi.sub_apply,
    innerSL_apply_apply, smul_eq_mul, zero_sub]
  ring

/-- The temporal cutoff contributes no derivative anywhere in the target interval. -/
theorem jointDerivative_coneWeight (T ε t : ℝ) (x₀ x : Momentum)
    (ht : t ∈ Set.Icc 0 T) (v : ClassicalParameter) :
    jointDerivative (coneWeight T ε x₀) v (t, x) =
      deriv Real.smoothTransition (coneArgument T ε x₀ (t, x)) *
        (-2 * (T - t + ε) * v.1 - 2 * ⟪x - x₀, v.2⟫) := by
  have hb := (coneTimeCutoff_eventually_one T t ht).comp_tendsto
    (continuous_fst.tendsto (t, x))
  have heq : coneWeight T ε x₀ =ᶠ[𝓝 (t, x)]
      (fun z => Real.smoothTransition (coneArgument T ε x₀ z)) := by
    filter_upwards [hb] with z hz
    simp only [coneWeight, Function.comp_def] at hz ⊢
    rw [hz, one_mul]
  have hd := (((Real.smoothTransition.contDiff (n := 1)).differentiable
    (by norm_num) (coneArgument T ε x₀ (t, x))).hasDerivAt).comp_hasFDerivAt (t, x)
    (((contDiff_coneArgument T ε x₀).differentiable (by simp) (t, x)).hasFDerivAt)
  change HasFDerivAt (fun z => Real.smoothTransition (coneArgument T ε x₀ z)) _ (t, x) at hd
  unfold jointDerivative
  rw [heq.fderiv_eq, hd.fderiv]
  simp only [ContinuousLinearMap.smul_apply, smul_eq_mul]
  rw [← jointDerivative, jointDerivative_coneArgument]

/-- Spatial gradient of a spacetime weight, using actual joint coordinate derivatives. -/
def weightSpatialGradient (φ : ClassicalParameter → ℝ) (z : ClassicalParameter) : Momentum :=
  WithLp.toLp 2 (fun i => jointDerivative φ (spaceDirection i) z)

theorem coneWeight_timeDerivative (T ε t : ℝ) (x₀ x : Momentum) (ht : t ∈ Set.Icc 0 T) :
    jointDerivative (coneWeight T ε x₀) timeDirection (t, x) =
      -2 * (T - t + ε) * deriv Real.smoothTransition (coneArgument T ε x₀ (t, x)) := by
  rw [jointDerivative_coneWeight T ε t x₀ x ht]
  simp only [timeDirection, inner_zero_right, mul_zero, sub_zero, mul_one]
  ring

set_option backward.isDefEq.respectTransparency false in
theorem coneWeight_spatialGradient (T ε t : ℝ) (x₀ x : Momentum) (ht : t ∈ Set.Icc 0 T) :
    weightSpatialGradient (coneWeight T ε x₀) (t, x) =
      (-2 * deriv Real.smoothTransition (coneArgument T ε x₀ (t, x))) • (x - x₀) := by
  ext i
  change jointDerivative (coneWeight T ε x₀) (spaceDirection i) (t, x) = _
  rw [jointDerivative_coneWeight T ε t x₀ x ht]
  simp only [spaceDirection, mul_zero, zero_sub, EuclideanSpace.inner_single_right,
    RCLike.conj_to_real, one_mul, PiLp.smul_apply, smul_eq_mul]
  ring

/-- Speed-one weight inequality on the specified finite interval, including its boundary. -/
theorem coneWeight_speed_bound (T ε : ℝ) (hε : 0 < ε) (x₀ : Momentum)
    (t : ℝ) (ht : t ∈ Set.Icc 0 T) (x : Momentum) :
    jointDerivative (coneWeight T ε x₀) timeDirection (t, x) +
      ‖weightSpatialGradient (coneWeight T ε x₀) (t, x)‖ ≤ 0 := by
  rw [coneWeight_timeDerivative T ε t x₀ x ht, coneWeight_spatialGradient T ε t x₀ x ht,
    norm_smul, Real.norm_eq_abs, abs_mul, abs_neg, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2),
    abs_of_nonneg Real.smoothTransition.monotone.deriv_nonneg]
  by_cases hq : coneArgument T ε x₀ (t, x) ≤ 0
  · rw [smoothTransition_deriv_zero_of_nonpos hq]
    simp only [mul_zero, zero_mul, add_zero, le_refl]
  · have hr := coneArgument_radius (show 0 ≤ T - t + ε by linarith [ht.2, hε]) (lt_of_not_ge hq)
    have hd := Real.smoothTransition.monotone.deriv_nonneg
      (x := coneArgument T ε x₀ (t, x))
    have hi := mul_le_mul_of_nonneg_left hr.le (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hd)
    nlinarith

set_option backward.isDefEq.respectTransparency false in
/-- The actual energy-flux bound controls the rate produced by any weight. -/
theorem localizedEnergyRate_le (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (φ : ClassicalParameter → ℝ) (z : ClassicalParameter) :
    localizedEnergyRate m hm h φ z ≤
      (jointDerivative φ timeDirection z + ‖weightSpatialGradient φ z‖) *
        localEnergy m hm h z := by
  have hi : (∑ i : Fin 3, jointDerivative φ (spaceDirection i) z * localFlux m hm h z i) =
      ⟪weightSpatialGradient φ z, localFlux m hm h z⟫ := by
    rw [PiLp.inner_apply]
    simp only [weightSpatialGradient, RCLike.inner_apply, conj_trivial]
    apply Finset.sum_congr rfl
    intro i _
    ring
  have hb := (real_inner_le_norm (weightSpatialGradient φ z) (localFlux m hm h z)).trans
    (mul_le_mul_of_nonneg_left (norm_localFlux_le_energy m hm h z)
      (norm_nonneg (weightSpatialGradient φ z)))
  unfold localizedEnergyRate
  rw [hi, add_mul]
  exact add_le_add le_rfl hb

/-- The actual localized energy derivative is nonpositive on the finite cone interval. -/
theorem deriv_coneLocalizedEnergy_nonpos (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε) (x₀ : Momentum)
    (t : ℝ) (ht : t ∈ Set.Icc 0 T) :
    deriv (localizedEnergy m hm h (coneWeight T ε x₀)) t ≤ 0 := by
  rw [deriv_localizedEnergy m hm h (contDiff_coneWeight T ε x₀)
    (coneWeight_hasCompactSupport T ε hT hε x₀)]
  apply integral_nonpos
  intro x
  exact (localizedEnergyRate_le m hm h (coneWeight T ε x₀) (t, x)).trans
    (mul_nonpos_of_nonpos_of_nonneg (coneWeight_speed_bound T ε hε x₀ t ht x)
      (localEnergy_nonneg m hm h (t, x)))

/-- Nonincrease of the actual weighted field energy on `[0,T]`, earned from
its integral identity and the explicitly constructed cone weight. -/
theorem coneLocalizedEnergy_antitoneOn (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε) (x₀ : Momentum) :
    AntitoneOn (localizedEnergy m hm h (coneWeight T ε x₀)) (Set.Icc 0 T) := by
  have hd : Differentiable ℝ (localizedEnergy m hm h (coneWeight T ε x₀)) := fun t =>
    (hasDerivAt_localizedEnergy m hm h (contDiff_coneWeight T ε x₀)
      (coneWeight_hasCompactSupport T ε hT hε x₀) t).differentiableAt
  exact antitoneOn_of_deriv_nonpos (convex_Icc (0 : ℝ) T)
    hd.continuous.continuousOn hd.differentiableOn
    (fun t ht => deriv_coneLocalizedEnergy_nonpos m hm h T ε hT hε x₀ t (interior_subset ht))

/-- The weight is also strictly positive at the center of its initial spatial ball. -/
theorem coneWeight_initial_center_pos (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε)
    (x₀ : Momentum) : 0 < coneWeight T ε x₀ (0, x₀) := by
  rw [coneWeight, coneTimeCutoff_one T 0 ⟨le_rfl, hT⟩, one_mul]
  apply Real.smoothTransition.pos_of_pos
  simp only [coneArgument, sub_zero, sub_self, norm_zero, zero_pow (by decide : 2 ≠ 0),
    sub_zero]
  exact sq_pos_of_pos (add_pos_of_nonneg_of_pos hT hε)

/-- A compact real test gives strictly positive initial energy for this actual
cone weight. Thus interval monotonicity is tested on a nonzero weight and field. -/
theorem coneLocalizedEnergy_compact_positive (m : ℝ) (hm : 0 < m)
    (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε) :
    ∃ h : SpatialSchwartz, HasCompactSupport (h : Momentum → ℝ) ∧
      0 < localizedEnergy m hm h (coneWeight T ε 0) 0 := by
  obtain ⟨h, hc, he⟩ := localEnergy_compact_positive m hm
  refine ⟨h, hc, ?_⟩
  apply integral_pos_of_integrable_nonneg_nonzero (x := (0 : Momentum))
    (((contDiff_coneWeight T ε 0).continuous.comp (continuous_const.prodMk continuous_id)).mul
      ((contDiff_localEnergy m hm h).continuous.comp
        (continuous_const.prodMk continuous_id)))
    (integrable_localizedEnergy m hm h (contDiff_coneWeight T ε 0)
      (coneWeight_hasCompactSupport T ε hT hε 0) 0)
    (fun x => mul_nonneg (coneWeight_nonneg T ε 0 (0, x)) (localEnergy_nonneg m hm h (0, x)))
  change coneWeight T ε 0 (0, 0) * localEnergy m hm h (0, 0) ≠ 0
  exact ne_of_gt (mul_pos (coneWeight_initial_center_pos T ε hT hε 0) he)

#check coneWeight_speed_bound
#check coneLocalizedEnergy_antitoneOn

example : 0 < coneWeight 1 1 (0 : Momentum) (1, 0) :=
  coneWeight_tip_pos 1 1 (by norm_num) (by norm_num) 0

assert_pure_kernel coneTimeCutoff_eventually_one
assert_pure_kernel contDiff_coneWeight
assert_pure_kernel coneWeight_hasCompactSupport
assert_pure_kernel coneWeight_initial_tsupport
assert_pure_kernel coneWeight_tip_pos
assert_pure_kernel smoothTransition_deriv_zero_of_nonpos
assert_pure_kernel jointDerivative_coneWeight
assert_pure_kernel coneWeight_speed_bound
assert_pure_kernel localizedEnergyRate_le
assert_pure_kernel coneLocalizedEnergy_antitoneOn
assert_pure_kernel coneLocalizedEnergy_compact_positive

#print axioms coneWeight_speed_bound
#print axioms coneLocalizedEnergy_antitoneOn
#print axioms coneLocalizedEnergy_compact_positive

end PhysProof.PauliJordan
