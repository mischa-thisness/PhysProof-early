/- @dashboard
id: metrology_sensitivity
label: Photon event statistics and phase sensitivity
domain: information_theory
phase: 10
difficulty: medium
blocks: metrology_sensitivity_bridge
blockedBy:
desc: Derives independent event-count variance, binary score information and photon-cost-normalized sensitivity from a declared interference fringe.
relevance: Visibility and fringe frequency alone do not certify precision; unsuccessful trials consume resources too.
ref: Okamoto et al. (2008), equations 1-5
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
A rapidly oscillating fringe is useful only if its detection events carry enough
information. This model counts successful and unsuccessful trials, derives the
count fluctuations, and compares the local information with the photons spent.
confidence: 93
breaks: The fringe is an effective input model; optical state preparation, losses, calibration and finite-sample estimator performance need separate evidence.
-/

import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import PhysProof.Util.AssertPureKernel

/-!
The event law is the declared effective fringe from Okamoto et al., arXiv
0804.0087, Eq.1. It is not a derivation of that fringe from an interferometer
Hamiltonian. Repeated trials have an explicit product probability on bit strings.
The local error-propagation quantity is not asserted to be the exact mean-square
error of a finite-sample inverse-fringe estimator. All photons in all trials are
charged as resources. Intrinsic efficiency does not automatically include loss
or detector quantum efficiency; the paper's prospective sensitivity assumes
ideal final detection. No experimental value is introduced here.
-/

set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
open scoped BigOperators
namespace PhysProof.MetrologySensitivity

/-- A recursive presentation of an actual finite sequence of binary trials. -/
def Sample : ℕ → Type
  | 0 => Unit
  | n + 1 => Bool × Sample n

instance sampleFintype : (n : ℕ) → Fintype (Sample n)
  | 0 => inferInstanceAs (Fintype Unit)
  | n + 1 => letI := sampleFintype n; inferInstanceAs (Fintype (Bool × Sample n))

def bitWeight (p : ℝ) (b : Bool) : ℝ := if b then p else 1 - p

def weight (p : ℝ) : (n : ℕ) → Sample n → ℝ
  | 0, _ => 1
  | n + 1, s => bitWeight p s.1 * weight p n s.2

def count : (n : ℕ) → Sample n → ℝ
  | 0, _ => 0
  | n + 1, s => (if s.1 then 1 else 0) + count n s.2

def average (p : ℝ) (n : ℕ) (f : Sample n → ℝ) : ℝ :=
  ∑ s, weight p n s * f s

theorem average_succ (p : ℝ) (n : ℕ) (f : Sample (n+1) → ℝ) :
    average p (n+1) f = p * average p n (fun s => f (true, s)) +
      (1-p) * average p n (fun s => f (false, s)) := by
  change (∑ s : Bool × Sample n, bitWeight p s.1 * weight p n s.2 * f s) = _
  rw [Fintype.sum_prod_type, Fintype.sum_bool]
  simp [average, bitWeight, mul_assoc, Finset.mul_sum]

