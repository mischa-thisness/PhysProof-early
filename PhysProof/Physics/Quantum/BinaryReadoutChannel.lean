/- @dashboard
id: binary_readout_channel
label: Binary confusion and outcome-dependent loss as POVMs
domain: quantum_info
phase: 3
difficulty: medium
blocks: qd_readout_bridge
blockedBy: repeated_measurement_witness
desc: Constructs noisy measurement effects and derives uniform calibration and retained-outcome laws.
relevance: A stated detector-error tolerance needs an operational measurement model.
ref: Bourennane et al. (2004), witness Eq.1; readout extension derived here
url: https://arxiv.org/html/quant-ph/0309043
-/
/- PLAIN
A fixed readout can mistake no for yes or yes for no. We construct its quantum
measurement and bound the resulting probability error for every input state.
Discarding detections is different: unequal retention changes the proportions
in the retained sample, even if the original measurement was exact.
confidence: 100
breaks: Channel parameters are supplied, not measured; conditioning requires positive retention and does not establish fair sampling.
-/
import PhysProof.Physics.Quantum.RepeatedMeasurementWitness

/-!
All confusion and retention parameters are fixed independently of the input
state, so the effects define one POVM on every density operator. The total
retention probability depends on the state by the Born rule. The conditioned
distribution is not asserted to be an affine quantum measurement.
The formulas below are a derived model extension, not a calibration reported
by the cited experiment. Local implementation of a target projector is separate.
-/
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false
open scoped BigOperators RealInnerProductSpace
noncomputable section
namespace PhysProof.BinaryReadoutChannel

variable {d : Type*} [Fintype d] [DecidableEq d]

def yesProbability (Λ : POVM Bool d) (ρ : MState d) : ℝ := (Λ.measure ρ true : ℝ)

theorem yes_bounds (Λ : POVM Bool d) (ρ : MState d) :
    0 ≤ yesProbability Λ ρ ∧ yesProbability Λ ρ ≤ 1 :=
  ⟨Prob.zero_le_coe, Prob.coe_le_one⟩

theorem no_probability (Λ : POVM Bool d) (ρ : MState d) :
    (Λ.measure ρ false : ℝ) = 1 - yesProbability Λ ρ := by
  have h := (Λ.measure ρ).normalized
  simp only [Fintype.sum_bool] at h
  unfold yesProbability
  linarith

/-- Alpha is no-to-yes error; beta is yes-to-no error, fixed for every state. -/
structure Confusion where
  alpha : ℝ
  beta : ℝ
  alpha_nonneg : 0 ≤ alpha
  alpha_le_one : alpha ≤ 1
  beta_nonneg : 0 ≤ beta
  beta_le_one : beta ≤ 1

/-- A normalized classical conditional reporting law for each ideal outcome. -/
def reportGiven (r : Confusion) (ideal : Bool) : ProbDistribution Bool :=
  ProbDistribution.mk'
    (fun report => if ideal then (if report then 1-r.beta else r.beta)
      else (if report then r.alpha else 1-r.alpha))
    (by
      intro report
      cases ideal <;> cases report <;> simp only [Bool.false_eq_true, ↓reduceIte]
      · exact sub_nonneg.mpr r.alpha_le_one
      · exact r.alpha_nonneg
      · exact r.beta_nonneg
      · exact sub_nonneg.mpr r.beta_le_one)
    (by cases ideal <;> simp)

def confused (Λ : POVM Bool d) (r : Confusion) : POVM Bool d where
  mats b := if b then (1-r.beta) • Λ.mats true + r.alpha • Λ.mats false
    else r.beta • Λ.mats true + (1-r.alpha) • Λ.mats false
  nonneg b := by
    cases b
    · exact add_nonneg (smul_nonneg r.beta_nonneg (Λ.nonneg true))
        (smul_nonneg (sub_nonneg.mpr r.alpha_le_one) (Λ.nonneg false))
    · exact add_nonneg (smul_nonneg (sub_nonneg.mpr r.beta_le_one) (Λ.nonneg true))
        (smul_nonneg r.alpha_nonneg (Λ.nonneg false))
  normalized := by
    simp only [Fintype.sum_bool, Bool.false_eq_true, ↓reduceIte]
    calc
      _ = Λ.mats true + Λ.mats false := by module
      _ = 1 := by simpa only [Fintype.sum_bool] using Λ.normalized

/-- Actual Born probability after the classical confusion channel. -/
theorem confused_probability (Λ : POVM Bool d) (ρ : MState d) (r : Confusion) :
    yesProbability (confused Λ r) ρ =
      (1-r.beta)*yesProbability Λ ρ + r.alpha*(1-yesProbability Λ ρ) := by
  change ⟪(1-r.beta) • Λ.mats true + r.alpha • Λ.mats false, ρ.M⟫ = _
  rw [HermitianMat.inner_add_left, HermitianMat.inner_smul_left,
    HermitianMat.inner_smul_left]
  change (1-r.beta)*yesProbability Λ ρ + r.alpha*(Λ.measure ρ false : ℝ) = _
  rw [no_probability]

