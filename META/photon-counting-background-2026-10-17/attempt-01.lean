/- @dashboard
id: photon_counting_background
label: Independent photon background dilution
domain: quantum_info
phase: 10
difficulty: medium
blocks: antibunching_background_bridge
blockedBy: semiclassical_photon_counting
desc: Derives the dilution of factorial photon-count correlations by an independent Poisson background from a normalized product count law.
relevance: Separates a background correction from the independent calibration and detector assumptions needed to apply it to an experiment.
ref: Beveratos et al., Nonclassical radiation from diamond nanocrystals (2001), background correction before equation 1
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
  | succ n => simp only [factorialCount, Nat.cast_add, Nat.cast_one]; positivity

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
  simpa [jointWeight] using hasSum_product s.normalized b.normalized s.nonneg b.nonneg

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
  <;> ring

/-- Inferring the signal requires the independently justified signal fraction. -/
theorem poisson_background_inversion (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    s.g2 = 1 + (observedG2 s (poisson rate hr) - 1) / (signalFraction s rate)^2 := by
  rw [poisson_background_dilution s rate hs hr]
  have hρ : signalFraction s rate ≠ 0 := ne_of_gt (signalFraction_range s rate hs hr).1
  field_simp
  <;> ring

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

#check jointWeight_hasSum
#check independent_second_hasSum
#check poisson_background_dilution
#check observed_lt_one_iff

end
end PhysProof.Quantum.PhotonCountingBackground

assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.jointWeight_hasSum
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.independent_first_hasSum
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.independent_second_hasSum
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.poisson_background_dilution
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.poisson_background_inversion
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.observed_lt_one_iff
assert_pure_kernel PhysProof.Quantum.PhotonCountingBackground.subunit_dilution_range