theorem weight_nonneg (p : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    ∀ n s, 0 ≤ weight p n s := by
  intro n
  induction n with
  | zero => intro s; simp [weight]
  | succ n ih =>
    intro s
    apply mul_nonneg _ (ih s.2)
    unfold bitWeight
    split_ifs <;> linarith

theorem weight_sum (p : ℝ) : ∀ n, ∑ s, weight p n s = 1 := by
  intro n
  induction n with
  | zero =>
    change ∑ _ : Unit, (1 : ℝ) = 1
    simp
  | succ n ih =>
    have h : average p (n+1) (fun _ => 1) = 1 := by
      rw [average_succ]
      simp [average, ih]
    simpa [average] using h

theorem average_const (p c : ℝ) (n : ℕ) : average p n (fun _ => c) = c := by
  simp [average, ← Finset.sum_mul, weight_sum]

theorem average_add (p : ℝ) (n : ℕ) (f g : Sample n → ℝ) :
    average p n (fun s => f s + g s) = average p n f + average p n g := by
  simp [average, mul_add, Finset.sum_add_distrib]

theorem average_mul (p c : ℝ) (n : ℕ) (f : Sample n → ℝ) :
    average p n (fun s => c * f s) = c * average p n f := by
  simp [average, Finset.mul_sum]; congr 1; ext s; ring

/-- The mean is computed from all independent trial outcomes. -/
theorem mean_count (p : ℝ) : ∀ n, average p n (count n) = n*p := by
  intro n
  induction n with
  | zero => simp [average, count, Sample]
  | succ n ih =>
    rw [average_succ]
    simp only [count, Bool.false_eq_true, if_true, if_false, zero_add]
    rw [average_add, average_const, ih]
    push_cast
    ring

theorem second_count (p : ℝ) : ∀ n,
    average p n (fun s => (count n s)^2) = (n*p)^2 + n*p*(1-p) := by
  intro n
  induction n with
  | zero => simp [average, count, Sample]
  | succ n ih =>
    rw [average_succ]
    simp only [count, Bool.false_eq_true, if_true, if_false, zero_add]
    have h : (fun s : Sample n => (1 + count n s)^2) =
        (fun s => 1 + 2*count n s + (count n s)^2) := by ext s; ring
    rw [h, average_add, average_add, average_const, average_mul, mean_count, ih]
    push_cast
    ring

def countVariance (p : ℝ) (n : ℕ) : ℝ :=
  average p n (fun s => (count n s - average p n (count n))^2)

/-- Binomial variance, derived from the explicit normalized product law. -/
theorem variance_count (p : ℝ) (n : ℕ) : countVariance p n = n*p*(1-p) := by
  unfold countVariance
  rw [mean_count]
  have h : (fun s : Sample n => (count n s - n*p)^2) =
      (fun s => (count n s)^2 + (-2*(n*p))*count n s + (n*p)^2) := by ext s; ring
  rw [h, average_add, average_add, average_const, average_mul, mean_count, second_count]
  ring

/-- Bias is incorporated into phi; N is photons spent per trial. -/
def eventProbability (N : ℕ) (eta V phi : ℝ) : ℝ :=
  eta/2 * (1 + V * Real.sin (N*phi))

def eventSlope (N : ℕ) (eta V phi : ℝ) : ℝ :=
  eta/2 * V * N * Real.cos (N*phi)

theorem event_probability_valid (N : ℕ) (eta V phi : ℝ)
    (he : 0 ≤ eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V ≤ 1) :
    0 ≤ eventProbability N eta V phi ∧ eventProbability N eta V phi ≤ 1 := by
  have hlo := mul_le_mul_of_nonneg_left (Real.neg_one_le_sin (N*phi)) hv
  have hhi := mul_le_mul_of_nonneg_left (Real.sin_le_one (N*phi)) hv
  unfold eventProbability
  constructor
  · exact mul_nonneg (by positivity) (by nlinarith)
  · have := mul_nonneg (show 0 ≤ eta by exact he) (show 0 ≤ 1 - V*Real.sin (N*phi) by nlinarith)
    nlinarith

theorem event_probability_derivative (N : ℕ) (eta V phi : ℝ) :
    HasDerivAt (eventProbability N eta V) (eventSlope N eta V phi) phi := by
  have h := (((hasDerivAt_id phi).const_mul (N : ℝ)).sin.const_mul V).const_add 1
  convert h.const_mul (eta/2) using 1 <;>
    first | rfl | (simp [eventProbability, eventSlope]; ring)

/-- Probabilities are strictly inside the regular domain when visibility is below one. -/
theorem event_probability_regular (N : ℕ) (eta V phi : ℝ)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1) :
    0 < eventProbability N eta V phi ∧ eventProbability N eta V phi < 1 := by
  have hlo := mul_le_mul_of_nonneg_left (Real.neg_one_le_sin (N*phi)) hv
  have hhi := mul_le_mul_of_nonneg_left (Real.sin_le_one (N*phi)) hv
  have ha : 0 < 1 + V * Real.sin (N*phi) := by nlinarith
  have hb : 1 + V * Real.sin (N*phi) < 2 := by nlinarith
  unfold eventProbability
  constructor
  · exact mul_pos (half_pos he) ha
  · have := mul_le_mul_of_nonneg_right he1 (le_of_lt ha)
    nlinarith

/-- Binary score at a regular probability; false events contribute too. -/
def score (p slope : ℝ) (b : Bool) : ℝ := if b then slope/p else -slope/(1-p)
def information (p slope : ℝ) : ℝ := ∑ b : Bool, bitWeight p b * (score p slope b)^2

