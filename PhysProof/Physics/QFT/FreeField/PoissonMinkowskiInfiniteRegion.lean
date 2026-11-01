import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiFiniteVolumeLaw
import Mathlib.Analysis.SpecialFunctions.Exp

/- @dashboard
id: poisson_minkowski_infinite_region
label: Actual infinite-volume regional Poisson counts
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_finite_volume_law
desc: Fixed measurable infinite-volume regions have infinite actual counts almost surely.
relevance: Completes actual regional count laws while preserving opaque sprinkling interfaces.
integrity: 100
findings: 0
contagion: 0
---
-/

/-!+# Actual infinite-region Poisson counts

For each fixed measurable region of infinite four-volume, positive density
gives infinitely many retained locations almost surely. The proof uses finite
Poisson lower tails of bounded truncations, not an inference from infinite
expectation. The order of the fixed-region and almost-everywhere quantifiers
is essential. Original sprinkling interfaces remain unchanged.
-/

set_option autoImplicit false
noncomputable section
open MeasureTheory ProbabilityTheory Set Filter
open scoped ENNReal NNReal Topology BigOperators
namespace PhysProof.PoissonMinkowskiInfiniteRegion
open PoissonMinkowskiLocallyFinite PoissonMinkowskiBoundedLaw
open PoissonMinkowskiLorentzLaw PoissonMinkowskiFirstMoment
open PoissonMinkowskiFiniteVolumeLaw PoissonMinkowskiDistinctCount
open PoissonMinkowskiSimplicity

/-- The actual Poisson probability of at most K points is a finite singleton sum. -/
theorem poisson_lowerTail (r : ℝ≥0) (K : ℕ) :
    (poissonMeasure r).real {n : ℕ | n ≤ K} =
      ∑ k ∈ Finset.range (K+1), Real.exp (-(r:ℝ)) * (r:ℝ)^k / k.factorial := by
  have hs : {n : ℕ | n ≤ K} = (↑(Finset.range (K+1)) : Set ℕ) := by
    ext n
    simp
  rw [hs, ← sum_measureReal_singleton]
  simp only [poissonMeasure_real_singleton]

/-- Every fixed finite Poisson lower tail vanishes as the genuine rate diverges. -/
theorem poisson_lowerTail_tendsto (K : ℕ) (r : ℕ → ℝ≥0)
    (hr : Tendsto (fun n => (r n : ℝ)) atTop atTop) :
    Tendsto (fun n => (poissonMeasure (r n)).real {k : ℕ | k ≤ K}) atTop (𝓝 0) := by
  simp_rw [poisson_lowerTail]
  have h := tendsto_finsetSum (Finset.range (K+1)) (fun k _ =>
    ((Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero k).comp hr).div_const
      (k.factorial : ℝ))
  simpa only [mul_comm, zero_div, Finset.sum_const_zero] using! h

/-- Bounded counts use finite ENNReal mass before converting to the real Poisson law. -/
theorem bounded_count_lowerTail (ρ : ℝ≥0) (B : Set Spacetime)
    (hB : MeasurableSet B) (hb : Bornology.IsBounded B) (K : ℕ) :
    (samplingLaw ρ).real {ω | sampleMeasure ω B ≤ (K : ℝ≥0∞)} =
      (poissonMeasure (ρ * (volume B).toNNReal)).real {k : ℕ | k ≤ K} := by
  have he : {ω | sampleMeasure ω B ≤ (K : ℝ≥0∞)} =
      (fun ω => (sampleMeasure ω).real B) ⁻¹' Iic (K : ℝ) := by
    ext ω
    change sampleMeasure ω B ≤ (K : ℝ≥0∞) ↔ (sampleMeasure ω B).toReal ≤ (K : ℝ)
    rw [← ENNReal.toReal_natCast K]
    exact (ENNReal.toReal_le_toReal (sampleMeasure_bounded_lt_top ω B hB hb).ne
      (by simp)).symm
  have hn : (fun k : ℕ => (k : ℝ)) ⁻¹' Iic (K : ℝ) = {k : ℕ | k ≤ K} := by
    ext k
    simp
  rw [he, measureReal_def, ← Measure.map_apply (bounded_count_measurable B hB)
    measurableSet_Iic, bounded_count_law ρ B hB hb,
    Measure.map_apply (measurable_of_countable _) measurableSet_Iic, hn]
  rfl

