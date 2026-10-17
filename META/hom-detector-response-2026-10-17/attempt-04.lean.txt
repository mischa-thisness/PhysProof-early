/- @dashboard
id: hom_detection_response
label: HOM detector response
domain: quantum_info
phase: 10
difficulty: medium
blocks:
blockedBy: hom_measurement_bridge
desc: Derives inefficient coincidence detection and HOM visibility.
relevance: Explicit response model with externally calibrated assumptions.
ref: PhysProof HOMMeasurementBridge; finite binary POVM postprocessing
-/

/- PLAIN
A coincidence detector is a counter that sometimes misses a genuine event.
If it keeps the same fraction of events in the dip and reference measurements,
that fraction cancels from their ratio. A steady extra count background fills
in the dip, while a counter whose response changes between settings can create
a misleading dip. The proof makes these conditions explicit.
confidence: 93
breaks: Stable efficiency, independent clicks and constant background need apparatus calibration.
-/

import PhysProof.Physics.Quantum.HOMMeasurementBridge

/-!
# An explicit finite detector response for HOM

The quantum state and lossless splitter are unchanged. A binary POVM is
postprocessed by retaining its true outcome with probability `k`; a missed
true outcome is grouped with false. There are no false positives in this
POVM. This represents event-independent coincidence loss, not arbitrary
mode-dependent optical loss or a microscopic detector construction.

The scalar efficiency can be the product of two independently modeled
single-photon click efficiencies. The cancellation theorem uses fixed response
and a positive reference probability. The separate additive-background
section concerns expected counts/rates, not normalized single-trial POVM
probabilities or a derived dark-count stochastic process.

No experimental value, uncertainty interval or source attribution is used.
-/

namespace PhysProof.Quantum.HOMDetectionResponse

noncomputable section
open scoped BigOperators RealInnerProductSpace
open HongOuMandel HOMMeasurementBridge
set_option autoImplicit false
set_option linter.style.longLine false

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- Retain a true outcome with efficiency `k`, aggregating misses with false.
This is classical postprocessing of a binary quantum measurement. -/
def inefficientMeasurement (Λ : POVM Bool d) (k : ℝ) (hk0 : 0 ≤ k) (hk1 : k ≤ 1) :
    POVM Bool d where
  mats outcome := if outcome then k • Λ.mats true
    else Λ.mats false + (1 - k) • Λ.mats true
  nonneg outcome := by
    cases outcome
    · exact add_nonneg (Λ.nonneg false) (smul_nonneg (sub_nonneg.mpr hk1) (Λ.nonneg true))
    · exact smul_nonneg hk0 (Λ.nonneg true)
  normalized := by
    have hΛ := Λ.normalized
    simp only [Fintype.sum_bool] at hΛ ⊢
    dsimp
    calc
      _ = Λ.mats false + Λ.mats true := by module
      _ = 1 := by simpa [add_comm] using hΛ

#check inefficientMeasurement

/-- The true effect is precisely the original effect scaled by efficiency. -/
theorem inefficient_true_effect (Λ : POVM Bool d) (k : ℝ)
    (hk0 : 0 ≤ k) (hk1 : k ≤ 1) :
    (inefficientMeasurement Λ k hk0 hk1).mats true = k • Λ.mats true := rfl

/-- Born probabilities for every mixed state scale by the same efficiency. -/
theorem inefficient_probability (Λ : POVM Bool d) (k : ℝ)
    (hk0 : 0 ≤ k) (hk1 : k ≤ 1) (ρ : MState d) :
    ((inefficientMeasurement Λ k hk0 hk1).measure ρ true : ℝ) =
      k * (Λ.measure ρ true : ℝ) := by
  change ⟪k • Λ.mats true, ρ.M⟫ = k * ⟪Λ.mats true, ρ.M⟫
  exact HermitianMat.inner_smul_left _ _ _

/-- Missing true events are transferred to the complementary outcome. -/
theorem inefficient_false_probability (Λ : POVM Bool d) (k : ℝ)
    (hk0 : 0 ≤ k) (hk1 : k ≤ 1) (ρ : MState d) :
    ((inefficientMeasurement Λ k hk0 hk1).measure ρ false : ℝ) =
      (Λ.measure ρ false : ℝ) + (1-k) * (Λ.measure ρ true : ℝ) := by
  change ⟪Λ.mats false + (1-k) • Λ.mats true, ρ.M⟫ = _
  rw [HermitianMat.inner_add_left, HermitianMat.inner_smul_left]
  rfl