/-- The score is the actual derivative of the log probability of each outcome. -/
theorem score_is_log_derivative (f : ℝ → ℝ) (slope x : ℝ) (b : Bool)
    (hf : HasDerivAt f slope x) (hp : 0 < f x) (hp1 : f x < 1) :
    HasDerivAt (fun y => Real.log (bitWeight (f y) b)) (score (f x) slope b) x := by
  cases b
  · simpa [bitWeight, score] using
      ((hasDerivAt_const x (1 : ℝ)).sub hf).log (show 1 - f x ≠ 0 by linarith)
  · simpa [bitWeight, score] using hf.log (ne_of_gt hp)

theorem information_eq (p slope : ℝ) (hp : p ≠ 0) (hp1 : 1-p ≠ 0) :
    information p slope = slope^2 / (p*(1-p)) := by
  simp only [information, Fintype.sum_bool, bitWeight, score, if_true, if_false,
    Bool.false_eq_true]
  field_simp
  <;> ring

/-- This is information per photon for a regular binary event, not an
unqualified assertion of an attained finite-sample estimation error. -/
def informationPerPhoton (N : ℕ) (eta V phi : ℝ) : ℝ :=
  information (eventProbability N eta V phi) (eventSlope N eta V phi) / N

/-- Local linear error propagation for k trials, meaningful when slope is nonzero. -/
def localPhaseVariance (k : ℕ) (p slope : ℝ) : ℝ :=
  countVariance p k / ((k : ℝ)*slope)^2

theorem local_sql_gain (k N : ℕ) (p slope : ℝ) (hk : 0 < k) (hN : 0 < N)
    (hp : 0 < p) (hp1 : p < 1) (hs : slope ≠ 0) :
    1 / ((k : ℝ)*N*localPhaseVariance k p slope) = information p slope / N := by
  have hk' : (k : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hk)
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  rw [localPhaseVariance, variance_count, information_eq p slope (ne_of_gt hp) (by linarith)]
  field_simp
  <;> ring

theorem information_fringe (N : ℕ) (eta V phi : ℝ) (hN : 0 < N) (he : 0 < eta)
    (hp : 0 < eventProbability N eta V phi) (hp1 : eventProbability N eta V phi < 1) :
    informationPerPhoton N eta V phi =
      (N : ℝ)*eta*V^2*(Real.cos (N*phi))^2 /
        ((1+V*Real.sin (N*phi))*(2-eta*(1+V*Real.sin (N*phi)))) := by
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  have he' : eta ≠ 0 := ne_of_gt he
  have ha : 1+V*Real.sin (N*phi) ≠ 0 := by intro h; simp [eventProbability, h] at hp
  have hb : 2-eta*(1+V*Real.sin (N*phi)) ≠ 0 := by
    unfold eventProbability at hp1; linarith
  rw [informationPerPhoton, information_eq _ _ (ne_of_gt hp) (by linarith)]
  unfold eventProbability eventSlope
  field_simp
  <;> ring

/-- An efficiency ceiling holds at every regular phase, regardless of how
quickly the fringe oscillates. -/
theorem information_efficiency_ceiling (N : ℕ) (eta V phi : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V ≤ 1)
    (hp : 0 < eventProbability N eta V phi) (hp1 : eventProbability N eta V phi < 1) :
    informationPerPhoton N eta V phi ≤ N*eta := by
  rw [information_fringe N eta V phi hN he hp hp1]
  have ha : 0 < 1+V*Real.sin (N*phi) := by
    exact (mul_pos_iff_of_pos_left (by positivity : 0 < eta/2)).mp hp
  have hb : 0 < 2-eta*(1+V*Real.sin (N*phi)) := by unfold eventProbability at hp1; linarith
  apply (div_le_iff₀ (mul_pos ha hb)).mpr
  have hsq : 0 ≤ 1-V^2 := by nlinarith
  have hgap := mul_nonneg (sub_nonneg.mpr he1) (sq_nonneg (1+V*Real.sin (N*phi)))
  have htrig := Real.sin_sq_add_cos_sq (N*phi)
  have hcore : V^2*(Real.cos (N*phi))^2 ≤
      (1+V*Real.sin (N*phi))*(2-eta*(1+V*Real.sin (N*phi))) := by
    nlinarith [mul_nonneg (sq_nonneg V) (show 0 ≤ 1 from zero_le_one),
      congrArg (fun x : ℝ => V^2*x) htrig]
  have h := mul_le_mul_of_nonneg_left hcore (show 0 ≤ (N : ℝ)*eta by positivity)
  nlinarith

