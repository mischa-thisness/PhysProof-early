import PhysProof.Foundations.Pregeometry.FaithfulEmbedding
import PhysProof.Util.AssertPureKernel
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.MeasurableSpace.Constructions
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Set.Card

/- @dashboard
id: sprinkling_expected_count_boundary
label: Legacy volume and random-count additivity
phase: 6
difficulty: medium
blocks:
blockedBy: causal_embedding
desc: A normalized monotone legacy volume need not support any positive-density expected-count law.
relevance: Identifies missing measure structure without changing the opaque sprinkling predicate.
integrity: 100
findings: 0
contagion: 0
---
-/

/-!
# A finite expected-count boundary for the legacy volume interface

The legacy LorentzianManifold record permits a nonnegative set function that
is normalized at the empty set and monotone, yet not additive. A two-event
record with this defect cannot support the stated regional first moments
under any probability law on its actual finite subsets at positive density.
This is an interface countermodel, not a smooth Lorentzian manifold or a
refutation of the original opaque expected-count proposition.
-/

set_option autoImplicit false
noncomputable section
open MeasureTheory Set
open scoped ENNReal NNReal
namespace PhysProof.Pregeometry.SprinklingExpectedCountBoundary

/-- Actual intersection cardinality; finite-carrier hypotheses below exclude ncard's
infinite-set fallback from every probabilistic use in this leaf. -/
def count {α : Type*} (A S : Set α) : ℝ := ((S ∩ A).ncard : ℝ)

/-- Every count is genuinely measurable on the finite configuration space. -/
theorem count_measurable {α : Type*} [Finite α] (A : Set α) : Measurable (count A) :=
  measurable_of_countable _

/-- Actual count integrability is earned before any use of integral linearity. -/
theorem count_integrable {α : Type*} [Finite α] (μ : Measure (Set α))
    [IsFiniteMeasure μ] (A : Set α) : Integrable (count A) μ := Integrable.of_finite

/-- Counts add pointwise on disjoint regions. -/
theorem count_union {α : Type*} [Finite α] (A B : Set α) (hAB : Disjoint A B)
    (S : Set α) : count (A ∪ B) S = count A S + count B S := by
  unfold count
  rw [Set.inter_union_distrib_left,
    Set.ncard_union_eq (hAB.mono Set.inter_subset_right Set.inter_subset_right), Nat.cast_add]

/-- Expected count is additive under every finite measure on finite configurations. -/
theorem expected_count_union {α : Type*} [Finite α] (μ : Measure (Set α))
    [IsFiniteMeasure μ] (A B : Set α) (hAB : Disjoint A B) :
    (∫ S, count (A ∪ B) S ∂μ) = (∫ S, count A S ∂μ) + ∫ S, count B S ∂μ := by
  simp_rw [count_union A B hAB]
  exact integral_add (count_integrable μ A) (count_integrable μ B)

/-- Any exact regional first-moment identity at nonzero density forces volume additivity. -/
theorem volume_additive_of_expected_count {α : Type*} [Finite α]
    (μ : Measure (Set α)) [IsFiniteMeasure μ] (v : Set α → ℝ)
    (ρ : ℝ) (hρ : ρ ≠ 0) (hcount : ∀ A, (∫ S, count A S ∂μ) = ρ * v A)
    (A B : Set α) (hAB : Disjoint A B) : v (A ∪ B) = v A + v B := by
  have he := expected_count_union μ A B hAB
  rw [hcount, hcount, hcount, ← mul_add] at he
  exact mul_left_cancel₀ hρ he

/-- The same identity forces the empty-set normalization as well. -/
theorem volume_empty_of_expected_count {α : Type*} [Finite α]
    (μ : Measure (Set α)) [IsFiniteMeasure μ] (v : Set α → ℝ)
    (ρ : ℝ) (hρ : ρ ≠ 0) (hcount : ∀ A, (∫ S, count A S ∂μ) = ρ * v A) :
    v ∅ = 0 := by
  have he := hcount ∅
  simp only [count, Set.inter_empty, Set.ncard_empty, Nat.cast_zero, integral_zero] at he
  exact (mul_eq_zero.mp he.symm).resolve_left hρ

/-- A subset-valued sample cannot count more points in a region than the region contains. -/
theorem count_le_card {α : Type*} [Finite α] (A S : Set α) :
    count A S ≤ (A.ncard : ℝ) := by
  unfold count
  exact_mod_cast Set.ncard_le_ncard (Set.inter_subset_right : S ∩ A ⊆ A)

