/- @dashboard
id: poisson_minkowski_distinct_count
label: Distinct Poisson Event Counts
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_simplicity
desc: Actual distinct events have bounded-region Poisson counts and expected geometric volume.
relevance: Connects the constructed random counting measure to distinct geometric events.
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiSimplicity

/-!
# Distinct retained locations and their expected counts

The retained-location set is the actual range of the sampled finite lists in
all shells. Its intersection with every bounded set is finite, even for samples
with repetitions. The realized counting measure is supported on those locations.
On the previously earned full-probability `GoodSample` event each retained point
has mass exactly one, so bounded distinct-point cardinality equals measure mass.

Real distinct counts are therefore almost everywhere equal to the proved
integrable bounded counts, with expectation density times actual four-volume.
This earns AE strong measurability and integrability on the actual sample space;
no set-valued or arbitrary-Giry measurability shortcut is used. Infinite sets have
the library's junk `ncard = 0`, so cardinality/mass and expectation assertions are
explicitly bounded. Neither the opaque sprinkling proposition nor its legacy
finite configuration/manifold interface is changed.
-/

/- PLAIN
Counting distinct geometric events in a bounded region gives the same answer as
the random counting measure almost surely. Its average is density times the
region's four-volume. Repeated inputs can disagree, but occur with probability
zero under the constructed law. A cloud can still have infinitely many events
in total while every bounded region contains only finitely many.
confidence: 95
breaks: The expectation is for measurable bounded regions in this actual Minkowski
model. It does not identify the legacy finite sprinkling interface or use natural
cardinality as a meaningful count of an infinite set.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiDistinctCount
open PoissonMinkowskiLocallyFinite PoissonMinkowskiSimplicity PoissonMinkowskiBoundedLaw
open Pregeometry.PoissonSpatial (sampleCountingMeasure)
open PoissonMinkowskiCovariance (unitCube unitCube_measurable unitCube_volume)
open PoissonMinkowskiWindowLaw (unitCube_bounded)

/-- The actual locations of every retained index; repeated locations appear only once. -/
def retainedLocations (ω : Sample) : Set Spacetime :=
  Set.range (fun p : Σ n, Fin (ω n).1 => ((ω p.1).2 p.2).val)

#check retainedLocations

theorem retainedLocations_countable (ω : Sample) : (retainedLocations ω).Countable :=
  Set.countable_range _

theorem retainedLocations_measurable (ω : Sample) : MeasurableSet (retainedLocations ω) :=
  (retainedLocations_countable ω).measurableSet

/-- Bounded local finiteness is pointwise and does not depend on the noncollision event. -/
theorem retainedLocations_inter_finite (ω : Sample) (A : Set Spacetime)
    (hb : Bornology.IsBounded A) : (retainedLocations ω ∩ A).Finite := by
  obtain ⟨N, hN⟩ := bounded_cutoff A hb
  let S := ⋃ n : Fin N, Set.range (fun i : Fin (ω n).1 => ((ω n).2 i).val)
  have hS : S.Finite := Set.finite_iUnion (fun _ => Set.finite_range _)
  apply hS.subset
  rintro x ⟨⟨⟨n, i⟩, rfl⟩, hx⟩
  have hn : n < N := by
    have hl := ((ω n).2 i).property.1
    have hu := hN _ hx
    exact_mod_cast (lt_of_le_of_lt hl hu)
  exact Set.mem_iUnion.mpr ⟨⟨n, hn⟩, ⟨i, rfl⟩⟩

/-- All the realized measure is carried by retained locations, with multiplicities unchanged. -/
theorem sampleMeasure_compl_retainedLocations (ω : Sample) :
    sampleMeasure ω (retainedLocations ω)ᶜ = 0 := by
  classical
  have hm := (retainedLocations_measurable ω).compl
  rw [sampleMeasure, Measure.sum_apply _ hm, ENNReal.tsum_eq_zero]
  intro n
  rw [shellMeasure, Measure.map_apply measurable_subtype_coe hm,
    sampleCountingMeasure, Measure.finset_sum_apply]
  apply Finset.sum_eq_zero
  intro i hi
  have hx : ((ω n).2 i).val ∈ retainedLocations ω :=
    ⟨⟨n, ⟨i, Finset.mem_range.mp hi⟩⟩, rfl⟩
  simp [Measure.dirac_apply, hx]

/-- A retained location contributes at least one, even in a sample with duplicates. -/
theorem sampleMeasure_singleton_ge_one (ω : Sample) (x : Spacetime)
    (hx : x ∈ retainedLocations ω) : 1 ≤ sampleMeasure ω {x} := by
  classical
  rcases hx with ⟨⟨n, i⟩, rfl⟩
  rw [sampleMeasure_singleton_of_mem ω n _ ((ω n).2 i).property,
    sampleCountingMeasure, Measure.finset_sum_apply]
  calc
    1 = Measure.dirac ((ω n).2 i) {((ω n).2 i)} := by simp
    _ ≤ ∑ j ∈ Finset.range (ω n).1, Measure.dirac ((ω n).2 j) {((ω n).2 i)} :=
      Finset.single_le_sum (f := fun j => Measure.dirac ((ω n).2 j) {((ω n).2 i)})
        (fun _ _ => zero_le _) (Finset.mem_range.mpr i.isLt)

