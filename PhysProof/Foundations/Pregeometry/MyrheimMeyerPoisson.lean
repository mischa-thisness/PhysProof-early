import PhysProof.Foundations.Pregeometry.MyrheimMeyerDiamondTransport
import PhysProof.Foundations.Pregeometry.PoissonSpatialNoncollision
import Mathlib.Probability.ConditionalProbability

/-!
# Poisson sampling of every two-dimensional causal diamond

The sample size is genuinely Poisson and the positions are iid normalized
ambient-volume samples in the specified geometric diamond. Prefix laws and
conditioning on a positive-probability size event connect this process to the
proved finite-sample pair statistics. Empty and singleton samples remain
explicit; the random ordering fraction is not assumed to be exactly one half.
-/

set_option autoImplicit false
noncomputable section
open MeasureTheory ProbabilityTheory Set
open scoped ENNReal NNReal
namespace PhysProof.MyrheimMeyerPoisson
open MyrheimMeyerTwoDimensional MyrheimMeyerDiamondTransport
open MyrheimMeyerDiamondTransport.Diamond
open Pregeometry

variable (D : Diamond)

/-- The first n actual spacetime positions in the infinite placement sequence. -/
def samplePrefix (n : ℕ) (x : ℕ → Event) : Fin n → Event := fun i => x i

@[fun_prop] theorem measurable_samplePrefix (n : ℕ) : Measurable (samplePrefix n) := by
  exact Measurable.of_eval (fun i => measurable_pi_apply i.val)

/-- The actual infinite iid sequence has the previously constructed finite product marginals. -/
theorem samplePrefix_preserving (n : ℕ) :
    MeasurePreserving (samplePrefix n) (PoissonSpatial.placementLaw D.law) (D.iidLaw n) where
  measurable := measurable_samplePrefix n
  map_eq := by
    have hi := iIndepFun.precomp (g := (Fin.val : Fin n → ℕ)) Fin.val_injective
      (PoissonSpatial.positions_independent D.law)
    have he := (iIndepFun_iff_map_fun_eq_pi_map
      (fun i : Fin n => (measurable_pi_apply i.val).aemeasurable)).mp hi
    simpa only [samplePrefix,PoissonSpatial.placementLaw,Measure.infinitePi_map_eval,iidLaw]
      using! he

/-- Actual finite random sample: Poisson size, independently sampled positions. -/
def poissonLaw (r : ℝ≥0) : Measure (ℕ × (ℕ → Event)) := PoissonSpatial.spatialLaw r D.law

instance poissonLaw_isProbabilityMeasure (r : ℝ≥0) : IsProbabilityMeasure (poissonLaw D r) :=
  inferInstanceAs (IsProbabilityMeasure (PoissonSpatial.spatialLaw r D.law))

/-- Observable count of directed distinct-index causal pairs among the retained points. -/
def pairCount (ω : ℕ × (ℕ → Event)) : ℝ := causalCount (samplePrefix ω.1 ω.2)

/-- Conventional ordering fraction, including the totalized value zero for sizes zero and one. -/
def fraction (ω : ℕ × (ℕ → Event)) : ℝ := causalFraction (samplePrefix ω.1 ω.2)

@[fun_prop] theorem measurable_pairCount : Measurable pairCount := by
  apply measurable_from_prod_countable_right
  intro n
  exact (measurable_causalCount n).comp (measurable_samplePrefix n)

@[fun_prop] theorem measurable_fraction : Measurable fraction := by
  apply measurable_from_prod_countable_right
  intro n
  change Measurable (fun x : ℕ → Event =>
    (2/((n:ℝ)*((n:ℝ)-1))) * causalCount (samplePrefix n x))
  exact measurable_const.mul ((measurable_causalCount n).comp (measurable_samplePrefix n))

/-- The finite-prefix count is integrable, so its expectation is not a fallback value. -/
theorem integrable_pairCount_slice (n : ℕ) :
    Integrable (fun x => pairCount (n,x)) (PoissonSpatial.placementLaw D.law) :=
  (samplePrefix_preserving D n).integrable_comp_of_integrable (D.causalCount_integrable n)

theorem expected_pairCount_slice (n : ℕ) :
    (∫ x, pairCount (n,x) ∂PoissonSpatial.placementLaw D.law) =
      (n:ℝ)*((n:ℝ)-1)/4 := by
  rw [← D.expected_causalCount n, ← (samplePrefix_preserving D n).map_eq,
    integral_map_of_stronglyMeasurable (measurable_samplePrefix n)
      (measurable_causalCount n).stronglyMeasurable]
  rfl