/-- This capacity bound holds for every actual probability law on finite subsets. -/
theorem expected_count_le_card {α : Type*} [Finite α] (μ : Measure (Set α))
    [IsProbabilityMeasure μ] (A : Set α) : (∫ S, count A S ∂μ) ≤ (A.ncard : ℝ) := by
  calc
    (∫ S, count A S ∂μ) ≤ ∫ _S : Set α, (A.ncard : ℝ) ∂μ :=
      integral_mono (count_integrable μ A) (integrable_const _) (count_le_card A)
    _ = (A.ncard : ℝ) := by simp

/-- Even genuine counting volume cannot support density greater than one in this simple
subset model. Atomic multiplicities would require a different configuration space. -/
theorem no_counting_volume_law_above_one (ρ : ℝ) (hρ : 1 < ρ) :
    ¬ ∃ μ : Measure (Set (Fin 2)), IsProbabilityMeasure μ ∧
      ∀ A : Set (Fin 2), (∫ S, count A S ∂μ) = ρ * (A.ncard : ℝ) := by
  rintro ⟨μ, hμ, he⟩
  letI : IsProbabilityMeasure μ := hμ
  have hc := expected_count_le_card μ ({0} : Set (Fin 2))
  rw [he] at hc
  simp only [Set.ncard_singleton, Nat.cast_one, mul_one] at hc
  exact (not_le_of_gt hρ) hc

/-- Every nonempty region is assigned volume one, independently of its two-point size. -/
def twoPointVolume (A : Set (Fin 2)) : ℝ := by
  classical
  exact if A.Nonempty then 1 else 0

/-- An actual inhabitant of the legacy record, with a nontrivial two-event causal chain.
The dimension field is declared one; no topological or smooth manifold is asserted. -/
def twoPointModel : LorentzianManifold where
  carrier := Fin 2
  dim := 1
  causalOrder := (· ≤ ·)
  volume := twoPointVolume
  causal_refl := le_refl
  causal_antisymm := fun _ _ => le_antisymm
  causal_trans := fun _ _ _ => le_trans
  volume_nonneg A := by unfold twoPointVolume; split_ifs <;> norm_num

/-- By construction, twoPointVolume assigns zero to the empty region. -/
theorem twoPoint_empty : twoPointModel.volume ∅ = 0 := by
  change twoPointVolume (∅ : Set (Fin 2)) = 0
  simp [twoPointVolume]

/-- By construction, every inhabited singleton receives volume one. -/
theorem twoPoint_singleton (i : Fin 2) : twoPointModel.volume {i} = 1 := by
  change twoPointVolume ({i} : Set (Fin 2)) = 1
  simp [twoPointVolume]

/-- By construction, the inhabited two-point universe also receives volume one. -/
theorem twoPoint_univ : twoPointModel.volume Set.univ = 1 := by
  simp [twoPointModel, twoPointVolume]

/-- The countermodel satisfies monotonicity in addition to the actual record fields. -/
theorem twoPoint_monotone : Monotone twoPointModel.volume := by
  change Monotone twoPointVolume
  intro A B hAB
  by_cases hA : A.Nonempty
  · simp [twoPointVolume, hA, hA.mono hAB]
  · simp only [twoPointVolume, if_neg hA]
    split_ifs <;> norm_num

theorem twoPoint_union : ({0} : Set (Fin 2)) ∪ {1} = Set.univ := by
  ext i
  fin_cases i <;> simp

/-- Both points, their causal relation, and nonadditivity are explicit. -/
theorem twoPoint_control :
    (0 : Fin 2) ≠ 1 ∧ twoPointModel.causalOrder (0 : Fin 2) (1 : Fin 2) ∧
      ¬ twoPointModel.causalOrder (1 : Fin 2) (0 : Fin 2) ∧
      twoPointModel.volume (({0} : Set (Fin 2)) ∪ ({1} : Set (Fin 2))) ≠
        twoPointModel.volume ({0} : Set (Fin 2)) + twoPointModel.volume ({1} : Set (Fin 2)) := by
  change (0 : Fin 2) ≠ 1 ∧ (0 : Fin 2) ≤ 1 ∧ ¬ (1 : Fin 2) ≤ 0 ∧
    twoPointVolume (({0} : Set (Fin 2)) ∪ {1}) ≠ twoPointVolume {0} + twoPointVolume {1}
  norm_num [twoPointVolume]

/-- No actual probability measure on finite subsets has all the proposed first moments. -/
theorem no_expected_count_law (ρ : ℝ) (hρ : 0 < ρ) :
    ¬ ∃ μ : Measure (Set (Fin 2)), IsProbabilityMeasure μ ∧
      ∀ A : Set (Fin 2), (∫ S, count A S ∂μ) = ρ * twoPointModel.volume A := by
  rintro ⟨μ, hμ, he⟩
  letI : IsProbabilityMeasure μ := hμ
  have hadd := volume_additive_of_expected_count μ twoPointModel.volume ρ hρ.ne' he
    ({0} : Set (Fin 2)) {1} (by simp)
  exact twoPoint_control.2.2.2 hadd

