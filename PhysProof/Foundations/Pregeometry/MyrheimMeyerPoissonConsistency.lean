import PhysProof.Foundations.Pregeometry.MyrheimMeyerConcentration
import Mathlib.Analysis.SpecialFunctions.Exp

/-!
# Consistency with a genuinely Poisson sample size

The actual random-size ordering fraction concentrates as intensity grows.
Finite Poisson lower tails control small samples; the earned fixed-size
Chebyshev bound controls the remaining sizes. This is a varying-law probability
limit, without an assumed almost-sure coupling across intensities.
-/

set_option autoImplicit false
noncomputable section
open MeasureTheory ProbabilityTheory Set Filter
open scoped BigOperators ENNReal NNReal Topology
namespace PhysProof.MyrheimMeyerPoissonConsistency
open MyrheimMeyerTwoDimensional (Event)
open MyrheimMeyerDiamondTransport (Diamond)
open MyrheimMeyerPoisson MyrheimMeyerConcentration

/-- Every finite Poisson lower tail is an actual finite sum of atom probabilities. -/
theorem lower_tail_formula (r : ℝ≥0) (K : ℕ) :
    (poissonMeasure r).real {n | n < K} =
      ∑ k ∈ Finset.range K, Real.exp (-(r:ℝ))*(r:ℝ)^k/(k.factorial:ℝ) := by
  have he : {n : ℕ | n < K} = (Finset.range K : Set ℕ) := by ext n; simp
  rw [he,← sum_measureReal_singleton]
  simp only [poissonMeasure_real_singleton]

/-- Small sample sizes disappear in probability as the actual intensity grows. -/
theorem lower_tail_tendsto_zero (K : ℕ) :
    Tendsto (fun r : ℝ≥0 => (poissonMeasure r).real {n | n < K}) atTop (𝓝 0) := by
  simp_rw [lower_tail_formula]
  have h : ∀ k ∈ Finset.range K,
      Tendsto (fun r : ℝ≥0 => Real.exp (-(r:ℝ))*(r:ℝ)^k/(k.factorial:ℝ))
        atTop (𝓝 0) := by
    intro k _
    have h := ((Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero k).comp
      (NNReal.tendsto_coe_atTop.mpr tendsto_id)).div_const (k.factorial:ℝ)
    simpa only [Function.comp_def,mul_comm,zero_div] using! h
  simpa only [Finset.sum_const_zero] using tendsto_finsetSum _ h

/-- Deviation observable on the genuine Poisson-size/placement product space. -/
def deviationEvent (ε : ℝ) : Set (ℕ × (ℕ → Event)) :=
  {ω | ε ≤ |fraction ω-1/2|}

theorem measurable_deviationEvent (ε : ℝ) : MeasurableSet (deviationEvent ε) := by
  apply measurableSet_le measurable_const
  simpa only [Real.norm_eq_abs] using (measurable_fraction.sub_const (1/2)).norm

/-- The actual prefix deviation probability at a fixed size. -/
def sliceProbability (D : Diamond) (ε : ℝ) (n : ℕ) : ℝ :=
  (Pregeometry.PoissonSpatial.placementLaw D.law).real
    {ω | ε ≤ |prefixFraction n ω-1/2|}

theorem sliceProbability_bounds (D : Diamond) (ε : ℝ) (n : ℕ) :
    0 ≤ sliceProbability D ε n ∧ sliceProbability D ε n ≤ 1 :=
  ⟨measureReal_nonneg,measureReal_le_one⟩

theorem sliceProbability_integrable (D : Diamond) (ε : ℝ) (r : ℝ≥0) :
    Integrable (sliceProbability D ε) (poissonMeasure r) := by
  apply (integrable_const (1:ℝ)).mono' (measurable_of_countable _).aestronglyMeasurable
  exact ae_of_all _ fun n => by
    rw [Real.norm_eq_abs,abs_of_nonneg (sliceProbability_bounds D ε n).1]
    exact (sliceProbability_bounds D ε n).2

