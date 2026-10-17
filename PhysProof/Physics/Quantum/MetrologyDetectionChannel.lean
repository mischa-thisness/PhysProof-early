/- @dashboard
id: metrology_detection_channel
label: Detection loss, false positives and photon budgets
domain: information_theory
phase: 10
difficulty: medium
blocks: metrology_detection_bridge
blockedBy: metrology_optimal_phase
desc: Derives observable event probabilities and information loss from a finite detection channel.
relevance: Discarded trials cost photons; false positives cannot recover lost information.
ref: Navarrete et al. (2018), Eq. 4; Combes et al. (2014), Eqs. 21-23
url: https://arxiv.org/abs/1710.08495
-/

/- PLAIN
Missed events and false clicks change the information carried by a measured
fringe. This proof builds those changes from a normalized probability model
and counts the photons spent on discarded trials as well as accepted ones.
confidence: 93
breaks: Event registration is an input; apparatus calibration and estimator performance remain open.
-/

import PhysProof.Physics.Quantum.MetrologyOptimalPhase

/-!
# Loss and independent false positives as an actual event channel

An ideal event bit Y, a registration bit R, and a false-positive bit D are
independent. The observed click is D or (R and Y). Thus `eff` is an event
registration probability, not automatically a per-photon quantum efficiency
for a multi-photon coincidence. Both channel parameters are phase independent.
This finite model does not include afterpulsing, dead time, or other correlations.
Weights are probabilities only on the stated closed unit parameter domains.
The score is a log derivative on positive support. At zero-weight outcomes,
Lean's totalized division/logarithm supplies an algebraic convention, not a
regular statistical limit or an estimator guarantee. The herald derivative
also holds algebraically for eff>1, which is outside the probability model.

The no-click law agrees with the n=0,1 restriction of the threshold-detector
model of Navarrete et al., arXiv:1710.08495, Eq.4. Its application to an ideal
multi-photon event classifier remains an explicit effective-model assumption.
The information budget counts every incident N-photon trial, including misses.
The separate phase-independent herald realizes the acceptance-weighted
information decomposition in Combes et al., arXiv:1309.6620, Eqs.21--23, for
this finite classical special case; no general quantum estimation result is
formalized here.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.MetrologyDetectionChannel
open PhysProof.MetrologySensitivity PhysProof.MetrologyOptimalPhase
open scoped BigOperators

abbrev ChannelSample := Bool × Bool × Bool
def channelWeight (p eff dark : ℝ) (s : ChannelSample) : ℝ :=
  bitWeight p s.1 * bitWeight eff s.2.1 * bitWeight dark s.2.2
def observedClick (s : ChannelSample) : Bool := s.2.2 || (s.2.1 && s.1)
def observedWeight (p eff dark : ℝ) (b : Bool) : ℝ :=
  ∑ s : ChannelSample, if observedClick s = b then channelWeight p eff dark s else 0
def responseGain (eff dark : ℝ) : ℝ := eff * (1-dark)
def clickProbability (p eff dark : ℝ) : ℝ := dark + responseGain eff dark * p

theorem bit_weight_nonneg (p : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1) (b : Bool) :
    0 ≤ bitWeight p b := by cases b <;> simp [bitWeight] <;> linarith

theorem channel_weight_nonneg (p eff dark : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) (s : ChannelSample) :
    0 ≤ channelWeight p eff dark s :=
  mul_nonneg (mul_nonneg (bit_weight_nonneg p hp hp1 s.1)
    (bit_weight_nonneg eff he he1 s.2.1)) (bit_weight_nonneg dark hd hd1 s.2.2)

theorem channel_weight_sum (p eff dark : ℝ) :
    ∑ s : ChannelSample, channelWeight p eff dark s = 1 := by
  simp [channelWeight, Fintype.sum_prod_type, bitWeight]
  ring

theorem observed_weight_eq (p eff dark : ℝ) (b : Bool) :
    observedWeight p eff dark b = bitWeight (clickProbability p eff dark) b := by
  cases b <;>
    simp [observedWeight, observedClick, channelWeight, Fintype.sum_prod_type,
      bitWeight, clickProbability, responseGain] <;> ring

theorem observed_weight_sum (p eff dark : ℝ) :
    ∑ b : Bool, observedWeight p eff dark b = 1 := by
  simp [observed_weight_eq, bitWeight]

