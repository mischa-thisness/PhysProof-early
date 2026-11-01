/- @dashboard
id: poisson_minkowski_first_moment
label: All-Region Poisson First Moment
phase: 6
difficulty: medium
blocks:
blockedBy: poisson_minkowski_infinite_total
desc: Actual ENNReal expected count equals density times four-volume on every measurable region.
relevance: Extends bounded-region intensity to unbounded and infinite-volume observations.
diffRationale: Exhaustion and noncollision retain infinity and earn finite-volume integrability.
ref: Actual constructed Minkowski Poisson law and monotone convergence
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Integral/Lebesgue/Add.html
-/

/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiEmbeddingBoundary
import Mathlib.MeasureTheory.Measure.Count
import Mathlib.MeasureTheory.Integral.Lebesgue.Markov

/-!
# The first moment on every measurable Minkowski region

The actual locally finite Poisson sample has intensity density times geometric
four-volume on every measurable region, including infinite-volume regions.
Extended nonnegative counts retain infinity. Only after finite volume earns
almost-sure finite count do we recover the real natural-cardinality expectation.
The globally finite legacy Sprinkling interface and its opaque axiom are unchanged.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiFirstMoment
open PoissonMinkowskiLocallyFinite PoissonMinkowskiBoundedLaw PoissonMinkowskiDistinctCount
open PoissonMinkowskiSimplicity PoissonMinkowskiLorentzLaw PoissonMinkowskiInfiniteTotal

/-- Counting distinct retained locations with infinity preserved. -/
noncomputable def extendedDistinctCount (A : Set Spacetime) (ω : Sample) : ℝ≥0∞ :=
  Measure.count (retainedLocations ω ∩ A)

/-- On the earned noncollision certificate, distinct count equals actual random mass
on every region simultaneously, without a boundedness hypothesis. -/
theorem extendedDistinctCount_eq_sampleMeasure (ω : Sample) (hω : GoodSample ω)
    (A : Set Spacetime) : extendedDistinctCount A ω = sampleMeasure ω A := by
  classical
  unfold extendedDistinctCount
  rw [measure_eq_iSup_bounded Measure.count (retainedLocations ω ∩ A),
    measure_eq_iSup_bounded (sampleMeasure ω) A]
  congr 1
  funext n
  have hb : Bornology.IsBounded (A ∩ Metric.closedBall (0 : Spacetime) n) :=
    Metric.isBounded_closedBall.subset Set.inter_subset_right
  have hf := retainedLocations_inter_finite ω _ hb
  rw [Set.inter_assoc, Measure.count_apply_finite _ hf,
    sampleMeasure_eq_distinctCount ω hω _ hb, distinctCount,
    Set.ncard_eq_toFinset_card _ hf]