/-- Fubini uses the actual independent Poisson size and iid positions. -/
theorem deviation_probability_mixture (D : Diamond) (r : ℝ≥0) (ε : ℝ) :
    (poissonLaw D r).real (deviationEvent ε) =
      ∫ n, sliceProbability D ε n ∂poissonMeasure r := by
  have hm := measurable_deviationEvent ε
  have hi : Integrable ((deviationEvent ε).indicator (fun _ => (1:ℝ))) (poissonLaw D r) :=
    (integrable_const _).indicator hm
  have hind : (∫ ω, (deviationEvent ε).indicator (fun _ => (1:ℝ)) ω ∂poissonLaw D r) =
      (poissonLaw D r).real (deviationEvent ε) := by
    simpa only [smul_eq_mul,mul_one] using
      integral_indicator_const (μ := poissonLaw D r) (1:ℝ) hm
  rw [← hind,poissonLaw,
    Pregeometry.PoissonSpatial.spatialLaw,integral_prod _ hi]
  congr 1
  ext n
  have hs : MeasurableSet {ω : ℕ → Event | ε ≤ |prefixFraction n ω-1/2|} := by
    apply measurableSet_le measurable_const
    simpa only [Real.norm_eq_abs] using ((measurable_prefixFraction n).sub_const (1/2)).norm
  simpa only [smul_eq_mul,mul_one] using!
    integral_indicator_const (μ := Pregeometry.PoissonSpatial.placementLaw D.law) (1:ℝ) hs

/-- A cutoff separates the rare small samples from the concentrated large samples. -/
theorem deviation_probability_cutoff (D : Diamond) (r : ℝ≥0) (ε : ℝ) (hε : 0 < ε)
    (K : ℕ) (hK : 2 ≤ K) :
    (poissonLaw D r).real (deviationEvent ε) ≤
      (poissonMeasure r).real {n | n < K} + (64/(K:ℝ))/ε^2 := by
  classical
  rw [deviation_probability_mixture]
  have hm : MeasurableSet {n : ℕ | n < K} := measurableSet_lt measurable_id measurable_const
  calc
    _ ≤ ∫ n : ℕ, {n : ℕ | n < K}.indicator (fun _ => (1:ℝ)) n +
        (64/(K:ℝ))/ε^2 ∂poissonMeasure r := by
      apply integral_mono (sliceProbability_integrable D ε r)
        (((integrable_const (1:ℝ)).indicator hm).add (integrable_const _))
      intro n
      change sliceProbability D ε n ≤
        {n : ℕ | n < K}.indicator (fun _ => (1:ℝ)) n + (64/(K:ℝ))/ε^2
      by_cases hn : n < K
      · rw [Set.indicator_of_mem (show n ∈ {n : ℕ | n < K} from hn)]
        exact (sliceProbability_bounds D ε n).2.trans (le_add_of_nonneg_right (by positivity))
      · rw [Set.indicator_of_notMem (show n ∉ {n : ℕ | n < K} from hn),zero_add]
        have hKn : K ≤ n := by omega
        calc
          sliceProbability D ε n ≤ (64/(n:ℝ))/ε^2 := by
            rw [sliceProbability,prefixFraction_deviation_law]
            exact deviation_probability_bound D n (hK.trans hKn) ε hε
          _ ≤ (64/(K:ℝ))/ε^2 := by
            gcongr
    _ = _ := by
      rw [integral_add ((integrable_const (1:ℝ)).indicator hm) (integrable_const _),
        integral_indicator_const (1:ℝ) hm,integral_const]
      simp

