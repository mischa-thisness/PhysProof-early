import PhysProof.Physics.QFT.FreeField.PauliJordanConeWeight
import Mathlib.Topology.Order.DenselyOrdered

/-!
# Finite propagation of the actual massive Pauli–Jordan classical solution

For arbitrary real spatial Schwartz data, the actual solution at `(t,x)` is
zero if the data vanish on the closed ball with center `x` and radius `|t|`.
The proof computes the initial spatial jet, uses the earned compact cone-energy
identity, reaches the exact cone boundary by continuity, and derives negative
time from momentum reflection and complex conjugation of the actual integral.
No PDE, support, conservation or finite-propagation hypothesis is supplied.
The distributional causal-support application and free-field locality remain
separate steps; this leaf does not change the original locality axiom.
-/

noncomputable section

open MeasureTheory
open scoped Topology ContDiff ComplexConjugate

namespace PhysProof.PauliJordan

/-- The initial spatial jet is zero because the actual initial displacement is
identically zero, not because of an assumed support statement. -/
theorem fieldJet_spatial_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (x : Momentum) (i : Fin 3) : fieldJet m hm h (spaceDirection i) (0, x) = 0 := by
  have hs := fderiv_spatial_slice (contDiff_energyField m hm h) 0 x i
  have hz : (fun y : Momentum => energyField m hm h (0, y)) = fun _ => (0 : ℝ) := by
    funext y
    exact classicalSolution_zero m hm h y
  rw [hz, fderiv_const_apply, ContinuousLinearMap.zero_apply] at hs
  exact hs.symm

/-- The actual initial time jet retains the positive `2π` Fourier normalization. -/
theorem fieldJet_time_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (x : Momentum) : fieldJet m hm h timeDirection (0, x) = 2 * Real.pi * h x :=
  (hasDerivAt_energyField_time m hm h 0 x).deriv.symm.trans
    (hasDerivAt_classicalSolution_zero m hm h x).deriv

/-- Exact initial energy, including the earned vanishing spatial gradient. -/
theorem localEnergy_initial (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (x : Momentum) :
    localEnergy m hm h (0, x) = (2 * Real.pi * h x) ^ 2 / 2 := by
  simp only [localEnergy, fieldJet_time_zero, fieldJet_spatial_zero, energyField,
    classicalSolution_zero, zero_pow (by decide : 2 ≠ 0), Finset.sum_const_zero,
    mul_zero, add_zero]

/-- Zero initial data on the cone's initial ball give zero actual weighted energy. -/
theorem coneLocalizedEnergy_initial_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε) (x₀ : Momentum)
    (hzero : ∀ y ∈ Metric.closedBall x₀ (T + ε), h y = 0) :
    localizedEnergy m hm h (coneWeight T ε x₀) 0 = 0 := by
  apply integral_eq_zero_of_ae
  filter_upwards [] with y
  change coneWeight T ε x₀ (0, y) * localEnergy m hm h (0, y) = 0
  by_cases hy : y ∈ Metric.closedBall x₀ (T + ε)
  · simp only [localEnergy_initial, hzero y hy, mul_zero, zero_pow (by decide : 2 ≠ 0),
      zero_div]
  · have hw : coneWeight T ε x₀ (0, y) = 0 := by
      by_contra hn
      exact hy (coneWeight_initial_tsupport T ε hT hε x₀ (subset_closure hn))
    rw [hw, zero_mul]

/-- Positive mass makes nonzero actual field value have positive actual energy. -/
theorem localEnergy_pos_of_field_ne_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) (hu : energyField m hm h z ≠ 0) :
    0 < localEnergy m hm h z := by
  rw [localEnergy_eq_norm]
  have hmass : 0 < (2 * Real.pi * m) ^ 2 := by positivity
  have hfield : 0 < energyField m hm h z ^ 2 := sq_pos_iff.mpr hu
  have hp := mul_pos hmass hfield
  have hv := sq_nonneg (fieldJet m hm h timeDirection z)
  have hg := sq_nonneg ‖localGradient m hm h z‖
  linarith

