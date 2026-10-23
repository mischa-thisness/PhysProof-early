/- @dashboard
id: page_wootters_finite_window_bridge
label: Populated finite-window bounds and short-window control
domain: quantum_info
phase: 10
difficulty: medium
blocks: unified_validation
blockedBy: page_wootters_finite_window
desc: Certifies a long finite window and an exact short-window departure from the period law.
relevance: Positive conditioning mass alone does not justify complete-period averaging.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/html/1310.4691v1
-/

/- PLAIN
A window of phase length 32 has a positive clock-event population and a
controlled error for every starting phase. A shorter window gives a different
conditional probability even though both clock-event populations are positive.
These are exact ideal-model comparisons, not new experimental error bars.
confidence: 88
breaks: Phase length and uniform sampling are stipulated; plate settings are not calibrated here.
-/

import PhysProof.Physics.Quantum.PageWoottersFiniteWindow

/-!
The Moreva v1 Eq.11 discrepancy and all earlier empirical admissions are
preserved. The source's random plate choices do not establish continuous
uniform sampling on these stipulated windows. No cosmological clock or
physical delay calibration follows from the dimensionless phase calculation.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.Validation.PageWoottersFiniteWindowBridge
open PhysProof.Quantum.PageWoottersTwoTimeInstrument
open PhysProof.Quantum.PageWoottersFiniteWindow

