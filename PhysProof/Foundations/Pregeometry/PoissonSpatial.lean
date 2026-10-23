/- @dashboard
id: finite_spatial_poisson_sampling
label: Finite Spatial Poisson Sampling
phase: 6
difficulty: medium
blocks:
blockedBy:
desc: Poisson many independent spatial samples give expected subregion count equal to intensity.
relevance: Constructs actual random positions; noncollision and Lorentz covariance remain open.
diffRationale: Uses product measures, measurable finite counts, domination, and Fubini.
ref: Mathlib Measure.infinitePi and ProbabilityTheory.poissonMeasure
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Probability/ProductMeasure.html
-/

import PhysProof.Linter
import PhysProof.Foundations.Pregeometry.PoissonCount
import Mathlib.Probability.Independence.InfinitePi
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.NormNum

/-!
# Finite spatial Poisson sampling

Sample a Poisson number `N` and, independently, a sequence of iid positions with
law `μ`. Retain the first `N` positions. For every measurable region `A`, its
count is integrable and has expectation `r * μ.real A`. Normalizing a nonzero
finite spatial volume gives the expectation `density * volume.real A`.

Counts retain multiplicity: this is an ordered finite sample, not yet a finite
set of distinct points. Almost-sure noncollision requires an atomless placement
law and a separate proof. This file does not prove the full Poisson subregion
distribution, independence of disjoint-region counts, an infinite-spacetime
process, or Lorentz covariance. Existing opaque sprinkling statements are
unchanged.
-/

/- PLAIN
First draw how many drops fall, then choose that many positions independently.
This file proves that a marked part of the space gets the expected share of
the drops. It checks that the count is an actual finite sum and has a finite
average. Repeated positions are still counted separately.
confidence: 95
breaks: A causal-set sprinkling needs distinct spacetime points, compatible
regions, and Lorentz covariance, which this finite sampling model does not prove.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory
open scoped NNReal ENNReal

namespace PhysProof.Pregeometry.PoissonSpatial

variable {X : Type*} [MeasurableSpace X]

/-- An iid sequence of positions with the given probability law. -/
noncomputable def placementLaw (μ : Measure X) [IsProbabilityMeasure μ] : Measure (ℕ → X) :=
  Measure.infinitePi (fun _ : ℕ => μ)

instance placementLaw_isProbabilityMeasure (μ : Measure X) [IsProbabilityMeasure μ] :
    IsProbabilityMeasure (placementLaw μ) :=
  inferInstanceAs (IsProbabilityMeasure (Measure.infinitePi (fun _ : ℕ => μ)))

/-- Joint law of the Poisson sample size and an independent sequence of positions. -/
noncomputable def spatialLaw (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ] :
    Measure (ℕ × (ℕ → X)) :=
  (poissonMeasure r).prod (placementLaw μ)

instance spatialLaw_isProbabilityMeasure (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ] :
    IsProbabilityMeasure (spatialLaw r μ) :=
  inferInstanceAs (IsProbabilityMeasure ((poissonMeasure r).prod (placementLaw μ)))

#check spatialLaw

/-- The spatial coordinates are mutually independent under the placement law. -/
theorem positions_independent (μ : Measure X) [IsProbabilityMeasure μ] :
    iIndepFun (fun (i : ℕ) (x : ℕ → X) => x i) (placementLaw μ) :=
  iIndepFun_infinitePi (fun _ : ℕ => (measurable_id : Measurable (id : X → X)))

/-- The sample size is independent of the whole sequence of positions. -/
theorem count_independent_positions (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ] :
    IndepFun (Prod.fst : ℕ × (ℕ → X) → ℕ) Prod.snd (spatialLaw r μ) :=
  indepFun_prod (X := id) (Y := id) measurable_id measurable_id

/-- The sample size has exactly the Poisson distribution. -/
theorem sample_size_law (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ] :
    Measure.map Prod.fst (spatialLaw r μ) = poissonMeasure r := by
  simp [spatialLaw, Measure.map_fst_prod]