/-- Finite propagation with a positive radius margin, from the actual compact
weighted energy and positivity at the cone tip. -/
theorem classicalSolution_eq_zero_of_initial_margin (m : ℝ) (hm : 0 < m)
    (h : SpatialSchwartz) (T ε : ℝ) (hT : 0 ≤ T) (hε : 0 < ε) (x₀ : Momentum)
    (hzero : ∀ y ∈ Metric.closedBall x₀ (T + ε), h y = 0) :
    classicalSolution m hm h T x₀ = 0 := by
  have hmono := coneLocalizedEnergy_antitoneOn m hm h T ε hT hε x₀
    ⟨le_rfl, hT⟩ ⟨hT, le_rfl⟩ hT
  rw [coneLocalizedEnergy_initial_zero m hm h T ε hT hε x₀ hzero] at hmono
  by_contra hu
  have he := localEnergy_pos_of_field_ne_zero m hm h (T, x₀) hu
  have hpos : 0 < localizedEnergy m hm h (coneWeight T ε x₀) T := by
    apply integral_pos_of_integrable_nonneg_nonzero (x := x₀)
      (((contDiff_coneWeight T ε x₀).continuous.comp
        (continuous_const.prodMk continuous_id)).mul
        ((contDiff_localEnergy m hm h).continuous.comp
          (continuous_const.prodMk continuous_id)))
      (integrable_localizedEnergy m hm h (contDiff_coneWeight T ε x₀)
        (coneWeight_hasCompactSupport T ε hT hε x₀) T)
      (fun y => mul_nonneg (coneWeight_nonneg T ε x₀ (T, y))
        (localEnergy_nonneg m hm h (T, y)))
    exact ne_of_gt (mul_pos (coneWeight_tip_pos T ε hT hε x₀) he)
  exact (not_lt_of_ge hmono) hpos