theorem integrable_fraction_slice (n : ℕ) :
    Integrable (fun x => fraction (n,x)) (PoissonSpatial.placementLaw D.law) :=
  (integrable_pairCount_slice D n).const_mul (2/((n:ℝ)*((n:ℝ)-1)))

theorem expected_fraction_slice (n : ℕ) (hn : 2 ≤ n) :
    (∫ x, fraction (n,x) ∂PoissonSpatial.placementLaw D.law) = 1/2 := by
  simp only [fraction,causalFraction]
  rw [integral_const_mul]
  change 2/((n:ℝ)*((n:ℝ)-1)) *
    (∫ x, pairCount (n,x) ∂PoissonSpatial.placementLaw D.law) = _
  rw [expected_pairCount_slice]
  have hn' : (2:ℝ) ≤ n := by exact_mod_cast hn
  have h0 : (n:ℝ) ≠ 0 := by linarith
  have h1 : (n:ℝ)-1 ≠ 0 := by linarith
  field_simp
  ring

/-- Exact-size events have the actual Poisson probability. -/
theorem size_probability (r : ℝ≥0) (n : ℕ) :
    (poissonLaw D r) ({n} ×ˢ (univ : Set (ℕ → Event))) = poissonMeasure r {n} := by
  simp [poissonLaw,PoissonSpatial.spatialLaw,Measure.prod_prod]

theorem size_probability_pos {r : ℝ≥0} (hr : 0 < r) (n : ℕ) :
    0 < (poissonLaw D r).real ({n} ×ˢ (univ : Set (ℕ → Event))) := by
  rw [measureReal_def,size_probability D]
  exact poissonMeasure_real_singleton_pos n hr

/-- Conditioning on a possible Poisson size gives that size and the unchanged iid placement law. -/
theorem conditional_size_law {r : ℝ≥0} (hr : 0 < r) (n : ℕ) :
    ProbabilityTheory.cond (poissonLaw D r) ({n} ×ˢ (univ : Set (ℕ → Event))) =
      (Measure.dirac n).prod (PoissonSpatial.placementLaw D.law) := by
  have hp : poissonMeasure r {n} ≠ 0 := by
    have h := poissonMeasure_real_singleton_pos n hr
    exact ne_of_gt (ENNReal.toReal_pos_iff.mp h).1
  rw [ProbabilityTheory.cond,size_probability D,poissonLaw,PoissonSpatial.spatialLaw,
    ← Measure.prod_restrict,
    Measure.restrict_univ,Measure.restrict_singleton,Measure.prod_smul_left,smul_smul,
    ENNReal.inv_mul_cancel hp (measure_ne_top _ _),one_smul]

/-- Causal counts are nonnegative actual sums of indicators. -/
theorem pairCount_nonneg (ω : ℕ × (ℕ → Event)) : 0 ≤ pairCount ω := by
  classical
  unfold pairCount causalCount
  apply Finset.sum_nonneg
  intro ij hij
  exact Set.indicator_nonneg (fun _ _ => by norm_num) _

/-- A crude quadratic bound suffices to establish integrability of the random-size pair count. -/
theorem pairCount_le_square (ω : ℕ × (ℕ → Event)) : pairCount ω ≤ (ω.1:ℝ)^2 := by
  classical
  unfold pairCount causalCount
  calc
    _ ≤ ∑ _ ∈ (Finset.univ : Finset (Fin ω.1)).offDiag, (1:ℝ) := by
      apply Finset.sum_le_sum
      intro ij hij
      exact Set.indicator_le_self' (by norm_num) _
    _ = ((Finset.univ : Finset (Fin ω.1)).offDiag.card : ℝ) := by simp
    _ ≤ (ω.1:ℝ)^2 := by
      simp only [Finset.offDiag_card,Finset.card_univ,Fintype.card_fin]
      have h := Nat.sub_le (ω.1*ω.1) ω.1
      norm_cast
      simpa only [pow_two] using h

/-- The real square of a Poisson variable is integrable, established from its summable series. -/
theorem integrable_size_square (r : ℝ≥0) :
    Integrable (fun n : ℕ => (n:ℝ)^2) (poissonMeasure r) := by
  rw [integrable_poissonMeasure_iff]
  simpa only [Real.norm_eq_abs,abs_sq] using (PoissonCount.hasSum_secondMoment r).summable