/-- Finite truncation volumes diverge in real value, using finite conversions at each step. -/
theorem exhaustion_volume_tendsto (A : Set Spacetime) (hv : volume A = ∞) :
    Tendsto (fun n : ℕ => volume.real (A ∩ Metric.closedBall (0 : Spacetime) n))
      atTop atTop := by
  have hm : Monotone (fun n : ℕ => volume (A ∩ Metric.closedBall (0 : Spacetime) n)) := by
    intro m n hmn
    apply measure_mono
    exact Set.inter_subset_inter_right _
      (Metric.closedBall_subset_closedBall (by exact_mod_cast hmn))
  have ht := tendsto_atTop_iSup hm
  rw [← measure_eq_iSup_bounded volume A, hv] at ht
  apply ENNReal.tendsto_ofReal_nhds_top.mp
  convert ht using 1
  ext n
  exact ofReal_measureReal ((Metric.isBounded_closedBall.subset
    (Set.inter_subset_right (s := A))).measure_lt_top.ne)

/-- Every finite upper bound has probability zero in a fixed infinite-volume region. -/
theorem infinite_region_lowerTail_zero (ρ : ℝ≥0) (hρ : 0 < ρ)
    (A : Set Spacetime) (hA : MeasurableSet A) (hv : volume A = ∞) (K : ℕ) :
    (samplingLaw ρ) {ω | sampleMeasure ω A ≤ (K : ℝ≥0∞)} = 0 := by
  let B : ℕ → Set Spacetime := fun n => A ∩ Metric.closedBall 0 n
  have hm (n : ℕ) : MeasurableSet (B n) := hA.inter measurableSet_closedBall
  have hb (n : ℕ) : Bornology.IsBounded (B n) :=
    Metric.isBounded_closedBall.subset Set.inter_subset_right
  let r : ℕ → ℝ≥0 := fun n => ρ * (volume (B n)).toNNReal
  have hr : Tendsto (fun n => (r n : ℝ)) atTop atTop :=
    (exhaustion_volume_tendsto A hv).const_mul_atTop (show (0:ℝ) < ρ from hρ)
  have ht : Tendsto (fun n => (samplingLaw ρ).real
      {ω | sampleMeasure ω (B n) ≤ (K : ℝ≥0∞)}) atTop (𝓝 0) := by
    simp_rw [bounded_count_lowerTail ρ _ (hm _) (hb _) K]
    exact poisson_lowerTail_tendsto K r hr
  have hle (n : ℕ) : (samplingLaw ρ).real {ω | sampleMeasure ω A ≤ (K : ℝ≥0∞)} ≤
      (samplingLaw ρ).real {ω | sampleMeasure ω (B n) ≤ (K : ℝ≥0∞)} := by
    apply measureReal_mono _ (measure_ne_top _ _)
    intro ω hω
    exact (measure_mono Set.inter_subset_left).trans hω
  apply (measureReal_eq_zero_iff).mp
  exact le_antisymm (ge_of_tendsto ht (Eventually.of_forall hle)) measureReal_nonneg

/-- Countably many null finite-count events earn actual infinite mass almost surely. -/
theorem samplingLaw_ae_mass_top (ρ : ℝ≥0) (hρ : 0 < ρ)
    (A : Set Spacetime) (hA : MeasurableSet A) (hv : volume A = ∞) :
    ∀ᵐ ω ∂samplingLaw ρ, sampleMeasure ω A = ∞ := by
  have hk (K : ℕ) : ∀ᵐ ω ∂samplingLaw ρ, ¬ sampleMeasure ω A ≤ (K : ℝ≥0∞) := by
    rw [ae_iff]
    simpa only [not_not] using infinite_region_lowerTail_zero ρ hρ A hA hv K
  filter_upwards [ae_all_iff.2 hk] with ω hω
  by_contra hf
  obtain ⟨K, hK⟩ := ENNReal.exists_nat_gt hf
  exact hω K hK.le

