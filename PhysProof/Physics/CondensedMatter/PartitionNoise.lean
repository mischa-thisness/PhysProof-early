import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Finite-window partition noise and charge inference

A normalized finite ensemble of Boolean transmission trials has mean count `N*p`.
Pairwise independent trial indicators have count variance `N*p*(1-p)`; independence
is supplied as the off-diagonal joint moment, not as the desired noise formula.
The transported charge is `q` times this count. Hence the finite-window quantities
`I = E[Q]/T` and `S = 2 Var(Q)/T` satisfy `S = 2*q*I*(1-p)`.

This is a conditional statistical model, not a derivation of fractional charge
from an electronic Hamiltonian. Here `p` is TRANSMISSION probability and `I` is
TRANSMITTED current. Identifying `S` with a one-sided low-frequency spectral density
requires a stationary time process, its long-time limit and detector calibration;
none is silently built into the finite-window definition. Thermal/Johnson noise,
amplifier noise, energy-dependent transmission and interactions are not modeled.

Source: de Picciotto et al., "Direct observation of a fractional charge",
Nature 389, 162–164 (1997), doi:10.1038/38241;
https://arxiv.org/pdf/cond-mat/9707289, p.2 Eq.(2) and following paragraphs.
The paper explicitly adopts its finite-temperature interpolation for weak FQH
backscattering and discusses gain/noise calibration and nonlinear transport.
The present theorem establishes only the ideal partition-statistics component.
-/

noncomputable section
open scoped BigOperators
namespace PhysProof.Physics.CondensedMatter.PartitionNoise

/-- A finite probability ensemble; zero-weight outcomes are allowed. -/
structure Ensemble (Ω : Type*) [Fintype Ω] where
  weight : Ω → ℝ
  nonneg : ∀ ω, 0 ≤ weight ω
  total : ∑ ω, weight ω = 1

namespace Ensemble
variable {Ω : Type*} [Fintype Ω] (μ : Ensemble Ω)

/-- Weighted expectation of a real observable. -/
def mean (f : Ω → ℝ) : ℝ := ∑ ω, μ.weight ω * f ω

@[simp] theorem mean_const (c : ℝ) : μ.mean (fun _ => c) = c := by
  simp [mean, ← Finset.sum_mul, μ.total]

theorem mean_add (f g : Ω → ℝ) :
    μ.mean (fun ω => f ω + g ω) = μ.mean f + μ.mean g := by
  simp [mean, mul_add, Finset.sum_add_distrib]

theorem mean_sub (f g : Ω → ℝ) :
    μ.mean (fun ω => f ω - g ω) = μ.mean f - μ.mean g := by
  simp [mean, mul_sub, Finset.sum_sub_distrib]

theorem mean_mul (c : ℝ) (f : Ω → ℝ) :
    μ.mean (fun ω => c * f ω) = c * μ.mean f := by
  simp [mean, ← Finset.mul_sum, mul_left_comm]

theorem mean_sum {ι : Type*} [Fintype ι] (f : ι → Ω → ℝ) :
    μ.mean (fun ω => ∑ i, f i ω) = ∑ i, μ.mean (f i) := by
  simp only [mean, Finset.mul_sum]
  exact Finset.sum_comm

/-- Central second moment, defined before any trial assumptions. -/
def variance (f : Ω → ℝ) : ℝ := μ.mean (fun ω => (f ω - μ.mean f)^2)

theorem variance_nonneg (f : Ω → ℝ) : 0 ≤ μ.variance f := by
  exact Finset.sum_nonneg (fun ω _ => mul_nonneg (μ.nonneg ω) (sq_nonneg _))

theorem variance_mul (q : ℝ) (f : Ω → ℝ) :
    μ.variance (fun ω => q * f ω) = q^2 * μ.variance f := by
  unfold variance
  rw [mean_mul]
  calc
    _ = μ.mean (fun ω => q^2 * (f ω - μ.mean f)^2) := by
      congr 1
      funext ω
      ring
    _ = _ := μ.mean_mul _ _
end Ensemble

/-- A transmitted trial contributes one unit; a reflected trial contributes zero. -/
def indicator (b : Bool) : ℝ := if b then 1 else 0