/-- Actual Poisson-size ordering fractions concentrate at one half as intensity grows. -/
theorem deviation_probability_tendsto (D : Diamond) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun r : ℝ≥0 => (poissonLaw D r).real (deviationEvent ε)) atTop (𝓝 0) := by
  apply tendsto_order.2
  constructor
  · intro a ha
    exact Eventually.of_forall fun _ => ha.trans_le measureReal_nonneg
  · intro b hb
    have hKlim : Tendsto (fun K : ℕ => (64/(K:ℝ))/ε^2) atTop (𝓝 0) := by
      simpa only [zero_div] using
        ((tendsto_natCast_atTop_atTop (R := ℝ)).const_div_atTop (64:ℝ)).div_const (ε^2)
    obtain ⟨K,hK,hKb⟩ := ((eventually_ge_atTop 2).and
      (hKlim (gt_mem_nhds (half_pos hb)))).exists
    filter_upwards [lower_tail_tendsto_zero K (gt_mem_nhds (half_pos hb))] with r hr
    dsimp at hr hKb
    have hbound := deviation_probability_cutoff D r ε hε K hK
    linarith

/-- The actual geometric intensity diverges with density in every nondegenerate diamond. -/
theorem intensity_tendsto (D : Diamond) : Tendsto (intensity D) atTop atTop := by
  apply NNReal.tendsto_coe_atTop.mp
  have hv : 0 < ((volume D.region).toNNReal:ℝ) :=
    ENNReal.toNNReal_pos D.region_volume_ne_zero D.region_volume_ne_top
  have h := (NNReal.tendsto_coe_atTop.mpr
    (tendsto_id : Tendsto (id : ℝ≥0 → ℝ≥0) atTop atTop)).const_mul_atTop hv
  simpa only [intensity,NNReal.coe_mul,mul_comm] using! h

/-- Density consistency concerns the same finite-volume geometric Poisson construction. -/
theorem density_deviation_probability_tendsto (D : Diamond) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun density : ℝ≥0 =>
      (poissonLaw D (intensity D density)).real (deviationEvent ε)) atTop (𝓝 0) :=
  (deviation_probability_tendsto D ε hε).comp (intensity_tendsto D)

/-- The exact empty/singleton correction vanishes in the mean as well. -/
theorem mean_fraction_tendsto (D : Diamond) :
    Tendsto (fun r : ℝ≥0 => ∫ ω, fraction ω ∂poissonLaw D r) atTop (𝓝 (1/2:ℝ)) := by
  have hco : Tendsto (fun r : ℝ≥0 => (r:ℝ)) atTop atTop :=
    NNReal.tendsto_coe_atTop.mpr tendsto_id
  have h0 := (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 0).comp hco
  have h1 := (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 1).comp hco
  have h := ((h0.add h1).const_sub 1).div_const 2
  norm_num only [pow_zero,one_mul,pow_one,zero_add,sub_zero] at h
  apply h.congr'
  exact Eventually.of_forall fun r => by
    dsimp
    rw [expected_fraction]
    ring

/-- The density limit is also stated directly for the normalized geometric-volume construction. -/
theorem finiteVolume_deviation_probability_tendsto (D : Diamond) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun density : ℝ≥0 =>
      (Pregeometry.PoissonSpatial.finiteVolumeLaw density
        ((volume : Measure Event).restrict D.region)).real (deviationEvent ε)) atTop (𝓝 0) := by
  simp_rw [← poissonLaw_eq_finiteVolume D]
  exact density_deviation_probability_tendsto D ε hε

/-- Empty samples give a strictly positive deviation probability at every finite intensity. -/
theorem empty_sample_deviation_bound (D : Diamond) (r : ℝ≥0) :
    Real.exp (-(r:ℝ)) ≤ (poissonLaw D r).real (deviationEvent (1/4)) := by
  have hs : ({0} ×ˢ (univ : Set (ℕ → Event))) ⊆ deviationEvent (1/4) := by
    rintro ⟨n,x⟩ ⟨hn,_⟩
    have hn0 : n = 0 := hn
    subst n
    change (1/4:ℝ) ≤ |fraction (0,x)-1/2|
    rw [fraction_small (0,x) (by norm_num)]
    norm_num
  calc
    Real.exp (-(r:ℝ)) = (poissonLaw D r).real ({0} ×ˢ (univ : Set (ℕ → Event))) := by
      rw [measureReal_def,size_probability D]
      change Real.exp (-(r:ℝ)) = (poissonMeasure r).real {0}
      rw [poissonMeasure_real_singleton]
      norm_num
    _ ≤ _ := measureReal_mono hs