/-- An inhabited finite window with a nontrivial uniform error bound. -/
theorem length32_certificate (a δ : ℝ) (b j : Fin 2) :
    31/128 ≤ windowClock a 32 δ b ∧
    |windowConditional a 32 δ b j-conditional δ b j| ≤ 17/248 ∧
    (∑ j, windowConditional a 32 δ b j) = 1 := by
  refine ⟨?_,?_,(windowConditional_distribution a 32 δ b (by norm_num)).2⟩
  · have h := (windowClock_lower a 32 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 32 δ b j (by norm_num)
    norm_num at h
    exact h

/-- The full-period predecessor is recovered at arbitrary start for two periods. -/
theorem two_periods_exact (a δ : ℝ) (b j : Fin 2) :
    windowJoint a (4*Real.pi) δ (b,j) = averagedJoint δ (b,j) := by
  simpa only [Nat.cast_ofNat, show (2:ℝ)*(2*Real.pi) = 4*Real.pi by ring] using
    full_periods_exact a δ 2 (by norm_num) b j

lemma short_cos_two : cosineWindow 0 (Real.pi/4) 2 0 = 2/Real.pi := by
  unfold cosineWindow
  rw [show (2:ℝ)*(0+Real.pi/4)+0 = Real.pi/2 by ring,Real.sin_pi_div_two]
  norm_num
  ring

lemma short_cos_four : cosineWindow 0 (Real.pi/4) 4 0 = 0 := by
  unfold cosineWindow
  rw [show (4:ℝ)*(0+Real.pi/4)+0 = Real.pi by ring,Real.sin_pi]
  norm_num

theorem short_window_masses :
    windowJoint 0 (Real.pi/4) 0 (0,1) = 3/16+1/(2*Real.pi) ∧
    windowClock 0 (Real.pi/4) 0 0 = 1/4+1/(2*Real.pi) ∧
    windowClock 0 (Real.pi/4) 0 1 = 1/4-1/(2*Real.pi) := by
  have hL : Real.pi/4 ≠ 0 := by positivity
  rw [windowJoint_formula _ _ _ _ _ hL,windowClock_formula _ _ _ _ hL,
    windowClock_formula _ _ _ _ hL]
  norm_num [center,clockSign,systemSign,short_cos_two,short_cos_four]
  constructor
  · ring
  · constructor <;> ring

/-- A short uniform window differs from the full-period law, with no null conditioning. -/
theorem short_window_control :
    0 < windowClock 0 (Real.pi/4) 0 0 ∧
    0 < windowClock 0 (Real.pi/4) 0 1 ∧
    windowConditional 0 (Real.pi/4) 0 0 1 = (3*Real.pi+8)/(4*Real.pi+8) ∧
    conditional 0 0 1 < windowConditional 0 (Real.pi/4) 0 0 1 := by
  have hm := short_window_masses
  have hc : windowConditional 0 (Real.pi/4) 0 0 1 =
      (3*Real.pi+8)/(4*Real.pi+8) := by
    rw [windowConditional,hm.1,hm.2.1]
    field_simp
    ring
  refine ⟨?_,?_,hc,?_⟩
  · rw [hm.2.1]; positivity
  · rw [hm.2.2]
    have hf : 1/(2*Real.pi) < (1/4:ℝ) := by
      apply (div_lt_iff₀ (by positivity : 0 < 2*Real.pi)).mpr
      nlinarith [Real.pi_gt_three]
    linarith
  · rw [hc,conditional_HV]
    norm_num
    apply (lt_div_iff₀ (by positivity : 0 < 4*Real.pi+8)).mpr
    nlinarith

/-- Derived length-32 finite-window conditional error bound and clock mass floor. -/
theorem pw_finite_window_length32_matches_derived (a δ : ℝ) (b j : Fin 2) :
    |windowConditional a 32 δ b j - conditional δ b j| ≤ 17 / 248 ∧
    31 / 128 ≤ windowClock a 32 δ b :=
  ⟨(length32_certificate a δ b j).2.1, (length32_certificate a δ b j).1⟩

/-- Derived exact recovery of the full-period joint law over a two-period window. -/
theorem pw_two_period_window_matches_derived (a δ : ℝ) (b j : Fin 2) :
    windowJoint a (4 * Real.pi) δ (b, j) = averagedJoint δ (b, j) :=
  two_periods_exact a δ b j

/-- Derived short-window conditional law and strict departure from the full-period law. -/
theorem pw_win_w6_short_window_departure_matches_derived :
    0 < windowClock 0 (Real.pi/4) 0 0 ∧
    0 < windowClock 0 (Real.pi/4) 0 1 ∧
    windowConditional 0 (Real.pi/4) 0 0 1 = (3*Real.pi+8)/(4*Real.pi+8) ∧
    conditional 0 0 1 < windowConditional 0 (Real.pi/4) 0 0 1 :=
  short_window_control

/-- Derived exact joint and clock marginal masses on the short window [0, π/4]. -/
theorem pw_win_w6_short_window_masses_matches_derived :
    windowJoint 0 (Real.pi/4) 0 (0,1) = 3/16 + 1/(2*Real.pi) ∧
    windowClock 0 (Real.pi/4) 0 0 = 1/4 + 1/(2*Real.pi) ∧
    windowClock 0 (Real.pi/4) 0 1 = 1/4 - 1/(2*Real.pi) :=
  short_window_masses

/-- Derived length-32 raw joint and clock marginal error bounds with total
    probability conservation. -/
theorem pw_win_s987_length32_raw_joint_and_clock_error_matches_derived (a δ : ℝ) (b j : Fin 2) :
    |windowJoint a 32 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 1024 ∧
    |windowClock a 32 δ b - 1 / 4| ≤ 1 / 128 ∧
    (∑ z : D, windowJoint a 32 δ z) = 1 / 2 ∧
    (∑ k, windowConditional a 32 δ b k) = 1 := by
  refine ⟨?_, ?_, windowJoint_total a 32 δ (by norm_num), (length32_certificate a δ b j).2.2⟩
  · have h := windowJoint_error a 32 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowClock_error a 32 δ b (by norm_num)
    norm_num at h
    exact h

/-- Derived single-period exact recovery, exact rational short-window HH joint mass 1/16,
    and clock marginal sum. -/
theorem pw_win_s987_single_period_exact_and_short_complement_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    windowJoint a (2 * Real.pi) δ (b, j) = averagedJoint δ (b, j) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) = 1 / 16 ∧
    windowClock 0 (Real.pi / 4) 0 0 + windowClock 0 (Real.pi / 4) 0 1 = 1 / 2 := by
  have h1 : windowJoint a (2 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
    simpa only [Nat.cast_one, one_mul] using full_periods_exact a δ 1 (by norm_num) b j
  have hsum : windowClock 0 (Real.pi / 4) 0 0 =
      windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (0, 1) := by
    unfold windowClock
    exact Fin.sum_univ_two _
  refine ⟨h1, ?_, ?_⟩
  · linarith [short_window_masses.1, short_window_masses.2.1, hsum]
  · linarith [short_window_masses.2.1, short_window_masses.2.2]

/-- Derived short-window H-branch conditional probability, binary conditional normalization, and second-clock-branch joint probabilities. -/
theorem pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived :
    windowConditional 0 (Real.pi / 4) 0 0 0 = Real.pi / (4 * Real.pi + 8) ∧
    windowConditional 0 (Real.pi / 4) 0 0 0 + windowConditional 0 (Real.pi / 4) 0 0 1 = 1 ∧
    windowJoint 0 (Real.pi / 4) 0 (1, 0) = 3 / 16 - 1 / (2 * Real.pi) ∧
    windowJoint 0 (Real.pi / 4) 0 (1, 1) = 1 / 16 := by
  have hpi : (Real.pi : ℝ) ≠ 0 := ne_of_gt Real.pi_pos
  have hden : (4 * Real.pi + 8 : ℝ) ≠ 0 := by linarith [Real.pi_pos]
  have hhh : windowJoint 0 (Real.pi / 4) 0 (0, 0) = 1 / 16 :=
    (pw_win_s987_single_period_exact_and_short_complement_matches_derived 0 0 0 0).2.1
  have hcond0 : windowConditional 0 (Real.pi / 4) 0 0 0 = Real.pi / (4 * Real.pi + 8) := by
    unfold windowConditional
    rw [hhh, short_window_masses.2.1]
    field_simp
    ring
  have h10 : windowJoint 0 (Real.pi / 4) 0 (1, 0) = 3 / 16 - 1 / (2 * Real.pi) := by
    have hL : Real.pi / 4 ≠ 0 := by positivity
    rw [windowJoint_formula _ _ _ _ _ hL]
    norm_num [center, clockSign, systemSign, short_cos_two, short_cos_four]
    ring
  have hsum1 : windowClock 0 (Real.pi / 4) 0 1 =
      windowJoint 0 (Real.pi / 4) 0 (1, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 1) := by
    unfold windowClock
    exact Fin.sum_univ_two _
  refine ⟨hcond0, ?_, h10, ?_⟩
  · rw [hcond0, short_window_control.2.2.1]
    field_simp
    ring
  · linarith [short_window_masses.2.2, h10, hsum1]

/-- Derived length-64 tightened conditional and joint window error bounds, clock marginal lower bound, and 3-period exact average recovery. -/
theorem pw_win_s991_length64_tightened_bounds_and_three_periods_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    63 / 256 ≤ windowClock a 64 δ b ∧
    |windowConditional a 64 δ b j - conditional δ b j| ≤ 17 / 504 ∧
    |windowJoint a 64 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 2048 ∧
    windowJoint a (6 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · have h := (windowClock_lower a 64 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 64 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowJoint_error a 64 δ b j (by norm_num)
    norm_num at h
    exact h
  · simpa only [Nat.cast_ofNat, show (3 : ℝ) * (2 * Real.pi) = 6 * Real.pi by ring] using
      full_periods_exact a δ 3 (by norm_num) b j

/-- Derived length-128 tightened conditional, joint, and clock marginal error bounds, clock marginal lower bound 127/512, and 4-period exact average recovery. -/
theorem pw_win_w18_length128_tightened_bounds_and_four_periods_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    127 / 512 ≤ windowClock a 128 δ b ∧
    |windowConditional a 128 δ b j - conditional δ b j| ≤ 17 / 1016 ∧
    |windowJoint a 128 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 4096 ∧
    |windowClock a 128 δ b - 1 / 4| ≤ 1 / 512 ∧
    windowJoint a (8 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have h := (windowClock_lower a 128 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 128 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowJoint_error a 128 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowClock_error a 128 δ b (by norm_num)
    norm_num at h
    exact h
  · simpa only [Nat.cast_ofNat, show (4 : ℝ) * (2 * Real.pi) = 8 * Real.pi by ring] using
      full_periods_exact a δ 4 (by norm_num) b j

/-- Derived second-clock-branch (b = 1) short-window conditional probabilities, binary conditional normalization, and four-outcome joint probability sum 1/2. -/
theorem pw_win_w18_short_window_second_clock_branch_conditional_and_total_sum_matches_derived :
    windowConditional 0 (Real.pi / 4) 0 1 0 = (3 * Real.pi - 8) / (4 * Real.pi - 8) ∧
    windowConditional 0 (Real.pi / 4) 0 1 1 = Real.pi / (4 * Real.pi - 8) ∧
    windowConditional 0 (Real.pi / 4) 0 1 0 + windowConditional 0 (Real.pi / 4) 0 1 1 = 1 ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (0, 1) +
      windowJoint 0 (Real.pi / 4) 0 (1, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 1) = 1 / 2 := by
  have hpi : (Real.pi : ℝ) ≠ 0 := ne_of_gt Real.pi_pos
  have hden : (4 * Real.pi - 8 : ℝ) ≠ 0 := by linarith [Real.pi_gt_three]
  have hclock1 : (1 / 4 - 1 / (2 * Real.pi) : ℝ) ≠ 0 := by
    rw [← short_window_masses.2.2]
    exact ne_of_gt short_window_control.2.1
  have h10 : windowJoint 0 (Real.pi / 4) 0 (1, 0) = 3 / 16 - 1 / (2 * Real.pi) :=
    pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived.2.2.1
  have h11 : windowJoint 0 (Real.pi / 4) 0 (1, 1) = 1 / 16 :=
    pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived.2.2.2
  have h00 : windowJoint 0 (Real.pi / 4) 0 (0, 0) = 1 / 16 :=
    (pw_win_s987_single_period_exact_and_short_complement_matches_derived 0 0 0 0).2.1
  have hcond10 : windowConditional 0 (Real.pi / 4) 0 1 0 =
      (3 * Real.pi - 8) / (4 * Real.pi - 8) := by
    unfold windowConditional
    rw [h10, short_window_masses.2.2, div_eq_div_iff hclock1 hden]
    field_simp
    ring
  have hcond11 : windowConditional 0 (Real.pi / 4) 0 1 1 =
      Real.pi / (4 * Real.pi - 8) := by
    unfold windowConditional
    rw [h11, short_window_masses.2.2, div_eq_div_iff hclock1 hden]
    field_simp
    ring
  refine ⟨hcond10, hcond11, ?_, ?_⟩
  · rw [hcond10, hcond11, ← add_div, div_eq_iff hden]
    ring
  · linarith [h00, short_window_masses.1, h10, h11]

/-- Derived length-256 tightened conditional (1/120), joint (9/8192), and clock (1/1024) error
    bounds, clock marginal lower bound 255/1024, and 5-period exact average recovery. -/
theorem pw_win_w22_length256_tightened_bounds_and_five_periods_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    255 / 1024 ≤ windowClock a 256 δ b ∧
    |windowConditional a 256 δ b j - conditional δ b j| ≤ 1 / 120 ∧
    |windowJoint a 256 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 8192 ∧
    |windowClock a 256 δ b - 1 / 4| ≤ 1 / 1024 ∧
    windowJoint a (10 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have h := (windowClock_lower a 256 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 256 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowJoint_error a 256 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowClock_error a 256 δ b (by norm_num)
    norm_num at h
    exact h
  · simpa only [Nat.cast_ofNat, show (5 : ℝ) * (2 * Real.pi) = 10 * Real.pi by ring] using
      full_periods_exact a δ 5 (by norm_num) b j

/-- Derived short-window [0, π/4] conditional branch biases on both clock branches,
    cross-branch joint probability sums (3/8 and 1/8), and clock-branch asymmetry 1/π. -/
theorem pw_win_w22_short_window_conditional_bias_and_cross_branch_sums_matches_derived :
    windowConditional 0 (Real.pi / 4) 0 0 1 -
      windowConditional 0 (Real.pi / 4) 0 0 0 = (2 * Real.pi + 8) / (4 * Real.pi + 8) ∧
    windowConditional 0 (Real.pi / 4) 0 1 0 -
      windowConditional 0 (Real.pi / 4) 0 1 1 = (2 * Real.pi - 8) / (4 * Real.pi - 8) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 1) +
      windowJoint 0 (Real.pi / 4) 0 (1, 0) = 3 / 8 ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) +
      windowJoint 0 (Real.pi / 4) 0 (1, 1) = 1 / 8 ∧
    windowClock 0 (Real.pi / 4) 0 0 - windowClock 0 (Real.pi / 4) 0 1 = 1 / Real.pi := by
  have h991 := pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived
  have hw18 := pw_win_w18_short_window_second_clock_branch_conditional_and_total_sum_matches_derived
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [short_window_control.2.2.1, h991.1]
    ring
  · rw [hw18.1, hw18.2.1]
    ring
  · linarith [short_window_masses.1, h991.2.2.1]
  · linarith [(pw_win_s987_single_period_exact_and_short_complement_matches_derived 0 0 0 0).2.1,
      h991.2.2.2]
  · rw [short_window_masses.2.1, short_window_masses.2.2]
    ring

/-- Derived length-512 tightened conditional (17/4088), joint (9/16384), and clock (1/2048) error
    bounds, clock marginal lower bound 511/2048, and 6-period exact average recovery. -/
theorem pw_win_w26_length512_tightened_bounds_and_six_periods_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    511 / 2048 ≤ windowClock a 512 δ b ∧
    |windowConditional a 512 δ b j - conditional δ b j| ≤ 17 / 4088 ∧
    |windowJoint a 512 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 16384 ∧
    |windowClock a 512 δ b - 1 / 4| ≤ 1 / 2048 ∧
    windowJoint a (12 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have h := (windowClock_lower a 512 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 512 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowJoint_error a 512 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowClock_error a 512 δ b (by norm_num)
    norm_num at h
    exact h
  · simpa only [Nat.cast_ofNat, show (6 : ℝ) * (2 * Real.pi) = 12 * Real.pi by ring] using
      full_periods_exact a δ 6 (by norm_num) b j

/-- Derived short-window [0, π/4] conditional departure 2 / (4π + 8) from the full-period
    limit, within-clock-branch joint biases, cross-branch asymmetry 1/π, and diagonal equality. -/
theorem pw_win_w26_short_window_branch_ratio_and_conditional_departures_matches_derived :
    windowConditional 0 (Real.pi / 4) 0 0 1 - conditional 0 0 1 =
      2 / (4 * Real.pi + 8) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 1) -
      windowJoint 0 (Real.pi / 4) 0 (0, 0) = 1 / 8 + 1 / (2 * Real.pi) ∧
    windowJoint 0 (Real.pi / 4) 0 (1, 0) -
      windowJoint 0 (Real.pi / 4) 0 (1, 1) = 1 / 8 - 1 / (2 * Real.pi) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 1) -
      windowJoint 0 (Real.pi / 4) 0 (1, 0) = 1 / Real.pi ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) =
      windowJoint 0 (Real.pi / 4) 0 (1, 1) := by
  have h991 := pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived
  have h00 := (pw_win_s987_single_period_exact_and_short_complement_matches_derived 0 0 0 0).2.1
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [short_window_control.2.2.1, conditional_HV]
    norm_num
    have hden : (4 * Real.pi + 8 : ℝ) ≠ 0 := by linarith [Real.pi_pos]
    field_simp [hden]
    ring
  · rw [short_window_masses.1, h00]
    ring
  · rw [h991.2.2.1, h991.2.2.2]
    ring
  · rw [short_window_masses.1, h991.2.2.1]
    ring
  · rw [h00, h991.2.2.2]

/-- **Derived `L = 1024` tightened finite-window clock/conditional/joint bounds and exact seven-period (`L = 14π`) recovery.**
    Instantiates the finite-window theorems at `L = 1024` to establish
    `windowClock a 1024 δ b ≥ 1023 / 4096`, conditional error `≤ 17 / 8184`,
    joint error `≤ 9 / 32768`, and clock error `≤ 1 / 4096`, and proves exact
    joint recovery at seven periods `L = 14π`. -/
theorem pw_win_w30_length1024_tightened_bounds_and_seven_periods_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    1023 / 4096 ≤ windowClock a 1024 δ b ∧
    |windowConditional a 1024 δ b j - conditional δ b j| ≤ 17 / 8184 ∧
    |windowJoint a 1024 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 32768 ∧
    |windowClock a 1024 δ b - 1 / 4| ≤ 1 / 4096 ∧
    windowJoint a (14 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have h := (windowClock_lower a 1024 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 1024 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowJoint_error a 1024 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowClock_error a 1024 δ b (by norm_num)
    norm_num at h
    exact h
  · simpa only [Nat.cast_ofNat, show (7 : ℝ) * (2 * Real.pi) = 14 * Real.pi by ring] using
      full_periods_exact a δ 7 (by norm_num) b j

/-- **Derived short-window `[0, π/4]` squared clock-marginal difference `1 / (2π)`, system-branch joint marginals, and diagonal sum `1/8 ∈ [12/100, 13/100]`.**
    Proves that on the quarter-eighth-turn window `[0, π/4]` at `δ = 0`, the squared clock-branch
    difference satisfies `windowClock 0 (π/4) 0 0 ^ 2 - windowClock 0 (π/4) 0 1 ^ 2 = 1 / (2π)`,
    the `j = 1` and `j = 0` system marginals equal `1/4 + 1/(2π)` and `1/4 - 1/(2π)`, and the
    diagonal joint sum `windowJoint 0 (π/4) 0 (0, 0) + windowJoint 0 (π/4) 0 (1, 1) = 1/8 ∈ [12/100, 13/100]`. -/
theorem pw_win_w30_short_window_clock_sq_diff_and_joint_values_matches_derived :
    windowClock 0 (Real.pi / 4) 0 0 ^ 2 - windowClock 0 (Real.pi / 4) 0 1 ^ 2 =
      1 / (2 * Real.pi) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 1) + windowJoint 0 (Real.pi / 4) 0 (1, 1) =
      1 / 4 + 1 / (2 * Real.pi) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 0) =
      1 / 4 - 1 / (2 * Real.pi) ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) * windowJoint 0 (Real.pi / 4) 0 (1, 1) = 1 / 256 ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 1) ∈
      Set.Icc (12 / 100 : ℝ) (13 / 100) := by
  have h991 := pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived
  have h00 := (pw_win_s987_single_period_exact_and_short_complement_matches_derived 0 0 0 0).2.1
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [short_window_masses.2.1, short_window_masses.2.2]
    ring
  · rw [short_window_masses.1, h991.2.2.2]
    ring
  · rw [h00, h991.2.2.1]
    ring
  · rw [h00, h991.2.2.2]
    norm_num
  · rw [h00, h991.2.2.2, Set.mem_Icc]
    norm_num

/-- **Derived `L = 2048` tightened finite-window clock/conditional/joint bounds and exact eight-period (`L = 16π`) recovery.**
    Instantiates the finite-window theorems at `L = 2048` to establish
    `windowClock a 2048 δ b ≥ 2047 / 8192`, conditional error `≤ 17 / 16376`,
    joint error `≤ 9 / 65536`, and clock error `≤ 1 / 8192`, and proves exact
    joint recovery at eight periods `L = 16π`. -/
theorem pw_win_w34_length2048_matches_derived
    (a δ : ℝ) (b j : Fin 2) :
    2047 / 8192 ≤ windowClock a 2048 δ b ∧
    |windowConditional a 2048 δ b j - conditional δ b j| ≤ 17 / 16376 ∧
    |windowJoint a 2048 δ (b, j) - averagedJoint δ (b, j)| ≤ 9 / 65536 ∧
    |windowClock a 2048 δ b - 1 / 4| ≤ 1 / 8192 ∧
    windowJoint a (16 * Real.pi) δ (b, j) = averagedJoint δ (b, j) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have h := (windowClock_lower a 2048 δ b (by norm_num)).2
    norm_num at h
    exact h
  · have h := windowConditional_error a 2048 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowJoint_error a 2048 δ b j (by norm_num)
    norm_num at h
    exact h
  · have h := windowClock_error a 2048 δ b (by norm_num)
    norm_num at h
    exact h
  · simpa only [Nat.cast_ofNat, show (8 : ℝ) * (2 * Real.pi) = 16 * Real.pi by ring] using
      full_periods_exact a δ 8 (by norm_num) b j

/-- **Derived short-window `[0, π/4]` anti-diagonal vs diagonal joint difference `1/4`, ratio `3`, squared clock-sum `1/4`, and `[37/100, 38/100]` witness.**
    Proves that on `[0, π/4]` at `δ = 0`, the anti-diagonal joint sum `windowJoint 0 (π/4) 0 (0, 1) + windowJoint 0 (π/4) 0 (1, 0) = 3/8`
    exceeds the diagonal joint sum `windowJoint 0 (π/4) 0 (0, 0) + windowJoint 0 (π/4) 0 (1, 1) = 1/8` by `1/4`
    with exact ratio `3` and product `3/64`, the squared clock-marginal sum equals `1/4`, and the anti-diagonal
    sum `3/8` lies in `Set.Icc (37/100 : ℝ) (38/100)`. -/
theorem pw_win_w34_short_prod_matches_derived :
    (windowJoint 0 (Real.pi / 4) 0 (0, 1) + windowJoint 0 (Real.pi / 4) 0 (1, 0)) -
      (windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 1)) = 1 / 4 ∧
    (windowJoint 0 (Real.pi / 4) 0 (0, 1) + windowJoint 0 (Real.pi / 4) 0 (1, 0)) /
      (windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 1)) = 3 ∧
    (windowJoint 0 (Real.pi / 4) 0 (0, 1) + windowJoint 0 (Real.pi / 4) 0 (1, 0)) *
      (windowJoint 0 (Real.pi / 4) 0 (0, 0) + windowJoint 0 (Real.pi / 4) 0 (1, 1)) = 3 / 64 ∧
    (windowClock 0 (Real.pi / 4) 0 0 + windowClock 0 (Real.pi / 4) 0 1) ^ 2 = 1 / 4 ∧
    windowJoint 0 (Real.pi / 4) 0 (0, 1) + windowJoint 0 (Real.pi / 4) 0 (1, 0) ∈
      Set.Icc (37 / 100 : ℝ) (38 / 100) := by
  have hw22 := pw_win_w22_short_window_conditional_bias_and_cross_branch_sums_matches_derived
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [hw22.2.2.1, hw22.2.2.2.1]
    norm_num
  · rw [hw22.2.2.1, hw22.2.2.2.1]
    norm_num
  · rw [hw22.2.2.1, hw22.2.2.2.1]
    norm_num
  · rw [short_window_masses.2.1, short_window_masses.2.2]
    ring
  · rw [hw22.2.2.1, Set.mem_Icc]
    norm_num