@[simp] theorem indicator_sq (b : Bool) : indicator b ^ 2 = indicator b := by
  cases b <;> norm_num [indicator]

/-- Finite, identically distributed transmission trials with pairwise factorized
joint moments. For Boolean variables the joint moment together with the marginals
specifies pairwise independence. Higher-order independence is unnecessary here. -/
structure Trials (Ω ι : Type*) [Fintype Ω] [Fintype ι] where
  law : Ensemble Ω
  transmitted : ι → Ω → Bool
  p : ℝ
  p_nonneg : 0 ≤ p
  p_le_one : p ≤ 1
  marginal : ∀ i, law.mean (fun ω => indicator (transmitted i ω)) = p
  pairwise : ∀ i j, i ≠ j →
    law.mean (fun ω => indicator (transmitted i ω) * indicator (transmitted j ω)) = p^2

namespace Trials
variable {Ω ι : Type*} [Fintype Ω] [Fintype ι] (M : Trials Ω ι)

/-- Number of transmitted trials in the observation window. -/
def count (ω : Ω) : ℝ := ∑ i, indicator (M.transmitted i ω)

theorem mean_count : M.law.mean M.count = Fintype.card ι * M.p := by
  change M.law.mean (fun ω => ∑ i, indicator (M.transmitted i ω)) = _
  rw [M.law.mean_sum]
  simp [M.marginal]

/-- Centered one-trial fluctuation. -/
def centered (i : ι) (ω : Ω) : ℝ := indicator (M.transmitted i ω) - M.p

theorem centered_moment [DecidableEq ι] (i j : ι) :
    M.law.mean (fun ω => M.centered i ω * M.centered j ω) =
      if i = j then M.p * (1-M.p) else 0 := by
  classical
  have hexpand : M.law.mean (fun ω => M.centered i ω * M.centered j ω) =
      M.law.mean (fun ω =>
        indicator (M.transmitted i ω) * indicator (M.transmitted j ω)) - M.p^2 := by
    have h : (fun ω => M.centered i ω * M.centered j ω) =
        (fun ω => indicator (M.transmitted i ω) * indicator (M.transmitted j ω) -
          M.p * indicator (M.transmitted i ω) - M.p * indicator (M.transmitted j ω) + M.p^2) := by
      funext ω
      simp only [centered]
      ring
    rw [h, M.law.mean_add, M.law.mean_sub, M.law.mean_sub,
      M.law.mean_mul, M.law.mean_mul, M.marginal, M.marginal, M.law.mean_const]
    ring
  rw [hexpand]
  split_ifs with hij
  · subst j
    simp_rw [← pow_two, indicator_sq]
    rw [M.marginal]
    ring
  · rw [M.pairwise i j hij]
    ring

/-- The binomial variance follows from summing the diagonal covariance terms.
No count-variance or current-noise formula is among the premises. -/
theorem variance_count :
    M.law.variance M.count = Fintype.card ι * M.p * (1-M.p) := by
  classical
  have hcenter (ω : Ω) : M.count ω - M.law.mean M.count = ∑ i, M.centered i ω := by
    rw [M.mean_count]
    simp [count, centered, Finset.sum_sub_distrib]
  unfold Ensemble.variance
  simp_rw [hcenter, pow_two, Finset.sum_mul, Finset.mul_sum]
  rw [M.law.mean_sum]
  simp_rw [M.law.mean_sum, M.centered_moment]
  simp [mul_assoc]

/-- Charge accumulated during the window, with fixed carrier charge `q`. -/
def charge (q : ℝ) (ω : Ω) : ℝ := q * M.count ω

/-- Average transmitted current over a window of duration `T`. -/
def current (q T : ℝ) : ℝ := M.law.mean (M.charge q) / T

/-- Finite-window noise statistic. Its identification with spectral density is
an additional physical bridge, not part of this definition or theorems below. -/
def windowNoise (q T : ℝ) : ℝ := 2 * M.law.variance (M.charge q) / T

theorem mean_charge (q : ℝ) :
    M.law.mean (M.charge q) = q * (Fintype.card ι * M.p) := by
  change M.law.mean (fun ω => q * M.count ω) = _
  rw [M.law.mean_mul, M.mean_count]

