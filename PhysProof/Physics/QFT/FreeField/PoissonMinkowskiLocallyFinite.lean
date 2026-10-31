/- @dashboard
id: poisson_minkowski_locally_finite
label: Locally Finite Minkowski Poisson Sampling
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_covariance
desc: Independent finite-volume shell samples form a measurable locally finite counting measure.
relevance: Constructs an infinite-volume random measure with the actual compact-region intensity.
diffRationale: Proves a disjoint geometric partition, pointwise local finiteness and integrability.
ref: Mathlib infinitePi and locally finite measures
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Probability/ProductMeasure.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiCovariance
import Mathlib.Analysis.Normed.Module.RCLike.Real

/-!
# A locally finite random counting measure on Minkowski coordinates

Partition actual four-dimensional coordinate space into half-open radial shells.
Each shell has its actual finite positive Lebesgue volume and carries the existing
finite-volume Poisson sample. Positions live in the shell subtype, so every
realization is locally finite, not merely almost every realization. Independent
shell samples are combined by a countable sum of actual Dirac counting measures.
Compact counts are natural numbers and integrable, with mean density times volume.

The radial partition is an auxiliary Euclidean construction. This leaf does not
assert partition independence, arbitrary-region Poisson laws, global Lorentz
covariance, simplicity or causal-order properties. Those require further proofs.
Existing opaque sprinkling declarations and finite-volume laws are unchanged.
-/

/- PLAIN
Divide space into concentric bands and draw a finite cloud independently in each.
Every bounded viewing window meets only finitely many bands, so its count is finite
for every draw. Averaging those finitely many contributions recovers its volume.
confidence: 95
breaks: The bands choose coordinates; invariance of the complete random law and
absence of repeated positions are separate mathematical claims.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiLocallyFinite
open Pregeometry.PoissonSpatial

abbrev Spacetime := EuclideanSpace ℝ (Fin 4)

/-- The half-open shell with integer inner and outer radii. -/
def shell (n : ℕ) : Set Spacetime := {x | (n : ℝ) ≤ ‖x‖ ∧ ‖x‖ < n + 1}

theorem shell_measurable (n : ℕ) : MeasurableSet (shell n) :=
  (measurableSet_le measurable_const continuous_norm.measurable).inter
    (measurableSet_lt continuous_norm.measurable measurable_const)

theorem shell_disjoint : Pairwise (fun n m => Disjoint (shell n) (shell m)) := by
  intro n m hnm
  apply Set.disjoint_left.2
  intro x hx hy
  rcases lt_or_gt_of_ne hnm with h | h
  · have : (n : ℝ) + 1 ≤ m := by exact_mod_cast h
    exact (not_lt_of_ge (le_trans this hy.1)) hx.2
  · have : (m : ℝ) + 1 ≤ n := by exact_mod_cast h
    exact (not_lt_of_ge (le_trans this hx.1)) hy.2

theorem shell_cover (x : Spacetime) : ∃ n, x ∈ shell n :=
  ⟨⌊‖x‖⌋₊, Nat.floor_le (norm_nonneg x), Nat.lt_floor_add_one ‖x‖⟩

theorem shell_volume_pos (n : ℕ) : 0 < volume (shell n) := by
  let U : Set Spacetime := {x | (n : ℝ) < ‖x‖ ∧ ‖x‖ < n + 1}
  have ho : IsOpen U := (isOpen_lt continuous_const continuous_norm).inter
    (isOpen_lt continuous_norm continuous_const)
  obtain ⟨x, hx⟩ := exists_norm_eq Spacetime (show 0 ≤ (n : ℝ) + 1 / 2 by positivity)
  have hU : U.Nonempty := ⟨x, by change _ < ‖x‖ ∧ ‖x‖ < _; rw [hx]; constructor <;> linarith⟩
  exact lt_of_lt_of_le (ho.measure_pos volume hU)
    (measure_mono (fun _ h => ⟨h.1.le, h.2⟩))

theorem shell_volume_lt_top (n : ℕ) : volume (shell n) < ∞ := by
  apply lt_of_le_of_lt (measure_mono (t := Metric.closedBall (0 : Spacetime) (n + 1)) ?_)
    (isCompact_closedBall (0 : Spacetime) (n + 1)).measure_lt_top
  intro x hx
  simpa using hx.2.le

/-- Actual ambient Lebesgue volume transported to the measurable shell subtype. -/
noncomputable def shellVolume (n : ℕ) : Measure (shell n) :=
  Measure.comap Subtype.val volume