theorem pairCount_integrable (r : ℝ≥0) : Integrable pairCount (poissonLaw D r) := by
  apply ((integrable_size_square r).comp_fst (PoissonSpatial.placementLaw D.law)).mono_nonneg
    measurable_pairCount.aestronglyMeasurable
  · exact Filter.Eventually.of_forall pairCount_nonneg
  · exact Filter.Eventually.of_forall pairCount_le_square

/-- Averaging the earned fixed-size count gives intensity squared divided by four. -/
theorem expected_pairCount (r : ℝ≥0) :
    (∫ ω, pairCount ω ∂poissonLaw D r) = (r:ℝ)^2/4 := by
  rw [poissonLaw,PoissonSpatial.spatialLaw,integral_prod _ (pairCount_integrable D r)]
  simp_rw [expected_pairCount_slice]
  rw [integral_div,integral_poissonMeasure]
  have h := (PoissonCount.hasSum_factorialSecondMoment r).tsum_eq
  simpa only [smul_eq_mul,mul_assoc] using congrArg (fun x : ℝ => x/4) h

/-- Empty and singleton samples have zero fraction under the stated denominator convention. -/
theorem fraction_small (ω : ℕ × (ℕ → Event)) (h : ω.1 < 2) : fraction ω = 0 := by
  have hn : ω.1 = 0 ∨ ω.1 = 1 := by omega
  rcases hn with hn | hn <;> simp [fraction,causalFraction,hn]

/-- A uniform bound valid even on coincident, measure-zero configurations. -/
theorem fraction_bounds (ω : ℕ × (ℕ → Event)) : 0 ≤ fraction ω ∧ fraction ω ≤ 4 := by
  by_cases h : ω.1 < 2
  · rw [fraction_small ω h]
    norm_num
  have hn : (2:ℝ) ≤ ω.1 := by exact_mod_cast (by omega : 2 ≤ ω.1)
  have hd : 0 < (ω.1:ℝ)*((ω.1:ℝ)-1) := mul_pos (by linarith) (by linarith)
  change 0 ≤ 2/((ω.1:ℝ)*((ω.1:ℝ)-1))*pairCount ω ∧
    2/((ω.1:ℝ)*((ω.1:ℝ)-1))*pairCount ω ≤ 4
  constructor
  · exact mul_nonneg (div_nonneg (by norm_num) hd.le) (pairCount_nonneg ω)
  · rw [div_mul_eq_mul_div,div_le_iff₀ hd]
    have hc := pairCount_le_square ω
    nlinarith

/-- The uniform bound makes the fraction integrable for every finite law of the sample size. -/
theorem fraction_integrable_product (ν : Measure ℕ) [IsFiniteMeasure ν] :
    Integrable fraction (ν.prod (PoissonSpatial.placementLaw D.law)) := by
  apply (integrable_const (4:ℝ)).mono'
    measurable_fraction.aestronglyMeasurable
  exact Filter.Eventually.of_forall fun ω => by
    rw [Real.norm_eq_abs,abs_of_nonneg (fraction_bounds ω).1]
    exact (fraction_bounds ω).2

/-- The slice expectation is exactly half the indicator of a sample with at least two points. -/
theorem expected_fraction_slice_all (n : ℕ) :
    (∫ x, fraction (n,x) ∂PoissonSpatial.placementLaw D.law) =
      (Ici (2:ℕ)).indicator (fun _ => (1:ℝ)/2) n := by
  by_cases h : 2 ≤ n
  · rw [Set.indicator_of_mem (show n ∈ Ici 2 from h)]
    exact expected_fraction_slice D n h
  · rw [Set.indicator_of_notMem (show n ∉ Ici 2 from h)]
    have hz : ∀ x : ℕ → Event, fraction (n,x) = 0 := fun x => fraction_small _ (by omega)
    simp_rw [hz]
    simp

/-- The unconditional mean includes the possibility of fewer than two points. -/
theorem expected_fraction_tail (r : ℝ≥0) :
    (∫ ω, fraction ω ∂poissonLaw D r) = (poissonMeasure r).real (Ici 2)/2 := by
  rw [poissonLaw,PoissonSpatial.spatialLaw,
    integral_prod _ (fraction_integrable_product D (poissonMeasure r))]
  simp_rw [expected_fraction_slice_all]
  rw [integral_indicator measurableSet_Ici,setIntegral_const]
  simp [measureReal_def,smul_eq_mul,div_eq_mul_inv]

