/- @dashboard
id: finite_spatial_poisson_noncollision
label: Finite Spatial Poisson Noncollision
phase: 6
difficulty: medium
blocks:
blockedBy:
desc: Atomless placement makes the constructed finite Poisson sample almost surely simple.
relevance: Proves distinct retained positions without changing the sampling model.
diffRationale: Combines measurable-diagonal Fubini with independent pairs and countable null unions.
ref: Mathlib MeasurableEq, NoAtoms, and product measures
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/Prod.html
-/

import PhysProof.Foundations.Pregeometry.PoissonSpatialCountingMeasure
import Mathlib.MeasureTheory.Constructions.UnitInterval

/-!
# Almost-sure noncollision for finite spatial Poisson sampling

If the placement law has zero singleton masses and the diagonal is measurable,
its countable iid sequence is almost surely injective. Thus every random finite
cutoff has distinct positions. The existing sum of Dirac measures is almost
surely simple: every singleton has mass at most one, simultaneously for all
points. This statement is on the actual sample space; no measurability of the
uncountable simplicity predicate on arbitrary `FiniteMeasure X` is assumed.

`MeasurableEq X` and `NoAtoms μ` are explicit hypotheses. The sample space,
`spatialLaw`, and multiplicity-retaining counting measure are unchanged. The
unit interval supplies an atomless probability example with positive probability
of exactly two distinct retained positions. Infinite-spacetime consistency,
Lorentz covariance, and the geometric-volume interface remain separate work.
-/

/- PLAIN
Independent drops chosen from a continuous distribution do not land at exactly
the same point, except on a probability-zero event. The proof handles every
possible finite number of drops and shows that the existing counting measure
assigns at most one unit to each point. A unit-interval example gives positive
probability to two distinct drops, so the claim is not confined to empty samples.
confidence: 95
breaks: Atomic placement can produce collisions. A measurable diagonal is needed;
this result does not construct an infinite-spacetime or Lorentz-invariant process.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory
open scoped NNReal ENNReal unitInterval

namespace PhysProof.Pregeometry.PoissonSpatial

variable {X : Type*} [MeasurableSpace X] [MeasurableEq X]

/-- Two independent positions with atomless marginals almost surely differ. -/
theorem positions_ae_ne (μ : Measure X) [IsProbabilityMeasure μ] [NullSingletonClass μ]
    {i j : ℕ} (hij : i ≠ j) :
    ∀ᵐ x ∂placementLaw μ, x i ≠ x j := by
  have hpair : (placementLaw μ).map (fun x => (x i, x j)) = μ.prod μ := by
    rw [(indepFun_iff_map_prod_eq_prod_map_map
      (measurable_pi_apply i).aemeasurable (measurable_pi_apply j).aemeasurable).mp
      ((positions_independent μ).indepFun hij)]
    simp only [placementLaw, Measure.infinitePi_map_eval]
  have hne : ∀ᵐ p : X × X ∂μ.prod μ, p.1 ≠ p.2 := by
    apply (Measure.ae_prod_iff_ae_ae
      (measurableSet_eq_fun measurable_fst measurable_snd).compl).2
    exact Filter.Eventually.of_forall fun x => (μ.ae_ne x).mono fun _ h => Ne.symm h
  apply ae_of_ae_map (μ := placementLaw μ) (p := fun p : X × X => p.1 ≠ p.2)
    ((measurable_pi_apply i).prodMk (measurable_pi_apply j)).aemeasurable
  rwa [hpair]

/-- Countably many pairs suffice to prove injectivity of the whole placement sequence. -/
theorem placementLaw_ae_injective (μ : Measure X) [IsProbabilityMeasure μ] [NullSingletonClass μ] :
    ∀ᵐ x ∂placementLaw μ, Function.Injective x := by
  have hp : ∀ i j : ℕ, ∀ᵐ x ∂placementLaw μ, i ≠ j → x i ≠ x j := by
    intro i j
    by_cases hij : i = j
    · exact Filter.Eventually.of_forall fun _ h => (h hij).elim
    · exact (positions_ae_ne μ hij).mono fun _ h _ => h
  filter_upwards [ae_all_iff.2 (fun i => ae_all_iff.2 (hp i))] with x hx i j hij
  by_contra h
  exact hx i j h hij

/-- Every retained position is distinct, at the actual random Poisson cutoff. -/
theorem spatialLaw_ae_noCollisions (r : ℝ≥0) (μ : Measure X)
    [IsProbabilityMeasure μ] [NullSingletonClass μ] :
    ∀ᵐ ω ∂spatialLaw r μ, Function.Injective (fun i : Fin ω.1 => ω.2 i) := by
  have h : ∀ᵐ ω ∂spatialLaw r μ, Function.Injective ω.2 :=
    Measure.quasiMeasurePreserving_snd.ae (placementLaw_ae_injective μ)
  filter_upwards [h] with ω hω i j hij
  exact Fin.ext (hω hij)

