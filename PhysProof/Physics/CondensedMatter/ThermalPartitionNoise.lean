/- @dashboard
id: thermal_partition_noise
label: Finite thermal and partition noise
phase: 3
difficulty: medium
blocks:
blockedBy:
witness_level: declared
desc: Constructs bidirectional transfer from independent occupation and transmission bits, deriving its signed mean and thermal-plus-partition variance. Finite independent channels are combined from an explicit product law.
relevance: Explains why zero current and full transmission do not imply zero thermal noise. Carrier charge and the connection to stationary spectral density remain physical inputs.
ref: Levitov, Lee and Lesovik (1996), section VI Eq. (49)
url: https://doi.org/10.1063/1.531672
-/

import PhysProof.Physics.CondensedMatter.PartitionNoise

/-!
# Finite bidirectional thermal transport

Three independent Boolean variables represent left/right occupations and a
transmission decision. The signed transfer is `B * (L - R)`, left-to-right
positive. Jointly occupied states transfer zero net charge. This is an
effective finite counting law, not a derivation from fermionic scattering.

Levitov, Lee and Lesovik, "Electron Counting Statistics and Coherent States of
Electric Current", J. Math. Phys. 37, 4845–4866 (1996), doi:10.1063/1.531672,
https://arxiv.org/html/cond-mat/9607137, section VI Eq. (49), gives these
single-energy counting factors (with opposite sign convention). Its discrete
product neglects switching effects; Eq. (51)'s continuum/long-time limit is a
separate step. We prove only a finite independent-channel probability model.

Occupation probabilities are parameters in [0,1], not a derived Fermi function.
There is no density-of-states factor, zero-point noise, continuum integral, coth
formula, interacting FQHE claim, or calibration of temperature/transmission/gain.
Charge is an input, including when chosen fractional. `2 Var(Q)/duration` is a
finite-window statistic; spectral-density identification needs an additional
stationary time-process and detector model.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped BigOperators
namespace PhysProof.Physics.CondensedMatter.ThermalPartitionNoise
open PartitionNoise

/-- Parameters for one finite opportunity to exchange a carrier. -/
structure Channel where
  left : ℝ
  right : ℝ
  transmission : ℝ
  left_nonneg : 0 ≤ left
  left_le_one : left ≤ 1
  right_nonneg : 0 ≤ right
  right_le_one : right ≤ 1
  transmission_nonneg : 0 ≤ transmission
  transmission_le_one : transmission ≤ 1

/-- Left occupation, right occupation, and transmission decision. -/
abbrev Microstate := Bool × Bool × Bool

/-- Explicit normalized product law; microscopic independence is constructed. -/
def Channel.law (c : Channel) : Ensemble Microstate where
  weight ω := bernoulliWeight c.left ω.1 * bernoulliWeight c.right ω.2.1 *
    bernoulliWeight c.transmission ω.2.2
  nonneg ω := mul_nonneg
    (mul_nonneg ((bernoulli c.left c.left_nonneg c.left_le_one).nonneg ω.1)
      ((bernoulli c.right c.right_nonneg c.right_le_one).nonneg ω.2.1))
    ((bernoulli c.transmission c.transmission_nonneg c.transmission_le_one).nonneg ω.2.2)
  total := by simp [Fintype.sum_prod_type, bernoulliWeight]; ring

/-- Net transfer in carrier units; both occupied or both empty give zero. -/
def transfer (ω : Microstate) : ℝ :=
  indicator ω.2.2 * (indicator ω.1 - indicator ω.2.1)

/-- Probability of each real-valued transfer outcome, defined by its fiber. -/
def Channel.probability (c : Channel) (k : ℝ) : ℝ :=
  ∑ ω, if transfer ω = k then c.law.weight ω else 0

theorem transfer_support (ω : Microstate) :
    transfer ω = -1 ∨ transfer ω = 0 ∨ transfer ω = 1 := by
  rcases ω with ⟨l, r, b⟩
  cases l <;> cases r <;> cases b <;> norm_num [transfer, indicator]

theorem Channel.probability_nonneg (c : Channel) (k : ℝ) : 0 ≤ c.probability k := by
  exact Finset.sum_nonneg (fun ω _ => by split_ifs <;> first | exact c.law.nonneg ω | positivity)

/-- The three signed probabilities are derived by summing microscopic fibers. -/
theorem Channel.transfer_probabilities (c : Channel) :
    c.probability 1 = c.transmission * c.left * (1 - c.right) ∧
    c.probability (-1) = c.transmission * c.right * (1 - c.left) ∧
    c.probability 0 = 1 - c.transmission *
      (c.left * (1 - c.right) + c.right * (1 - c.left)) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [probability, law, transfer, indicator, Fintype.sum_prod_type, bernoulliWeight] <;> ring