theorem shellVolume_univ (n : ℕ) : shellVolume n Set.univ = volume (shell n) := by
  rw [shellVolume, comap_subtype_coe_apply (shell_measurable n)]
  simp

instance shellVolume_finite (n : ℕ) : IsFiniteMeasure (shellVolume n) :=
  ⟨by rw [shellVolume_univ]; exact shell_volume_lt_top n⟩

instance shellVolume_neZero (n : ℕ) : NeZero (shellVolume n) := by
  constructor
  intro h
  have := shell_volume_pos n
  rw [← shellVolume_univ, h] at this
  simp at this

theorem shellVolume_region (n : ℕ) (A : Set Spacetime) :
    shellVolume n (Subtype.val ⁻¹' A) = volume (A ∩ shell n) := by
  rw [shellVolume, comap_subtype_coe_apply (shell_measurable n),
    Set.image_preimage_eq_inter_range, Subtype.range_coe]

/-- A sample in one shell, with every position carrying its shell membership. -/
abbrev ShellSample (n : ℕ) := ℕ × (ℕ → shell n)

/-- All shell samples; no global finiteness predicate is assumed in this type. -/
abbrev Sample := (n : ℕ) → ShellSample n

/-- The genuine finite-volume spatial law on one shell. -/
noncomputable def shellLaw (ρ : ℝ≥0) (n : ℕ) : Measure (ShellSample n) :=
  finiteVolumeLaw ρ (shellVolume n)

instance shellLaw_probability (ρ : ℝ≥0) (n : ℕ) : IsProbabilityMeasure (shellLaw ρ n) :=
  inferInstanceAs (IsProbabilityMeasure (finiteVolumeLaw ρ (shellVolume n)))

/-- Countably many independent shell samples. -/
noncomputable def samplingLaw (ρ : ℝ≥0) : Measure Sample := Measure.infinitePi (shellLaw ρ)

instance samplingLaw_probability (ρ : ℝ≥0) : IsProbabilityMeasure (samplingLaw ρ) :=
  inferInstanceAs (IsProbabilityMeasure (Measure.infinitePi (shellLaw ρ)))

theorem shells_independent (ρ : ℝ≥0) :
    iIndepFun (fun n (ω : Sample) => ω n) (samplingLaw ρ) :=
  iIndepFun_infinitePi (fun _ => measurable_id)

/-- A shell's finite counting measure embedded into actual spacetime. -/
noncomputable def shellMeasure (ω : Sample) (n : ℕ) : Measure Spacetime :=
  (sampleCountingMeasure (ω n)).map Subtype.val

instance shellMeasure_finite (ω : Sample) (n : ℕ) : IsFiniteMeasure (shellMeasure ω n) := by
  unfold shellMeasure
  infer_instance

/-- The realized infinite-volume counting measure, retaining multiplicities. -/
noncomputable def sampleMeasure (ω : Sample) : Measure Spacetime :=
  Measure.sum (shellMeasure ω)

#check sampleMeasure

theorem sampleMeasure_measurable : Measurable sampleMeasure := by
  apply Measure.measurable_of_measurable_coe
  intro A hA
  simp only [sampleMeasure, Measure.sum_apply _ hA]
  exact Measurable.ennreal_tsum (fun n => (Measure.measurable_coe hA).comp
    ((Measure.measurable_map _ measurable_subtype_coe).comp
      (sampleCountingMeasure_measurable.comp (measurable_pi_apply n))))

theorem bounded_cutoff (A : Set Spacetime) (hA : Bornology.IsBounded A) :
    ∃ N : ℕ, ∀ x ∈ A, ‖x‖ < N := by
  obtain ⟨r, hr⟩ := hA.subset_closedBall (0 : Spacetime)
  obtain ⟨N, hN⟩ := exists_nat_gt r
  exact ⟨N, fun x hx => lt_of_le_of_lt (by simpa using hr hx) hN⟩

theorem shellMeasure_zero_of_cutoff (ω : Sample) (A : Set Spacetime)
    (hA : MeasurableSet A) (N n : ℕ) (hN : ∀ x ∈ A, ‖x‖ < N) (hn : N ≤ n) :
    shellMeasure ω n A = 0 := by
  rw [shellMeasure, Measure.map_apply measurable_subtype_coe hA]
  have he : (Subtype.val : shell n → Spacetime) ⁻¹' A = ∅ := by
    apply Set.eq_empty_iff_forall_notMem.2
    intro x hx
    have hl := x.property.1
    have hu := hN x.val hx
    have : (N : ℝ) ≤ n := by exact_mod_cast hn
    linarith
  rw [he, measure_empty]

theorem sampleMeasure_apply_bounded (ω : Sample) (A : Set Spacetime)
    (hA : MeasurableSet A) (N : ℕ) (hN : ∀ x ∈ A, ‖x‖ < N) :
    sampleMeasure ω A = ∑ n ∈ Finset.range N, shellMeasure ω n A := by
  rw [sampleMeasure, Measure.sum_apply _ hA]
  apply tsum_eq_sum
  intro n hn
  exact shellMeasure_zero_of_cutoff ω A hA N n hN (by simpa using hn)

theorem sampleMeasure_real_bounded (ω : Sample) (A : Set Spacetime)
    (hA : MeasurableSet A) (N : ℕ) (hN : ∀ x ∈ A, ‖x‖ < N) :
    (sampleMeasure ω).real A =
      ∑ n ∈ Finset.range N, countIn (Subtype.val ⁻¹' A) (ω n) := by
  rw [measureReal_def, sampleMeasure_apply_bounded ω A hA N hN,
    ENNReal.toReal_sum (fun n _ => measure_ne_top (shellMeasure ω n) A)]
  apply Finset.sum_congr rfl
  intro n _
  rw [shellMeasure, Measure.map_apply measurable_subtype_coe hA]
  exact sampleCountingMeasure_eval (ω n) _ (measurable_subtype_coe hA)

/-- A bounded measurable region has finite mass for every realization. -/
theorem sampleMeasure_bounded_lt_top (ω : Sample) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) : sampleMeasure ω A < ∞ := by
  obtain ⟨N, hN⟩ := bounded_cutoff A hb
  rw [sampleMeasure_apply_bounded ω A hA N hN]
  exact ENNReal.sum_lt_top.2 (fun n _ => measure_lt_top (shellMeasure ω n) A)

instance sampleMeasure_finiteOnCompacts (ω : Sample) :
    IsFiniteMeasureOnCompacts (sampleMeasure ω) :=
  ⟨fun _ hK => sampleMeasure_bounded_lt_top ω _ hK.measurableSet hK.isBounded⟩

/-- Local finiteness is proved for every sample, without an almost-everywhere exception. -/
theorem sampleMeasure_isLocallyFinite (ω : Sample) :
    IsLocallyFiniteMeasure (sampleMeasure ω) := inferInstance

/-- Compact mass is an actual natural-number count, with multiplicity. -/
theorem sampleMeasure_compact_count (ω : Sample) (K : Set Spacetime) (hK : IsCompact K) :
    ∃ n : ℕ, sampleMeasure ω K = n := by
  classical
  obtain ⟨N, hN⟩ := bounded_cutoff K hK.isBounded
  refine ⟨∑ n ∈ Finset.range N,
    ((Finset.range (ω n).1).filter (fun i => ((ω n).2 i).val ∈ K)).card, ?_⟩
  apply (ENNReal.toReal_eq_toReal_iff' hK.measure_ne_top (by simp)).mp
  change (sampleMeasure ω).real K = _
  rw [sampleMeasure_real_bounded ω K hK.measurableSet N hN]
  rw [ENNReal.toReal_natCast]
  simp only [Nat.cast_sum]
  apply Finset.sum_congr rfl
  intro n _
  exact countIn_eq_card _ _

/-- The measure-valued probability law for the actual infinite-volume sample. -/
noncomputable def countingMeasureLaw (ρ : ℝ≥0) : Measure (Measure Spacetime) :=
  (samplingLaw ρ).map sampleMeasure

instance countingMeasureLaw_probability (ρ : ℝ≥0) :
    IsProbabilityMeasure (countingMeasureLaw ρ) :=
  inferInstanceAs (IsProbabilityMeasure ((samplingLaw ρ).map sampleMeasure))

/-- Each coordinate's regional count is integrable under the full independent product. -/
theorem shell_count_integrable (ρ : ℝ≥0) (n : ℕ) (A : Set Spacetime)
    (hA : MeasurableSet A) :
    Integrable (fun ω : Sample => countIn (Subtype.val ⁻¹' A) (ω n)) (samplingLaw ρ) :=
  (measurePreserving_eval_infinitePi (shellLaw ρ) n).integrable_comp_of_integrable
    (finiteVolume_count_integrable ρ (shellVolume n) _ (measurable_subtype_coe hA))

/-- Integrability is earned by a finite sum before the compact-count expectation is used. -/
theorem compact_count_integrable (ρ : ℝ≥0) (K : Set Spacetime) (hK : IsCompact K) :
    Integrable (fun ω => (sampleMeasure ω).real K) (samplingLaw ρ) := by
  obtain ⟨N, hN⟩ := bounded_cutoff K hK.isBounded
  have he : (fun ω => (sampleMeasure ω).real K) =
      fun ω => ∑ n ∈ Finset.range N, countIn (Subtype.val ⁻¹' K) (ω n) :=
    funext (fun ω => sampleMeasure_real_bounded ω K hK.measurableSet N hN)
  rw [he]
  exact integrable_finsetSum _ (fun n _ => shell_count_integrable ρ n K hK.measurableSet)

theorem expected_shell_count (ρ : ℝ≥0) (n : ℕ) (A : Set Spacetime)
    (hA : MeasurableSet A) :
    (∫ ω : Sample, countIn (Subtype.val ⁻¹' A) (ω n) ∂samplingLaw ρ) =
      (ρ : ℝ) * volume.real (A ∩ shell n) := by
  rw [← integral_map_of_stronglyMeasurable (measurable_pi_apply n)
    (countIn_measurable _ (measurable_subtype_coe hA)).stronglyMeasurable]
  rw [samplingLaw, Measure.infinitePi_map_eval, shellLaw,
    expected_count_volume ρ (shellVolume n) _ (measurable_subtype_coe hA)]
  rw [measureReal_def, shellVolume_region]
  rfl

theorem bounded_partition (A : Set Spacetime) (N : ℕ) (hN : ∀ x ∈ A, ‖x‖ < N) :
    A = ⋃ n ∈ Finset.range N, A ∩ shell n := by
  ext x
  constructor
  · intro hx
    obtain ⟨n, hn⟩ := shell_cover x
    have hnN : n < N := by exact_mod_cast lt_of_le_of_lt hn.1 (hN x hx)
    exact Set.mem_iUnion.2 ⟨n, Set.mem_iUnion.2 ⟨Finset.mem_range.2 hnN, hx, hn⟩⟩
  · intro hx
    obtain ⟨n, _, hx, _⟩ := Set.mem_iUnion.1 hx |>.imp (fun n h =>
      Set.mem_iUnion.1 h)
    exact hx

theorem compact_volume_partition (K : Set Spacetime) (hK : IsCompact K)
    (N : ℕ) (hN : ∀ x ∈ K, ‖x‖ < N) :
    volume.real K = ∑ n ∈ Finset.range N, volume.real (K ∩ shell n) := by
  conv_lhs => rw [bounded_partition K N hN]
  apply measureReal_biUnion_finset
  · intro n _ m _ hnm
    exact (shell_disjoint hnm).mono Set.inter_subset_right Set.inter_subset_right
  · intro n _
    exact hK.measurableSet.inter (shell_measurable n)
  · intro n _
    exact ne_top_of_le_ne_top hK.measure_ne_top (measure_mono Set.inter_subset_left)

/-- The constructed infinite-volume measure has the exact compact-region intensity. -/
theorem expected_compact_count (ρ : ℝ≥0) (K : Set Spacetime) (hK : IsCompact K) :
    (∫ ω, (sampleMeasure ω).real K ∂samplingLaw ρ) = (ρ : ℝ) * volume.real K := by
  obtain ⟨N, hN⟩ := bounded_cutoff K hK.isBounded
  have he : (fun ω => (sampleMeasure ω).real K) =
      fun ω => ∑ n ∈ Finset.range N, countIn (Subtype.val ⁻¹' K) (ω n) :=
    funext (fun ω => sampleMeasure_real_bounded ω K hK.measurableSet N hN)
  rw [he, integral_finsetSum _ (fun n _ => shell_count_integrable ρ n K hK.measurableSet)]
  simp_rw [expected_shell_count ρ _ K hK.measurableSet]
  rw [← Finset.mul_sum, ← compact_volume_partition K hK N hN]

/-- Compact evaluation is also integrable under the measure-valued law. -/
theorem countingMeasureLaw_compact_integrable (ρ : ℝ≥0) (K : Set Spacetime)
    (hK : IsCompact K) :
    Integrable (fun ν : Measure Spacetime => ν.real K) (countingMeasureLaw ρ) := by
  have hm : Measurable (fun ν : Measure Spacetime => ν.real K) :=
    (Measure.measurable_coe hK.measurableSet).ennreal_toReal
  exact (integrable_map_measure hm.aestronglyMeasurable
    sampleMeasure_measurable.aemeasurable).2 (compact_count_integrable ρ K hK)

/-- The same expectation holds for the actual pushforward measure law. -/
theorem countingMeasureLaw_expected_compact (ρ : ℝ≥0) (K : Set Spacetime)
    (hK : IsCompact K) :
    (∫ ν, ν.real K ∂countingMeasureLaw ρ) = (ρ : ℝ) * volume.real K := by
  have hm : Measurable (fun ν : Measure Spacetime => ν.real K) :=
    (Measure.measurable_coe hK.measurableSet).ennreal_toReal
  rw [countingMeasureLaw, integral_map sampleMeasure_measurable.aemeasurable
    hm.aestronglyMeasurable]
  exact expected_compact_count ρ K hK

/-- No other shell contributes to a shell's count, pointwise. -/
theorem sampleMeasure_shell (ω : Sample) (n : ℕ) :
    sampleMeasure ω (shell n) = ((ω n).1 : ℝ≥0∞) := by
  rw [sampleMeasure, Measure.sum_apply _ (shell_measurable n)]
  rw [tsum_eq_single n]
  · rw [shellMeasure, Measure.map_apply measurable_subtype_coe (shell_measurable n)]
    have he : (Subtype.val : shell n → Spacetime) ⁻¹' shell n = Set.univ := by
      ext x
      simp
    rw [he, sampleCountingMeasure_total_mass]
  · intro m hmn
    rw [shellMeasure, Measure.map_apply measurable_subtype_coe (shell_measurable n)]
    have he : (Subtype.val : shell m → Spacetime) ⁻¹' shell n = ∅ := by
      apply Set.eq_empty_iff_forall_notMem.2
      intro x hx
      exact Set.disjoint_left.1 (shell_disjoint hmn) x.property hx
    rw [he, measure_empty]

/-- Positive density gives positive probability of one point in any specified shell. -/
theorem shell_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) (n : ℕ) :
    0 < shellLaw ρ n {s | s.1 = 1} := by
  have hp : 0 < (shellVolume n Set.univ).toNNReal := by
    rw [shellVolume_univ]
    exact ENNReal.toNNReal_pos (ne_of_gt (shell_volume_pos n)) (shell_volume_lt_top n).ne
  have hm := sample_size_law (ρ * (shellVolume n Set.univ).toNNReal)
    ((shellVolume n Set.univ)⁻¹ • shellVolume n)
  have he : shellLaw ρ n {s | s.1 = 1} =
      poissonMeasure (ρ * (shellVolume n Set.univ).toNNReal) {1} := by
    rw [← hm, Measure.map_apply measurable_fst (measurableSet_singleton 1)]
    rfl
  rw [he]
  exact ENNReal.toReal_pos_iff.1 (poissonMeasure_real_singleton_pos 1 (mul_pos hρ hp)) |>.1

/-- A nontrivial independent two-shell event has positive probability. -/
theorem two_shells_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < samplingLaw ρ {ω | sampleMeasure ω (shell 0) = 1 ∧
      sampleMeasure ω (shell 1) = 1} := by
  have he : {ω : Sample | sampleMeasure ω (shell 0) = 1 ∧
      sampleMeasure ω (shell 1) = 1} =
      Set.pi ({0, 1} : Finset ℕ) (fun n => {s : ShellSample n | s.1 = 1}) := by
    ext ω
    simp [sampleMeasure_shell]
  rw [he, samplingLaw, Measure.infinitePi_pi]
  · simp only [Finset.prod_insert, Finset.mem_singleton, Nat.zero_ne_one, not_false_eq_true,
      Finset.prod_singleton]
    exact ENNReal.mul_pos_iff.2 ⟨shell_one_pos ρ hρ 0, shell_one_pos ρ hρ 1⟩
  · intro n _
    exact measurableSet_eq_fun measurable_fst measurable_const

example (K : Set Spacetime) (hK : IsCompact K) :
    (∫ ω, (sampleMeasure ω).real K ∂samplingLaw 0) = 0 := by
  simp [expected_compact_count 0 K hK]

assert_pure_kernel shell_volume_pos
assert_pure_kernel shell_cover
assert_pure_kernel shells_independent
assert_pure_kernel sampleMeasure_measurable
assert_pure_kernel sampleMeasure_isLocallyFinite
assert_pure_kernel sampleMeasure_compact_count
assert_pure_kernel compact_count_integrable
assert_pure_kernel expected_compact_count
assert_pure_kernel countingMeasureLaw_compact_integrable
assert_pure_kernel countingMeasureLaw_expected_compact
assert_pure_kernel two_shells_one_pos

#print axioms sampleMeasure_isLocallyFinite
#print axioms sampleMeasure_compact_count
#print axioms expected_compact_count
#print axioms two_shells_one_pos

end PhysProof.PoissonMinkowskiLocallyFinite