/-- The same positive response factor cancels in the ratio of two settings.
`D > 0` is the physical requirement that the reference rate is defined. -/
theorem visibility_same_efficiency (k C D : ℝ) (hk : 0 < k) (hD : 0 < D) :
    1 - (k * C) / (k * D) = 1 - C / D := by
  field_simp

/-- Operational cancellation for any two states measured by the same binary
POVM and the same strictly positive efficiency. -/
theorem measured_visibility_same_efficiency (Λ : POVM Bool d)
    (k : ℝ) (hk : 0 < k) (hk1 : k ≤ 1) (ρ σ : MState d)
    (hσ : 0 < (Λ.measure σ true : ℝ)) :
    1 - ((inefficientMeasurement Λ k hk.le hk1).measure ρ true : ℝ) /
      ((inefficientMeasurement Λ k hk.le hk1).measure σ true : ℝ) =
      1 - (Λ.measure ρ true : ℝ) / (Λ.measure σ true : ℝ) := by
  rw [inefficient_probability, inefficient_probability]
  exact visibility_same_efficiency k _ _ hk hσ

/-- The inefficient spatial coincidence detector. False includes both genuine
noncoincidences and coincidences missed by the detector. -/
def coincidenceDetector (k : ℝ) (hk0 : 0 ≤ k) (hk1 : k ≤ 1) :
    POVM Bool (Mode × Mode) := inefficientMeasurement coincidenceMeasurement k hk0 hk1

/-- The detector law follows from the existing quantum channel/POVM bridge. -/
theorem detected_coincidence_after_channel (k : ℝ) (hk0 : 0 ≤ k) (hk1 : k ≤ 1)
    (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) (ψ : State) (hψ : totalProbability ψ = 1) :
    ((coincidenceDetector k hk0 hk1).measure
      (splitterChannel t r h (density ψ hψ)) true : ℝ) =
      k * coincidence (evolve t r ψ) := by
  rw [coincidenceDetector, inefficient_probability, coincidence_after_channel]

/-- Concrete nondegenerate detector controls: ideal bunching stays zero,
while the distinguishable reference is reduced to `k/2`. -/
theorem balanced_detector_response (k : ℝ) (hk0 : 0 ≤ k) (hk1 : k ≤ 1) :
    ((coincidenceDetector k hk0 hk1).measure balancedBosonOutput true : ℝ) = 0 ∧
    ((coincidenceDetector k hk0 hk1).measure balancedDistinguishableOutput true : ℝ) = k/2 := by
  simp only [coincidenceDetector, inefficient_probability, balanced_detector_outputs.1,
    balanced_detector_outputs.2.1]
  constructor <;> ring

/-- Bernoulli click/no-click weight for one calibrated efficiency parameter. -/
def clickWeight (η : ℝ) (click : Bool) : ℝ := if click then η else 1 - η

/-- A genuine joint click distribution constructed as the product of two
Bernoulli distributions. Independence is part of this specified detector model. -/
def independentClicks (η₁ η₂ : ℝ) (h₁ : 0 ≤ η₁ ∧ η₁ ≤ 1) (h₂ : 0 ≤ η₂ ∧ η₂ ≤ 1) :
    ProbDistribution (Bool × Bool) :=
  ProbDistribution.mk' (fun c => clickWeight η₁ c.1 * clickWeight η₂ c.2)
    (by
      intro c
      apply mul_nonneg
      · cases c.1 <;> simp only [clickWeight, Bool.false_eq_true, ↓reduceIte]
        · exact sub_nonneg.mpr h₁.2
        · exact h₁.1
      · cases c.2 <;> simp only [clickWeight, Bool.false_eq_true, ↓reduceIte]
        · exact sub_nonneg.mpr h₂.2
        · exact h₂.1)
    (by simp only [Fintype.sum_prod_type, Fintype.sum_bool, clickWeight,
      Bool.false_eq_true, ↓reduceIte]; ring)

/-- The joint model, rather than an assumed coincidence probability, gives
the product of efficiencies when one photon reaches each detector. -/
theorem independent_both_click (η₁ η₂ : ℝ)
    (h₁ : 0 ≤ η₁ ∧ η₁ ≤ 1) (h₂ : 0 ≤ η₂ ∧ η₂ ≤ 1) :
    (independentClicks η₁ η₂ h₁ h₂ (true, true) : ℝ) = η₁ * η₂ := rfl

/-- The product click efficiency lies in the interval needed by the POVM. -/
theorem product_efficiency_bounds (η₁ η₂ : ℝ)
    (h₁ : 0 ≤ η₁ ∧ η₁ ≤ 1) (h₂ : 0 ≤ η₂ ∧ η₂ ≤ 1) :
    0 ≤ η₁ * η₂ ∧ η₁ * η₂ ≤ 1 := by
  constructor
  · exact mul_nonneg h₁.1 h₂.1
  · nlinarith [mul_nonneg (sub_nonneg.mpr h₁.2) h₂.1]