/-- Distinct retained positions give singleton masses at most one in the unchanged Dirac sum. -/
theorem sampleCountingMeasure_singleton_le_one_of_injective
    (ω : ℕ × (ℕ → X)) (hω : Function.Injective (fun i : Fin ω.1 => ω.2 i)) (x : X) :
    sampleCountingMeasure ω {x} ≤ 1 := by
  classical
  have hc : ((Finset.range ω.1).filter (fun i => ω.2 i = x)).card ≤ 1 := by
    apply Finset.card_le_one.mpr
    intro i hi j hj
    rcases Finset.mem_filter.mp hi with ⟨hi, hix⟩
    rcases Finset.mem_filter.mp hj with ⟨hj, hjx⟩
    exact congrArg Fin.val (hω (show
      ω.2 (⟨i, Finset.mem_range.mp hi⟩ : Fin ω.1) =
      ω.2 (⟨j, Finset.mem_range.mp hj⟩ : Fin ω.1) from hix.trans hjx.symm))
  apply (ENNReal.toReal_le_toReal (measure_ne_top _ _) (by simp)).mp
  rw [← measureReal_def, sampleCountingMeasure_eval ω {x} (measurableSet_singleton x),
    countIn_eq_card]
  simpa only [Set.mem_singleton_iff, ENNReal.toReal_one] using
    (show (((Finset.range ω.1).filter (fun i => ω.2 i = x)).card : ℝ) ≤ 1 by exact_mod_cast hc)

/-- On the sample space, all singleton masses are simultaneously at most one almost surely. -/
theorem spatialLaw_ae_simple (r : ℝ≥0) (μ : Measure X)
    [IsProbabilityMeasure μ] [NullSingletonClass μ] :
    ∀ᵐ ω ∂spatialLaw r μ, ∀ x, sampleCountingMeasure ω {x} ≤ 1 := by
  filter_upwards [spatialLaw_ae_noCollisions r μ] with ω hω x
  exact sampleCountingMeasure_singleton_le_one_of_injective ω hω x

/-- The two-distinct-points event has exactly the Poisson probability of a sample size of two. -/
theorem probability_two_distinct (r : ℝ≥0) (μ : Measure X)
    [IsProbabilityMeasure μ] [NullSingletonClass μ] :
    (spatialLaw r μ).real {ω | ω.1 = 2 ∧ ω.2 0 ≠ ω.2 1} =
      (poissonMeasure r).real {2} := by
  have hne : ∀ᵐ ω ∂spatialLaw r μ, ω.2 0 ≠ ω.2 1 :=
    Measure.quasiMeasurePreserving_snd.ae (positions_ae_ne μ (by decide : (0 : ℕ) ≠ 1))
  have hset : {ω | ω.1 = 2 ∧ ω.2 0 ≠ ω.2 1} =ᵐ[spatialLaw r μ] {ω | ω.1 = 2} :=
    hne.mono fun ω h => propext (and_iff_left h)
  rw [measureReal_congr hset, measureReal_def, measureReal_def, ← sample_size_law r μ,
    Measure.map_apply measurable_fst (measurableSet_singleton 2)]
  rfl

/-- Continuous unit-interval placement genuinely realizes two distinct retained points. -/
theorem unitInterval_two_distinct_pos :
    0 < (spatialLaw 2 (volume : Measure I)).real {ω | ω.1 = 2 ∧ ω.2 0 ≠ ω.2 1} := by
  rw [probability_two_distinct]
  exact poissonMeasure_real_singleton_pos 2 (by norm_num)

#check spatialLaw_ae_noCollisions
#check spatialLaw_ae_simple

example : ∀ᵐ ω ∂spatialLaw 2 (volume : Measure I),
    ∀ x, sampleCountingMeasure ω {x} ≤ 1 :=
  spatialLaw_ae_simple 2 volume

assert_pure_kernel positions_ae_ne
assert_pure_kernel placementLaw_ae_injective
assert_pure_kernel spatialLaw_ae_noCollisions
assert_pure_kernel sampleCountingMeasure_singleton_le_one_of_injective
assert_pure_kernel spatialLaw_ae_simple
assert_pure_kernel probability_two_distinct
assert_pure_kernel unitInterval_two_distinct_pos

#print axioms spatialLaw_ae_noCollisions
#print axioms spatialLaw_ae_simple
#print axioms unitInterval_two_distinct_pos

end PhysProof.Pregeometry.PoissonSpatial