theorem confused_affine (Λ : POVM Bool d) (ρ : MState d) (r : Confusion) :
    yesProbability (confused Λ r) ρ = r.alpha+(1-r.alpha-r.beta)*yesProbability Λ ρ := by
  rw [confused_probability]
  ring

/-- The quantum output is the classical reporting channel applied to the Born law. -/
theorem classical_postprocessing (Λ : POVM Bool d) (ρ : MState d) (r : Confusion) :
    yesProbability (confused Λ r) ρ =
      ∑ b : Bool, (Λ.measure ρ b : ℝ) * (reportGiven r b true : ℝ) := by
  rw [Fintype.sum_bool]
  change yesProbability (confused Λ r) ρ =
    yesProbability Λ ρ * (1-r.beta) + (Λ.measure ρ false : ℝ)*r.alpha
  rw [confused_probability, no_probability]
  ring

/-- The calibration envelope is uniform in the input density. -/
theorem calibration_bound (Λ : POVM Bool d) (ρ : MState d) (r : Confusion) :
    |yesProbability (confused Λ r) ρ - yesProbability Λ ρ| ≤ max r.alpha r.beta := by
  rw [confused_probability]
  obtain ⟨hp,hp1⟩ := yes_bounds Λ ρ
  have hα := mul_nonneg r.alpha_nonneg (sub_nonneg.mpr hp1)
  have hβ := mul_nonneg r.beta_nonneg hp
  have hα1 := mul_le_mul_of_nonneg_left (sub_le_self (1 : ℝ) hp) r.alpha_nonneg
  have hβ1 := mul_le_mul_of_nonneg_left hp1 r.beta_nonneg
  apply abs_le.mpr
  constructor <;> nlinarith [le_max_left r.alpha r.beta, le_max_right r.alpha r.beta]

theorem calibrated_to_delta (Λ : POVM Bool d) (ρ : MState d) (r : Confusion)
    (delta : ℝ) (hα : r.alpha ≤ delta) (hβ : r.beta ≤ delta) :
    |yesProbability (confused Λ r) ρ - yesProbability Λ ρ| ≤ delta :=
  (calibration_bound Λ ρ r).trans (max_le hα hβ)

/-- With nonnegative slope the null ceiling has a sharper affine transfer. -/
theorem monotone_ceiling (Λ : POVM Bool d) (ρ : MState d) (r : Confusion)
    (c : ℝ) (hs : r.alpha + r.beta ≤ 1) (hc : yesProbability Λ ρ ≤ c) :
    yesProbability (confused Λ r) ρ ≤ r.alpha+(1-r.alpha-r.beta)*c := by
  rw [confused_affine]
  have h := mul_le_mul_of_nonneg_left hc (show 0 ≤ 1-r.alpha-r.beta by linarith)
  linarith

theorem error_at_zero (Λ : POVM Bool d) (ρ : MState d) (r : Confusion)
    (hp : yesProbability Λ ρ = 0) :
    yesProbability (confused Λ r) ρ - yesProbability Λ ρ = r.alpha := by
  rw [confused_probability, hp]
  ring

theorem error_at_one (Λ : POVM Bool d) (ρ : MState d) (r : Confusion)
    (hp : yesProbability Λ ρ = 1) :
    yesProbability (confused Λ r) ρ - yesProbability Λ ρ = -r.beta := by
  rw [confused_probability, hp]
  ring

structure Retention where
  yes : ℝ
  no : ℝ
  yes_nonneg : 0 ≤ yes
  yes_le_one : yes ≤ 1
  no_nonneg : 0 ≤ no
  no_le_one : no ≤ 1

/-- `none` is discarded; `some b` is a retained report b. -/
def lossy (Λ : POVM Bool d) (r : Retention) : POVM (Option Bool) d where
  mats b := match b with
    | none => (1-r.yes) • Λ.mats true + (1-r.no) • Λ.mats false
    | some true => r.yes • Λ.mats true
    | some false => r.no • Λ.mats false
  nonneg b := by
    cases b with
    | none =>
      exact add_nonneg
        (smul_nonneg (sub_nonneg.mpr r.yes_le_one) (Λ.nonneg true))
        (smul_nonneg (sub_nonneg.mpr r.no_le_one) (Λ.nonneg false))
    | some b =>
      cases b
      · exact smul_nonneg r.no_nonneg (Λ.nonneg false)
      · exact smul_nonneg r.yes_nonneg (Λ.nonneg true)
  normalized := by
    simp only [Fintype.sum_option, Fintype.sum_bool]
    calc
      _ = Λ.mats true + Λ.mats false := by module
      _ = 1 := by simpa only [Fintype.sum_bool] using Λ.normalized