/-- The exact Poisson tail identifies the finite-intensity correction. -/
theorem size_tail_real (r : ℝ≥0) :
    (poissonMeasure r).real (Ici 2) = 1-Real.exp (-(r:ℝ))*(1+r) := by
  have hs : Ici (2:ℕ) = ({0} ∪ {1})ᶜ := by ext n; simp; omega
  rw [hs,measureReal_compl (by measurability),measureReal_union
    (by simp : Disjoint ({0}:Set ℕ) {1}) (by measurability)]
  simp only [probReal_univ,poissonMeasure_real_singleton]
  norm_num
  ring

/-- Actual unconditional mean; no conditional sampling is silently substituted. -/
theorem expected_fraction (r : ℝ≥0) :
    (∫ ω, fraction ω ∂poissonLaw D r) = (1-Real.exp (-(r:ℝ))*(1+r))/2 := by
  rw [expected_fraction_tail,size_tail_real]

/-- Conditioning a product law on its sample-size coordinate preserves spatial independence. -/
theorem conditional_size_set_law (r : ℝ≥0) (S : Set ℕ) :
    ProbabilityTheory.cond (poissonLaw D r) (S ×ˢ (univ : Set (ℕ → Event))) =
      (ProbabilityTheory.cond (poissonMeasure r) S).prod (PoissonSpatial.placementLaw D.law) := by
  simp only [ProbabilityTheory.cond,poissonLaw,PoissonSpatial.spatialLaw,
    Measure.prod_prod,measure_univ,mul_one,← Measure.prod_restrict,
    Measure.restrict_univ,Measure.prod_smul_left]

/-- The event on which an ordering fraction has a nonzero denominator is possible. -/
theorem size_tail_pos {r : ℝ≥0} (hr : 0 < r) : poissonMeasure r (Ici 2) ≠ 0 := by
  have hp : poissonMeasure r {2} ≠ 0 :=
    ne_of_gt (ENNReal.toReal_pos_iff.mp (poissonMeasure_real_singleton_pos 2 hr)).1
  exact ne_of_gt (lt_of_lt_of_le (pos_iff_ne_zero.mpr hp)
    (measure_mono (by intro n hn; simp only [Set.mem_singleton_iff] at hn; subst n; simp)))

/-- Conditional on at least two actual Poisson points, the mean ordering fraction is one half. -/
theorem expected_fraction_conditioned {r : ℝ≥0} (hr : 0 < r) :
    (∫ ω, fraction ω ∂ProbabilityTheory.cond (poissonLaw D r)
      (Ici 2 ×ˢ (univ : Set (ℕ → Event)))) = 1/2 := by
  rw [conditional_size_set_law]
  let ν := ProbabilityTheory.cond (poissonMeasure r) (Ici 2)
  letI : IsProbabilityMeasure ν := cond_isProbabilityMeasure (size_tail_pos hr)
  rw [integral_prod _ (fraction_integrable_product D ν)]
  have he : ∀ᵐ n ∂ν, (∫ x, fraction (n,x) ∂PoissonSpatial.placementLaw D.law) = (1:ℝ)/2 := by
    filter_upwards [ae_cond_mem (μ := poissonMeasure r) measurableSet_Ici] with n hn
    exact expected_fraction_slice D n hn
  rw [integral_congr_ae he]
  simp

/-- Fixed-size conditional expectations use the actual conditioned random-size process. -/
theorem expected_pairCount_given_size {r : ℝ≥0} (hr : 0 < r) (n : ℕ) :
    (∫ ω, pairCount ω ∂ProbabilityTheory.cond (poissonLaw D r)
      ({n} ×ˢ (univ : Set (ℕ → Event)))) = (n:ℝ)*((n:ℝ)-1)/4 := by
  rw [conditional_size_law D hr,Measure.dirac_prod,
    integral_map_of_stronglyMeasurable (by fun_prop) measurable_pairCount.stronglyMeasurable]
  exact expected_pairCount_slice D n

theorem expected_fraction_given_size {r : ℝ≥0} (hr : 0 < r) (n : ℕ) (hn : 2 ≤ n) :
    (∫ ω, fraction ω ∂ProbabilityTheory.cond (poissonLaw D r)
      ({n} ×ˢ (univ : Set (ℕ → Event)))) = 1/2 := by
  rw [conditional_size_law D hr,Measure.dirac_prod,
    integral_map_of_stronglyMeasurable (by fun_prop) measurable_fraction.stronglyMeasurable]
  exact expected_fraction_slice D n hn