/-- Connect the independently modeled two-detector click distribution to the
quantum coincidence POVM. There are no false-positive clicks in this model. -/
theorem independent_detected_probability (η₁ η₂ : ℝ)
    (h₁ : 0 ≤ η₁ ∧ η₁ ≤ 1) (h₂ : 0 ≤ η₂ ∧ η₂ ≤ 1)
    (ρ : MState (Mode × Mode)) :
    ((coincidenceDetector (η₁ * η₂) (product_efficiency_bounds η₁ η₂ h₁ h₂).1
      (product_efficiency_bounds η₁ η₂ h₁ h₂).2).measure ρ true : ℝ) =
      (independentClicks η₁ η₂ h₁ h₂ (true, true) : ℝ) *
        (coincidenceMeasurement.measure ρ true : ℝ) := by
  rw [coincidenceDetector, inefficient_probability, independent_both_click]

/-- The full normalized polarization-overlap law survives the same nonzero
efficiency at the interfering setting and its distinguishable reference. -/
theorem detected_polarization_visibility (k : ℝ) (hk : 0 < k) (hk1 : k ≤ 1)
    (t r s : ℝ) (a b : ℂ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2)
    (hs : 2 * s ^ 2 = 1) (hab : Complex.normSq a + Complex.normSq b = 1) :
    1 - ((coincidenceDetector k hk.le hk1).measure
      (polarizedChannel t r (by linarith) (polarizedJointDensity (polarizedInput s a b)
        (polarizedInput_normalized s a b hs hab))).traceLeft true : ℝ) /
      ((coincidenceDetector k hk.le hk1).measure (splitterChannel t r (by linarith)
        (density distinguishableInput distinguishableInput_normalized)) true : ℝ) =
      Complex.normSq a := by
  have hD : 0 < (coincidenceMeasurement.measure (splitterChannel t r (by linarith)
      (density distinguishableInput distinguishableInput_normalized)) true : ℝ) := by
    rw [distinguishable_probability]
    have ht4 : t ^ 4 = (t ^ 2) ^ 2 := by ring
    have hr4 : r ^ 4 = (r ^ 2) ^ 2 := by ring
    rw [ht4, hr4, ht, hr]
    norm_num
  rw [coincidenceDetector, measured_visibility_same_efficiency _ _ hk hk1 _ _ hD]
  exact operational_visibility t r s a b ht hr hs hab

/-! ## Additive expected-count background

The next model uses real expected rates, not POVM probabilities. `gain` includes
common efficiency and exposure; `background` is a common additive rate. A
microscopic noise process and calibration of these parameters remain external.
-/

/-- A stated linear response model for an expected count rate. -/
def observedRate (gain background signal : ℝ) : ℝ := gain * signal + background

/-- Dip/reference visibility for the stated common-gain, common-background
expected-rate model. Theorems below require a strictly positive reference. -/
def observedVisibility (gain background C D : ℝ) : ℝ :=
  1 - observedRate gain background C / observedRate gain background D

/-- A positive signal reference remains positive after adding nonnegative
background under positive gain. -/
theorem observed_reference_pos (gain background D : ℝ)
    (hg : 0 < gain) (hb : 0 ≤ background) (hD : 0 < D) :
    0 < observedRate gain background D := by
  exact add_pos_of_pos_of_nonneg (mul_pos hg hD) hb

/-- Common additive background multiplies the true visibility by a derived
signal fraction. No value for that fraction is inferred from experimental data. -/
theorem background_visibility_formula (gain background C D : ℝ)
    (hg : 0 < gain) (hb : 0 ≤ background) (hD : 0 < D) :
    observedVisibility gain background C D =
      (gain * D / (gain * D + background)) * (1 - C / D) := by
  have hden : gain * D + background ≠ 0 := ne_of_gt (observed_reference_pos _ _ _ hg hb hD)
  unfold observedVisibility observedRate
  field_simp
  ring

