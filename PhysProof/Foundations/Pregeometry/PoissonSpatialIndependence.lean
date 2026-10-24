/- @dashboard
id: poisson_spatial_disjoint_independence
label: Independent Poisson Region Counts
phase: 6
difficulty: medium
blocks:
blockedBy:
desc: Disjoint measurable regions have independent counts under finite spatial Poisson sampling.
relevance: Establishes pairwise independent increments by computing the joint count law.
diffRationale: The joint transform must be averaged over the common random cutoff.
ref: Mathlib indepFun_iff_charFunDual_prod
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Probability/Independence/CharacteristicFunction.html
-/

import PhysProof.Foundations.Pregeometry.PoissonSpatialLaw

/-!
# Independence of disjoint-region counts

The pair of counts in disjoint measurable regions has a joint characteristic
function that factors after averaging over the Poisson sample size. This proves
independence for the actual observables under `spatialLaw`. Coordinate placement
independence alone would not suffice: both counts share the random cutoff.

Repeated placements are retained with multiplicity. This finite sampling model
does not establish noncollision, infinite-volume consistency or Lorentz
covariance, and no opaque sprinkling statement is changed.
-/

/- PLAIN
A random Poisson number of drops is placed independently. The counts in two
separate patches behave like two independently generated Poisson counts, even
though both come from the same original batch. The calculation averages over
the batch size before reaching that conclusion.
confidence: 95
breaks: Drops can share a location; the theorem does not construct a
Lorentz-invariant process on an unbounded spacetime.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory
open scoped NNReal ENNReal

namespace PhysProof.Pregeometry.PoissonSpatial

/-- A real continuous linear functional is multiplication by its value at one. -/
theorem charFunDual_real_eq_charFun (ν : Measure ℝ) (L : StrongDual ℝ ℝ) :
    charFunDual ν L = charFun ν (L 1) := by
  rw [charFunDual_apply, charFun_apply_real]
  congr 1
  funext x
  have hx : L x = L 1 * x := by
    calc
      L x = L (x • (1 : ℝ)) := by simp
      _ = x • L 1 := L.map_smul x 1
      _ = L 1 * x := by simp [mul_comm]
  rw [hx, Complex.ofReal_mul]

/-- The dual characteristic function of a probability law has norm at most one. -/
theorem norm_charFunDual_pair_le_one (ν : Measure (ℝ × ℝ)) [IsProbabilityMeasure ν]
    (L : StrongDual ℝ (ℝ × ℝ)) : ‖charFunDual ν L‖ ≤ 1 := by
  rw [charFunDual_eq_charFun_map_one]
  haveI : IsProbabilityMeasure (ν.map L) :=
    Measure.isProbabilityMeasure_map L.measurable.aemeasurable
  exact norm_charFun_le_one 1

variable {X : Type*} [MeasurableSpace X]

/-- Disjoint indicators have three possible joint values: neither, left, or right. -/
theorem charFunDual_disjoint_indicators (μ : Measure X) [IsProbabilityMeasure μ]
    (A B : Set X) (hA : MeasurableSet A) (hB : MeasurableSet B) (hAB : Disjoint A B)
    (L : StrongDual ℝ (ℝ × ℝ)) :
    charFunDual (μ.map (fun x =>
      (A.indicator (fun _ => (1 : ℝ)) x, B.indicator (fun _ => (1 : ℝ)) x))) L =
      1 + (μ.real A : ℂ) * (Complex.exp ((L (1, 0) : ℂ) * Complex.I) - 1) +
        (μ.real B : ℂ) * (Complex.exp ((L (0, 1) : ℂ) * Complex.I) - 1) := by
  rw [charFunDual_apply, integral_map_of_stronglyMeasurable
    ((measurable_const.indicator hA).prodMk (measurable_const.indicator hB))
    (by fun_prop)]
  have he (x : X) :
      Complex.exp ((L (A.indicator (fun _ => (1 : ℝ)) x,
        B.indicator (fun _ => (1 : ℝ)) x) : ℂ) * Complex.I) =
      1 + A.indicator (fun _ => Complex.exp ((L (1, 0) : ℂ) * Complex.I) - 1) x +
        B.indicator (fun _ => Complex.exp ((L (0, 1) : ℂ) * Complex.I) - 1) x := by
    by_cases hxA : x ∈ A
    · have hxB : x ∉ B := Set.disjoint_left.1 hAB hxA
      simp [Set.indicator, hxA, hxB]
    · by_cases hxB : x ∈ B
      · simp [Set.indicator, hxA, hxB]
      · simp only [Set.indicator_of_notMem hxA, Set.indicator_of_notMem hxB]
        change Complex.exp ((L (0 : ℝ × ℝ) : ℂ) * Complex.I) = 1 + 0 + 0
        simp
  simp_rw [he]
  have hsum : Integrable (fun x => (1 : ℂ) +
      A.indicator (fun _ => Complex.exp ((L (1, 0) : ℂ) * Complex.I) - 1) x) μ :=
    (integrable_const (1 : ℂ)).add ((integrable_const _).indicator hA)
  rw [integral_add hsum ((integrable_const _).indicator hB),
    integral_add (integrable_const (1 : ℂ)) ((integrable_const _).indicator hA)]
  simp only [integral_indicator_const _ hA, integral_indicator_const _ hB,
    integral_const, probReal_univ, one_smul]
  rfl