theorem variance_charge (q : ℝ) :
    M.law.variance (M.charge q) = q^2 * (Fintype.card ι * M.p * (1-M.p)) := by
  change M.law.variance (fun ω => q * M.count ω) = _
  rw [M.law.variance_mul, M.variance_count]

theorem partition_noise (q T : ℝ) :
    M.windowNoise q T = 2*q*M.current q T*(1-M.p) := by
  rw [windowNoise, current, M.variance_charge, M.mean_charge]
  ring
end Trials

/-- Charge estimate using a separately calibrated transmission probability. -/
def inferredCharge (S I p : ℝ) : ℝ := S / (2*I*(1-p))

namespace Trials
variable {Ω ι : Type*} [Fintype Ω] [Fintype ι] (M : Trials Ω ι)

theorem current_pos (hn : 0 < Fintype.card ι) {q T : ℝ}
    (hq : 0 < q) (hT : 0 < T) (hp : 0 < M.p) : 0 < M.current q T := by
  rw [current, M.mean_charge]
  exact div_pos (mul_pos hq (mul_pos (by exact_mod_cast hn) hp)) hT

/-- Exact recovery is conditional on the finite trial model and nondegenerate
current, duration and transmission. It is not a calibration theorem. -/
theorem inferred_charge_eq (hn : 0 < Fintype.card ι) {q T : ℝ}
    (hq : 0 < q) (hT : 0 < T) (hp : 0 < M.p) (hp1 : M.p < 1) :
    inferredCharge (M.windowNoise q T) (M.current q T) M.p = q := by
  rw [inferredCharge, M.partition_noise]
  have hI := ne_of_gt (M.current_pos hn hq hT hp)
  have hrest : 1-M.p ≠ 0 := ne_of_gt (sub_pos.mpr hp1)
  field_simp
end Trials

/-- Probability weight of a single Boolean transmission trial. -/
def bernoulliWeight (p : ℝ) (b : Bool) : ℝ := if b then p else 1-p

/-- Explicit single-trial distribution, including the two endpoint cases. -/
def bernoulli (p : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1) : Ensemble Bool where
  weight := bernoulliWeight p
  nonneg b := by cases b <;> simp [bernoulliWeight, hp, sub_nonneg.mpr hp1]
  total := by simp [bernoulliWeight]

/-- Product of two independent Bernoulli distributions. This gives actual
nondegenerate instances of all trial assumptions for every `0 < p < 1`. -/
def independentPair (p : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1) : Trials (Bool × Bool) Bool where
  law := {
    weight := fun ω => bernoulliWeight p ω.1 * bernoulliWeight p ω.2
    nonneg := fun ω => mul_nonneg ((bernoulli p hp hp1).nonneg ω.1)
      ((bernoulli p hp hp1).nonneg ω.2)
    total := by simp [Fintype.sum_prod_type, bernoulliWeight]; ring }
  transmitted := fun i ω => if i then ω.2 else ω.1
  p := p
  p_nonneg := hp
  p_le_one := hp1
  marginal := by
    intro i
    cases i <;> simp [Ensemble.mean, Fintype.sum_prod_type, bernoulliWeight, indicator] <;> ring
  pairwise := by
    intro i j hij
    cases i <;> cases j <;>
      simp_all [Ensemble.mean, Fintype.sum_prod_type, bernoulliWeight, indicator] <;> ring

/-- A full-charge independent control, in units where the elementary charge is one. -/
theorem independent_full_charge_control :
    let M := independentPair (1/2) (by norm_num) (by norm_num)
    M.current 1 1 = 1 ∧ M.windowNoise 1 1 = 1 ∧
      inferredCharge (M.windowNoise 1 1) (M.current 1 1) M.p = 1 := by
  dsimp
  have hcur : (independentPair (1/2) (by norm_num) (by norm_num)).current 1 1 = 1 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  rw [hcur, Trials.partition_noise, hcur]
  norm_num [independentPair, inferredCharge]