/-- Count retained positions in a region, with multiplicity. -/
noncomputable def countIn (A : Set X) (ω : ℕ × (ℕ → X)) : ℝ :=
  ∑ i ∈ Finset.range ω.1, A.indicator (fun _ => (1 : ℝ)) (ω.2 i)

omit [MeasurableSpace X] in
/-- The real-valued observable is an actual natural-number count. -/
theorem countIn_eq_card (A : Set X) [DecidablePred (· ∈ A)] (ω : ℕ × (ℕ → X)) :
    countIn A ω = ((Finset.range ω.1).filter (fun i => ω.2 i ∈ A)).card := by
  classical
  simp [countIn, Set.indicator, Finset.sum_boole]

omit [MeasurableSpace X] in
/-- Every finite count is nonnegative. -/
theorem countIn_nonneg (A : Set X) (ω : ℕ × (ℕ → X)) : 0 ≤ countIn A ω := by
  classical
  rw [countIn_eq_card]
  positivity

omit [MeasurableSpace X] in
/-- A region cannot contain more retained positions than the sample size. -/
theorem countIn_le (A : Set X) (ω : ℕ × (ℕ → X)) : countIn A ω ≤ (ω.1 : ℝ) := by
  classical
  rw [countIn_eq_card]
  exact_mod_cast (Finset.card_filter_le (Finset.range ω.1) (fun i => ω.2 i ∈ A)).trans_eq
    (Finset.card_range ω.1)

omit [MeasurableSpace X] in
/-- The empty region has count zero. -/
theorem countIn_empty (ω : ℕ × (ℕ → X)) : countIn ∅ ω = 0 := by
  simp [countIn]

omit [MeasurableSpace X] in
/-- Counting the whole space recovers the sampled number of positions. -/
theorem countIn_univ (ω : ℕ × (ℕ → X)) : countIn Set.univ ω = (ω.1 : ℝ) := by
  simp [countIn]

/-- Counts of measurable regions are measurable, including the random cutoff. -/
theorem countIn_measurable (A : Set X) (hA : MeasurableSet A) : Measurable (countIn A) := by
  apply measurable_from_prod_countable_right
  intro n
  exact Finset.measurable_sum (Finset.range n) fun i _ =>
    (measurable_const.indicator hA).comp (measurable_pi_apply i)

/-- The sample-size bound proves integrability before Fubini is used. -/
theorem countIn_integrable (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) : Integrable (countIn A) (spatialLaw r μ) := by
  apply ((PoissonCount.integrable_count r).comp_fst (placementLaw μ)).mono_nonneg
    (countIn_measurable A hA).aestronglyMeasurable
  · exact Filter.Eventually.of_forall (countIn_nonneg A)
  · exact Filter.Eventually.of_forall (countIn_le A)

/-- Each position's regional indicator is integrable under the placement law. -/
theorem position_indicator_integrable (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) (i : ℕ) :
    Integrable (fun x : ℕ → X => A.indicator (fun _ => (1 : ℝ)) (x i)) (placementLaw μ) :=
  (measurePreserving_eval_infinitePi (fun _ : ℕ => μ) i).integrable_comp_of_integrable
    ((integrable_const (1 : ℝ)).indicator hA)

/-- Every sampled position has the prescribed spatial marginal. -/
theorem expected_position_indicator (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) (i : ℕ) :
    (∫ x : ℕ → X, A.indicator (fun _ => (1 : ℝ)) (x i) ∂placementLaw μ) = μ.real A := by
  rw [← integral_map_of_stronglyMeasurable (measurable_pi_apply i)
    (measurable_const.indicator hA).stronglyMeasurable]
  rw [placementLaw, Measure.infinitePi_map_eval]
  exact integral_indicator_one hA