/-- The actual retained locations are infinite in each fixed infinite-volume region. -/
theorem samplingLaw_ae_infinite_region (ρ : ℝ≥0) (hρ : 0 < ρ)
    (A : Set Spacetime) (hA : MeasurableSet A) (hv : volume A = ∞) :
    ∀ᵐ ω ∂samplingLaw ρ,
      sampleMeasure ω A = ∞ ∧ (retainedLocations ω ∩ A).Infinite := by
  filter_upwards [samplingLaw_ae_mass_top ρ hρ A hA hv,
    samplingLaw_ae_extendedDistinctCount ρ] with ω hm he
  refine ⟨hm, Measure.count_apply_eq_top.mp ?_⟩
  change extendedDistinctCount A ω = ∞
  rw [he A, hm]

/-- Evaluation under the actual Giry law has the Dirac law at infinity. -/
theorem countingMeasureLaw_infinite_region (ρ : ℝ≥0) (hρ : 0 < ρ)
    (A : Set Spacetime) (hA : MeasurableSet A) (hv : volume A = ∞) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν A) = Measure.dirac ∞ := by
  rw [countingMeasureLaw, Measure.map_map (Measure.measurable_coe hA) sampleMeasure_measurable]
  change (samplingLaw ρ).map (fun ω => sampleMeasure ω A) = Measure.dirac ∞
  rw [Measure.map_congr (samplingLaw_ae_mass_top ρ hρ A hA hv)]
  simp [Measure.map_const]

/-- Finite-volume regional laws also hold in the extended count codomain. -/
theorem finiteVolume_extended_law (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hv : volume A ≠ ∞) :
    (samplingLaw ρ).map (fun ω => sampleMeasure ω A) =
      (poissonMeasure (ρ * (volume A).toNNReal)).map (fun n : ℕ => (n : ℝ≥0∞)) := by
  calc
    _ = ((samplingLaw ρ).map (fun ω => (sampleMeasure ω).real A)).map
        ENNReal.ofReal := by
      rw [Measure.map_map ENNReal.measurable_ofReal (bounded_count_measurable A hA)]
      apply Measure.map_congr
      filter_upwards [finiteVolume_mass_finite_ae ρ A hA hv] with ω hω
      exact (ofReal_measureReal hω.ne).symm
    _ = _ := by
      rw [finiteVolume_count_law ρ A hA hv,
        Measure.map_map ENNReal.measurable_ofReal (measurable_of_countable _)]
      congr 1
      ext n
      simp

/-- The ordinary Poisson law at rate zero is the actual point mass at zero. -/
theorem poisson_zero : poissonMeasure 0 = Measure.dirac 0 := by
  apply Measure.ext_of_singleton
  intro n
  cases n <;> simp [poissonMeasure_singleton]

/-- A genuine extended Poisson law: finite rates retain natural counts; infinite rate gives top. -/
def extendedPoissonMeasure (r : ℝ≥0∞) : Measure ℝ≥0∞ := by
  classical
  exact if r = ∞ then Measure.dirac ∞ else
    (poissonMeasure r.toNNReal).map (fun n : ℕ => (n : ℝ≥0∞))

#check extendedPoissonMeasure

/-- Zero intensity remains zero even when geometric volume is infinite. -/
theorem extendedPoissonMeasure_zero : extendedPoissonMeasure 0 = Measure.dirac 0 := by
  simp [extendedPoissonMeasure, poisson_zero]

