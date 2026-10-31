/- @dashboard
id: poisson_minkowski_simplicity
label: Global Minkowski Poisson Noncollision
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_lorentz_law, finite_spatial_poisson_noncollision
desc: The infinite sample almost surely has distinct retained locations and unit atoms.
relevance: Earns global simplicity without changing the multiplicity-retaining sample definition.
diffRationale: Uses a measurable countable certificate and pointwise disjoint-shell support.
ref: Mathlib countable almost-everywhere intersections and measurable subtype measures
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/OuterMeasure/AE.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiLorentzLaw
import PhysProof.Foundations.Pregeometry.PoissonSpatialNoncollision

/-!
# Global simplicity of the actual infinite-volume sample

Normalized geometric shell volumes are atomless. The finite noncollision theorem
therefore holds on every shell, simultaneously almost surely by a countable
intersection. A measurable certificate uses only natural shell and placement
indices. Disjoint shell subtypes prohibit cross-shell collisions pointwise, so
all retained locations are distinct and every singleton mass is at most one.
The universal point quantifier is inside the almost-sure statement; no
uncountable intersection of pointwise probability-one events is used.

Positive two-shell probability, a simple sample with infinite total mass, and an
explicit duplicate sample test the content. The unchanged sample type permits
collisions; the proof excludes them almost surely under the actual law. Zero
density yields the actual zero sample measure almost surely. No measurability
of the uncountable simplicity predicate on arbitrary Giry measures is assumed,
and no pushforward-law almost-sure simplicity statement is asserted here.
All predecessor sources and opaque sprinkling interfaces are preserved.
-/

/- PLAIN
Almost every infinite cloud has no repeated point, even across its infinitely
many sampling bands. A countable measurable certificate establishes this for
all points at once. This allows infinite clouds: an explicit example has one
point in every band and infinite total mass. Deliberately repeated inputs still
count twice, so the result comes from the probability law, not a changed definition.
confidence: 95
breaks: This is a statement on the actual sampling space. A separate measurability
argument is needed to state uncountable simplicity directly on arbitrary measure laws.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiSimplicity
open PoissonMinkowskiLocallyFinite
open Pregeometry.PoissonSpatial (spatialLaw_ae_noCollisions
  sampleCountingMeasure_singleton_le_one_of_injective sampleCountingMeasure
  sampleCountingMeasure_total_mass finiteVolumeLaw)

/-- Geometric volume on each shell has no point masses. -/
instance shellVolume_noAtoms (n : ℕ) : NullSingletonClass (shellVolume n) where
  measure_singleton x := by
    rw [shellVolume, comap_subtype_coe_apply (shell_measurable n)]
    simp

/-- Normalizing finite shell volume preserves the absence of point masses. -/
instance shellPlacement_noAtoms (n : ℕ) :
    NullSingletonClass ((shellVolume n Set.univ)⁻¹ • shellVolume n) where
  measure_singleton x := by
    rw [Measure.smul_apply]
    simp

/-- A countable coordinate certificate, not an uncountable intersection over spacetime. -/
def GoodSample (ω : Sample) : Prop :=
  ∀ n i j : ℕ, i < (ω n).1 → j < (ω n).1 → (ω n).2 i = (ω n).2 j → i = j

#check GoodSample

theorem goodSample_measurable : MeasurableSet {ω : Sample | GoodSample ω} := by
  simp only [GoodSample, Set.setOf_forall]
  refine MeasurableSet.iInter (fun n => MeasurableSet.iInter (fun i =>
    MeasurableSet.iInter (fun j => ?_)))
  have hm := measurable_fst.comp (measurable_pi_apply n : Measurable (fun ω : Sample => ω n))
  have hp (k : ℕ) : Measurable (fun ω : Sample => (ω n).2 k) :=
    (measurable_pi_apply k).comp (measurable_snd.comp (measurable_pi_apply n))
  exact (measurableSet_lt measurable_const hm).imp
    ((measurableSet_lt measurable_const hm).imp
      ((measurableSet_eq_fun (hp i) (hp j)).imp (MeasurableSet.const (i = j))))

theorem goodSample_iff (ω : Sample) :
    GoodSample ω ↔ ∀ n, Function.Injective (fun i : Fin (ω n).1 => (ω n).2 i) := by
  constructor
  · intro h n i j hij
    exact Fin.ext (h n i j i.isLt j.isLt hij)
  · intro h n i j hi hj hij
    exact congrArg Fin.val (h n (show
      (ω n).2 (⟨i, hi⟩ : Fin (ω n).1) = (ω n).2 (⟨j, hj⟩ : Fin (ω n).1) from hij))

