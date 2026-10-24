/- @dashboard
id: photon_counting_background
label: Independent photon background dilution
domain: quantum_info
phase: 10
difficulty: medium
blocks: antibunching_background_bridge
blockedBy: semiclassical_photon_counting
desc: Derives independent Poisson background dilution from normalized product count probabilities.
relevance: Keeps independent calibration and detector assumptions explicit in background correction.
ref: Beveratos et al. (2001), background correction before equation 1
url: https://arxiv.org/abs/quant-ph/0104028
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
An independent Poisson background pulls a photon-count correlation toward one.
The amount depends on the square of the signal's share of the mean counts.
This module derives that rule from the probabilities of the two counts and
shows why correlated background can break it even with Poisson marginals.
confidence: 92
breaks: Counts add in one fixed gate without saturation or dead time. Signal
and background must be independent; background calibration is separate work.
-/

import PhysProof.Physics.Quantum.SemiclassicalPhotonCounting
import Mathlib.Analysis.Normed.Ring.InfiniteSum

/-!
# Independent background and factorial count moments

`CountLaw` is a normalized nonnegative distribution on natural counts with
finite first and factorial second moments. Independence is modeled by the
explicit product weight on pairs of counts. The observed count is their sum;
the sum's moments are derived rather than supplied as premises.

The signal may be nonclassical. Only the background is assumed Poisson.
The normalized statistic is a fixed-gate factorial count ratio. Identifying it
with a laboratory zero-delay HBT estimator requires timing, response, and
coincidence calibration; this module does not derive that bridge. Additive
counts exclude detector saturation, dead time and coherent field interference.

Beveratos et al., DOI 10.1103/PhysRevA.64.061802, describe the corresponding
background correction before equation (1) and measure the signal/background
ratio independently. Their time-dependent coincidence estimator is not the
fixed-gate observable formalized here. No measured value is introduced.
-/

namespace PhysProof.Quantum.PhotonCountingBackground

noncomputable section
open scoped BigOperators
open SemiclassicalPhotonCounting
set_option autoImplicit false
set_option linter.style.longLine false

def factorialCount (n : ℕ) : ℝ := (n : ℝ) * ((n : ℝ) - 1)

theorem factorialCount_nonneg (n : ℕ) : 0 ≤ factorialCount n := by
  cases n with
  | zero => simp [factorialCount]
  | succ n => simp only [factorialCount, Nat.cast_succ, add_sub_cancel_right]; positivity

/-- A count law with finite moments, without any supplied correlation identity. -/
structure CountLaw where
  weight : ℕ → ℝ
  nonneg : ∀ n, 0 ≤ weight n
  normalized : HasSum weight 1
  first_summable : Summable (fun n : ℕ => (n : ℝ) * weight n)
  second_summable : Summable (fun n : ℕ => factorialCount n * weight n)

def CountLaw.mean (p : CountLaw) : ℝ := ∑' n : ℕ, (n : ℝ) * p.weight n
def CountLaw.second (p : CountLaw) : ℝ := ∑' n : ℕ, factorialCount n * p.weight n
def CountLaw.g2 (p : CountLaw) : ℝ := p.second / p.mean ^ 2

theorem CountLaw.mean_nonneg (p : CountLaw) : 0 ≤ p.mean :=
  tsum_nonneg fun n => mul_nonneg (Nat.cast_nonneg n) (p.nonneg n)

theorem CountLaw.second_nonneg (p : CountLaw) : 0 ≤ p.second :=
  tsum_nonneg fun n => mul_nonneg (factorialCount_nonneg n) (p.nonneg n)

theorem CountLaw.g2_nonneg (p : CountLaw) : 0 ≤ p.g2 :=
  div_nonneg p.second_nonneg (sq_nonneg _)

/-- Product weights encode independence, not merely Poisson marginals. -/
def jointWeight (s b : CountLaw) (nm : ℕ × ℕ) : ℝ :=
  s.weight nm.1 * b.weight nm.2