/-- All fixed measurable regions have the actual extended-valued Poisson count law. -/
theorem samplingLaw_region_count_law (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) :
    (samplingLaw ρ).map (fun ω => sampleMeasure ω A) =
      extendedPoissonMeasure ((ρ : ℝ≥0∞) * volume A) := by
  classical
  by_cases hρ : ρ = 0
  · subst ρ
    simp only [ENNReal.coe_zero, zero_mul, extendedPoissonMeasure_zero]
    have he : (fun ω => sampleMeasure ω A) =ᵐ[samplingLaw 0] fun _ => 0 := by
      filter_upwards [samplingLaw_zero_measure] with ω hω
      simp [hω]
    rw [Measure.map_congr he]
    simp [Measure.map_const]
  by_cases hv : volume A = ∞
  · have hr : (0 : ℝ≥0) < ρ := pos_iff_ne_zero.mpr hρ
    have hm : (ρ : ℝ≥0∞) * volume A = ∞ := by simp [hv, hρ]
    rw [hm, extendedPoissonMeasure, if_pos rfl]
    rw [← countingMeasureLaw_infinite_region ρ hr A hA hv,
      countingMeasureLaw, Measure.map_map (Measure.measurable_coe hA) sampleMeasure_measurable]
    rfl
  · rw [finiteVolume_extended_law ρ A hA hv, extendedPoissonMeasure,
      if_neg (ENNReal.mul_ne_top ENNReal.coe_ne_top hv)]
    simp only [ENNReal.toNNReal_mul, ENNReal.toNNReal_coe]

/-- The same all-region distribution is an evaluation of the actual random-measure law. -/
theorem countingMeasureLaw_region_count_law (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν A) =
      extendedPoissonMeasure ((ρ : ℝ≥0∞) * volume A) := by
  rw [countingMeasureLaw, Measure.map_map (Measure.measurable_coe hA) sampleMeasure_measurable]
  exact samplingLaw_region_count_law ρ A hA

/-- Actual distinct counts retain infinity and have the same law, using earned AE measurability. -/
theorem extendedDistinctCount_law (ρ : ℝ≥0) (A : Set Spacetime) (hA : MeasurableSet A) :
    (samplingLaw ρ).map (extendedDistinctCount A) =
      extendedPoissonMeasure ((ρ : ℝ≥0∞) * volume A) := by
  rw [Measure.map_congr ((samplingLaw_ae_extendedDistinctCount ρ).mono fun _ h => h A)]
  exact samplingLaw_region_count_law ρ A hA

/-- At positive density finite geometric volume exactly classifies finite regional counts. -/
theorem region_count_classification (ρ : ℝ≥0) (hρ : 0 < ρ)
    (A : Set Spacetime) (hA : MeasurableSet A) :
    ∀ᵐ ω ∂samplingLaw ρ,
      (sampleMeasure ω A < ∞ ↔ volume A < ∞) ∧
      ((retainedLocations ω ∩ A).Finite ↔ volume A < ∞) := by
  by_cases hv : volume A = ∞
  · filter_upwards [samplingLaw_ae_infinite_region ρ hρ A hA hv] with ω hω
    simp [hω.1, hω.2.not_finite, hv]
  · filter_upwards [finiteVolume_mass_finite_ae ρ A hA hv,
      samplingLaw_ae_finite_region ρ A hA hv] with ω hm hf
    exact ⟨iff_of_true hm (lt_top_iff_ne_top.mpr hv),
      iff_of_true hf (lt_top_iff_ne_top.mpr hv)⟩

/-- A deterministic countable family admits one joint probability-one certificate. -/
theorem infinite_regions_ae {ι : Type*} [Countable ι] (ρ : ℝ≥0) (hρ : 0 < ρ)
    (A : ι → Set Spacetime) (hA : ∀ i, MeasurableSet (A i))
    (hv : ∀ i, volume (A i) = ∞) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ i,
      sampleMeasure ω (A i) = ∞ ∧ (retainedLocations ω ∩ A i).Infinite :=
  ae_all_iff.mpr (fun i => samplingLaw_ae_infinite_region ρ hρ (A i) (hA i) (hv i))