/-- Asymptotic concentration does not give exact finite-intensity observations or means. -/
theorem finite_intensity_control (D : Diamond) (r : ℝ≥0) :
    0 < (poissonLaw D r).real (deviationEvent (1/4)) ∧
      (∫ ω, fraction ω ∂poissonLaw D r) < 1/2 :=
  ⟨(Real.exp_pos _).trans_le (empty_sample_deviation_bound D r),
    unconditional_fraction_lt_half D r⟩

/-- At zero intensity the deviation event has probability one and the mean is zero. -/
theorem zero_intensity_control (D : Diamond) :
    (poissonLaw D 0).real (deviationEvent (1/4)) = 1 ∧
      (∫ ω, fraction ω ∂poissonLaw D 0) = 0 := by
  constructor
  · apply le_antisymm measureReal_le_one
    simpa only [NNReal.coe_zero,neg_zero,Real.exp_zero] using empty_sample_deviation_bound D 0
  · rw [expected_fraction]
    norm_num

/-- The actual mean also converges as geometric sampling density increases. -/
theorem density_mean_fraction_tendsto (D : Diamond) :
    Tendsto (fun density : ℝ≥0 => ∫ ω, fraction ω ∂poissonLaw D (intensity D density))
      atTop (𝓝 (1 / 2 : ℝ)) :=
  (mean_fraction_tendsto D).comp (intensity_tendsto D)

example (D : Diamond) : (poissonLaw D 0).real (deviationEvent (1/4)) = 1 :=
  (zero_intensity_control D).1
example (D : Diamond) :
    Tendsto (fun density : ℝ≥0 =>
      (Pregeometry.PoissonSpatial.finiteVolumeLaw density
        ((volume : Measure Event).restrict D.region)).real (deviationEvent (1/4)))
      atTop (𝓝 0) :=
  finiteVolume_deviation_probability_tendsto D (1/4) (by norm_num)

#check deviation_probability_tendsto
#check finiteVolume_deviation_probability_tendsto
assert_pure_kernel lower_tail_formula
assert_pure_kernel lower_tail_tendsto_zero
assert_pure_kernel deviationEvent
assert_pure_kernel measurable_deviationEvent
assert_pure_kernel sliceProbability
assert_pure_kernel sliceProbability_bounds
assert_pure_kernel sliceProbability_integrable
assert_pure_kernel deviation_probability_mixture
assert_pure_kernel deviation_probability_cutoff
assert_pure_kernel deviation_probability_tendsto
assert_pure_kernel intensity_tendsto
assert_pure_kernel density_deviation_probability_tendsto
assert_pure_kernel mean_fraction_tendsto
assert_pure_kernel finiteVolume_deviation_probability_tendsto
assert_pure_kernel empty_sample_deviation_bound
assert_pure_kernel finite_intensity_control
assert_pure_kernel zero_intensity_control
assert_pure_kernel density_mean_fraction_tendsto
#print axioms lower_tail_tendsto_zero
#print axioms deviation_probability_mixture
#print axioms deviation_probability_cutoff
#print axioms deviation_probability_tendsto
#print axioms finiteVolume_deviation_probability_tendsto
#print axioms mean_fraction_tendsto
#print axioms empty_sample_deviation_bound
#print axioms finite_intensity_control
#print axioms zero_intensity_control
end PhysProof.MyrheimMeyerPoissonConsistency