/-- Conditional on sample size `n`, the expected regional count is `n * μ(A)`. -/
theorem expected_count_fixed_size (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) (n : ℕ) :
    (∫ x : ℕ → X, countIn A (n, x) ∂placementLaw μ) = (n : ℝ) * μ.real A := by
  simp only [countIn]
  rw [integral_finset_sum _ (fun i _ => position_indicator_integrable μ A hA i)]
  simp [expected_position_indicator μ A hA]

/-- The constructed finite spatial law has the expected regional count. -/
theorem expected_count (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) :
    (∫ ω, countIn A ω ∂spatialLaw r μ) = (r : ℝ) * μ.real A := by
  rw [spatialLaw, integral_prod _ (countIn_integrable r μ A hA)]
  simp_rw [expected_count_fixed_size μ A hA]
  rw [integral_mul_const, PoissonCount.integral_count]

/-- Positive intensity and positive spatial probability give a positive mean. -/
theorem expected_count_pos {r : ℝ≥0} (hr : 0 < r) (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) (hpos : 0 < μ.real A) :
    0 < ∫ ω, countIn A ω ∂spatialLaw r μ := by
  rw [expected_count r μ A hA]
  exact mul_pos (by exact_mod_cast hr) hpos

/-- Normalize a finite nonzero volume and sample at density times its total volume. -/
noncomputable def finiteVolumeLaw (density : ℝ≥0) (volume : Measure X)
    [IsFiniteMeasure volume] [NeZero volume] : Measure (ℕ × (ℕ → X)) :=
  spatialLaw (density * (volume Set.univ).toNNReal) ((volume Set.univ)⁻¹ • volume)

instance finiteVolumeLaw_isProbabilityMeasure (density : ℝ≥0) (volume : Measure X)
    [IsFiniteMeasure volume] [NeZero volume] :
    IsProbabilityMeasure (finiteVolumeLaw density volume) :=
  inferInstanceAs (IsProbabilityMeasure
    (spatialLaw (density * (volume Set.univ).toNNReal) ((volume Set.univ)⁻¹ • volume)))

/-- Counts are integrable for the normalized finite-volume spatial model. -/
theorem finiteVolume_count_integrable (density : ℝ≥0) (volume : Measure X)
    [IsFiniteMeasure volume] [NeZero volume] (A : Set X) (hA : MeasurableSet A) :
    Integrable (countIn A) (finiteVolumeLaw density volume) :=
  countIn_integrable _ _ A hA

/-- Expected count equals density times actual subregion volume in the constructed model. -/
theorem expected_count_volume (density : ℝ≥0) (volume : Measure X)
    [IsFiniteMeasure volume] [NeZero volume] (A : Set X) (hA : MeasurableSet A) :
    (∫ ω, countIn A ω ∂finiteVolumeLaw density volume) = (density : ℝ) * volume.real A := by
  rw [finiteVolumeLaw, expected_count _ _ A hA]
  simp only [NNReal.coe_mul, measureReal_ennreal_smul_apply, ENNReal.toReal_inv]
  change (density : ℝ) * volume.real Set.univ *
    ((volume.real Set.univ)⁻¹ * volume.real A) = (density : ℝ) * volume.real A
  have hv : volume.real Set.univ ≠ 0 := measureReal_univ_ne_zero
  field_simp [hv]

/-- The entire space is a nonvacuous region with mean equal to sample intensity. -/
example (μ : Measure X) [IsProbabilityMeasure μ] :
    (∫ ω, countIn Set.univ ω ∂spatialLaw 2 μ) = 2 := by
  simpa using expected_count 2 μ Set.univ MeasurableSet.univ

assert_no_sorry expected_count
assert_pure_kernel positions_independent
assert_pure_kernel count_independent_positions
assert_pure_kernel sample_size_law
assert_pure_kernel countIn_eq_card
assert_pure_kernel countIn_integrable
assert_pure_kernel expected_count
assert_pure_kernel expected_count_pos
assert_pure_kernel finiteVolume_count_integrable
assert_pure_kernel expected_count_volume

#print axioms expected_count
#print axioms expected_count_volume

end PhysProof.Pregeometry.PoissonSpatial