#check length32_certificate
#check short_window_control
#check pw_finite_window_length32_matches_derived
#check pw_two_period_window_matches_derived
#check pw_win_w6_short_window_departure_matches_derived
#check pw_win_w6_short_window_masses_matches_derived
#check pw_win_s987_length32_raw_joint_and_clock_error_matches_derived
#check pw_win_s987_single_period_exact_and_short_complement_matches_derived
#check pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived
#check pw_win_s991_length64_tightened_bounds_and_three_periods_matches_derived
#check pw_win_w18_length128_tightened_bounds_and_four_periods_matches_derived
#check pw_win_w18_short_window_second_clock_branch_conditional_and_total_sum_matches_derived
#check pw_win_w22_length256_tightened_bounds_and_five_periods_matches_derived
#check pw_win_w22_short_window_conditional_bias_and_cross_branch_sums_matches_derived
#check pw_win_w26_length512_tightened_bounds_and_six_periods_matches_derived
#check pw_win_w26_short_window_branch_ratio_and_conditional_departures_matches_derived
#check pw_win_w30_length1024_tightened_bounds_and_seven_periods_matches_derived
#check pw_win_w30_short_window_clock_sq_diff_and_joint_values_matches_derived
#check pw_win_w34_length2048_matches_derived
#check pw_win_w34_short_prod_matches_derived
assert_pure_kernel length32_certificate
assert_pure_kernel two_periods_exact
assert_pure_kernel short_window_masses
assert_pure_kernel short_window_control
assert_pure_kernel pw_finite_window_length32_matches_derived
assert_pure_kernel pw_two_period_window_matches_derived
assert_pure_kernel pw_win_w6_short_window_departure_matches_derived
assert_pure_kernel pw_win_w6_short_window_masses_matches_derived
assert_pure_kernel pw_win_s987_length32_raw_joint_and_clock_error_matches_derived
assert_pure_kernel pw_win_s987_single_period_exact_and_short_complement_matches_derived
assert_pure_kernel pw_win_s991_short_window_complement_conditional_and_second_branch_matches_derived
assert_pure_kernel pw_win_s991_length64_tightened_bounds_and_three_periods_matches_derived
assert_pure_kernel pw_win_w18_length128_tightened_bounds_and_four_periods_matches_derived
assert_pure_kernel pw_win_w18_short_window_second_clock_branch_conditional_and_total_sum_matches_derived
assert_pure_kernel pw_win_w22_length256_tightened_bounds_and_five_periods_matches_derived
assert_pure_kernel pw_win_w22_short_window_conditional_bias_and_cross_branch_sums_matches_derived
assert_pure_kernel pw_win_w26_length512_tightened_bounds_and_six_periods_matches_derived
assert_pure_kernel pw_win_w26_short_window_branch_ratio_and_conditional_departures_matches_derived
assert_pure_kernel pw_win_w30_length1024_tightened_bounds_and_seven_periods_matches_derived
assert_pure_kernel pw_win_w30_short_window_clock_sq_diff_and_joint_values_matches_derived
assert_pure_kernel pw_win_w34_length2048_matches_derived
assert_pure_kernel pw_win_w34_short_prod_matches_derived

end PhysProof.Validation.PageWoottersFiniteWindowBridge