/-- The sample-dependent complement has infinite volume but no actual sampled mass. -/
theorem adaptive_complement_control (ω : Sample) :
    MeasurableSet (retainedLocations ω)ᶜ ∧
      volume (retainedLocations ω)ᶜ = ∞ ∧ sampleMeasure ω (retainedLocations ω)ᶜ = 0 := by
  have hz : volume (retainedLocations ω) = 0 :=
    (retainedLocations_countable ω).measure_zero volume
  have he := measure_add_measure_compl (μ := (volume : Measure Spacetime))
    (retainedLocations_measurable ω)
  rw [hz, zero_add, PoissonMinkowskiEmbeddingBoundary.minkowski_volume_univ] at he
  exact ⟨(retainedLocations_measurable ω).compl, he, sampleMeasure_compl_retainedLocations ω⟩

/-- Consequently no sample obeys the infinite-volume assertion for all measurable regions. -/
theorem simultaneous_all_regions_false (ω : Sample) :
    ¬ ∀ A : Set Spacetime, MeasurableSet A → volume A = ∞ → sampleMeasure ω A = ∞ := by
  intro h
  have hc := adaptive_complement_control ω
  have he := h _ hc.1 hc.2.1
  rw [hc.2.2] at he
  exact ENNReal.zero_ne_top he

/-- A proper infinite-volume region built from actual separated unit cubes. -/
def infiniteTube : Set Spacetime := ⋃ n, PoissonMinkowskiInfiniteTotal.trialCube n

theorem infiniteTube_measurable : MeasurableSet infiniteTube :=
  MeasurableSet.iUnion PoissonMinkowskiInfiniteTotal.trialCube_measurable

theorem infiniteTube_volume : volume infiniteTube = ∞ := by
  rw [infiniteTube, measure_iUnion PoissonMinkowskiInfiniteTotal.trialCube_disjoint
    PoissonMinkowskiInfiniteTotal.trialCube_measurable]
  simp_rw [PoissonMinkowskiInfiniteTotal.trialCube_volume]
  exact ENNReal.tsum_const_eq_top_of_ne_zero (by norm_num)

theorem infiniteTube_proper : infiniteTube ≠ Set.univ := by
  intro h
  have hm : PoissonMinkowskiCausalSet.timeEvent (-1) ∈ infiniteTube := by simp [h]
  obtain ⟨n, hn⟩ := Set.mem_iUnion.mp hm
  have ht := (PoissonMinkowskiInfiniteTotal.trialCube_time_bounds n _ hn).1
  have hp : (0:ℝ) ≤ 3 * (n:ℝ) := by positivity
  have he := hp.trans ht
  norm_num [PoissonMinkowskiCausalSet.timeEvent] at he

/-- Positive density gives infinitely many actual points even in this proper region. -/
theorem proper_infinite_region_control (ρ : ℝ≥0) (hρ : 0 < ρ) :
    infiniteTube ≠ Set.univ ∧ volume infiniteTube = ∞ ∧
      ∀ᵐ ω ∂samplingLaw ρ,
        sampleMeasure ω infiniteTube = ∞ ∧ (retainedLocations ω ∩ infiniteTube).Infinite :=
  ⟨infiniteTube_proper, infiniteTube_volume,
    samplingLaw_ae_infinite_region ρ hρ infiniteTube infiniteTube_measurable infiniteTube_volume⟩

/-- The same infinite-volume region has no events at zero density. -/
theorem zero_density_infinite_region_control :
    volume infiniteTube = ∞ ∧
      ∀ᵐ ω ∂samplingLaw 0, sampleMeasure ω infiniteTube = 0 ∧
        retainedLocations ω ∩ infiniteTube = ∅ := by
  refine ⟨infiniteTube_volume, ?_⟩
  filter_upwards [samplingLaw_zero_measure, zero_density_retainedLocations] with ω hm hp
  simp [hm, hp]