/-- When the ideal signal is a dip, a nonnegative common background can only
reduce its visibility, and does not create a negative visibility. -/
theorem background_suppresses_visibility (gain background C D : ℝ)
    (hg : 0 < gain) (hb : 0 ≤ background) (hD : 0 < D) (hCD : C ≤ D) :
    0 ≤ observedVisibility gain background C D ∧
      observedVisibility gain background C D ≤ 1 - C / D := by
  rw [background_visibility_formula _ _ _ _ hg hb hD]
  have hden : 0 < gain * D + background := observed_reference_pos _ _ _ hg hb hD
  have hf0 : 0 ≤ gain * D / (gain * D + background) :=
    div_nonneg (mul_nonneg hg.le hD.le) hden.le
  have hf1 : gain * D / (gain * D + background) ≤ 1 :=
    (div_le_one hden).mpr (le_add_of_nonneg_right hb)
  have hv : 0 ≤ 1 - C / D := sub_nonneg.mpr ((div_le_one hD).mpr hCD)
  constructor
  · exact mul_nonneg hf0 hv
  · exact mul_le_of_le_one_left hv hf1

/-- With nonzero background and a genuine dip, suppression is strict. -/
theorem background_strictly_suppresses_visibility (gain background C D : ℝ)
    (hg : 0 < gain) (hb : 0 < background) (hD : 0 < D) (hCD : C < D) :
    observedVisibility gain background C D < 1 - C / D := by
  rw [background_visibility_formula _ _ _ _ hg hb.le hD]
  have hden : 0 < gain * D + background := observed_reference_pos _ _ _ hg hb.le hD
  have hf : gain * D / (gain * D + background) < 1 :=
    (div_lt_one hden).mpr (lt_add_of_pos_right _ hb)
  have hv : 0 < 1 - C / D := sub_pos.mpr ((div_lt_one hD).mpr hCD)
  nlinarith

/-- Zero background recovers the unchanged visibility of a stable detector. -/
theorem zero_background_visibility (gain C D : ℝ) (hg : 0 < gain) (hD : 0 < D) :
    observedVisibility gain 0 C D = 1 - C / D := by
  simpa [observedVisibility, observedRate] using visibility_same_efficiency gain C D hg hD

/-- A positive background halves the ideal unit visibility in this inhabited
rate example. These rational controls are not experimental measurements. -/
example : observedVisibility (1/2) (1/4) 0 (1/2) = 1/2 := by
  norm_num [observedVisibility, observedRate]

/-- A changing detector can fabricate a dip even when the input state and its
ideal coincidence probability are identical at both settings. -/
theorem setting_dependent_response_counterexample :
    (1 - ((coincidenceDetector (1/4) (by norm_num) (by norm_num)).measure
        balancedDistinguishableOutput true : ℝ) /
      ((coincidenceDetector 1 (by norm_num) (by norm_num)).measure
        balancedDistinguishableOutput true : ℝ) = 3/4) ∧
    (1 - (coincidenceMeasurement.measure balancedDistinguishableOutput true : ℝ) /
      (coincidenceMeasurement.measure balancedDistinguishableOutput true : ℝ) = 0) := by
  rw [(balanced_detector_response (1/4) (by norm_num) (by norm_num)).2,
    (balanced_detector_response 1 (by norm_num) (by norm_num)).2,
    balanced_detector_outputs.2.1]
  norm_num

example : ((coincidenceDetector (1/2) (by norm_num) (by norm_num)).measure
    balancedDistinguishableOutput true : ℝ) = 1/4 := by
  rw [(balanced_detector_response (1/2) (by norm_num) (by norm_num)).2]
  norm_num

example : ((coincidenceDetector 0 (by norm_num) (by norm_num)).measure
    balancedDistinguishableOutput true : ℝ) = 0 := by
  rw [(balanced_detector_response 0 (by norm_num) (by norm_num)).2]
  norm_num

#check inefficient_probability
#check measured_visibility_same_efficiency
#check detected_coincidence_after_channel
#check balanced_detector_response
#check independentClicks
#check independent_detected_probability
#check detected_polarization_visibility
#check background_visibility_formula
#check background_suppresses_visibility
#check setting_dependent_response_counterexample

end
end PhysProof.Quantum.HOMDetectionResponse

assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.inefficientMeasurement
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.inefficient_probability
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.measured_visibility_same_efficiency
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.detected_coincidence_after_channel
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.balanced_detector_response
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.independentClicks
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.independent_detected_probability
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.detected_polarization_visibility
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.background_visibility_formula
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.background_suppresses_visibility
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.background_strictly_suppresses_visibility
assert_pure_kernel PhysProof.Quantum.HOMDetectionResponse.setting_dependent_response_counterexample

#print axioms PhysProof.Quantum.HOMDetectionResponse.detected_polarization_visibility
#print axioms PhysProof.Quantum.HOMDetectionResponse.background_suppresses_visibility
#print axioms PhysProof.Quantum.HOMDetectionResponse.setting_dependent_response_counterexample