theorem jointWeight_nonneg (s b : CountLaw) (nm : ℕ × ℕ) :
    0 ≤ jointWeight s b nm := mul_nonneg (s.nonneg _) (b.nonneg _)

private theorem hasSum_product {f g : ℕ → ℝ} {a b : ℝ}
    (hf : HasSum f a) (hg : HasSum g b)
    (hfn : ∀ n, 0 ≤ f n) (hgn : ∀ n, 0 ≤ g n) :
    HasSum (fun nm : ℕ × ℕ => f nm.1 * g nm.2) (a * b) :=
  hf.mul hg (hf.summable.mul_of_nonneg hg.summable hfn hgn)

/-- The joint distribution over all count pairs is normalized. -/
theorem jointWeight_hasSum (s b : CountLaw) : HasSum (jointWeight s b) 1 := by
  convert hasSum_product s.normalized b.normalized s.nonneg b.nonneg using 1 <;>
    first | rfl | simp

/-- Mean of the actual summed count on the product probability space. -/
theorem independent_first_hasSum (s b : CountLaw) :
    HasSum (fun nm : ℕ × ℕ => ((nm.1 + nm.2 : ℕ) : ℝ) * jointWeight s b nm)
      (s.mean + b.mean) := by
  have h1 := hasSum_product s.first_summable.hasSum b.normalized
    (fun n => mul_nonneg (Nat.cast_nonneg n) (s.nonneg n)) b.nonneg
  have h2 := hasSum_product s.normalized b.first_summable.hasSum
    s.nonneg (fun n => mul_nonneg (Nat.cast_nonneg n) (b.nonneg n))
  convert h1.add h2 using 1
  · funext nm; simp only [jointWeight, Nat.cast_add]; ring
  · simp [CountLaw.mean]

/-- Factorial second moment of the summed count, including the cross term. -/
theorem independent_second_hasSum (s b : CountLaw) :
    HasSum (fun nm : ℕ × ℕ => factorialCount (nm.1 + nm.2) * jointWeight s b nm)
      (s.second + 2 * s.mean * b.mean + b.second) := by
  have h1 := hasSum_product s.second_summable.hasSum b.normalized
    (fun n => mul_nonneg (factorialCount_nonneg n) (s.nonneg n)) b.nonneg
  have h2 := (hasSum_product s.first_summable.hasSum b.first_summable.hasSum
    (fun n => mul_nonneg (Nat.cast_nonneg n) (s.nonneg n))
    (fun n => mul_nonneg (Nat.cast_nonneg n) (b.nonneg n))).mul_left 2
  have h3 := hasSum_product s.normalized b.second_summable.hasSum
    s.nonneg (fun n => mul_nonneg (factorialCount_nonneg n) (b.nonneg n))
  convert (h1.add h2).add h3 using 1
  · funext nm; simp only [jointWeight, factorialCount, Nat.cast_add]; ring
  · simp [CountLaw.mean, CountLaw.second]; ring