/-- Fractional-charge controls instantiate the same model with different carrier
charges; they do not derive these charges from filling factors. -/
theorem independent_fractional_controls :
    let M := independentPair (1/2) (by norm_num) (by norm_num)
    inferredCharge (M.windowNoise (1/3) 1) (M.current (1/3) 1) M.p = 1/3 ∧
    inferredCharge (M.windowNoise (1/4) 1) (M.current (1/4) 1) M.p = 1/4 := by
  dsimp
  constructor <;> apply Trials.inferred_charge_eq <;> norm_num [independentPair]

/-- Two perfectly correlated transmissions, on a single Bernoulli coin. This
observable is deliberately not packaged as `Trials`: its pair condition fails. -/
def correlatedCount (b : Bool) : ℝ := indicator b + indicator b

/-- The marginals alone do not imply the factorized off-diagonal moment. -/
theorem correlated_pair_fails :
    let μ := bernoulli (1/2) (by norm_num) (by norm_num)
    μ.mean indicator = 1/2 ∧
    μ.mean (fun b => indicator b * indicator b) ≠ (1/2 : ℝ)^2 := by
  norm_num [bernoulli, bernoulliWeight, Ensemble.mean, indicator]

/-- With the same two trials and marginal transmission 1/2, perfect correlation
makes the calibrated partition estimator report twice the true carrier charge.
The current remains positive and the charge variance is strictly positive. -/
theorem correlated_counterfeit :
    let μ := bernoulli (1/2) (by norm_num) (by norm_num)
    let Q := fun b => (1/3 : ℝ) * correlatedCount b
    μ.mean Q = 1/3 ∧ μ.variance Q = 1/9 ∧
    inferredCharge (2 * μ.variance Q / 1) (μ.mean Q / 1) (1/2) = 2/3 := by
  norm_num [bernoulli, bernoulliWeight, Ensemble.mean, Ensemble.variance,
    indicator, correlatedCount, inferredCharge]

/-- Even within the independent model, equal current and noise do not identify
charge without transmission calibration: q=1 and q=1/3 produce the same pair
(I,S)=(1,1/2) at different transmissions and incident trial rates. -/
theorem transmission_nonidentifiability :
    let A := independentPair (3/4) (by norm_num) (by norm_num)
    let B := independentPair (1/4) (by norm_num) (by norm_num)
    A.current 1 (3/2) = 1 ∧ B.current (1/3) (1/6) = 1 ∧
    A.windowNoise 1 (3/2) = 1/2 ∧ B.windowNoise (1/3) (1/6) = 1/2 := by
  dsimp
  simp only [Trials.partition_noise, Trials.current, Trials.mean_charge]
  norm_num [independentPair]

/-- The end points have zero partition variance, so the estimator's denominator
vanishes; they cannot identify a nonzero charge. Lean's totalized division
returning zero at these end points is not a physical charge measurement. -/
theorem endpoints_no_charge_inference :
    let A := independentPair 0 (by norm_num) (by norm_num)
    let B := independentPair 1 (by norm_num) (by norm_num)
    inferredCharge (A.windowNoise 1 1) (A.current 1 1) A.p = 0 ∧
    inferredCharge (B.windowNoise 1 1) (B.current 1 1) B.p = 0 := by
  dsimp
  simp only [Trials.partition_noise, Trials.current, Trials.mean_charge]
  norm_num [independentPair, inferredCharge]

#check independentPair
example : Nonempty (Trials (Bool × Bool) Bool) :=
  ⟨independentPair (1/2) (by norm_num) (by norm_num)⟩
assert_pure_kernel independentPair
assert_pure_kernel independent_full_charge_control
assert_pure_kernel independent_fractional_controls
assert_pure_kernel correlated_pair_fails
assert_pure_kernel correlated_counterfeit
assert_pure_kernel transmission_nonidentifiability
assert_pure_kernel endpoints_no_charge_inference

#check Trials.variance_count
#check Trials.partition_noise
#check Trials.inferred_charge_eq
assert_pure_kernel Trials.variance_count
assert_pure_kernel Trials.partition_noise
assert_pure_kernel Trials.inferred_charge_eq
end PhysProof.Physics.CondensedMatter.PartitionNoise