theorem loss_yes (Λ : POVM Bool d) (ρ : MState d) (r : Retention) :
    ((lossy Λ r).measure ρ (some true) : ℝ) = r.yes*yesProbability Λ ρ := by
  change ⟪r.yes • Λ.mats true, ρ.M⟫ = _
  rw [HermitianMat.inner_smul_left]
  rfl

theorem loss_no (Λ : POVM Bool d) (ρ : MState d) (r : Retention) :
    ((lossy Λ r).measure ρ (some false) : ℝ) = r.no*(1-yesProbability Λ ρ) := by
  change ⟪r.no • Λ.mats false, ρ.M⟫ = _
  rw [HermitianMat.inner_smul_left]
  change r.no*(Λ.measure ρ false : ℝ) = _
  rw [no_probability]

theorem loss_discard (Λ : POVM Bool d) (ρ : MState d) (r : Retention) :
    ((lossy Λ r).measure ρ none : ℝ) =
      (1-r.yes)*yesProbability Λ ρ + (1-r.no)*(1-yesProbability Λ ρ) := by
  change ⟪(1-r.yes) • Λ.mats true + (1-r.no) • Λ.mats false, ρ.M⟫ = _
  rw [HermitianMat.inner_add_left, HermitianMat.inner_smul_left,
    HermitianMat.inner_smul_left]
  change (1-r.yes)*yesProbability Λ ρ + (1-r.no)*(Λ.measure ρ false : ℝ) = _
  rw [no_probability]

def retention (Λ : POVM Bool d) (ρ : MState d) (r : Retention) : ℝ :=
  ((lossy Λ r).measure ρ (some true) : ℝ) + ((lossy Λ r).measure ρ (some false) : ℝ)

theorem retention_eq (Λ : POVM Bool d) (ρ : MState d) (r : Retention) :
    retention Λ ρ r = r.yes*yesProbability Λ ρ + r.no*(1-yesProbability Λ ρ) := by
  rw [retention, loss_yes, loss_no]

/-- The retained distribution is defined only with a positive Born denominator. -/
def retained (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hD : 0 < retention Λ ρ r) : ProbDistribution Bool :=
  ProbDistribution.mk'
    (fun b => ((lossy Λ r).measure ρ (some b) : ℝ) / retention Λ ρ r)
    (fun _ => div_nonneg Prob.zero_le_coe hD.le)
    (by rw [Fintype.sum_bool, ← add_div]; exact div_self (ne_of_gt hD))

theorem retained_yes (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hD : 0 < retention Λ ρ r) :
    (retained Λ ρ r hD true : ℝ) = r.yes*yesProbability Λ ρ / retention Λ ρ r := by
  change ((lossy Λ r).measure ρ (some true) : ℝ) / retention Λ ρ r = _
  rw [loss_yes]

theorem retained_bias (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hD : 0 < retention Λ ρ r) :
    (retained Λ ρ r hD true : ℝ) - yesProbability Λ ρ =
      yesProbability Λ ρ*(1-yesProbability Λ ρ)*(r.yes-r.no)/retention Λ ρ r := by
  rw [retained_yes]
  have he := retention_eq Λ ρ r
  field_simp [ne_of_gt hD]
  rw [he]
  ring

/-- Equal fixed retention rates remove the selection bias whenever retention is positive. -/
theorem equal_retention (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hD : 0 < retention Λ ρ r) (he : r.yes = r.no) :
    (retained Λ ρ r hD true : ℝ) = yesProbability Λ ρ := by
  have h := retained_bias Λ ρ r hD
  rw [he, sub_self, mul_zero, zero_div] at h
  linarith

/-- No positive-denominator conditional law can be supplied when all detections are lost. -/
theorem zero_retention (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hy : r.yes = 0) (hn : r.no = 0) : retention Λ ρ r = 0 := by
  rw [retention_eq, hy, hn]
  ring

#check confused_probability
#check retained_bias
assert_pure_kernel reportGiven
assert_pure_kernel confused
assert_pure_kernel lossy
assert_pure_kernel retained
assert_pure_kernel confused_probability
assert_pure_kernel confused_affine
assert_pure_kernel classical_postprocessing
assert_pure_kernel calibration_bound
assert_pure_kernel calibrated_to_delta
assert_pure_kernel monotone_ceiling
assert_pure_kernel error_at_zero
assert_pure_kernel error_at_one
assert_pure_kernel loss_yes
assert_pure_kernel loss_no
assert_pure_kernel loss_discard
assert_pure_kernel retention_eq
assert_pure_kernel retained_yes
assert_pure_kernel retained_bias
assert_pure_kernel equal_retention
assert_pure_kernel zero_retention
end PhysProof.BinaryReadoutChannel
