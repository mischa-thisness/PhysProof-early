/- @dashboard
id: metrology_optimal_phase
label: Optimal photon-event bias and dark-fringe limit
domain: information_theory
phase: 10
difficulty: medium
blocks: metrology_optimal_phase_bridge
blockedBy: metrology_sensitivity
desc: Derives a global maximum of actual photon-normalized event information, an attaining physical phase, and the perfect-visibility dark limit.
relevance: The strongest fringe slope need not give the most information, and a dark-endpoint limit differs from evaluation at zero probability.
ref: Okamoto et al. (2008), equations 6-8
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
The best working phase depends on both visibility and intrinsic efficiency.
This proof finds that phase, checks it against every other phase, and shows why
a perfect dark fringe needs a limiting calculation.
confidence: 93
breaks: The effective event fringe is assumed; preparation, losses, detector calibration and finite-sample estimator performance remain separate obligations.
-/

import PhysProof.Physics.Quantum.MetrologySensitivity
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse

/-!
# Optimal bias of a specified binary interference fringe

For the Bernoulli event law of `MetrologySensitivity`, this module optimizes
the actual score information per spent photon. A square certificate proves
the global bound and an arcsine phase attains it. The efficiency and visibility
are model inputs; neither detector calibration nor an efficient estimator is
derived. The normalization counts unsuccessful trials as photon expenditure.

The algebra is the excess-noise rearrangement in Okamoto et al. (2008),
arXiv:0804.0087v1, Eqs. (6)--(8). Our rationalized optimizer also covers eta=1.
The perfect-visibility dark fringe needs a separate limiting statement: the
totalized score formula at probability zero is not its regular limiting value.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.MetrologyOptimalPhase

open PhysProof.MetrologySensitivity
open scoped BigOperators Topology
open Filter

def excessA (eta V : ℝ) : ℝ := 2 - eta * (1 + V^2)
def excessB (eta V : ℝ) : ℝ := 2 * (1-eta) * V
def rootScale (A B : ℝ) : ℝ := (A + Real.sqrt (A^2-B^2))/2
def biasSine (A B : ℝ) : ℝ := -B / (A + Real.sqrt (A^2-B^2))
def optimalSine (eta V : ℝ) : ℝ := biasSine (excessA eta V) (excessB eta V)
def optimalPhase (N : ℕ) (eta V : ℝ) : ℝ := Real.arcsin (optimalSine eta V) / N
def maximumInformation (N : ℕ) (eta V : ℝ) : ℝ :=
  (N : ℝ) * eta * V^2 / (eta * V^2 + rootScale (excessA eta V) (excessB eta V))

#check optimalPhase
#check maximumInformation

theorem excess_domain (eta V : ℝ) (he : 0 < eta) (he1 : eta ≤ 1)
    (hv : 0 ≤ V) (hv1 : V < 1) :
    0 ≤ excessB eta V ∧ excessB eta V < excessA eta V := by
  have h1 : 0 < 1-V := by linarith
  have h2 : 0 < 2-eta*(1-V) := by
    have : eta*(1-V) ≤ 1 := by nlinarith
    linarith
  constructor
  · unfold excessB; exact mul_nonneg (mul_nonneg (by norm_num) (sub_nonneg.mpr he1)) hv
  · unfold excessA excessB
    nlinarith [mul_pos h1 h2]

/-- The radical produces an interior bias and a global square certificate.
These premises are domain constraints, not the optimization conclusion. -/
theorem square_certificate (A B : ℝ) (hB : 0 ≤ B) (hAB : B < A) :
    0 < rootScale A B ∧ -1 < biasSine A B ∧ biasSine A B < 1 ∧
      ∀ s : ℝ, A+B*s-rootScale A B*(1-s^2) =
        rootScale A B*(s-biasSine A B)^2 := by
  have hA : 0 < A := by linarith
  have hd : 0 < A^2-B^2 := by nlinarith
  have hr : 0 < Real.sqrt (A^2-B^2) := Real.sqrt_pos.2 hd
  have hrsq := Real.sq_sqrt hd.le
  have hden : 0 < A+Real.sqrt (A^2-B^2) := by positivity
  have hL : 0 < rootScale A B := by unfold rootScale; positivity
  have hslo : -1 < biasSine A B := by
    unfold biasSine
    apply (lt_div_iff₀ hden).2
    linarith
  have hshi : biasSine A B < 1 := by
    unfold biasSine
    apply (div_lt_iff₀ hden).2
    linarith
  have hLs : rootScale A B * biasSine A B = -B/2 := by
    unfold rootScale biasSine
    field_simp
  have hquad : (rootScale A B)^2-A*rootScale A B+B^2/4 = 0 := by
    unfold rootScale
    nlinarith
  have hsquares : (rootScale A B * biasSine A B)^2 = (-B/2)^2 := by rw [hLs]
  have hAs : A = rootScale A B * (1+(biasSine A B)^2) := by
    have hp : rootScale A B * (A-rootScale A B*(1+(biasSine A B)^2)) = 0 := by
      nlinarith [hquad, hsquares]
    exact (sub_eq_zero.mp ((mul_eq_zero.mp hp).resolve_left (ne_of_gt hL)))
  refine ⟨hL, hslo, hshi, fun s => ?_⟩
  have hzero : B+2*rootScale A B*biasSine A B = 0 := by linarith [hLs]
  calc
    _ = (A-rootScale A B*(1+(biasSine A B)^2)) +
        (B+2*rootScale A B*biasSine A B)*s + rootScale A B*(s-biasSine A B)^2 := by ring
    _ = _ := by rw [← hAs, hzero]; ring