/-- Measured factorial ratio of the sum on the actual independent product law. -/
def observedG2 (s b : CountLaw) : ℝ :=
  (∑' nm : ℕ × ℕ, factorialCount (nm.1 + nm.2) * jointWeight s b nm) /
    (∑' nm : ℕ × ℕ, ((nm.1 + nm.2 : ℕ) : ℝ) * jointWeight s b nm) ^ 2

theorem observedG2_eq (s b : CountLaw) :
    observedG2 s b = (s.second + 2*s.mean*b.mean + b.second) / (s.mean+b.mean)^2 := by
  unfold observedG2
  rw [(independent_first_hasSum s b).tsum_eq, (independent_second_hasSum s b).tsum_eq]

theorem observedG2_nonneg (s b : CountLaw) : 0 ≤ observedG2 s b :=
  div_nonneg (tsum_nonneg fun nm => mul_nonneg (factorialCount_nonneg _)
    (jointWeight_nonneg s b nm)) (sq_nonneg _)

/-- Poisson background: normalization and moments come from the predecessor derivation. -/
def poisson (rate : ℝ) (hr : 0 ≤ rate) : CountLaw where
  weight := poissonWeight rate
  nonneg := poissonWeight_nonneg rate hr
  normalized := poissonWeight_hasSum rate
  first_summable := (poissonWeight_first_hasSum rate).summable
  second_summable := (poissonWeight_second_hasSum rate).summable

@[simp] theorem poisson_mean (rate : ℝ) (hr : 0 ≤ rate) : (poisson rate hr).mean = rate :=
  (poissonWeight_first_hasSum rate).tsum_eq

@[simp] theorem poisson_second (rate : ℝ) (hr : 0 ≤ rate) :
    (poisson rate hr).second = rate^2 := (poissonWeight_second_hasSum rate).tsum_eq

def signalFraction (s : CountLaw) (rate : ℝ) : ℝ := s.mean / (s.mean + rate)

/-- The measured mean in the denominator is genuinely positive on the stated domain. -/
theorem observed_mean_pos (s : CountLaw) (rate : ℝ) (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    0 < ∑' nm : ℕ × ℕ,
      ((nm.1 + nm.2 : ℕ) : ℝ) * jointWeight s (poisson rate hr) nm := by
  rw [(independent_first_hasSum s _).tsum_eq, poisson_mean]
  exact add_pos_of_pos_of_nonneg hs hr

theorem signalFraction_range (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    0 < signalFraction s rate ∧ signalFraction s rate ≤ 1 := by
  have ht : 0 < s.mean + rate := add_pos_of_pos_of_nonneg hs hr
  exact ⟨div_pos hs ht, (div_le_one ht).mpr (by linarith)⟩

/-- Background dilution is derived from the product law's actual count moments. -/
theorem poisson_background_dilution (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    observedG2 s (poisson rate hr) = 1 + (signalFraction s rate)^2 * (s.g2 - 1) := by
  rw [observedG2_eq, poisson_mean, poisson_second]
  unfold signalFraction CountLaw.g2
  have hm : s.mean ≠ 0 := ne_of_gt hs
  have ht : s.mean + rate ≠ 0 := ne_of_gt (add_pos_of_pos_of_nonneg hs hr)
  field_simp
  ring

/-- Inferring the signal requires the independently justified signal fraction. -/
theorem poisson_background_inversion (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    s.g2 = 1 + (observedG2 s (poisson rate hr) - 1) / (signalFraction s rate)^2 := by
  rw [poisson_background_dilution s rate hs hr]
  have hρ : signalFraction s rate ≠ 0 := ne_of_gt (signalFraction_range s rate hs hr).1
  field_simp
  ring

/-- Independent Poisson background cannot manufacture subunit count correlation. -/
theorem observed_lt_one_iff (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    observedG2 s (poisson rate hr) < 1 ↔ s.g2 < 1 := by
  rw [poisson_background_dilution s rate hs hr]
  have hp : 0 < (signalFraction s rate)^2 := sq_pos_of_pos (signalFraction_range s rate hs hr).1
  constructor <;> intro h <;> nlinarith

/-- A subunit signal is diluted toward one, with an explicit nonnegative floor. -/
theorem subunit_dilution_range (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) (hg : s.g2 ≤ 1) :
    1 - (signalFraction s rate)^2 ≤ observedG2 s (poisson rate hr) ∧
      s.g2 ≤ observedG2 s (poisson rate hr) ∧ observedG2 s (poisson rate hr) ≤ 1 := by
  rw [poisson_background_dilution s rate hs hr]
  obtain ⟨hp, hu⟩ := signalFraction_range s rate hs hr
  have hsq : (signalFraction s rate)^2 ≤ 1 := by nlinarith
  have hnn := s.g2_nonneg
  have hn := sq_nonneg (signalFraction s rate)
  refine ⟨?_, ?_, ?_⟩
  · nlinarith [mul_nonneg hn hnn]
  · nlinarith [mul_nonneg (sub_nonneg.mpr hsq) (sub_nonneg.mpr hg)]
  · nlinarith [mul_nonneg hn (sub_nonneg.mpr hg)]

/-- The predecessor's classical mixture is also a normalized count law here. -/
def ofPoissonMixture {n : ℕ} (m : PoissonMixture n) : CountLaw where
  weight := m.countWeight
  nonneg := m.countWeight_nonneg
  normalized := m.countWeight_hasSum
  first_summable := m.first_hasSum.summable
  second_summable := m.second_hasSum.summable

@[simp] theorem ofPoissonMixture_mean {n : ℕ} (m : PoissonMixture n) :
    (ofPoissonMixture m).mean = m.mean := m.first_hasSum.tsum_eq

theorem ofPoissonMixture_g2 {n : ℕ} (m : PoissonMixture n) :
    (ofPoissonMixture m).g2 = factorialG2 m.countWeight := rfl

/-- Adding independent Poisson counts preserves the classical mixture floor. -/
theorem classical_background_floor {n : ℕ} (m : PoissonMixture n) (rate : ℝ)
    (hm : 0 < m.mean) (hr : 0 ≤ rate) :
    1 ≤ observedG2 (ofPoissonMixture m) (poisson rate hr) := by
  have hs : 0 < (ofPoissonMixture m).mean := by simpa using hm
  rw [poisson_background_dilution _ rate hs hr, ofPoissonMixture_g2]
  have hg := m.one_le_factorialG2 hm
  nlinarith [mul_nonneg (sq_nonneg (signalFraction (ofPoissonMixture m) rate))
    (sub_nonneg.mpr hg)]

/-! ## Inhabited signal and domain controls -/

private theorem point_first (k : ℕ) :
    HasSum (fun n : ℕ => (n : ℝ) * (if n = k then 1 else 0)) (k : ℝ) := by
  convert hasSum_ite_eq k (k : ℝ) using 1
  funext n
  split_ifs with h <;> simp_all

private theorem point_second (k : ℕ) :
    HasSum (fun n : ℕ => factorialCount n * (if n = k then 1 else 0))
      (factorialCount k) := by
  convert hasSum_ite_eq k (factorialCount k) using 1
  funext n
  split_ifs with h <;> simp_all

/-- Deterministic photon number, including a one-photon Fock count law. -/
def point (k : ℕ) : CountLaw where
  weight := fun n => if n = k then 1 else 0
  nonneg := by intro n; split_ifs <;> norm_num
  normalized := hasSum_ite_eq k 1
  first_summable := (point_first k).summable
  second_summable := (point_second k).summable

@[simp] theorem point_mean (k : ℕ) : (point k).mean = (k : ℝ) :=
  (point_first k).tsum_eq

@[simp] theorem point_second_eq (k : ℕ) : (point k).second = factorialCount k :=
  (point_second k).tsum_eq

/-- A nonzero one-photon signal plus nonzero Poisson background exhibits dilution. -/
theorem one_photon_with_background :
    (point 1).mean = 1 ∧ (poisson 1 (by norm_num)).mean = 1 ∧
      (point 1).g2 = 0 ∧ signalFraction (point 1) 1 = 1/2 ∧
      observedG2 (point 1) (poisson 1 (by norm_num)) = 3/4 := by
  norm_num [CountLaw.g2, factorialCount, signalFraction, observedG2_eq]

/-- With zero signal, the positive Poisson background alone has correlation one. -/
theorem zero_signal_control :
    (point 0).mean = 0 ∧ signalFraction (point 0) 1 = 0 ∧
      observedG2 (point 0) (poisson 1 (by norm_num)) = 1 := by
  norm_num [signalFraction, observedG2_eq, factorialCount]

/-- Lean totalizes division at zero; the dark case is not a physical correlation. -/
theorem zero_denominator_control :
    (point 0).mean + (poisson 0 (by norm_num)).mean = 0 ∧
      observedG2 (point 0) (poisson 0 (by norm_num)) = 0 := by
  norm_num [observedG2_eq, factorialCount]

/-! ## A correlated-background failure despite Poisson marginals

On the normalized Poisson sample space, take both signal and background counts
to be the same count N. Each marginal is Poisson, but the observed sum is 2N.
The mixed moment is E[N²], not E[N]². This is a dependence counterexample, not
a proposed detector model for an actual experiment.
-/

def sameCountG2 (rate : ℝ) : ℝ :=
  (∑' n : ℕ, factorialCount (2*n) * poissonWeight rate n) /
    (∑' n : ℕ, ((2*n : ℕ) : ℝ) * poissonWeight rate n)^2

theorem sameCount_first_hasSum (rate : ℝ) :
    HasSum (fun n : ℕ => ((2*n : ℕ) : ℝ) * poissonWeight rate n) (2*rate) := by
  convert (poissonWeight_first_hasSum rate).mul_left 2 using 1
  funext n; push_cast; ring

theorem sameCount_second_hasSum (rate : ℝ) :
    HasSum (fun n : ℕ => factorialCount (2*n) * poissonWeight rate n)
      (4*rate^2 + 2*rate) := by
  convert ((poissonWeight_second_hasSum rate).mul_left 4).add
    ((poissonWeight_first_hasSum rate).mul_left 2) using 1
  funext n; simp only [factorialCount, Nat.cast_mul, Nat.cast_ofNat]; ring

/-- The correlated Poisson model is normalized, with positive means. Its actual
ratio is 3/2 whereas the independent product with the same marginals gives 1. -/
theorem correlated_poisson_counterexample :
    HasSum (poissonWeight 1) 1 ∧
      (poisson 1 (by norm_num)).mean = 1 ∧
      sameCountG2 1 = 3/2 ∧
      observedG2 (poisson 1 (by norm_num)) (poisson 1 (by norm_num)) = 1 := by
  refine ⟨poissonWeight_hasSum 1, poisson_mean _ _, ?_, ?_⟩
  · rw [sameCountG2, (sameCount_first_hasSum 1).tsum_eq,
      (sameCount_second_hasSum 1).tsum_eq]
    norm_num
  · norm_num [observedG2_eq]

/-- Explicit mixed-moment failure: E[SB]=2 while E[S]E[B]=1. -/
theorem correlated_mixed_moment :
    (∑' n : ℕ, (n : ℝ) * (n : ℝ) * poissonWeight 1 n) = 2 ∧
      (poisson 1 (by norm_num)).mean * (poisson 1 (by norm_num)).mean = 1 := by
  constructor
  · have h := (poissonWeight_second_hasSum 1).add (poissonWeight_first_hasSum 1)
    have he : HasSum (fun n : ℕ => (n : ℝ) * (n : ℝ) * poissonWeight 1 n) 2 := by
      convert h using 1
      · funext n; ring
      · norm_num
    exact he.tsum_eq
  · norm_num

example : 0 < (point 1).mean := by norm_num
example : ¬ 0 < (point 0).mean := by norm_num

#check jointWeight_hasSum
#check independent_second_hasSum
#check poisson_background_dilution
#check observed_lt_one_iff
#check one_photon_with_background
#check correlated_poisson_counterexample

end
end PhysProof.Quantum.PhotonCountingBackground

assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.jointWeight_hasSum
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.independent_first_hasSum
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.independent_second_hasSum
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.observed_mean_pos
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.poisson_background_dilution
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.poisson_background_inversion
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.observed_lt_one_iff
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.subunit_dilution_range
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.classical_background_floor
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.one_photon_with_background
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.zero_signal_control
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.zero_denominator_control
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.correlated_poisson_counterexample
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.correlated_mixed_moment