/-- Zero density does admit the empty-configuration law, even for the bad volume.
This is a probability-law boundary, not an inhabitant of legacy Sprinkling at density zero.
The count is zero by construction for the chosen empty configuration; Dirac integration
earns the corresponding probability-law identity. -/
theorem zero_density_control :
    ∀ A : Set (Fin 2),
      (∫ S, count A S ∂Measure.dirac (∅ : Set (Fin 2))) = 0 * twoPointModel.volume A := by
  intro A
  simp [count]

/-- A genuinely random law choosing each singleton with probability one half. -/
def fairSingletonLaw : Measure (Set (Fin 2)) :=
  (1 / 2 : ℝ≥0) • Measure.dirac ({0} : Set (Fin 2)) +
    (1 / 2 : ℝ≥0) • Measure.dirac ({1} : Set (Fin 2))

instance fairSingletonLaw_probability : IsProbabilityMeasure fairSingletonLaw := by
  constructor
  norm_num [fairSingletonLaw, Measure.add_apply, Measure.smul_apply, ENNReal.smul_def, smul_eq_mul]
  exact ENNReal.inv_two_add_inv_two

/-- Genuine counting volume is additive and compatible with this nontrivial random law. -/
theorem fairSingleton_expected_count (A : Set (Fin 2)) :
    (∫ S, count A S ∂fairSingletonLaw) = (1 / 2 : ℝ) * (A.ncard : ℝ) := by
  have he : count A {0} + count A {1} = (A.ncard : ℝ) := by
    have h := count_union ({0} : Set (Fin 2)) {1} (by simp) A
    rw [twoPoint_union] at h
    simpa [count, Set.inter_comm] using h.symm
  rw [fairSingletonLaw, integral_add_measure Integrable.of_finite Integrable.of_finite]
  simp only [integral_smul_nnreal_measure, integral_dirac, NNReal.smul_def, smul_eq_mul]
  norm_num only [NNReal.coe_div, NNReal.coe_one, NNReal.coe_ofNat]
  rw [← mul_add, he]

/-- Both distinct singleton outcomes have strictly positive probability. -/
theorem fairSingleton_outcomes :
    fairSingletonLaw {({0} : Set (Fin 2))} = (1 / 2 : ℝ≥0∞) ∧
      fairSingletonLaw {({1} : Set (Fin 2))} = (1 / 2 : ℝ≥0∞) := by
  norm_num [fairSingletonLaw, Measure.add_apply, Measure.smul_apply, ENNReal.smul_def, smul_eq_mul,
    Set.singleton_eq_singleton_iff]

example : ¬ ∃ μ : Measure (Set (Fin 2)), IsProbabilityMeasure μ ∧
    ∀ A : Set (Fin 2), (∫ S, count A S ∂μ) = twoPointModel.volume A := by
  simpa using no_expected_count_law 1 (by norm_num)

#check volume_additive_of_expected_count
#check no_expected_count_law
assert_pure_kernel count
assert_pure_kernel count_measurable
assert_pure_kernel count_integrable
assert_pure_kernel count_union
assert_pure_kernel expected_count_union
assert_pure_kernel volume_additive_of_expected_count
assert_pure_kernel volume_empty_of_expected_count
assert_pure_kernel count_le_card
assert_pure_kernel expected_count_le_card
assert_pure_kernel no_counting_volume_law_above_one
assert_pure_kernel twoPointVolume
assert_pure_kernel twoPointModel
assert_pure_kernel twoPoint_empty
assert_pure_kernel twoPoint_singleton
assert_pure_kernel twoPoint_univ
assert_pure_kernel twoPoint_monotone
assert_pure_kernel twoPoint_union
assert_pure_kernel twoPoint_control
assert_pure_kernel no_expected_count_law
assert_pure_kernel zero_density_control
assert_pure_kernel fairSingletonLaw
assert_pure_kernel fairSingletonLaw_probability
assert_pure_kernel fairSingleton_expected_count
assert_pure_kernel fairSingleton_outcomes
#print axioms count_integrable
#print axioms expected_count_union
#print axioms volume_additive_of_expected_count
#print axioms no_counting_volume_law_above_one
#print axioms twoPointModel
#print axioms twoPoint_control
#print axioms no_expected_count_law
#print axioms zero_density_control
#print axioms fairSingleton_expected_count
#print axioms fairSingleton_outcomes
end PhysProof.Pregeometry.SprinklingExpectedCountBoundary