/-- Fixed-size joint counts use independent coordinate pairs, not independent regions. -/
theorem charFunDual_count_pair_fixed_size (μ : Measure X) [IsProbabilityMeasure μ]
    (A B : Set X) (hA : MeasurableSet A) (hB : MeasurableSet B) (n : ℕ)
    (L : StrongDual ℝ (ℝ × ℝ)) :
    charFunDual ((placementLaw μ).map
      (fun x : ℕ → X => (countIn A (n, x), countIn B (n, x)))) L =
      charFunDual (μ.map (fun x =>
        (A.indicator (fun _ => (1 : ℝ)) x, B.indicator (fun _ => (1 : ℝ)) x))) L ^ n := by
  let mark : X → ℝ × ℝ := fun x =>
    (A.indicator (fun _ => (1 : ℝ)) x, B.indicator (fun _ => (1 : ℝ)) x)
  have hm : Measurable mark :=
    (measurable_const.indicator hA).prodMk (measurable_const.indicator hB)
  have hi : iIndepFun (fun (i : ℕ) (x : ℕ → X) => mark (x i)) (placementLaw μ) :=
    iIndepFun_infinitePi (fun _ : ℕ => hm)
  have hcoordmeas (i : ℕ) : Measurable (fun x : ℕ → X => mark (x i)) :=
    hm.comp (measurable_pi_apply i)
  have hpairs : (fun x : ℕ → X => (countIn A (n, x), countIn B (n, x))) =
      fun x => ∑ i ∈ Finset.range n, mark (x i) := by
    funext x
    apply Prod.ext <;> simp [countIn, mark, Prod.fst_sum, Prod.snd_sum]
  rw [hpairs, (hi.restrict (Finset.range n)).charFunDual_map_fun_finset_sum_eq_prod
    (fun i _ => (hcoordmeas i).aemeasurable)]
  have hcoord (i : ℕ) :
      (placementLaw μ).map (fun x : ℕ → X => mark (x i)) = μ.map mark := by
    rw [← Function.comp_def, ← Measure.map_map hm (measurable_pi_apply i)]
    rw [show (placementLaw μ).map (fun x : ℕ → X => x i) = μ from
      (measurePreserving_eval_infinitePi (fun _ : ℕ => μ) i).map_eq]
  simp [hcoord, mark]