theorem quadrature_information (N : ℕ) (eta V : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) :
    informationPerPhoton N eta V 0 = (N : ℝ)*eta*V^2/(2-eta) := by
  have hp : 0 < eventProbability N eta V 0 := by simpa [eventProbability] using half_pos he
  have hp1 : eventProbability N eta V 0 < 1 := by simp [eventProbability]; linarith
  rw [information_fringe N eta V 0 hN he hp hp1]
  simp

theorem quadrature_beats_sql_iff (N : ℕ) (eta V : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) :
    1 < informationPerPhoton N eta V 0 ↔ 2-eta < (N : ℝ)*eta*V^2 := by
  rw [quadrature_information N eta V hN he he1]
  exact (lt_div_iff₀ (by linarith)).trans (by simp)

/-! ## Inhabited and falsifying controls -/

theorem fair_two_trial_control :
    (∑ s, weight (1 / 2) 2 s) = 1 ∧ average (1 / 2) 2 (count 2) = 1 ∧
      countVariance (1 / 2) 2 = 1 / 2 := by
  norm_num [weight_sum, mean_count, variance_count]

theorem ideal_four_photon_quadrature : informationPerPhoton 4 1 1 0 = 4 := by
  rw [quadrature_information _ _ _ (by norm_num) (by norm_num) (by norm_num)]; norm_num

/-- A high-visibility fringe can fail at all regular phases when success is rare. -/
theorem high_visibility_insufficient_efficiency (phi : ℝ)
    :
    (1 / 2 : ℝ) < (4 / 5 : ℝ)^2 ∧ informationPerPhoton 4 (1 / 4) (4 / 5) phi ≤ 1 := by
  obtain ⟨hp, hp1⟩ := event_probability_regular 4 (1 / 4) (4 / 5) phi
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  constructor
  · norm_num
  · convert information_efficiency_ceiling 4 (1 / 4) (4 / 5) phi
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) hp hp1 using 1 <;> norm_num

/-- Keeping the same fringe but pretending every trial succeeds inflates precision. -/
theorem resource_omission_control :
    informationPerPhoton 4 (1 / 8) 1 0 = 4 / 15 ∧ informationPerPhoton 4 1 1 0 = 4 := by
  constructor
  · rw [quadrature_information _ _ _ (by norm_num) (by norm_num) (by norm_num)]; norm_num
  · exact ideal_four_photon_quadrature

theorem zero_slope_regular_control :
    eventProbability 1 1 (1 / 2) (Real.pi/2) = 3 / 4 ∧
      informationPerPhoton 1 1 (1 / 2) (Real.pi/2) = 0 := by
  norm_num [eventProbability, informationPerPhoton, eventSlope, information,
    Fintype.sum_bool, bitWeight, score, Real.sin_pi_div_two, Real.cos_pi_div_two]

/-- Boundary values are excluded from regular Fisher/error-propagation claims. -/
theorem dark_boundary_control : eventProbability 1 1 1 (-Real.pi/2) = 0 := by
  simp [eventProbability, neg_div, Real.sin_neg, Real.sin_pi_div_two]

theorem okamoto_parameter_quadrature :
    informationPerPhoton 4 (3 / 4) (41 / 50) 0 = 5043 / 3125 := by
  rw [quadrature_information _ _ _ (by norm_num) (by norm_num) (by norm_num)]; norm_num

#check weight_sum
#check variance_count
#check event_probability_derivative
#check local_sql_gain
#check information_efficiency_ceiling

assert_pure_kernel weight_nonneg
assert_pure_kernel weight_sum
assert_pure_kernel mean_count
assert_pure_kernel variance_count
assert_pure_kernel event_probability_valid
assert_pure_kernel event_probability_derivative
assert_pure_kernel event_probability_regular
assert_pure_kernel score_is_log_derivative
assert_pure_kernel information_eq
assert_pure_kernel local_sql_gain
assert_pure_kernel information_fringe
assert_pure_kernel information_efficiency_ceiling
assert_pure_kernel quadrature_beats_sql_iff
assert_pure_kernel fair_two_trial_control
assert_pure_kernel high_visibility_insufficient_efficiency
assert_pure_kernel resource_omission_control
assert_pure_kernel zero_slope_regular_control
assert_pure_kernel dark_boundary_control
assert_pure_kernel okamoto_parameter_quadrature

end PhysProof.MetrologySensitivity