/-- Each actual shell law has no repeated retained location almost surely. -/
theorem shellLaw_ae_noCollisions (ρ : ℝ≥0) (n : ℕ) :
    ∀ᵐ s ∂shellLaw ρ n, Function.Injective (fun i : Fin s.1 => s.2 i) := by
  exact spatialLaw_ae_noCollisions (ρ * (shellVolume n Set.univ).toNNReal)
    ((shellVolume n Set.univ)⁻¹ • shellVolume n)

/-- One measurable event certifies all countably many shells simultaneously. -/
theorem samplingLaw_ae_goodSample (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, GoodSample ω := by
  have h (n : ℕ) : ∀ᵐ ω ∂samplingLaw ρ,
      Function.Injective (fun i : Fin (ω n).1 => (ω n).2 i) :=
    (measurePreserving_eval_infinitePi (shellLaw ρ) n).quasiMeasurePreserving.ae
      (shellLaw_ae_noCollisions ρ n)
  exact (ae_all_iff.2 h).mono fun ω hω => (goodSample_iff ω).2 hω

/-- Disjoint shell membership excludes all cross-shell collisions, pointwise. -/
theorem retained_injective_of_goodSample (ω : Sample) (hω : GoodSample ω) :
    Function.Injective (fun p : Σ n, Fin (ω n).1 => ((ω p.1).2 p.2).val) := by
  rintro ⟨n, i⟩ ⟨m, j⟩ he
  change ((ω n).2 i).val = ((ω m).2 j).val at he
  have hnm : n = m := by
    by_contra hnm
    apply Set.disjoint_left.1 (shell_disjoint hnm) ((ω n).2 i).property
    rw [he]
    exact ((ω m).2 j).property
  subst m
  have hij : i = j := (goodSample_iff ω).1 hω n (Subtype.ext he)
  cases hij
  rfl

/-- All retained points in the entire infinite sample are simultaneously distinct. -/
theorem samplingLaw_ae_retained_injective (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ,
      Function.Injective (fun p : Σ n, Fin (ω n).1 => ((ω p.1).2 p.2).val) :=
  (samplingLaw_ae_goodSample ρ).mono retained_injective_of_goodSample

/-- At a point of one shell, every other shell contributes exactly zero mass. -/
theorem sampleMeasure_singleton_of_mem (ω : Sample) (n : ℕ)
    (x : Spacetime) (hx : x ∈ shell n) :
    sampleMeasure ω {x} = sampleCountingMeasure (ω n) {⟨x, hx⟩} := by
  rw [sampleMeasure, Measure.sum_apply _ (measurableSet_singleton x), tsum_eq_single n]
  · rw [shellMeasure, Measure.map_apply measurable_subtype_coe (measurableSet_singleton x)]
    congr 1
    ext y
    simp only [Set.mem_preimage, Set.mem_singleton_iff, Subtype.ext_iff]
  · intro m hmn
    rw [shellMeasure, Measure.map_apply measurable_subtype_coe (measurableSet_singleton x)]
    have he : (Subtype.val : shell m → Spacetime) ⁻¹' {x} = ∅ := by
      apply Set.eq_empty_iff_forall_notMem.2
      intro y hy
      have hyx : y.val = x := hy
      exact Set.disjoint_left.1 (shell_disjoint hmn) y.property (hyx.symm ▸ hx)
    rw [he, measure_empty]

theorem sampleMeasure_simple_of_goodSample (ω : Sample) (hω : GoodSample ω) :
    ∀ x : Spacetime, sampleMeasure ω {x} ≤ 1 := by
  intro x
  obtain ⟨n, hx⟩ := shell_cover x
  rw [sampleMeasure_singleton_of_mem ω n x hx]
  exact sampleCountingMeasure_singleton_le_one_of_injective (ω n)
    ((goodSample_iff ω).1 hω n) ⟨x, hx⟩

/-- The universal point quantifier is inside the almost-sure conclusion. -/
theorem samplingLaw_ae_simple (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ x : Spacetime, sampleMeasure ω {x} ≤ 1 :=
  (samplingLaw_ae_goodSample ρ).mono sampleMeasure_simple_of_goodSample

/-- The measurable global certificate retains the positive two-shell probability. -/
theorem goodSample_two_shells_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < samplingLaw ρ {ω | GoodSample ω ∧ sampleMeasure ω (shell 0) = 1 ∧
      sampleMeasure ω (shell 1) = 1} := by
  have he : {ω | GoodSample ω ∧ sampleMeasure ω (shell 0) = 1 ∧
      sampleMeasure ω (shell 1) = 1} =ᵐ[samplingLaw ρ]
      {ω | sampleMeasure ω (shell 0) = 1 ∧ sampleMeasure ω (shell 1) = 1} :=
    (samplingLaw_ae_goodSample ρ).mono fun ω hω => by
      exact propext (and_iff_right hω)
  rw [measure_congr he]
  exact two_shells_one_pos ρ hρ

/-- A concrete choice of a point in the interior of each shell. -/
noncomputable def shellPoint (n : ℕ) : shell n := Classical.choice (by
  obtain ⟨x, hx⟩ := exists_norm_eq Spacetime (show 0 ≤ (n : ℝ) + 1 / 2 by positivity)
  refine ⟨⟨x, ?_⟩⟩
  change (n : ℝ) ≤ ‖x‖ ∧ ‖x‖ < n + 1
  rw [hx]
  constructor <;> linarith)

/-- A genuine sample with one retained point in every shell. -/
noncomputable def onePerShell : Sample := fun n => (1, fun _ => shellPoint n)

#check onePerShell

theorem onePerShell_goodSample : GoodSample onePerShell := by
  apply (goodSample_iff onePerShell).2
  intro n
  change Function.Injective (fun i : Fin 1 => (onePerShell n).2 i)
  exact fun i j _ => Subsingleton.elim i j

theorem onePerShell_infinite_mass : sampleMeasure onePerShell Set.univ = ∞ := by
  simp only [sampleMeasure, Measure.sum_apply _ MeasurableSet.univ, shellMeasure,
    Measure.map_apply measurable_subtype_coe MeasurableSet.univ, Set.preimage_univ,
    sampleCountingMeasure_total_mass, onePerShell]
  exact ENNReal.tsum_const_eq_top_of_ne_zero (by norm_num)

/-- Simplicity is compatible with infinite total mass, not confined to finite samples. -/
theorem simple_infinite_sample :
    (∀ x : Spacetime, sampleMeasure onePerShell {x} ≤ 1) ∧
      sampleMeasure onePerShell Set.univ = ∞ :=
  ⟨sampleMeasure_simple_of_goodSample onePerShell onePerShell_goodSample,
    onePerShell_infinite_mass⟩

/-- The unchanged sample type also permits two copies of one retained point. -/
noncomputable def duplicateSample : Sample :=
  fun n => (if n = 0 then 2 else 0, fun _ => shellPoint n)

#check duplicateSample

theorem duplicateSample_mass_two :
    sampleMeasure duplicateSample {(shellPoint 0).val} = 2 := by
  rw [sampleMeasure_singleton_of_mem duplicateSample 0 _ (shellPoint 0).property]
  simp [sampleCountingMeasure, duplicateSample]

theorem duplicateSample_not_simple :
    ¬ ∀ x : Spacetime, sampleMeasure duplicateSample {x} ≤ 1 := by
  intro h
  have hh := h (shellPoint 0).val
  rw [duplicateSample_mass_two] at hh
  norm_num at hh

/-- Zero density yields the actual zero measure almost surely on the sampling space. -/
theorem samplingLaw_zero_measure :
    ∀ᵐ ω ∂samplingLaw 0, sampleMeasure ω = 0 := by
  have hm : MeasurableSet {ν : Measure Spacetime | ν Set.univ = 0} :=
    measurableSet_eq_fun (Measure.measurable_coe MeasurableSet.univ) measurable_const
  have h : ∀ᵐ ν ∂countingMeasureLaw 0, ν Set.univ = 0 := by
    rw [PoissonMinkowskiLorentzLaw.countingMeasureLaw_zero]
    exact (ae_dirac_iff hm).2 (by simp)
  have hs := ae_of_ae_map sampleMeasure_measurable.aemeasurable h
  simpa only [Measure.measure_univ_eq_zero] using hs

example : 0 < samplingLaw 1 {ω | GoodSample ω ∧ sampleMeasure ω (shell 0) = 1 ∧
    sampleMeasure ω (shell 1) = 1} := goodSample_two_shells_pos 1 (by norm_num)

assert_pure_kernel goodSample_measurable
assert_pure_kernel samplingLaw_ae_goodSample
assert_pure_kernel samplingLaw_ae_retained_injective
assert_pure_kernel sampleMeasure_singleton_of_mem
assert_pure_kernel samplingLaw_ae_simple
assert_pure_kernel goodSample_two_shells_pos
assert_pure_kernel onePerShell_goodSample
assert_pure_kernel simple_infinite_sample
assert_pure_kernel duplicateSample_mass_two
assert_pure_kernel duplicateSample_not_simple
assert_pure_kernel samplingLaw_zero_measure

#print axioms goodSample_measurable
#print axioms samplingLaw_ae_simple
#print axioms simple_infinite_sample
#print axioms duplicateSample_mass_two
#print axioms samplingLaw_zero_measure

end PhysProof.PoissonMinkowskiSimplicity