theorem observed_weight_nonneg (p eff dark : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) (b : Bool) :
    0 ≤ observedWeight p eff dark b := by
  apply Finset.sum_nonneg
  intro s _
  split_ifs
  · exact channel_weight_nonneg p eff dark hp hp1 he he1 hd hd1 s
  · rfl

theorem response_gain_bounds (eff dark : ℝ) (he : 0 ≤ eff) (he1 : eff ≤ 1)
    (_hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    0 ≤ responseGain eff dark ∧ dark+responseGain eff dark ≤ 1 := by
  unfold responseGain
  constructor
  · exact mul_nonneg he (sub_nonneg.mpr hd1)
  · nlinarith [mul_nonneg (sub_nonneg.mpr he1) (sub_nonneg.mpr hd1)]

theorem click_probability_regular (p eff dark : ℝ) (hp : 0 < p) (hp1 : p < 1)
    (he : 0 < eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark < 1) :
    0 < clickProbability p eff dark ∧ clickProbability p eff dark < 1 := by
  have ha : 0 < responseGain eff dark := mul_pos he (sub_pos.mpr hd1)
  have hab := response_gain_bounds eff dark he.le he1 hd hd1.le
  unfold clickProbability
  constructor
  · positivity
  · nlinarith

/-- Exact Bernoulli total-variance decomposition for the noisy event. -/
theorem channel_variance_gap (p eff dark : ℝ) :
    clickProbability p eff dark * (1-clickProbability p eff dark) -
      (responseGain eff dark)^2*p*(1-p) =
      p*(dark+responseGain eff dark)*(1-(dark+responseGain eff dark)) +
        (1-p)*dark*(1-dark) := by
  unfold clickProbability
  ring

theorem information_nonneg (p slope : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    0 ≤ information p slope := by
  apply Finset.sum_nonneg
  intro b _
  exact mul_nonneg (bit_weight_nonneg p hp hp1 b) (sq_nonneg _)

theorem channel_data_processing (p slope eff dark : ℝ) (hp : 0 < p) (hp1 : p < 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    information (clickProbability p eff dark) (responseGain eff dark * slope) ≤
      information p slope := by
  by_cases he0 : eff = 0
  · simp [responseGain, he0, information, score]
    simpa [information, score] using information_nonneg p slope hp.le hp1.le
  by_cases hd0 : dark = 1
  · simp [responseGain, hd0, information, score]
    simpa [information, score] using information_nonneg p slope hp.le hp1.le
  obtain ⟨hq,hq1⟩ := click_probability_regular p eff dark hp hp1
    (lt_of_le_of_ne he (Ne.symm he0)) he1 hd (lt_of_le_of_ne hd1 hd0)
  obtain ⟨ha,hab⟩ := response_gain_bounds eff dark he he1 hd hd1
  have hvar : 0 ≤ clickProbability p eff dark * (1-clickProbability p eff dark) -
      (responseGain eff dark)^2*p*(1-p) := by
    rw [channel_variance_gap]
    apply add_nonneg
    · exact mul_nonneg (mul_nonneg hp.le (by linarith)) (sub_nonneg.mpr hab)
    · exact mul_nonneg (mul_nonneg (by linarith) hd) (sub_nonneg.mpr hd1)
  rw [information_eq _ _ (ne_of_gt hq) (by linarith),
    information_eq _ _ (ne_of_gt hp) (by linarith)]
  apply (div_le_div_iff₀ (mul_pos hq (by linarith)) (mul_pos hp (by linarith))).2
  nlinarith [mul_nonneg (sq_nonneg slope) hvar]

def observedProbability (N : ℕ) (eta V eff dark phi : ℝ) : ℝ :=
  clickProbability (eventProbability N eta V phi) eff dark
def observedSlope (N : ℕ) (eta V eff dark phi : ℝ) : ℝ :=
  responseGain eff dark * eventSlope N eta V phi
def observedInformationPerPhoton (N : ℕ) (eta V eff dark phi : ℝ) : ℝ :=
  information (observedProbability N eta V eff dark phi) (observedSlope N eta V eff dark phi) / N

theorem observed_derivative (N : ℕ) (eta V eff dark phi : ℝ) :
    HasDerivAt (observedProbability N eta V eff dark)
      (observedSlope N eta V eff dark phi) phi := by
  exact ((event_probability_derivative N eta V phi).const_mul
    (responseGain eff dark)).const_add dark

theorem observed_log_score (N : ℕ) (eta V eff dark phi : ℝ) (b : Bool)
    (hp : 0 < observedProbability N eta V eff dark phi)
    (hp1 : observedProbability N eta V eff dark phi < 1) :
    HasDerivAt (fun x => Real.log (observedWeight (eventProbability N eta V x) eff dark b))
      (score (observedProbability N eta V eff dark phi)
        (observedSlope N eta V eff dark phi) b) phi := by
  simp_rw [observed_weight_eq]
  exact score_is_log_derivative _ _ _ b (observed_derivative N eta V eff dark phi) hp hp1

theorem observed_information_formula (N : ℕ) (eta V eff dark phi : ℝ)
    (hp : 0 < observedProbability N eta V eff dark phi)
    (hp1 : observedProbability N eta V eff dark phi < 1) :
    observedInformationPerPhoton N eta V eff dark phi =
      (responseGain eff dark * eventSlope N eta V phi)^2 /
      (observedProbability N eta V eff dark phi *
        (1-observedProbability N eta V eff dark phi)) / N := by
  rw [observedInformationPerPhoton, information_eq _ _ (ne_of_gt hp) (by linarith)]
  rfl

theorem observed_information_le_ideal (N : ℕ) (eta V eff dark phi : ℝ)
    (hp : 0 < eventProbability N eta V phi) (hp1 : eventProbability N eta V phi < 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton N eta V eff dark phi ≤ informationPerPhoton N eta V phi := by
  exact div_le_div_of_nonneg_right
    (channel_data_processing _ _ eff dark hp hp1 he he1 hd hd1) (Nat.cast_nonneg N)

theorem observed_information_le_optimum (N : ℕ) (eta V eff dark phi : ℝ) (hN : 0 < N)
    (heta : 0 < eta) (heta1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton N eta V eff dark phi ≤ maximumInformation N eta V := by
  obtain ⟨hp,hp1⟩ := event_probability_regular N eta V phi heta heta1 hv hv1
  exact (observed_information_le_ideal N eta V eff dark phi hp hp1 he he1 hd hd1).trans
    (information_le_maximum N eta V phi hN heta heta1 hv hv1)

/-- A sharper bound charges the probability of failing to register an event.
Independent false positives cannot restore that lost information. -/
theorem channel_information_le_registration (p slope eff dark : ℝ)
    (hp : 0 < p) (hp1 : p < 1) (he : 0 ≤ eff) (he1 : eff ≤ 1)
    (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    information (clickProbability p eff dark) (responseGain eff dark*slope) ≤
      eff*information p slope := by
  by_cases he0 : eff = 0
  · simp [he0, responseGain, information, score]
  by_cases hd0 : dark = 1
  · have hi := mul_nonneg he (information_nonneg p slope hp.le hp1.le)
    simpa [responseGain, hd0, information, score] using hi
  obtain ⟨hq,hq1⟩ := click_probability_regular p eff dark hp hp1
    (lt_of_le_of_ne he (Ne.symm he0)) he1 hd (lt_of_le_of_ne hd1 hd0)
  have hep : 0 ≤ 1-eff*p := by nlinarith [mul_nonneg (sub_nonneg.mpr he1) hp.le]
  have hgap : 0 ≤ clickProbability p eff dark*(1-clickProbability p eff dark)-
      eff*(1-dark)^2*p*(1-p) := by
    have h1 := mul_nonneg (mul_nonneg (sub_nonneg.mpr hd1) hd) hep
    have h2 := mul_nonneg (mul_nonneg (mul_nonneg (sq_nonneg (1-dark)) he)
      (sub_nonneg.mpr he1)) (sq_nonneg p)
    unfold clickProbability responseGain
    nlinarith
  rw [information_eq _ _ (ne_of_gt hq) (by linarith),
    information_eq _ _ (ne_of_gt hp) (by linarith), ← mul_div_assoc]
  apply (div_le_div_iff₀ (mul_pos hq (by linarith)) (mul_pos hp (by linarith))).2
  unfold responseGain
  nlinarith [mul_nonneg (mul_nonneg he (sq_nonneg slope)) hgap]

theorem observed_information_le_registration (N : ℕ) (eta V eff dark phi : ℝ)
    (hp : 0 < eventProbability N eta V phi) (hp1 : eventProbability N eta V phi < 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton N eta V eff dark phi ≤ eff*informationPerPhoton N eta V phi := by
  have h := div_le_div_of_nonneg_right
    (channel_information_le_registration (eventProbability N eta V phi)
      (eventSlope N eta V phi) eff dark hp hp1 he he1 hd hd1)
    (Nat.cast_nonneg N : (0 : ℝ) ≤ N)
  simpa [observedInformationPerPhoton, observedProbability, observedSlope,
    informationPerPhoton, mul_div_assoc] using h

theorem observed_information_le_registration_optimum (N : ℕ) (eta V eff dark phi : ℝ)
    (hN : 0 < N) (heta : 0 < eta) (heta1 : eta ≤ 1) (hv : 0 ≤ V) (hv1 : V < 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton N eta V eff dark phi ≤ eff*maximumInformation N eta V := by
  obtain ⟨hp,hp1⟩ := event_probability_regular N eta V phi heta heta1 hv hv1
  exact (observed_information_le_registration N eta V eff dark phi hp hp1 he he1 hd hd1).trans
    (mul_le_mul_of_nonneg_left (information_le_maximum N eta V phi hN heta heta1 hv hv1) he)

/-- The outcome in which every photon independently registers. Its weight in
the normalized predecessor product distribution is the event efficiency. -/
def allRegistered : (N : ℕ) → Sample N
  | 0 => ()
  | N+1 => (true, allRegistered N)

theorem independent_all_photons_registration (e : ℝ) (N : ℕ) :
    weight e N (allRegistered N) = e^N := by
  induction N with
  | zero => simp [weight]
  | succ N ih => simp [weight, allRegistered, bitWeight, ih, pow_succ, mul_comm]

/-! A herald is a separate recorded acceptance flag. Unlike a click-only
detector, it distinguishes a discarded trial from an accepted false event. -/
def herald (s : Bool × Bool) : Option Bool := if s.2 then some s.1 else none
def heraldWeight (p eff : ℝ) (o : Option Bool) : ℝ :=
  match o with
  | none => 1-eff
  | some b => eff*bitWeight p b
def heraldScore (p slope : ℝ) (o : Option Bool) : ℝ :=
  match o with
  | none => 0
  | some b => score p slope b
def heraldInformation (p slope eff : ℝ) : ℝ :=
  ∑ o : Option Bool, heraldWeight p eff o * (heraldScore p slope o)^2
def heraldInformationPerPhoton (N : ℕ) (eta V eff phi : ℝ) : ℝ :=
  heraldInformation (eventProbability N eta V phi) (eventSlope N eta V phi) eff / N

theorem herald_pushforward (p eff : ℝ) (o : Option Bool) :
    (∑ s : Bool × Bool, if herald s = o then bitWeight p s.1*bitWeight eff s.2 else 0) =
      heraldWeight p eff o := by
  cases o with
  | none => simp [herald, heraldWeight, Fintype.sum_prod_type, bitWeight]; ring
  | some b => cases b <;>
      simp [herald, heraldWeight, Fintype.sum_prod_type, bitWeight] <;> ring

theorem herald_weight_sum (p eff : ℝ) : ∑ o : Option Bool, heraldWeight p eff o = 1 := by
  simp [Fintype.sum_option, heraldWeight, bitWeight]
  ring

theorem herald_weight_nonneg (p eff : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (he : 0 ≤ eff) (he1 : eff ≤ 1) (o : Option Bool) : 0 ≤ heraldWeight p eff o := by
  cases o with
  | none => exact sub_nonneg.mpr he1
  | some b => exact mul_nonneg he (bit_weight_nonneg p hp hp1 b)

theorem herald_acceptance (p eff : ℝ) :
    (∑ b : Bool, heraldWeight p eff (some b)) = eff := by
  simp [heraldWeight, bitWeight]
  ring

/-- The conditional distribution of accepted outcomes is derived by division
by the proved acceptance probability. -/
theorem herald_conditional (p eff : ℝ) (he : eff ≠ 0) (b : Bool) :
    heraldWeight p eff (some b)/(∑ c : Bool, heraldWeight p eff (some c)) = bitWeight p b := by
  rw [herald_acceptance]
  simp [heraldWeight, he]

theorem herald_score_is_log_derivative (f : ℝ → ℝ) (slope x eff : ℝ)
    (hf : HasDerivAt f slope x) (hp : 0 < f x) (hp1 : f x < 1)
    (he : 0 < eff) (o : Option Bool) :
    HasDerivAt (fun y => Real.log (heraldWeight (f y) eff o)) (heraldScore (f x) slope o) x := by
  cases o with
  | none => simpa [heraldWeight, heraldScore] using hasDerivAt_const x (Real.log (1-eff))
  | some b =>
    cases b
    · have h := (((hasDerivAt_const x (1 : ℝ)).sub hf).const_mul eff).log
        (mul_ne_zero (ne_of_gt he) (by linarith : 1-f x ≠ 0))
      simpa [heraldWeight, heraldScore, bitWeight, score,
        neg_div, mul_div_mul_left _ _ (ne_of_gt he)] using h
    · have h := (hf.const_mul eff).log (mul_ne_zero (ne_of_gt he) (ne_of_gt hp))
      simpa [heraldWeight, heraldScore, bitWeight, score,
        neg_div, mul_div_mul_left _ _ (ne_of_gt he)] using h

theorem herald_information_eq (p slope eff : ℝ) :
    heraldInformation p slope eff = eff*information p slope := by
  simp [heraldInformation, information, Fintype.sum_option,
    heraldWeight, heraldScore]
  ring

theorem herald_information_per_incident_photon (N : ℕ) (eta V eff phi : ℝ) :
    heraldInformationPerPhoton N eta V eff phi = eff*informationPerPhoton N eta V phi := by
  simp [heraldInformationPerPhoton, herald_information_eq, informationPerPhoton, mul_div_assoc]

theorem perfect_registration_control (N : ℕ) (eta V phi : ℝ) :
    observedInformationPerPhoton N eta V 1 0 phi = informationPerPhoton N eta V phi := by
  simp [observedInformationPerPhoton, observedProbability, observedSlope,
    clickProbability, responseGain, informationPerPhoton]

theorem dark_only_control (N : ℕ) (eta V phi : ℝ) :
    observedProbability N eta V 0 (1/4) phi = 1/4 ∧
      observedInformationPerPhoton N eta V 0 (1/4) phi = 0 := by
  simp [observedInformationPerPhoton, observedProbability, observedSlope,
    clickProbability, responseGain, information, score]

theorem populated_noisy_control :
    observedProbability 4 1 1 (1/2) (1/4) 0 = 7/16 ∧
      observedInformationPerPhoton 4 1 1 (1/2) (1/4) 0 = 4/7 := by
  norm_num [observedProbability, observedInformationPerPhoton, observedSlope,
    clickProbability, responseGain, eventProbability, eventSlope, information, score, bitWeight]

theorem discarded_trial_resource_control :
    heraldWeight (1/2) (1/8) none = 7/8 ∧
    heraldWeight (1/2) (1/8) (some true) = 1/16 ∧
    heraldWeight (1/2) (1/8) (some false) = 1/16 ∧
    informationPerPhoton 4 1 1 0 = 4 ∧
    heraldInformationPerPhoton 4 1 1 (1/8) 0 = 1/2 := by
  rw [herald_information_per_incident_photon, quadrature_information 4 1 1
    (by norm_num) (by norm_num) (by norm_num)]
  norm_num [heraldWeight, bitWeight]

#check observed_log_score
#check channel_information_le_registration
#check herald_conditional
#check discarded_trial_resource_control

assert_pure_kernel bit_weight_nonneg
assert_pure_kernel channel_weight_nonneg
assert_pure_kernel channel_weight_sum
assert_pure_kernel observed_weight_eq
assert_pure_kernel observed_weight_sum
assert_pure_kernel observed_weight_nonneg
assert_pure_kernel response_gain_bounds
assert_pure_kernel click_probability_regular
assert_pure_kernel channel_variance_gap
assert_pure_kernel information_nonneg
assert_pure_kernel channel_data_processing
assert_pure_kernel observed_derivative
assert_pure_kernel observed_log_score
assert_pure_kernel observed_information_formula
assert_pure_kernel observed_information_le_ideal
assert_pure_kernel observed_information_le_optimum
assert_pure_kernel channel_information_le_registration
assert_pure_kernel observed_information_le_registration
assert_pure_kernel observed_information_le_registration_optimum
assert_pure_kernel independent_all_photons_registration
assert_pure_kernel herald_pushforward
assert_pure_kernel herald_weight_sum
assert_pure_kernel herald_weight_nonneg
assert_pure_kernel herald_acceptance
assert_pure_kernel herald_conditional
assert_pure_kernel herald_score_is_log_derivative
assert_pure_kernel herald_information_eq
assert_pure_kernel herald_information_per_incident_photon
assert_pure_kernel perfect_registration_control
assert_pure_kernel dark_only_control
assert_pure_kernel populated_noisy_control
assert_pure_kernel discarded_trial_resource_control
end PhysProof.MetrologyDetectionChannel