/-- Continuous geometric volume makes the actual diamond law atomless. -/
instance diamondLaw_noAtoms : NullSingletonClass D.law := by
  letI : NullSingletonClass (volume : Measure Event) :=
    inferInstanceAs (NullSingletonClass ((volume : Measure ℝ).prod (volume : Measure ℝ)))
  constructor
  intro x
  rw [D.law_uniform,Measure.smul_apply,measure_singleton,smul_zero]

/-- Every position lies in the specified geometric diamond with probability one. -/
theorem placement_mem_region_ae : ∀ᵐ p ∂D.law, p ∈ D.region := by
  apply (mem_ae_iff_prob_eq_one D.region_measurable).mpr
  rw [Diamond.law,Measure.map_apply D.measurable_event D.region_measurable]
  have hp : D.event ⁻¹' D.region = univ := by
    ext p
    simp only [mem_preimage,mem_univ,iff_true]
    rw [← D.range_event]
    exact mem_range_self p
  rw [hp,measure_univ]

/-- All retained points simultaneously belong to the actual interval. -/
theorem retained_mem_region_ae (r : ℝ≥0) :
    ∀ᵐ ω ∂poissonLaw D r, ∀ i : Fin ω.1, ω.2 i ∈ D.region := by
  have hi : ∀ i : ℕ, ∀ᵐ x ∂PoissonSpatial.placementLaw D.law, x i ∈ D.region := by
    intro i
    exact (measurePreserving_eval_infinitePi (fun _ : ℕ => D.law) i).quasiMeasurePreserving.ae
      (placement_mem_region_ae D)
  have hall : ∀ᵐ x ∂PoissonSpatial.placementLaw D.law, ∀ i : ℕ, x i ∈ D.region :=
    ae_all_iff.mpr hi
  have h := (Measure.quasiMeasurePreserving_snd
    (μ := poissonMeasure r)).ae hall
  filter_upwards [h] with ω hω i
  exact hω i

/-- Randomly retained positions are distinct almost surely, not merely counted with multiplicity. -/
theorem retained_injective_ae (r : ℝ≥0) :
    ∀ᵐ ω ∂poissonLaw D r, Function.Injective (samplePrefix ω.1 ω.2) :=
  PoissonSpatial.spatialLaw_ae_noCollisions r D.law

/-- There is positive probability of actually retaining two distinct spacetime points. -/
theorem two_distinct_pos {r : ℝ≥0} (hr : 0 < r) :
    0 < (poissonLaw D r).real {ω | ω.1 = 2 ∧ ω.2 0 ≠ ω.2 1} := by
  rw [poissonLaw,PoissonSpatial.probability_two_distinct]
  exact poissonMeasure_real_singleton_pos 2 hr

/-- The restricted geometric volume is finite and nonzero by the actual diamond construction. -/
instance regionVolume_finite : IsFiniteMeasure ((volume : Measure Event).restrict D.region) :=
  ⟨by simpa only [Measure.restrict_apply_univ] using D.region_volume_ne_top.lt_top⟩

instance regionVolume_neZero : NeZero ((volume : Measure Event).restrict D.region) := by
  constructor
  intro h
  have hv := congrArg (fun μ : Measure Event => μ univ) h
  apply D.region_volume_ne_zero
  simpa using hv

/-- Intensity is actual density times actual diamond volume. -/
def intensity (density : ℝ≥0) : ℝ≥0 := density*(volume D.region).toNNReal

theorem intensity_pos {density : ℝ≥0} (hd : 0 < density) : 0 < intensity D density :=
  mul_pos hd (ENNReal.toNNReal_pos D.region_volume_ne_zero D.region_volume_ne_top)

/-- This is the existing finite-volume Poisson construction at its geometric volume,
with equality of laws proved from the earned normalized-volume identity. -/
theorem poissonLaw_eq_finiteVolume (density : ℝ≥0) :
    poissonLaw D (intensity D density) =
      PoissonSpatial.finiteVolumeLaw density ((volume : Measure Event).restrict D.region) := by
  simp only [poissonLaw,PoissonSpatial.finiteVolumeLaw,Measure.restrict_apply_univ,
    intensity,D.law_uniform]