/-- An unbounded positive-tail region still has finite count when its four-volume is finite. -/
theorem unbounded_finite_volume_control (ρ : ℝ≥0) (hρ : 0 < ρ) :
    ¬ Bornology.IsBounded (positiveTailWindow 0) ∧ volume (positiveTailWindow 0) = 1 ∧
      (∀ᵐ ω ∂samplingLaw ρ, (retainedLocations ω ∩ positiveTailWindow 0).Finite) ∧
      ∀ R : ℝ, 0 < ((samplingLaw ρ).map (fun ω => (sampleMeasure ω).real
        (positiveTailWindow 0 \ Metric.closedBall (0 : Spacetime) R))).real {1} := by
  refine ⟨positiveTailWindow_unbounded 0, positiveTailWindow_volume 0, ?_,
    fun R => positiveTailWindow_tail_one_pos ρ hρ 0 R⟩
  apply samplingLaw_ae_finite_region ρ _ (positiveTailWindow_measurable 0)
  rw [positiveTailWindow_volume]
  exact ENNReal.one_ne_top

/-- An unbounded nonempty null region remains empty at every density. -/
theorem unbounded_null_region_control (ρ : ℝ≥0) :
    timeLattice.Nonempty ∧ ¬ Bornology.IsBounded timeLattice ∧
      ∀ᵐ ω ∂samplingLaw ρ, retainedLocations ω ∩ timeLattice = ∅ :=
  ⟨⟨PoissonMinkowskiCausalSet.timeEvent 0, ⟨0, by simp⟩⟩,
    timeLattice_unbounded, timeLattice_ae_empty ρ⟩

/-- Natural cardinality and real measure lose infinity; neither is the infinite-region count. -/
theorem infinite_real_projection_control (ρ : ℝ≥0) (hρ : 0 < ρ) :
    ∀ᵐ ω ∂samplingLaw ρ, extendedDistinctCount infiniteTube ω = ∞ ∧
      distinctCount infiniteTube ω = 0 ∧ (sampleMeasure ω).real infiniteTube = 0 := by
  filter_upwards [samplingLaw_ae_infinite_region ρ hρ infiniteTube
    infiniteTube_measurable infiniteTube_volume,
    samplingLaw_ae_extendedDistinctCount ρ] with ω hm he
  refine ⟨(he infiniteTube).trans hm.1, hm.2.ncard, ?_⟩
  simp [measureReal_def, hm.1]

#check samplingLaw_region_count_law
#check samplingLaw_ae_infinite_region
assert_pure_kernel poisson_lowerTail
assert_pure_kernel poisson_lowerTail_tendsto
assert_pure_kernel bounded_count_lowerTail
assert_pure_kernel exhaustion_volume_tendsto
assert_pure_kernel infinite_region_lowerTail_zero
assert_pure_kernel samplingLaw_ae_mass_top
assert_pure_kernel samplingLaw_ae_infinite_region
assert_pure_kernel countingMeasureLaw_infinite_region
assert_pure_kernel finiteVolume_extended_law
assert_pure_kernel poisson_zero
assert_pure_kernel extendedPoissonMeasure
assert_pure_kernel extendedPoissonMeasure_zero
assert_pure_kernel samplingLaw_region_count_law
assert_pure_kernel countingMeasureLaw_region_count_law
assert_pure_kernel extendedDistinctCount_law
assert_pure_kernel region_count_classification
assert_pure_kernel infinite_regions_ae
assert_pure_kernel adaptive_complement_control
assert_pure_kernel simultaneous_all_regions_false
assert_pure_kernel infiniteTube
assert_pure_kernel infiniteTube_measurable
assert_pure_kernel infiniteTube_volume
assert_pure_kernel infiniteTube_proper
assert_pure_kernel proper_infinite_region_control
assert_pure_kernel zero_density_infinite_region_control
assert_pure_kernel unbounded_finite_volume_control
assert_pure_kernel unbounded_null_region_control
assert_pure_kernel infinite_real_projection_control
#print axioms bounded_count_lowerTail
#print axioms exhaustion_volume_tendsto
#print axioms samplingLaw_ae_infinite_region
#print axioms countingMeasureLaw_infinite_region
#print axioms samplingLaw_region_count_law
#print axioms extendedDistinctCount_law
#print axioms region_count_classification
#print axioms adaptive_complement_control
#print axioms simultaneous_all_regions_false
#print axioms proper_infinite_region_control
#print axioms zero_density_infinite_region_control
#print axioms infinite_real_projection_control
end PhysProof.PoissonMinkowskiInfiniteRegion