/-- The exact closed-cone radius follows by approaching the final time from
below. No support-density or tail-approximation premise is needed. -/
theorem classicalSolution_eq_zero_of_initial_closedBall_nonneg
    (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (T : ℝ) (hT : 0 ≤ T) (x₀ : Momentum)
    (hzero : ∀ y ∈ Metric.closedBall x₀ T, h y = 0) :
    classicalSolution m hm h T x₀ = 0 := by
  rcases hT.eq_or_lt with rfl | hT
  · exact classicalSolution_zero m hm h x₀
  have hc : ContinuousAt (fun s : ℝ => classicalSolution m hm h s x₀) T :=
    (hasDerivAt_energyField_time m hm h T x₀).continuousAt
  have hclosure : T ∈ closure (Set.Ico (0 : ℝ) T) := by
    rw [closure_Ico (ne_of_lt hT)]
    exact ⟨hT.le, le_rfl⟩
  apply hc.continuousWithinAt.eq_const_of_mem_closure hclosure
  intro s hs
  apply classicalSolution_eq_zero_of_initial_margin m hm h s ((T - s) / 2)
    hs.1 (by linarith [hs.2]) x₀
  intro y hy
  apply hzero y
  exact Metric.closedBall_subset_closedBall (by linarith [hs.2]) hy

/-- The positive-frequency phase at reversed time and momentum is conjugated. -/
theorem timePhase_neg_time_neg_momentum (m : ℝ) (hm : 0 < m) (t : ℝ) (p : Momentum) :
    timePhase m hm (-t) (-p) = conj (timePhase m hm t p) := by
  have hw : onShellEnergy m hm (-p) = onShellEnergy m hm p := by simp [onShellEnergy]
  simp only [timePhase, hw, ← Complex.exp_conj, map_mul, Complex.conj_ofReal,
    Complex.conj_I]
  congr 1
  push_cast
  ring

/-- Oddness in time, derived from the actual mass-shell density and reality of
the Schwartz test. The phase and measure normalization are preserved. -/
theorem timeKernel_neg (m : ℝ) (hm : 0 < m) (t : ℝ) (h : SpatialSchwartz) :
    timeKernel m hm (-t) h = -timeKernel m hm t h := by
  let G : ℝ → Momentum → ℂ := fun s p =>
    (1 / (2 * onShellEnergy m hm p) : ℝ) •
      (timePhase m hm s p * spatialInverseFourier h p)
  have hneg (p : Momentum) : G (-t) (-p) = conj (G t p) := by
    have hw : onShellEnergy m hm (-p) = onShellEnergy m hm p := by simp [onShellEnergy]
    dsimp only [G]
    rw [hw, timePhase_neg_time_neg_momentum, spatialInverseFourier_neg, ← map_mul]
    exact (Complex.conjCLE.map_smul (1 / (2 * onShellEnergy m hm p))
      (timePhase m hm t p * spatialInverseFourier h p)).symm
  have hc : (∫ p, G (-t) p) = conj (∫ p, G t p) := by
    calc
      _ = ∫ p, G (-t) (-p) := (integral_neg_eq_self (G (-t)) volume).symm
      _ = ∫ p, conj (G t p) := integral_congr_ae (Filter.Eventually.of_forall hneg)
      _ = _ := integral_conj
  rw [timeKernel_apply, timeKernel_apply, integral_massShell_eq_density,
    integral_massShell_eq_density]
  change 2 * (∫ p, G (-t) p).im = -(2 * (∫ p, G t p).im)
  rw [hc, Complex.conj_im]
  ring

/-- Time oddness of the actual classical solution at fixed position. -/
theorem classicalSolution_neg (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    classicalSolution m hm h (-t) x = -classicalSolution m hm h t x := by
  simp only [classicalSolution_eq_timeKernel, timeKernel_neg]

/-- Actual finite propagation at unit speed for arbitrary real Schwartz data,
including both time orientations and the exact closed-cone boundary. -/
theorem classicalSolution_eq_zero_of_initial_closedBall
    (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (t : ℝ) (x₀ : Momentum)
    (hzero : ∀ y ∈ Metric.closedBall x₀ |t|, h y = 0) :
    classicalSolution m hm h t x₀ = 0 := by
  rcases le_or_gt 0 t with ht | ht
  · apply classicalSolution_eq_zero_of_initial_closedBall_nonneg m hm h t ht x₀
    simpa only [abs_of_nonneg ht] using hzero
  · have hz := classicalSolution_eq_zero_of_initial_closedBall_nonneg m hm h (-t)
      (neg_nonneg.mpr ht.le) x₀ (by simpa only [abs_of_neg ht] using hzero)
    rw [classicalSolution_neg] at hz
    exact neg_eq_zero.mp hz

/-- A nonzero compact bump satisfies the actual vanishing-data hypothesis at
a spatially separated cone, while retaining nonzero initial velocity at the origin. -/
theorem finitePropagation_compact_control (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, HasCompactSupport (h : Momentum → ℝ) ∧ h 0 = 1 ∧
      (∀ y ∈ Metric.closedBall (EuclideanSpace.single (0 : Fin 3) (4 : ℝ)) 1, h y = 0) ∧
      classicalSolution m hm h 1 (EuclideanSpace.single (0 : Fin 3) (4 : ℝ)) = 0 ∧
      deriv (fun t => classicalSolution m hm h t 0) 0 = 2 * Real.pi := by
  let b : ContDiffBump (0 : Momentum) := ⟨1, 2, by norm_num, by norm_num⟩
  let h : SpatialSchwartz := b.hasCompactSupport.toSchwartzMap b.contDiff
  have h0 : h 0 = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
  have hz : ∀ y ∈ Metric.closedBall (EuclideanSpace.single (0 : Fin 3) (4 : ℝ)) 1,
      h y = 0 := by
    intro y hy
    apply b.zero_of_le_dist
    have hd := dist_triangle (EuclideanSpace.single (0 : Fin 3) (4 : ℝ)) y 0
    have hn : dist (EuclideanSpace.single (0 : Fin 3) (4 : ℝ)) (0 : Momentum) = 4 := by
      simp
    rw [hn, dist_comm _ y] at hd
    change dist y (EuclideanSpace.single (0 : Fin 3) (4 : ℝ)) ≤ 1 at hy
    change 2 ≤ dist y 0
    linarith
  refine ⟨h, b.hasCompactSupport, h0, hz, ?_, ?_⟩
  · apply classicalSolution_eq_zero_of_initial_closedBall m hm h 1
    simpa only [abs_one] using hz
  · rw [(hasDerivAt_classicalSolution_zero m hm h 0).deriv, h0, mul_one]

#check localEnergy_initial
#check timeKernel_neg
#check classicalSolution_eq_zero_of_initial_closedBall

example (h : SpatialSchwartz) (x : Momentum) : classicalSolution 1 one_pos h 0 x = 0 :=
  classicalSolution_zero 1 one_pos h x

assert_pure_kernel fieldJet_spatial_zero
assert_pure_kernel fieldJet_time_zero
assert_pure_kernel localEnergy_initial
assert_pure_kernel coneLocalizedEnergy_initial_zero
assert_pure_kernel localEnergy_pos_of_field_ne_zero
assert_pure_kernel classicalSolution_eq_zero_of_initial_margin
assert_pure_kernel classicalSolution_eq_zero_of_initial_closedBall_nonneg
assert_pure_kernel timeKernel_neg
assert_pure_kernel classicalSolution_neg
assert_pure_kernel classicalSolution_eq_zero_of_initial_closedBall

assert_pure_kernel finitePropagation_compact_control

#print axioms localEnergy_initial
#print axioms timeKernel_neg
#print axioms classicalSolution_eq_zero_of_initial_closedBall
#print axioms finitePropagation_compact_control

end PhysProof.PauliJordan