/-- The joint transform is calculated with an independently justified Fubini step. -/
theorem charFunDual_countIn_pair (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (A B : Set X) (hA : MeasurableSet A) (hB : MeasurableSet B) (hAB : Disjoint A B)
    (L : StrongDual ℝ (ℝ × ℝ)) :
    charFunDual ((spatialLaw r μ).map (fun ω => (countIn A ω, countIn B ω))) L =
      Complex.exp ((r : ℂ) * (μ.real A : ℂ) *
        (Complex.exp ((L (1, 0) : ℂ) * Complex.I) - 1) +
        (r : ℂ) * (μ.real B : ℂ) *
        (Complex.exp ((L (0, 1) : ℂ) * Complex.I) - 1)) := by
  have hm : Measurable (fun ω => (countIn A ω, countIn B ω)) :=
    (countIn_measurable A hA).prodMk (countIn_measurable B hB)
  have hint := integrable_regional_character (spatialLaw r μ)
    (fun ω => L (countIn A ω, countIn B ω)) (L.measurable.comp hm) 1
  simp only [Complex.ofReal_one, one_mul] at hint
  rw [charFunDual_apply, integral_map_of_stronglyMeasurable hm (by fun_prop),
    spatialLaw, integral_prod _ hint]
  have hfixed (n : ℕ) :
      (∫ x : ℕ → X, Complex.exp ((L (countIn A (n, x), countIn B (n, x)) : ℂ) *
        Complex.I) ∂placementLaw μ) =
      charFunDual (μ.map (fun x =>
        (A.indicator (fun _ => (1 : ℝ)) x, B.indicator (fun _ => (1 : ℝ)) x))) L ^ n := by
    have hmeas : Measurable (fun x : ℕ → X => (countIn A (n, x), countIn B (n, x))) :=
      hm.comp (measurable_const.prodMk measurable_id)
    rw [← charFunDual_count_pair_fixed_size μ A B hA hB n L, charFunDual_apply,
      integral_map_of_stronglyMeasurable hmeas (by fun_prop)]
  simp_rw [hfixed]
  haveI : IsProbabilityMeasure (μ.map (fun x =>
      (A.indicator (fun _ => (1 : ℝ)) x, B.indicator (fun _ => (1 : ℝ)) x))) :=
    Measure.isProbabilityMeasure_map
      ((measurable_const.indicator hA).prodMk (measurable_const.indicator hB)).aemeasurable
  rw [integral_poisson_power r _ (norm_charFunDual_pair_le_one _ L),
    charFunDual_disjoint_indicators μ A B hA hB hAB L]
  congr 1
  ring

/-- Counts in disjoint measurable regions are independent under the actual spatial law. -/
theorem countIn_indepFun_of_disjoint (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (A B : Set X) (hA : MeasurableSet A) (hB : MeasurableSet B) (hAB : Disjoint A B) :
    IndepFun (countIn A) (countIn B) (spatialLaw r μ) := by
  apply (indepFun_iff_charFunDual_prod (countIn_measurable A hA).aemeasurable
    (countIn_measurable B hB).aemeasurable).2
  intro L
  rw [charFunDual_countIn_pair r μ A B hA hB hAB L,
    charFunDual_real_eq_charFun, charFunDual_real_eq_charFun,
    charFun_countIn r μ A hA, charFun_countIn r μ B hB]
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inl_apply,
    ContinuousLinearMap.inr_apply, Complex.exp_add]

#check countIn_indepFun_of_disjoint

/-- The pair of disjoint-region counts has the product of the two Poisson laws. -/
theorem countIn_pair_law_of_disjoint (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (A B : Set X) (hA : MeasurableSet A) (hB : MeasurableSet B) (hAB : Disjoint A B) :
    (spatialLaw r μ).map (fun ω => (countIn A ω, countIn B ω)) =
      ((poissonMeasure (r * (μ A).toNNReal)).map (fun n : ℕ => (n : ℝ))).prod
        ((poissonMeasure (r * (μ B).toNNReal)).map (fun n : ℕ => (n : ℝ))) := by
  rw [← countIn_law r μ A hA, ← countIn_law r μ B hB]
  exact (indepFun_iff_map_prod_eq_prod_map_map (countIn_measurable A hA).aemeasurable
    (countIn_measurable B hB).aemeasurable).1
      (countIn_indepFun_of_disjoint r μ A B hA hB hAB)

/-- The other Boolean location also has probability one half. -/
theorem fairBooleanPlacement_false : fairBooleanPlacement {false} = (1 / 2 : ℝ≥0∞) := by
  rw [fairBooleanPlacement, PMF.toMeasure_apply_singleton _ _ (measurableSet_singleton false)]
  norm_num [PMF.bernoulli_apply]

/-- Two proper, nonempty disjoint regions give independent unit-rate Poisson counts. -/
theorem fairBoolean_pair_law :
    (spatialLaw 2 fairBooleanPlacement).map
      (fun ω => (countIn {true} ω, countIn {false} ω)) =
      ((poissonMeasure 1).map (fun n : ℕ => (n : ℝ))).prod
        ((poissonMeasure 1).map (fun n : ℕ => (n : ℝ))) := by
  rw [countIn_pair_law_of_disjoint 2 fairBooleanPlacement {true} {false}
    (measurableSet_singleton true) (measurableSet_singleton false) (by simp),
    fairBooleanPlacement_true, fairBooleanPlacement_false]
  norm_num [ENNReal.toNNReal_ofNat]

/-- The positive control gives positive probability to one count in each region. -/
theorem fairBoolean_both_one_pos :
    0 < ((spatialLaw 2 fairBooleanPlacement).map
      (fun ω => (countIn {true} ω, countIn {false} ω))).real {(1, 1)} := by
  rw [fairBoolean_pair_law, ← Set.singleton_prod_singleton, measureReal_prod_prod]
  apply mul_pos
  all_goals
    rw [measureReal_def, Measure.map_apply (measurable_of_countable _)
      (measurableSet_singleton (1 : ℝ))]
    have hpre : (fun n : ℕ => (n : ℝ)) ⁻¹' {1} = {1} := by
      ext n
      simp
    rw [hpre]
    exact poissonMeasure_real_singleton_pos 1 (by norm_num)

assert_pure_kernel charFunDual_disjoint_indicators
assert_pure_kernel charFunDual_count_pair_fixed_size
assert_pure_kernel charFunDual_countIn_pair
assert_pure_kernel countIn_indepFun_of_disjoint
assert_pure_kernel countIn_pair_law_of_disjoint
assert_pure_kernel fairBoolean_pair_law
assert_pure_kernel fairBoolean_both_one_pos

#print axioms countIn_indepFun_of_disjoint
#print axioms fairBoolean_both_one_pos

end PhysProof.Pregeometry.PoissonSpatial