theorem Channel.probabilities_normalized (c : Channel) :
    c.probability (-1) + c.probability 0 + c.probability 1 = 1 := by
  rw [c.transfer_probabilities.1, c.transfer_probabilities.2.1,
    c.transfer_probabilities.2.2]
  ring

theorem Channel.mean_transfer (c : Channel) :
    c.law.mean transfer = c.transmission * (c.left - c.right) := by
  simp [Ensemble.mean, law, transfer, indicator, Fintype.sum_prod_type, bernoulliWeight]
  ring

theorem Channel.second_moment (c : Channel) :
    c.law.mean (fun ω => transfer ω ^ 2) =
      c.transmission * (c.left * (1 - c.right) + c.right * (1 - c.left)) := by
  simp [Ensemble.mean, law, transfer, indicator, Fintype.sum_prod_type, bernoulliWeight]
  ring

/-- Central variance decomposes into thermal and partition fluctuations. -/
theorem Channel.variance_transfer (c : Channel) :
    c.law.variance transfer =
      c.transmission * (c.left * (1 - c.left) + c.right * (1 - c.right)) +
      c.transmission * (1 - c.transmission) * (c.left - c.right)^2 := by
  simp [Ensemble.variance, Ensemble.mean, law, transfer, indicator,
    Fintype.sum_prod_type, bernoulliWeight]
  ring

/-- Product measure on finitely many finite ensembles, including zero weights. -/
def independentProduct {ι Ω : Type*} [Fintype ι] [DecidableEq ι] [Fintype Ω]
    (μ : ι → Ensemble Ω) : Ensemble (ι → Ω) where
  weight ω := ∏ i, (μ i).weight (ω i)
  nonneg ω := Finset.prod_nonneg (fun i _ => (μ i).nonneg (ω i))
  total := by
    classical
    rw [← Fintype.prod_sum]
    simp only [Ensemble.total, Finset.prod_const_one]

theorem product_mean_product {ι Ω : Type*} [Fintype ι] [DecidableEq ι] [Fintype Ω]
    (μ : ι → Ensemble Ω) (f : ι → Ω → ℝ) :
    (independentProduct μ).mean (fun ω => ∏ i, f i (ω i)) =
      ∏ i, (μ i).mean (f i) := by
  classical
  simp only [Ensemble.mean, independentProduct, ← Finset.prod_mul_distrib]
  exact (Fintype.prod_sum (fun i (ω : Ω) => (μ i).weight ω * f i ω)).symm

