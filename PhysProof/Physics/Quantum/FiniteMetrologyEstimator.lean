/- @dashboard
id: finite_metrology_estimator
label: Finite-sample calibrated phase estimator and aliasing risk
domain: information_theory
phase: 10
difficulty: medium
blocks: metrology_estimator_bridge
blockedBy: metrology_detection_channel
desc: Derives exact finite-sample estimator bias and MSE from normalized trial probabilities, with aliasing and correlated-trial controls.
relevance: Local Fisher information alone does not determine global estimation error.
ref: Okamoto et al. (2008), equations 1-5
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
A calibrated straight-line estimate has a computable noise error and a separate
bias when the actual fringe bends away from that line. Repeated independent
trials reduce the noise, but cannot distinguish phases with identical outcomes.
confidence: 94
breaks: Calibration, independent trials and the effective event model are supplied; this is not a global optimality or apparatus-performance claim.
-/

import PhysProof.Physics.Quantum.MetrologyDetectionChannel

/-!
An actual function of the finite outcome sequence replaces error propagation
alone. The reference phase, reference probability and slope are fixed before
sampling. The reference probability/slope are calibrated inputs, not access to
the unknown true phase. The exact MSE separates finite-trial variance and bias.
Its inverse-information equality holds at the chosen regular reference point;
it does not prove a global Cramer-Rao bound or global unbiasedness.

The algebraic moment identities hold for real p. Their probabilistic use needs
0 <= p <= 1, giving nonnegative normalized weights. Positive trial count and a
nonzero slope are explicit wherever division has an estimation interpretation.
The correlated control uses a single Bernoulli bit copied into every trial.
-/

set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.FiniteMetrologyEstimator
open PhysProof.MetrologySensitivity PhysProof.MetrologyDetectionChannel
open scoped BigOperators

def linearEstimator (n : ℕ) (reference q0 slope0 : ℝ) (s : Sample n) : ℝ :=
  reference + (count n s - n*q0) / (n*slope0)

def meanSquareError (p : ℝ) (n : ℕ) (estimator : Sample n → ℝ) (truth : ℝ) : ℝ :=
  average p n (fun s => (estimator s - truth)^2)

theorem average_nonneg (p : ℝ) (n : ℕ) (f : Sample n → ℝ)
    (hp : 0 ≤ p) (hp1 : p ≤ 1) (hf : ∀ s, 0 ≤ f s) : 0 ≤ average p n f :=
  Finset.sum_nonneg (fun s _ => mul_nonneg (weight_nonneg p hp hp1 n s) (hf s))

theorem affine_count_mse (p a b truth : ℝ) (n : ℕ) :
    meanSquareError p n (fun s => a*count n s+b) truth =
      a^2*n*p*(1-p) + (a*n*p+b-truth)^2 := by
  unfold meanSquareError
  have h : (fun s : Sample n => (a*count n s+b-truth)^2) =
      (fun s => a^2*(count n s)^2 + (2*a*(b-truth))*count n s + (b-truth)^2) := by
    funext s
    ring
  rw [h, average_add, average_add, average_mul, average_mul, average_const,
    second_count, mean_count]
  ring

theorem mean_linear (p reference q0 slope0 : ℝ) (n : ℕ) (hn : 0 < n)
    (hs : slope0 ≠ 0) :
    average p n (linearEstimator n reference q0 slope0) = reference+(p-q0)/slope0 := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
  have h : linearEstimator n reference q0 slope0 =
      (fun s => (1/(n*slope0))*count n s + (reference-(n*q0)/(n*slope0))) := by
    funext s
    unfold linearEstimator
    ring
  rw [h, average_add, average_mul, average_const, mean_count]
  field_simp
  ring

/-- Exact finite-sample noise plus squared bias, without linearizing the true law. -/
theorem mse_linear (p reference q0 slope0 truth : ℝ) (n : ℕ) (hn : 0 < n)
    (hs : slope0 ≠ 0) :
    meanSquareError p n (linearEstimator n reference q0 slope0) truth =
      p*(1-p)/(n*slope0^2) + (reference+(p-q0)/slope0-truth)^2 := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
  have h : linearEstimator n reference q0 slope0 =
      (fun s => (1/(n*slope0))*count n s + (reference-(n*q0)/(n*slope0))) := by
    funext s
    unfold linearEstimator
    ring
  rw [h, affine_count_mse]
  field_simp
  ring

theorem mse_at_reference (reference q0 slope0 : ℝ) (n : ℕ) (hn : 0 < n)
    (hs : slope0 ≠ 0) :
    meanSquareError q0 n (linearEstimator n reference q0 slope0) reference =
      q0*(1-q0)/(n*slope0^2) := by
  rw [mse_linear _ _ _ _ _ n hn hs]
  ring