/-- Exactly one atom at each actual retained location, on the earned certificate. -/
theorem sampleMeasure_singleton_eq_one (ω : Sample) (hω : GoodSample ω)
    (x : Spacetime) (hx : x ∈ retainedLocations ω) : sampleMeasure ω {x} = 1 :=
  le_antisymm (sampleMeasure_simple_of_goodSample ω hω x)
    (sampleMeasure_singleton_ge_one ω x hx)

/-- Natural cardinality of actual distinct locations.
Only bounded uses assert a count interpretation. -/
noncomputable def distinctCount (A : Set Spacetime) (ω : Sample) : ℕ :=
  (retainedLocations ω ∩ A).ncard

#check distinctCount

/-- The cardinality/mass equality holds for every bounded region on the same global event. -/
theorem sampleMeasure_eq_distinctCount (ω : Sample) (hω : GoodSample ω)
    (A : Set Spacetime) (hb : Bornology.IsBounded A) :
    sampleMeasure ω A = (distinctCount A ω : ℝ≥0∞) := by
  classical
  have hf := retainedLocations_inter_finite ω A hb
  have he : sampleMeasure ω (retainedLocations ω ∩ A) = sampleMeasure ω A := by
    rw [Set.inter_comm]
    exact measure_inter_conull (sampleMeasure_compl_retainedLocations ω)
  rw [← he, distinctCount, Set.ncard_eq_toFinset_card _ hf]
  calc
    sampleMeasure ω (retainedLocations ω ∩ A) = sampleMeasure ω hf.toFinset :=
      congrArg (sampleMeasure ω) hf.coe_toFinset.symm
    _ = ∑ x ∈ hf.toFinset, sampleMeasure ω {x} := sum_measure_singleton.symm
    _ = ∑ _x ∈ hf.toFinset, (1 : ℝ≥0∞) := by
      apply Finset.sum_congr rfl
      intro x hx
      exact sampleMeasure_singleton_eq_one ω hω x (hf.mem_toFinset.mp hx).1
    _ = _ := by simp

theorem distinctCount_eq_measureReal (ω : Sample) (hω : GoodSample ω)
    (A : Set Spacetime) (hb : Bornology.IsBounded A) :
    (distinctCount A ω : ℝ) = (sampleMeasure ω).real A := by
  rw [measureReal_def, sampleMeasure_eq_distinctCount ω hω A hb, ENNReal.toReal_natCast]