theorem product_mean_coordinate {ι Ω : Type*} [Fintype ι] [DecidableEq ι] [Fintype Ω]
    (μ : ι → Ensemble Ω) (i : ι) (f : Ω → ℝ) :
    (independentProduct μ).mean (fun ω => f (ω i)) = (μ i).mean f := by
  classical
  have h := product_mean_product μ (fun j ω => if j = i then f ω else 1)
  have hm (j : ι) : (μ j).mean (fun ω => if j = i then f ω else 1) =
      if j = i then (μ i).mean f else 1 := by
    by_cases hj : j = i
    · subst j; simp
    · simp [hj]
  simp_rw [hm, Fintype.prod_ite_eq'] at h
  exact h

theorem product_mean_pair {ι Ω : Type*} [Fintype ι] [DecidableEq ι] [Fintype Ω]
    (μ : ι → Ensemble Ω) (i j : ι) (hij : i ≠ j) (f g : Ω → ℝ) :
    (independentProduct μ).mean (fun ω => f (ω i) * g (ω j)) =
      (μ i).mean f * (μ j).mean g := by
  classical
  have h := product_mean_product μ
    (fun k ω => (if k = i then f ω else 1) * (if k = j then g ω else 1))
  have hmean (k : ι) :
      (μ k).mean (fun ω => (if k = i then f ω else 1) * (if k = j then g ω else 1)) =
      (if k = i then (μ i).mean f else 1) * (if k = j then (μ j).mean g else 1) := by
    by_cases hi : k = i
    · subst k; simp [hij]
    · by_cases hj : k = j
      · subst k; simp [Ne.symm hij]
      · simp [hi, hj]
  simp_rw [hmean, Finset.prod_mul_distrib, Fintype.prod_ite_eq'] at h
  exact h

/-- Finite independent sums add variances; independence follows from the
constructed product distribution and is not an assumed noise identity. -/
theorem product_variance_sum {ι Ω : Type*} [Fintype ι] [DecidableEq ι] [Fintype Ω]
    (μ : ι → Ensemble Ω) (f : ι → Ω → ℝ) :
    (independentProduct μ).variance (fun ω => ∑ i, f i (ω i)) =
      ∑ i, (μ i).variance (f i) := by
  classical
  let g : ι → Ω → ℝ := fun i ω => f i ω - (μ i).mean (f i)
  have hmean (i : ι) : (μ i).mean (g i) = 0 := by
    dsimp [g]
    rw [Ensemble.mean_sub, Ensemble.mean_const]
    ring
  have hcenter (ω : ι → Ω) :
      (∑ i, f i (ω i)) - (independentProduct μ).mean (fun ω => ∑ i, f i (ω i)) =
      ∑ i, g i (ω i) := by
    rw [Ensemble.mean_sum]
    simp_rw [product_mean_coordinate]
    simp [g, Finset.sum_sub_distrib]
  have hcov (i j : ι) :
      (independentProduct μ).mean (fun ω => g i (ω i) * g j (ω j)) =
      if i = j then (μ i).variance (f i) else 0 := by
    split_ifs with hij
    · subst j
      simp_rw [← pow_two]
      exact product_mean_coordinate μ i (fun ω => (g i ω)^2)
    · rw [product_mean_pair μ i j hij, hmean, hmean, mul_zero]
  unfold Ensemble.variance
  simp_rw [hcenter, pow_two, Finset.sum_mul, Finset.mul_sum]
  rw [Ensemble.mean_sum]
  simp_rw [Ensemble.mean_sum, hcov]
  simp [Ensemble.variance, pow_two]

/-- Independent finite energy/channel opportunities; no continuum weighting or
temporal arrival rate is silently assigned. -/
def channelsLaw {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) : Ensemble (ι → Microstate) :=
  independentProduct (fun i => (c i).law)

def totalTransfer {ι : Type*} [Fintype ι] [DecidableEq ι] (ω : ι → Microstate) : ℝ :=
  ∑ i, transfer (ω i)

theorem mean_total {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) :
    (channelsLaw c).mean totalTransfer = ∑ i, (c i).transmission * ((c i).left - (c i).right) := by
  change (independentProduct (fun i => (c i).law)).mean (fun ω => ∑ i, transfer (ω i)) = _
  rw [Ensemble.mean_sum]
  simp_rw [product_mean_coordinate, Channel.mean_transfer]

theorem variance_total {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) :
    (channelsLaw c).variance totalTransfer =
      ∑ i, ((c i).transmission * ((c i).left * (1 - (c i).left) +
        (c i).right * (1 - (c i).right)) +
        (c i).transmission * (1 - (c i).transmission) * ((c i).left - (c i).right)^2) := by
  change (independentProduct (fun i => (c i).law)).variance (fun ω => ∑ i, transfer (ω i)) = _
  rw [product_variance_sum]
  simp_rw [Channel.variance_transfer]

def current {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) (q duration : ℝ) : ℝ :=
  (channelsLaw c).mean (fun ω => q * totalTransfer ω) / duration

def windowNoise {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) (q duration : ℝ) : ℝ :=
  2 * (channelsLaw c).variance (fun ω => q * totalTransfer ω) / duration

theorem current_eq {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) (q duration : ℝ) :
    current c q duration = q * (∑ i, (c i).transmission * ((c i).left - (c i).right)) /
      duration := by rw [current, Ensemble.mean_mul, mean_total]

theorem windowNoise_eq {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → Channel) (q duration : ℝ) :
    windowNoise c q duration = 2 * q^2 *
      (∑ i, ((c i).transmission * ((c i).left * (1 - (c i).left) +
        (c i).right * (1 - (c i).right)) +
        (c i).transmission * (1 - (c i).transmission) * ((c i).left - (c i).right)^2)) /
      duration := by
  rw [windowNoise, Ensemble.variance_mul, variance_total]
  ring

/-- Equal half-filled reservoirs: current vanishes while thermal noise survives. -/
def equilibrium (t : ℝ) (ht : 0 ≤ t) (ht1 : t ≤ 1) : Channel :=
  ⟨1/2, 1/2, t, by norm_num, by norm_num, by norm_num, by norm_num, ht, ht1⟩

theorem equilibrium_control (t : ℝ) (ht : 0 ≤ t) (ht1 : t ≤ 1) :
    (equilibrium t ht ht1).law.mean transfer = 0 ∧
    (equilibrium t ht ht1).law.variance transfer = t / 2 := by
  rw [Channel.mean_transfer, Channel.variance_transfer]
  simp [equilibrium]
  ring

theorem full_transmission_thermal_control :
    (equilibrium 1 (by norm_num) (by norm_num)).law.mean transfer = 0 ∧
    (equilibrium 1 (by norm_num) (by norm_num)).law.variance transfer = 1/2 := by
  exact equilibrium_control 1 (by norm_num) (by norm_num)

/-- The zero-temperature directed occupation limit recovers Bernoulli partition noise. -/
def directed (t : ℝ) (ht : 0 ≤ t) (ht1 : t ≤ 1) : Channel :=
  ⟨1, 0, t, by norm_num, by norm_num, by norm_num, by norm_num, ht, ht1⟩

theorem directed_control (t : ℝ) (ht : 0 ≤ t) (ht1 : t ≤ 1) :
    (directed t ht ht1).law.mean transfer = t ∧
    (directed t ht ht1).law.variance transfer = t * (1-t) := by
  rw [Channel.mean_transfer, Channel.variance_transfer]
  simp [directed]

/-- With perfectly correlated occupations L=R, both marginals are one-half
but transfer is identically zero. Thus marginals do not imply thermal noise. -/
theorem correlated_occupations_control :
    let μ := bernoulli (1/2) (by norm_num) (by norm_num)
    μ.mean indicator = 1/2 ∧
    μ.mean (fun b => transfer (b, b, true)) = 0 ∧
    μ.variance (fun b => transfer (b, b, true)) = 0 ∧
    μ.mean (fun b => indicator b * indicator b) ≠ (1/2 : ℝ)^2 := by
  norm_num [Ensemble.mean, Ensemble.variance, bernoulli, bernoulliWeight, transfer, indicator]

/-- Two distinct independent channel types exercise the finite product model. -/
def mixedChannels (i : Bool) : Channel :=
  if i then directed (1/2) (by norm_num) (by norm_num)
  else equilibrium 1 (by norm_num) (by norm_num)

theorem mixed_channels_control :
    (channelsLaw mixedChannels).mean totalTransfer = 1/2 ∧
    (channelsLaw mixedChannels).variance totalTransfer = 3/4 := by
  rw [mean_total, variance_total]
  norm_num [mixedChannels, equilibrium, directed]

/-- Reusing the same channel outcome twice preserves both channel marginals but
doubles the variance relative to two independent copies. -/
theorem correlated_channels_control :
    let c := equilibrium 1 (by norm_num) (by norm_num)
    c.law.variance (fun ω => 2 * transfer ω) = 2 ∧
    (channelsLaw (fun _ : Bool => c)).variance totalTransfer = 1 := by
  dsimp only
  rw [Ensemble.variance_mul, full_transmission_thermal_control.2, variance_total]
  norm_num [equilibrium]

/-- Nondegenerate thermal toy: occupations 3/4 and 1/4, transmission 1/2.
It is an assumed occupation model, not a fit to any historical apparatus. -/
def biasedThermal : Channel :=
  ⟨3/4, 1/4, 1/2, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num⟩

def biasedThermalChannels : Unit → Channel := fun _ => biasedThermal

theorem biased_thermal_charge (q : ℝ) :
    current biasedThermalChannels q 1 = q / 4 ∧
    windowNoise biasedThermalChannels q 1 = q^2 / 2 := by
  rw [current_eq, windowNoise_eq]
  norm_num [biasedThermalChannels, biasedThermal]
  constructor <;> ring

/-- Applying a directed zero-temperature estimator to the independent thermal
toy reports twice the supplied carrier charge. Its denominator is nonzero. -/
theorem biased_thermal_estimator {q : ℝ} (hq : 0 < q) :
    PartitionNoise.inferredCharge (windowNoise biasedThermalChannels q 1)
      (current biasedThermalChannels q 1) (1/2) = 2*q := by
  rw [(biased_thermal_charge q).1, (biased_thermal_charge q).2]
  unfold PartitionNoise.inferredCharge
  field_simp
  ring

/-- Positive current and finite-window noise inhabit the estimator's domain. -/
theorem biased_thermal_positive {q : ℝ} (hq : 0 < q) :
    0 < current biasedThermalChannels q 1 ∧
    0 < windowNoise biasedThermalChannels q 1 := by
  rw [(biased_thermal_charge q).1, (biased_thermal_charge q).2]
  constructor <;> positivity

#check Channel.law
#check channelsLaw
example : Nonempty Channel := ⟨equilibrium (1/2) (by norm_num) (by norm_num)⟩
assert_pure_kernel Channel.transfer_probabilities
assert_pure_kernel Channel.probabilities_normalized
assert_pure_kernel Channel.mean_transfer
assert_pure_kernel Channel.variance_transfer
assert_pure_kernel product_mean_pair
assert_pure_kernel product_variance_sum
assert_pure_kernel mean_total
assert_pure_kernel variance_total
assert_pure_kernel windowNoise_eq
assert_pure_kernel equilibrium_control
assert_pure_kernel full_transmission_thermal_control
assert_pure_kernel directed_control
assert_pure_kernel correlated_occupations_control
assert_pure_kernel mixed_channels_control
assert_pure_kernel correlated_channels_control
assert_pure_kernel biased_thermal_charge
assert_pure_kernel biased_thermal_estimator
assert_pure_kernel biased_thermal_positive

end PhysProof.Physics.CondensedMatter.ThermalPartitionNoise