/-- Equality at one calibrated regular point, not global estimator optimality. -/
theorem reference_mse_information (reference q0 slope0 : ℝ) (n : ℕ) (hn : 0 < n)
    (hp : 0 < q0) (hp1 : q0 < 1) (hs : slope0 ≠ 0) :
    meanSquareError q0 n (linearEstimator n reference q0 slope0) reference =
      1/(n*information q0 slope0) := by
  rw [mse_at_reference _ _ _ n hn hs,
    information_eq _ _ (ne_of_gt hp) (by linarith)]
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
  have hp' : 1-q0 ≠ 0 := by linarith
  field_simp

theorem locally_calibrated (q : ℝ → ℝ) (reference slope0 : ℝ) (n : ℕ)
    (hn : 0 < n) (hs : slope0 ≠ 0) (hq : HasDerivAt q slope0 reference) :
    average (q reference) n (linearEstimator n reference (q reference) slope0) = reference ∧
    HasDerivAt (fun phi => average (q phi) n
      (linearEstimator n reference (q reference) slope0)) 1 reference := by
  constructor
  · rw [mean_linear _ _ _ _ n hn hs]
    simp
  · simp_rw [mean_linear _ _ _ _ n hn hs]
    simpa [hs] using ((hq.sub_const (q reference)).div_const slope0).const_add reference

/-- Same observed law at two parameter values imposes a finite-sample risk floor. -/
theorem alias_risk_identity (p a b : ℝ) (n : ℕ) (estimator : Sample n → ℝ) :
    meanSquareError p n estimator a + meanSquareError p n estimator b =
      2*meanSquareError p n estimator ((a+b)/2) + (a-b)^2/2 := by
  unfold meanSquareError
  rw [← average_add]
  have h : (fun s : Sample n => (estimator s-a)^2+(estimator s-b)^2) =
      (fun s => 2*(estimator s-(a+b)/2)^2 + (a-b)^2/2) := by funext s; ring
  rw [h, average_add, average_mul, average_const]

theorem alias_risk_lower_bound (p a b : ℝ) (n : ℕ) (estimator : Sample n → ℝ)
    (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    (a-b)^2/2 ≤ meanSquareError p n estimator a + meanSquareError p n estimator b := by
  rw [alias_risk_identity]
  have h := average_nonneg p n (fun s => (estimator s-(a+b)/2)^2) hp hp1
    (fun _ => sq_nonneg _)
  unfold meanSquareError
  linarith

theorem one_alias_risk_large (p a b : ℝ) (n : ℕ) (estimator : Sample n → ℝ)
    (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    (a-b)^2/4 ≤ meanSquareError p n estimator a ∨
      (a-b)^2/4 ≤ meanSquareError p n estimator b := by
  have h := alias_risk_lower_bound p a b n estimator hp hp1
  by_cases ha : (a-b)^2/4 ≤ meanSquareError p n estimator a
  · exact Or.inl ha
  · exact Or.inr (by linarith)

def constantSample : (n : ℕ) → Bool → Sample n
  | 0, _ => ()
  | n+1, b => (b, constantSample n b)

theorem count_constant (b : Bool) : ∀ n, count n (constantSample n b) = n*(if b then 1 else 0) := by
  intro n
  induction n with
  | zero => simp [count]
  | succ n ih =>
    simp only [count, constantSample, ih, Nat.cast_add, Nat.cast_one]
    cases b <;> norm_num <;> ring

def correlatedMSE (p : ℝ) (n : ℕ) (estimator : Sample n → ℝ) (truth : ℝ) : ℝ :=
  ∑ b : Bool, bitWeight p b * (estimator (constantSample n b)-truth)^2

/-- A single random bit repeated n times retains the one-trial error. -/
theorem correlated_mse_reference (p reference slope0 : ℝ) (n : ℕ)
    (hn : 0 < n) (hs : slope0 ≠ 0) :
    correlatedMSE p n (linearEstimator n reference p slope0) reference = p*(1-p)/slope0^2 := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
  simp [correlatedMSE, linearEstimator, count_constant, bitWeight]
  field_simp
  ring

theorem zero_slope_control (n : ℕ) (reference q0 : ℝ) :
    linearEstimator n reference q0 0 = fun _ => reference := by
  funext s
  simp [linearEstimator]

example : meanSquareError (1/2) 10 (linearEstimator 10 0 (1/2) 1) 0 = 1/40 := by
  rw [mse_at_reference _ _ _ 10 (by norm_num) (by norm_num)]
  norm_num

example : correlatedMSE (1/2) 10 (linearEstimator 10 0 (1/2) 1) 0 = 1/4 := by
  rw [correlated_mse_reference _ _ _ 10 (by norm_num) (by norm_num)]
  norm_num

#check mse_linear
#check one_alias_risk_large
assert_pure_kernel affine_count_mse
assert_pure_kernel mean_linear
assert_pure_kernel mse_linear
assert_pure_kernel mse_at_reference
assert_pure_kernel reference_mse_information
assert_pure_kernel locally_calibrated
assert_pure_kernel alias_risk_identity
assert_pure_kernel alias_risk_lower_bound
assert_pure_kernel one_alias_risk_large
assert_pure_kernel count_constant
assert_pure_kernel correlated_mse_reference
assert_pure_kernel zero_slope_control

end PhysProof.FiniteMetrologyEstimator