/-- A simultaneous bounded-region conclusion on the actual probability space. -/
theorem samplingLaw_ae_distinctCount (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ A : Set Spacetime, Bornology.IsBounded A →
      (distinctCount A ω : ℝ) = (sampleMeasure ω).real A :=
  (samplingLaw_ae_goodSample ρ).mono fun ω hω A hb =>
    distinctCount_eq_measureReal ω hω A hb

/-- Integrability and AE strong measurability follow from the earned finite-cutoff count. -/
theorem distinctCount_integrable (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    Integrable (fun ω => (distinctCount A ω : ℝ)) (samplingLaw ρ) :=
  (bounded_count_integrable ρ A hA hb).congr
    ((samplingLaw_ae_distinctCount ρ).mono (fun _ h => (h A hb).symm))

/-- Expected number of distinct events equals density times actual geometric four-volume. -/
theorem expected_distinctCount (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (∫ ω, (distinctCount A ω : ℝ) ∂samplingLaw ρ) = (ρ : ℝ) * volume.real A := by
  rw [integral_congr_ae ((samplingLaw_ae_distinctCount ρ).mono (fun _ h => h A hb))]
  exact expected_bounded_count ρ A hA hb

/-- The actual distinct count also has the established Poisson law. -/
theorem distinctCount_law (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (samplingLaw ρ).map (fun ω => (distinctCount A ω : ℝ)) =
      (poissonMeasure (ρ * (volume A).toNNReal)).map (fun n : ℕ => (n : ℝ)) := by
  rw [Measure.map_congr ((samplingLaw_ae_distinctCount ρ).mono (fun _ h => h A hb))]
  exact bounded_count_law ρ A hA hb

/-- A zero sample measure forces the actual retained-location set to be empty. -/
theorem retainedLocations_eq_empty_of_measure_zero (ω : Sample) (hω : sampleMeasure ω = 0) :
    retainedLocations ω = ∅ := by
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro x hx
  have h := sampleMeasure_singleton_ge_one ω x hx
  rw [hω] at h
  simp at h

/-- Zero density gives no retained locations almost surely, not merely zero real expectation. -/
theorem zero_density_retainedLocations :
    ∀ᵐ ω ∂samplingLaw 0, retainedLocations ω = ∅ :=
  samplingLaw_zero_measure.mono retainedLocations_eq_empty_of_measure_zero

/-- Positive density gives a positive expected distinct count in the actual unit cube. -/
theorem expected_distinctCount_unitCube (ρ : ℝ≥0) :
    (∫ ω, (distinctCount unitCube ω : ℝ) ∂samplingLaw ρ) = (ρ : ℝ) := by
  rw [expected_distinctCount ρ unitCube unitCube_measurable unitCube_bounded]
  simp [measureReal_def, unitCube_volume]

/-- There is positive probability of exactly one distinct event in the volume-one cube. -/
theorem distinctCount_unitCube_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ((samplingLaw ρ).map (fun ω => (distinctCount unitCube ω : ℝ))).real {1} := by
  rw [distinctCount_law ρ unitCube unitCube_measurable unitCube_bounded,
    unitCube_volume, ENNReal.toNNReal_one, mul_one]
  rw [measureReal_def, Measure.map_apply (measurable_of_countable _) (measurableSet_singleton 1)]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' ({1} : Set ℝ) = {1} := by
    ext n
    simp
  rw [he]
  exact poissonMeasure_real_singleton_pos 1 hρ

/-- Duplicates are genuinely possible in the unchanged sample type. -/
theorem duplicate_retainedLocations : retainedLocations duplicateSample = {(shellPoint 0).val} := by
  ext x
  constructor
  · rintro ⟨⟨n, i⟩, rfl⟩
    have hn : n = 0 := by
      by_contra hn
      have hi := i.isLt
      simp [duplicateSample, hn] at hi
    subst n
    rfl
  · intro hx
    have he : x = (shellPoint 0).val := hx
    subst x
    exact ⟨⟨0, ⟨0, by simp [duplicateSample]⟩⟩, rfl⟩

/-- In the explicit duplicate sample one distinct point has counting-measure mass two. -/
theorem duplicate_distinction :
    distinctCount {(shellPoint 0).val} duplicateSample = 1 ∧
      sampleMeasure duplicateSample {(shellPoint 0).val} = 2 := by
  refine ⟨?_, duplicateSample_mass_two⟩
  simp [distinctCount, duplicate_retainedLocations]

/-- The one-per-shell sample has infinitely many distinct retained locations. -/
theorem onePerShell_locations_infinite : (retainedLocations onePerShell).Infinite := by
  have hi : Function.Injective (fun n : ℕ => (shellPoint n).val) := by
    intro n m he
    by_contra hnm
    change (shellPoint n).val = (shellPoint m).val at he
    exact Set.disjoint_left.1 (shell_disjoint hnm) (shellPoint n).property
      (he.symm ▸ (shellPoint m).property)
  apply (Set.infinite_range_of_injective hi).mono
  rintro x ⟨n, rfl⟩
  exact ⟨⟨n, ⟨0, by simp [onePerShell]⟩⟩, rfl⟩

/-- Bounded genuine counts coexist with infinite total mass; global ncard would lose this. -/
theorem infinite_total_boundary :
    (∀ A : Set Spacetime, Bornology.IsBounded A →
      (retainedLocations onePerShell ∩ A).Finite ∧
        sampleMeasure onePerShell A = (distinctCount A onePerShell : ℝ≥0∞)) ∧
    (retainedLocations onePerShell).Infinite ∧
    distinctCount Set.univ onePerShell = 0 ∧
    sampleMeasure onePerShell Set.univ = ∞ := by
  refine ⟨fun A hb => ⟨retainedLocations_inter_finite _ A hb,
    sampleMeasure_eq_distinctCount _ onePerShell_goodSample A hb⟩,
    onePerShell_locations_infinite, ?_, onePerShell_infinite_mass⟩
  simpa [distinctCount] using onePerShell_locations_infinite.ncard

example : (∫ ω, (distinctCount unitCube ω : ℝ) ∂samplingLaw 1) = 1 := by
  simpa using expected_distinctCount_unitCube 1

example : 0 < ((samplingLaw 1).map (fun ω => (distinctCount unitCube ω : ℝ))).real {1} :=
  distinctCount_unitCube_one_pos 1 (by norm_num)

assert_pure_kernel retainedLocations_inter_finite
assert_pure_kernel sampleMeasure_compl_retainedLocations
assert_pure_kernel sampleMeasure_singleton_eq_one
assert_pure_kernel sampleMeasure_eq_distinctCount
assert_pure_kernel samplingLaw_ae_distinctCount
assert_pure_kernel distinctCount_integrable
assert_pure_kernel expected_distinctCount
assert_pure_kernel distinctCount_law
assert_pure_kernel zero_density_retainedLocations
assert_pure_kernel expected_distinctCount_unitCube
assert_pure_kernel distinctCount_unitCube_one_pos
assert_pure_kernel duplicate_distinction
assert_pure_kernel onePerShell_locations_infinite
assert_pure_kernel infinite_total_boundary

#print axioms sampleMeasure_eq_distinctCount
#print axioms distinctCount_integrable
#print axioms expected_distinctCount
#print axioms duplicate_distinction
#print axioms infinite_total_boundary

end PhysProof.PoissonMinkowskiDistinctCount