theorem optimal_sine_interior (eta V : ℝ) (he : 0 < eta) (he1 : eta ≤ 1)
    (hv : 0 ≤ V) (hv1 : V < 1) :
    -1 < optimalSine eta V ∧ optimalSine eta V < 1 := by
  obtain ⟨hB,hAB⟩ := excess_domain eta V he he1 hv hv1
  obtain ⟨_, hlo, hhi, _⟩ := square_certificate _ _ hB hAB
  exact ⟨hlo,hhi⟩

theorem optimal_phase_attains_sine (N : ℕ) (eta V : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1) :
    Real.sin (N * optimalPhase N eta V) = optimalSine eta V := by
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  obtain ⟨hlo,hhi⟩ := optimal_sine_interior eta V he he1 hv hv1
  unfold optimalPhase
  rw [mul_div_cancel₀ _ hNr]
  exact Real.sin_arcsin hlo.le hhi.le

/-- Information is bounded at every physical phase, including zero-slope
extrema, for strictly subunit visibility. -/
theorem information_le_maximum (N : ℕ) (eta V phi : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1) :
    informationPerPhoton N eta V phi ≤ maximumInformation N eta V := by
  obtain ⟨hp,hp1⟩ := event_probability_regular N eta V phi he he1 hv hv1
  rw [information_fringe N eta V phi hN he hp hp1]
  obtain ⟨hB,hAB⟩ := excess_domain eta V he he1 hv hv1
  obtain ⟨hL, _, _, hcert⟩ := square_certificate _ _ hB hAB
  have hden1 : 0 < 1+V*Real.sin (N*phi) := by
    have := Real.neg_one_le_sin (N*phi)
    nlinarith
  have hden2 : 0 < 2-eta*(1+V*Real.sin (N*phi)) := by
    unfold eventProbability at hp1
    nlinarith
  have hden := mul_pos hden1 hden2
  have hmaxden : 0 < eta*V^2+rootScale (excessA eta V) (excessB eta V) := by positivity
  have hsq := sq_nonneg (Real.sin (N*phi)-optimalSine eta V)
  have hcert' := hcert (Real.sin (N*phi))
  have htrig := Real.sin_sq_add_cos_sq (N*phi)
  have hbound : (eta*V^2+rootScale (excessA eta V) (excessB eta V)) *
      (Real.cos (N*phi))^2 ≤
      (1+V*Real.sin (N*phi))*(2-eta*(1+V*Real.sin (N*phi))) := by
    have hnonneg : 0 ≤ excessA eta V+excessB eta V*Real.sin (N*phi)-
        rootScale (excessA eta V) (excessB eta V)*(1-(Real.sin (N*phi))^2) := by
      rw [hcert']
      exact mul_nonneg hL.le hsq
    unfold excessA excessB at hnonneg ⊢
    linear_combination hnonneg +
      (eta*V^2+rootScale (2-eta*(1+V^2)) (2*(1-eta)*V))*htrig
  unfold maximumInformation
  apply (div_le_div_iff₀ hden hmaxden).2
  have hscale : 0 ≤ (N : ℝ)*eta*V^2 := by positivity
  nlinarith [mul_nonneg hscale (sub_nonneg.mpr hbound)]

theorem information_at_optimal_phase (N : ℕ) (eta V : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1) :
    informationPerPhoton N eta V (optimalPhase N eta V) = maximumInformation N eta V := by
  let phi := optimalPhase N eta V
  obtain ⟨hp,hp1⟩ := event_probability_regular N eta V phi he he1 hv hv1
  rw [information_fringe N eta V phi hN he hp hp1]
  have hs := optimal_phase_attains_sine N eta V hN he he1 hv hv1
  obtain ⟨hB,hAB⟩ := excess_domain eta V he he1 hv hv1
  obtain ⟨hL, _, _, hcert⟩ := square_certificate _ _ hB hAB
  have hcert' := hcert (optimalSine eta V)
  have htrig := Real.sin_sq_add_cos_sq (N*phi)
  have hden1 : 0 < 1+V*Real.sin (N*phi) := by
    have := Real.neg_one_le_sin (N*phi)
    nlinarith
  have hden2 : 0 < 2-eta*(1+V*Real.sin (N*phi)) := by
    unfold eventProbability at hp1
    nlinarith
  have hden := mul_pos hden1 hden2
  have hmaxden : 0 < eta*V^2+rootScale (excessA eta V) (excessB eta V) := by positivity
  change Real.sin (N*phi) = optimalSine eta V at hs
  change excessA eta V+excessB eta V*optimalSine eta V-
    rootScale (excessA eta V) (excessB eta V)*(1-(optimalSine eta V)^2) =
    rootScale (excessA eta V) (excessB eta V)*(optimalSine eta V-optimalSine eta V)^2 at hcert'
  simp only [sub_self, zero_pow (by decide : 2 ≠ 0), mul_zero] at hcert'
  have hidentity : (1+V*Real.sin (N*phi))*(2-eta*(1+V*Real.sin (N*phi))) =
      (eta*V^2+rootScale (excessA eta V) (excessB eta V)) * (Real.cos (N*phi))^2 := by
    rw [hs] at htrig ⊢
    unfold excessA excessB at hcert' ⊢
    linear_combination hcert' -
      (eta*V^2+rootScale (2-eta*(1+V^2)) (2*(1-eta)*V))*htrig
  unfold maximumInformation
  apply (div_eq_div_iff (ne_of_gt hden) (ne_of_gt hmaxden)).2
  rw [hidentity]
  ring

theorem information_global_maximum (N : ℕ) (eta V : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1) :
    IsGreatest (Set.range (informationPerPhoton N eta V)) (maximumInformation N eta V) := by
  constructor
  · exact ⟨optimalPhase N eta V, information_at_optimal_phase N eta V hN he he1 hv hv1⟩
  · rintro _ ⟨phi, rfl⟩
    exact information_le_maximum N eta V phi hN he he1 hv hv1

theorem inefficient_positive_visibility_shifts_bias (eta V : ℝ)
    (he : 0 < eta) (he1 : eta < 1) (hv : 0 < V) (hv1 : V < 1) :
    optimalSine eta V < 0 := by
  obtain ⟨hB,hAB⟩ := excess_domain eta V he he1.le hv.le hv1
  have hA : 0 < excessA eta V := by linarith
  have hBpos : 0 < excessB eta V := by
    unfold excessB
    exact mul_pos (mul_pos (by norm_num) (sub_pos.mpr he1)) hv
  unfold optimalSine biasSine
  exact div_neg_of_neg_of_pos (neg_neg_of_pos hBpos) (by positivity)

/-- A useful parametrization of regular physical phases. -/
def phaseOfSine (N : ℕ) (s : ℝ) : ℝ := Real.arcsin s / N

theorem phase_of_sine (N : ℕ) (s : ℝ) (hN : 0 < N) (hs : s ∈ Set.Icc (-1 : ℝ) 1) :
    Real.sin (N*phaseOfSine N s) = s := by
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  unfold phaseOfSine
  rw [mul_div_cancel₀ _ hNr]
  exact Real.sin_arcsin hs.1 hs.2

/-- At V=1 the regular expression cancels a factor that vanishes at the dark
endpoint. The cancellation is valid only for the stated open interval. -/
theorem perfect_visibility_regular (N : ℕ) (eta s : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hs : s ∈ Set.Ioo (-1 : ℝ) 1) :
    informationPerPhoton N eta 1 (phaseOfSine N s) =
      (N : ℝ)*eta*(1-s)/(2-eta*(1+s)) := by
  have hsin := phase_of_sine N s hN ⟨hs.1.le,hs.2.le⟩
  have hplus : 0 < 1+s := by linarith [hs.1]
  have hden : 0 < 2-eta*(1+s) := by
    nlinarith [hs.2, mul_nonneg (sub_nonneg.mpr he1) hplus.le]
  have hp : 0 < eventProbability N eta 1 (phaseOfSine N s) := by
    unfold eventProbability
    rw [hsin]
    simpa using mul_pos (half_pos he) hplus
  have hp1 : eventProbability N eta 1 (phaseOfSine N s) < 1 := by
    unfold eventProbability
    rw [hsin]
    nlinarith
  rw [information_fringe N eta 1 (phaseOfSine N s) hN he hp hp1, hsin]
  have htrig := Real.sin_sq_add_cos_sq (N*phaseOfSine N s)
  rw [hsin] at htrig
  have hcos : (Real.cos (N*phaseOfSine N s))^2 = (1-s)*(1+s) := by nlinarith
  rw [hcos]
  simp only [one_pow, mul_one, one_mul]
  field_simp
  <;> ring

/-- This is a nonempty one-sided approach by actual physical phases, not
evaluation at an isolated totalized 0/0 expression. -/
theorem dark_approach_nonempty : NeBot (𝓝[Set.Ioo (-1 : ℝ) 1] (-1)) :=
  left_nhdsWithin_Ioo_neBot (by norm_num)

theorem phase_path_tends_dark (N : ℕ) :
    Tendsto (phaseOfSine N) (𝓝[Set.Ioo (-1 : ℝ) 1] (-1))
      (𝓝 ((-Real.pi/2)/(N : ℝ))) := by
  have h : Continuous (phaseOfSine N) := Real.continuous_arcsin.div_const N
  have ht : Tendsto (phaseOfSine N) (𝓝[Set.Ioo (-1 : ℝ) 1] (-1))
      (𝓝 (phaseOfSine N (-1))) := h.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  simpa only [phaseOfSine, Real.arcsin_neg_one, neg_div] using ht

theorem perfect_visibility_dark_limit (N : ℕ) (eta : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) :
    Tendsto (fun s => informationPerPhoton N eta 1 (phaseOfSine N s))
      (𝓝[Set.Ioo (-1 : ℝ) 1] (-1)) (𝓝 ((N : ℝ)*eta)) := by
  have hc : ContinuousAt (fun s : ℝ => (N : ℝ)*eta*(1-s)/(2-eta*(1+s))) (-1) := by
    apply ContinuousAt.div
    · fun_prop
    · fun_prop
    · norm_num
  have ht : Tendsto (fun s : ℝ => (N : ℝ)*eta*(1-s)/(2-eta*(1+s)))
      (𝓝[Set.Ioo (-1 : ℝ) 1] (-1)) (𝓝 ((N : ℝ)*eta)) := by
    have ht' : Tendsto (fun s : ℝ => (N : ℝ)*eta*(1-s)/(2-eta*(1+s)))
        (𝓝[Set.Ioo (-1 : ℝ) 1] (-1))
        (𝓝 ((N : ℝ)*eta*(1-(-1))/(2-eta*(1+(-1))))) :=
      hc.tendsto.mono_left nhdsWithin_le_nhds
    convert ht' using 1 <;> congr 1 <;> ring
  apply ht.congr'
  filter_upwards [self_mem_nhdsWithin] with s hs
  exact (perfect_visibility_regular N eta s hN he he1 hs).symm

theorem exact_dark_totalized_information (N : ℕ) (eta V : ℝ) (hN : 0 < N) :
    informationPerPhoton N eta V ((-Real.pi/2)/(N : ℝ)) = 0 := by
  have hNr : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  have hc : Real.cos (-Real.pi/2) = 0 := by rw [neg_div, Real.cos_neg, Real.cos_pi_div_two]
  simp [informationPerPhoton, information, score, eventSlope, mul_div_cancel₀ _ hNr, hc]

theorem subunit_visibility_dark_limit (N : ℕ) (eta V : ℝ) (hN : 0 < N)
    (he : 0 < eta) (he1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1) :
    Tendsto (fun s => informationPerPhoton N eta V (phaseOfSine N s))
      (𝓝[Set.Ioo (-1 : ℝ) 1] (-1)) (𝓝 0) := by
  let f : ℝ → ℝ := fun s => (N : ℝ)*eta*V^2*(1-s^2)/((1+V*s)*(2-eta*(1+V*s)))
  have hd1 : 0 < 1-V := by linarith
  have hd2 : 0 < 2-eta*(1-V) := by nlinarith [mul_nonneg he.le hv]
  have hc : ContinuousAt f (-1) := by
    apply ContinuousAt.div
    · fun_prop
    · fun_prop
    · dsimp
      convert ne_of_gt (mul_pos hd1 hd2) using 1 <;> ring
  have ht : Tendsto f (𝓝[Set.Ioo (-1 : ℝ) 1] (-1)) (𝓝 0) := by
    have ht' : Tendsto f (𝓝[Set.Ioo (-1 : ℝ) 1] (-1)) (𝓝 (f (-1))) :=
      hc.tendsto.mono_left nhdsWithin_le_nhds
    simpa [f] using ht'
  apply ht.congr'
  filter_upwards [self_mem_nhdsWithin] with s hs
  obtain ⟨hp,hp1⟩ := event_probability_regular N eta V (phaseOfSine N s) he he1 hv hv1
  rw [information_fringe N eta V (phaseOfSine N s) hN he hp hp1]
  have hsin := phase_of_sine N s hN ⟨hs.1.le,hs.2.le⟩
  have htrig := Real.sin_sq_add_cos_sq (N*phaseOfSine N s)
  rw [hsin] at htrig ⊢
  have hcos : (Real.cos (N*phaseOfSine N s))^2 = 1-s^2 := by nlinarith
  rw [hcos]

/-- Positive limiting information is not the totalized score value at the
zero-probability dark point. -/
theorem dark_limit_differs_from_value (N : ℕ) (eta : ℝ) (hN : 0 < N) (he : 0 < eta) :
    informationPerPhoton N eta 1 ((-Real.pi/2)/(N : ℝ)) < (N : ℝ)*eta := by
  rw [exact_dark_totalized_information N eta 1 hN]
  positivity

theorem unit_efficiency_control (N : ℕ) (V : ℝ) (hN : 0 < N)
    (hv : 0 ≤ V) (hv1 : V < 1) :
    optimalPhase N 1 V = 0 ∧ maximumInformation N 1 V = (N : ℝ)*V^2 := by
  have ho : optimalPhase N 1 V = 0 := by simp [optimalPhase, optimalSine, biasSine, excessB]
  refine ⟨ho, ?_⟩
  rw [← information_at_optimal_phase N 1 V hN (by norm_num) (by norm_num) hv hv1, ho,
    quadrature_information N 1 V hN (by norm_num) (by norm_num)]
  ring

theorem zero_visibility_control (N : ℕ) (eta phi : ℝ) :
    informationPerPhoton N eta 0 phi = 0 := by
  simp [informationPerPhoton, information, score, eventSlope]

/-- An inhabited interior example where maximum slope is strictly suboptimal.
These rational parameters are synthetic controls, not an experimental fit. -/
theorem shifted_optimum_control :
    optimalSine (50/77) (4/5) = -1/3 ∧
    informationPerPhoton 4 (50/77) (4/5) (optimalPhase 4 (50/77) (4/5)) = 160/121 ∧
    informationPerPhoton 4 (50/77) (4/5) 0 <
      informationPerPhoton 4 (50/77) (4/5) (optimalPhase 4 (50/77) (4/5)) := by
  have hsqrt : Real.sqrt ((excessA (50/77) (4/5))^2-(excessB (50/77) (4/5))^2) = 288/385 := by
    rw [show (excessA (50/77) (4/5))^2-(excessB (50/77) (4/5))^2 = (288/385 : ℝ)^2 by
      norm_num [excessA, excessB]]
    exact Real.sqrt_sq (by norm_num)
  have hmax : maximumInformation 4 (50/77) (4/5) = 160/121 := by
    unfold maximumInformation rootScale
    rw [hsqrt]
    norm_num [excessA]
  have hinfo := information_at_optimal_phase 4 (50/77) (4/5)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  rw [hmax] at hinfo
  refine ⟨?_, hinfo, ?_⟩
  · unfold optimalSine biasSine
    rw [hsqrt]
    norm_num [excessA, excessB]
  · rw [hinfo, quadrature_information 4 (50/77) (4/5) (by norm_num) (by norm_num) (by norm_num)]
    norm_num

#check information_global_maximum
#check perfect_visibility_dark_limit
#check subunit_visibility_dark_limit
assert_pure_kernel square_certificate
assert_pure_kernel optimal_sine_interior
assert_pure_kernel optimal_phase_attains_sine
assert_pure_kernel information_le_maximum
assert_pure_kernel information_at_optimal_phase
assert_pure_kernel information_global_maximum
assert_pure_kernel inefficient_positive_visibility_shifts_bias
assert_pure_kernel phase_of_sine
assert_pure_kernel perfect_visibility_regular
assert_pure_kernel dark_approach_nonempty
assert_pure_kernel phase_path_tends_dark
assert_pure_kernel perfect_visibility_dark_limit
assert_pure_kernel exact_dark_totalized_information
assert_pure_kernel subunit_visibility_dark_limit
assert_pure_kernel dark_limit_differs_from_value
assert_pure_kernel unit_efficiency_control
assert_pure_kernel zero_visibility_control
assert_pure_kernel shifted_optimum_control

end PhysProof.MetrologyOptimalPhase