/-- For every measurable marked region, the same actual process has the correct count mean. -/
theorem expected_region_count (density : ℝ≥0) (A : Set Event) (hA : MeasurableSet A) :
    (∫ ω, PoissonSpatial.countIn A ω ∂poissonLaw D (intensity D density)) =
      (density:ℝ)*(volume : Measure Event).real (A ∩ D.region) := by
  rw [poissonLaw_eq_finiteVolume,PoissonSpatial.expected_count_volume density _ A hA]
  simp only [measureReal_def,Measure.restrict_apply hA]

/-- The zero-intensity model has zero pair count and zero ordering fraction in expectation. -/
theorem zero_intensity_control :
    (∫ ω, pairCount ω ∂poissonLaw D 0) = 0 ∧
    (∫ ω, fraction ω ∂poissonLaw D 0) = 0 := by
  constructor
  · rw [expected_pairCount]; norm_num
  · rw [expected_fraction]; norm_num

/-- Every finite positive intensity has a strict downward correction before conditioning. -/
theorem unconditional_fraction_lt_half (r : ℝ≥0) :
    (∫ ω, fraction ω ∂poissonLaw D r) < 1/2 := by
  rw [expected_fraction]
  have h : 0 < Real.exp (-(r:ℝ))*(1+r) :=
    mul_pos (Real.exp_pos _) (by positivity)
  linarith

/-- Unit intensity already has a genuine pair count and a nonzero finite-size correction. -/
theorem unit_intensity_control :
    (∫ ω, pairCount ω ∂poissonLaw D 1) = 1/4 ∧
    (∫ ω, fraction ω ∂poissonLaw D 1) = 1/2-Real.exp (-1) := by
  constructor
  · rw [expected_pairCount]; norm_num
  · rw [expected_fraction]; norm_num; ring

#check @samplePrefix_preserving
#check @conditional_size_law
#check @expected_pairCount

assert_pure_kernel samplePrefix
assert_pure_kernel measurable_samplePrefix
assert_pure_kernel samplePrefix_preserving
assert_pure_kernel poissonLaw
assert_pure_kernel poissonLaw_isProbabilityMeasure
assert_pure_kernel pairCount
assert_pure_kernel fraction
assert_pure_kernel measurable_pairCount
assert_pure_kernel measurable_fraction
assert_pure_kernel integrable_pairCount_slice
assert_pure_kernel expected_pairCount_slice
assert_pure_kernel integrable_fraction_slice
assert_pure_kernel expected_fraction_slice
assert_pure_kernel size_probability
assert_pure_kernel size_probability_pos
assert_pure_kernel conditional_size_law
assert_pure_kernel pairCount_nonneg
assert_pure_kernel pairCount_le_square
assert_pure_kernel integrable_size_square
assert_pure_kernel pairCount_integrable
assert_pure_kernel expected_pairCount
assert_pure_kernel fraction_small
assert_pure_kernel fraction_bounds
assert_pure_kernel fraction_integrable_product
assert_pure_kernel expected_fraction_slice_all
assert_pure_kernel expected_fraction_tail
assert_pure_kernel size_tail_real
assert_pure_kernel expected_fraction
assert_pure_kernel conditional_size_set_law
assert_pure_kernel size_tail_pos
assert_pure_kernel expected_fraction_conditioned
assert_pure_kernel expected_pairCount_given_size
assert_pure_kernel expected_fraction_given_size
assert_pure_kernel diamondLaw_noAtoms
assert_pure_kernel placement_mem_region_ae
assert_pure_kernel retained_mem_region_ae
assert_pure_kernel retained_injective_ae
assert_pure_kernel two_distinct_pos
assert_pure_kernel regionVolume_finite
assert_pure_kernel regionVolume_neZero
assert_pure_kernel intensity
assert_pure_kernel intensity_pos
assert_pure_kernel poissonLaw_eq_finiteVolume
assert_pure_kernel expected_region_count
assert_pure_kernel zero_intensity_control
assert_pure_kernel unconditional_fraction_lt_half
assert_pure_kernel unit_intensity_control
#print axioms samplePrefix_preserving
#print axioms conditional_size_law
#print axioms expected_pairCount
#print axioms expected_fraction
#print axioms expected_fraction_conditioned
#print axioms expected_fraction_given_size
#print axioms retained_injective_ae
#print axioms retained_mem_region_ae
#print axioms poissonLaw_eq_finiteVolume
#print axioms expected_region_count
#print axioms unconditional_fraction_lt_half
#print axioms unit_intensity_control
end PhysProof.MyrheimMeyerPoisson