/-- One measurable probability-one certificate gives the equality for all regions. -/
theorem samplingLaw_ae_extendedDistinctCount (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ A : Set Spacetime,
      extendedDistinctCount A ω = sampleMeasure ω A :=
  (samplingLaw_ae_goodSample ρ).mono fun ω hω A =>
    extendedDistinctCount_eq_sampleMeasure ω hω A

/-- Measurability is transferred from the actual measure-valued sample, only almost surely. -/
theorem extendedDistinctCount_aemeasurable (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) : AEMeasurable (extendedDistinctCount A) (samplingLaw ρ) :=
  ((Measure.measurable_coe hA).comp sampleMeasure_measurable).aemeasurable.congr
    ((samplingLaw_ae_extendedDistinctCount ρ).mono fun _ h => (h A).symm)

/-- Conversion of the already earned bounded Bochner expectation preserves finite masses. -/
theorem expected_bounded_mass (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (∫⁻ ω, sampleMeasure ω A ∂samplingLaw ρ) = (ρ : ℝ≥0∞) * volume A := by
  have h := ofReal_integral_eq_lintegral_ofReal (bounded_count_integrable ρ A hA hb)
    (Filter.Eventually.of_forall fun ω => measureReal_nonneg)
  have he (ω : Sample) : ENNReal.ofReal ((sampleMeasure ω).real A) = sampleMeasure ω A :=
    ENNReal.ofReal_toReal (sampleMeasure_bounded_lt_top ω A hA hb).ne
  simp_rw [he] at h
  rw [expected_bounded_count ρ A hA hb] at h
  rw [← h, ENNReal.ofReal_mul ρ.coe_nonneg, ENNReal.ofReal_coe_nnreal,
    measureReal_def, ENNReal.ofReal_toReal hb.measure_lt_top.ne]

/-- Monotone bounded exhaustion extends the true first moment to every measurable region. -/
theorem expected_mass (ρ : ℝ≥0) (A : Set Spacetime) (hA : MeasurableSet A) :
    (∫⁻ ω, sampleMeasure ω A ∂samplingLaw ρ) = (ρ : ℝ≥0∞) * volume A := by
  have hm (n : ℕ) : Measurable (fun ω =>
      sampleMeasure ω (A ∩ Metric.closedBall (0 : Spacetime) n)) :=
    (Measure.measurable_coe (hA.inter measurableSet_closedBall)).comp sampleMeasure_measurable
  have hmono : Monotone (fun n : ℕ => fun ω : Sample =>
      sampleMeasure ω (A ∩ Metric.closedBall (0 : Spacetime) n)) := by
    intro m n hmn ω
    apply measure_mono
    exact Set.inter_subset_inter_right _
      (Metric.closedBall_subset_closedBall (by exact_mod_cast hmn))
  simp_rw [measure_eq_iSup_bounded (sampleMeasure _) A]
  rw [lintegral_iSup hm hmono]
  simp_rw [expected_bounded_mass ρ _ (hA.inter measurableSet_closedBall)
    (Metric.isBounded_closedBall.subset Set.inter_subset_right)]
  rw [← ENNReal.mul_iSup, ← measure_eq_iSup_bounded volume A]

/-- Expected distinct count equals density times actual volume, with infinite values visible. -/
theorem expected_extendedDistinctCount (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) :
    (∫⁻ ω, extendedDistinctCount A ω ∂samplingLaw ρ) = (ρ : ℝ≥0∞) * volume A := by
  rw [lintegral_congr_ae ((samplingLaw_ae_extendedDistinctCount ρ).mono fun _ h => h A)]
  exact expected_mass ρ A hA

/-- The same first moment holds on the actual Giry law of random counting measures. -/
theorem countingMeasureLaw_expected_mass (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) :
    (∫⁻ ν : Measure Spacetime, ν A ∂countingMeasureLaw ρ) =
      (ρ : ℝ≥0∞) * volume A := by
  rw [countingMeasureLaw, lintegral_map (Measure.measurable_coe hA) sampleMeasure_measurable]
  exact expected_mass ρ A hA

/-- Finite geometric volume earns finite distinct count almost surely, even for unbounded A. -/
theorem samplingLaw_ae_finite_region (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hv : volume A ≠ ∞) :
    ∀ᵐ ω ∂samplingLaw ρ, (retainedLocations ω ∩ A).Finite := by
  have hf : (∫⁻ ω, extendedDistinctCount A ω ∂samplingLaw ρ) ≠ ∞ := by
    rw [expected_extendedDistinctCount ρ A hA]
    exact ENNReal.mul_ne_top ENNReal.coe_ne_top hv
  exact (ae_lt_top' (extendedDistinctCount_aemeasurable ρ A hA) hf).mono
    fun ω hω => Measure.count_apply_lt_top.mp hω

/-- Natural-cardinality conversion is used only with an actual finiteness proof. -/
theorem distinctCount_eq_extended_toReal (ω : Sample) (A : Set Spacetime)
    (hf : (retainedLocations ω ∩ A).Finite) :
    (distinctCount A ω : ℝ) = (extendedDistinctCount A ω).toReal := by
  classical
  rw [extendedDistinctCount, Measure.count_apply_finite _ hf, distinctCount,
    Set.ncard_eq_toFinset_card _ hf, ENNReal.toReal_natCast]

/-- Finite-volume count is genuinely Bochner integrable; boundedness is unnecessary. -/
theorem distinctCount_integrable_of_volume_ne_top (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hv : volume A ≠ ∞) :
    Integrable (fun ω => (distinctCount A ω : ℝ)) (samplingLaw ρ) := by
  have hi := integrable_toReal_of_lintegral_ne_top
    (extendedDistinctCount_aemeasurable ρ A hA)
    (by rw [expected_extendedDistinctCount ρ A hA];
        exact ENNReal.mul_ne_top ENNReal.coe_ne_top hv)
  exact hi.congr ((samplingLaw_ae_finite_region ρ A hA hv).mono fun ω hω =>
    (distinctCount_eq_extended_toReal ω A hω).symm)

/-- The actual real distinct-count expectation for arbitrary measurable finite-volume regions. -/
theorem expected_distinctCount_of_volume_ne_top (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hv : volume A ≠ ∞) :
    (∫ ω, (distinctCount A ω : ℝ) ∂samplingLaw ρ) = (ρ : ℝ) * volume.real A := by
  rw [integral_congr_ae ((samplingLaw_ae_finite_region ρ A hA hv).mono fun ω hω =>
    distinctCount_eq_extended_toReal ω A hω)]
  rw [integral_toReal (extendedDistinctCount_aemeasurable ρ A hA)
    ((samplingLaw_ae_finite_region ρ A hA hv).mono fun ω hω =>
      Measure.count_apply_lt_top.mpr hω), expected_extendedDistinctCount ρ A hA,
    ENNReal.toReal_mul, ENNReal.coe_toReal, measureReal_def]

/-- Positive density has infinite total first moment; actual almost-sure infinity
comes from the independent-trial theorem, not from infinite expectation alone. -/
theorem positive_total_control (ρ : ℝ≥0) (hρ : 0 < ρ) :
    (∫⁻ ω, extendedDistinctCount Set.univ ω ∂samplingLaw ρ) = ∞ ∧
      ∀ᵐ ω ∂samplingLaw ρ, extendedDistinctCount Set.univ ω = ∞ := by
  constructor
  · rw [expected_extendedDistinctCount ρ Set.univ MeasurableSet.univ,
      PoissonMinkowskiEmbeddingBoundary.minkowski_volume_univ]
    exact ENNReal.mul_top (by exact_mod_cast hρ.ne')
  · exact (samplingLaw_ae_infinite_total ρ hρ).mono fun ω hω => by
      simpa [extendedDistinctCount] using Measure.count_apply_infinite hω.2

/-- Zero density gives zero expectation even on the infinite-volume whole space. -/
theorem zero_total_control :
    (volume : Measure Spacetime) Set.univ = ∞ ∧
      (∫⁻ ω, extendedDistinctCount Set.univ ω ∂samplingLaw 0) = 0 := by
  refine ⟨PoissonMinkowskiEmbeddingBoundary.minkowski_volume_univ, ?_⟩
  simp [expected_extendedDistinctCount 0 Set.univ MeasurableSet.univ]

/-- A concrete unbounded null set: the nonnegative integer time axis. -/
def timeLattice : Set Spacetime :=
  Set.range (fun n : ℕ => PoissonMinkowskiCausalSet.timeEvent n)

theorem timeLattice_countable : timeLattice.Countable := Set.countable_range _

theorem timeLattice_measurable : MeasurableSet timeLattice :=
  timeLattice_countable.measurableSet

theorem timeLattice_volume : (volume : Measure Spacetime) timeLattice = 0 :=
  timeLattice_countable.measure_zero volume

theorem timeLattice_unbounded : ¬ Bornology.IsBounded timeLattice := by
  rintro hb
  obtain ⟨C, hC⟩ := hb.exists_norm_le
  obtain ⟨n, hn⟩ := exists_nat_gt C
  have h := hC (PoissonMinkowskiCausalSet.timeEvent n) ⟨n, rfl⟩
  rw [PoissonMinkowskiCausalSet.norm_timeEvent, abs_of_nonneg (Nat.cast_nonneg n)] at h
  exact (not_lt_of_ge h) hn

/-- The genuine zero expectation makes this unbounded null region empty almost surely. -/
theorem timeLattice_ae_empty (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, retainedLocations ω ∩ timeLattice = ∅ := by
  have hz : (∫⁻ ω, extendedDistinctCount timeLattice ω ∂samplingLaw ρ) = 0 := by
    rw [expected_extendedDistinctCount ρ timeLattice timeLattice_measurable,
      timeLattice_volume, mul_zero]
  exact ((lintegral_eq_zero_iff'
    (extendedDistinctCount_aemeasurable ρ timeLattice timeLattice_measurable)).mp hz).mono
    fun ω hω => Measure.count_eq_zero_iff.mp hω

/-- A genuinely unbounded window of positive finite four-volume. -/
def unboundedWindow : Set Spacetime := PoissonMinkowskiCovariance.unitCube ∪ timeLattice

theorem unboundedWindow_measurable : MeasurableSet unboundedWindow :=
  PoissonMinkowskiCovariance.unitCube_measurable.union timeLattice_measurable

theorem unboundedWindow_unbounded : ¬ Bornology.IsBounded unboundedWindow :=
  fun h => timeLattice_unbounded (h.subset Set.subset_union_right)

theorem unboundedWindow_volume : (volume : Measure Spacetime) unboundedWindow = 1 := by
  apply le_antisymm
  · exact (measure_union_le _ _).trans (by
      rw [PoissonMinkowskiCovariance.unitCube_volume, timeLattice_volume, add_zero])
  · simpa only [PoissonMinkowskiCovariance.unitCube_volume] using!
      (measure_mono (μ := volume) (Set.subset_union_left :
        PoissonMinkowskiCovariance.unitCube ⊆ unboundedWindow))

/-- Finite count and its density-valued expectation do not require a bounded window. -/
theorem unboundedWindow_control (ρ : ℝ≥0) :
    (∀ᵐ ω ∂samplingLaw ρ, (retainedLocations ω ∩ unboundedWindow).Finite) ∧
      Integrable (fun ω => (distinctCount unboundedWindow ω : ℝ)) (samplingLaw ρ) ∧
      (∫ ω, (distinctCount unboundedWindow ω : ℝ) ∂samplingLaw ρ) = (ρ : ℝ) := by
  have hv : (volume : Measure Spacetime) unboundedWindow ≠ ∞ := by
    rw [unboundedWindow_volume]; exact ENNReal.one_ne_top
  refine ⟨samplingLaw_ae_finite_region ρ _ unboundedWindow_measurable hv,
    distinctCount_integrable_of_volume_ne_top ρ _ unboundedWindow_measurable hv, ?_⟩
  rw [expected_distinctCount_of_volume_ne_top ρ _ unboundedWindow_measurable hv,
    measureReal_def, unboundedWindow_volume, ENNReal.toReal_one, mul_one]

/-- Duplicates distinguish distinct-point count from random mass away from GoodSample. -/
theorem duplicate_control :
    extendedDistinctCount {(shellPoint 0).val} duplicateSample = 1 ∧
      sampleMeasure duplicateSample {(shellPoint 0).val} = 2 := by
  refine ⟨?_, duplicateSample_mass_two⟩
  simp [extendedDistinctCount, duplicate_retainedLocations]

/-- Extended counting retains the infinite sample that natural cardinality maps to zero. -/
theorem infinite_cardinality_control :
    extendedDistinctCount Set.univ onePerShell = ∞ ∧
      distinctCount Set.univ onePerShell = 0 ∧
      sampleMeasure onePerShell Set.univ = ∞ := by
  refine ⟨?_, infinite_total_boundary.2.2.1, onePerShell_infinite_mass⟩
  simpa [extendedDistinctCount] using Measure.count_apply_infinite onePerShell_locations_infinite

#check @extendedDistinctCount
#check @expected_mass
#check @expected_distinctCount_of_volume_ne_top

assert_pure_kernel extendedDistinctCount
assert_pure_kernel extendedDistinctCount_eq_sampleMeasure
assert_pure_kernel samplingLaw_ae_extendedDistinctCount
assert_pure_kernel extendedDistinctCount_aemeasurable
assert_pure_kernel expected_bounded_mass
assert_pure_kernel expected_mass
assert_pure_kernel expected_extendedDistinctCount
assert_pure_kernel countingMeasureLaw_expected_mass
assert_pure_kernel samplingLaw_ae_finite_region
assert_pure_kernel distinctCount_eq_extended_toReal
assert_pure_kernel distinctCount_integrable_of_volume_ne_top
assert_pure_kernel expected_distinctCount_of_volume_ne_top
assert_pure_kernel positive_total_control
assert_pure_kernel zero_total_control
assert_pure_kernel timeLattice
assert_pure_kernel timeLattice_countable
assert_pure_kernel timeLattice_measurable
assert_pure_kernel timeLattice_volume
assert_pure_kernel timeLattice_unbounded
assert_pure_kernel timeLattice_ae_empty
assert_pure_kernel unboundedWindow
assert_pure_kernel unboundedWindow_measurable
assert_pure_kernel unboundedWindow_unbounded
assert_pure_kernel unboundedWindow_volume
assert_pure_kernel unboundedWindow_control
assert_pure_kernel duplicate_control
assert_pure_kernel infinite_cardinality_control
#print axioms expected_mass
#print axioms expected_extendedDistinctCount
#print axioms expected_distinctCount_of_volume_ne_top
#print axioms positive_total_control
#print axioms timeLattice_ae_empty
#print axioms unboundedWindow_control
#print axioms duplicate_control
#print axioms infinite_cardinality_control
end PhysProof.PoissonMinkowskiFirstMoment
