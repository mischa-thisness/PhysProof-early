import PhysProof.Foundations.Pregeometry.MyrheimMeyerPoisson
import Mathlib.Probability.Moments.Variance
import Mathlib.MeasureTheory.Function.ConvergenceInMeasure

/-!
# Concentration of the actual two-dimensional ordering fraction

Disjoint index pairs give independent scores. Overlapping pairs need not be
independent; their covariance is bounded explicitly. Counting these overlaps
gives a variance bound and convergence in probability on the actual iid
placement law. Original opaque dimension-estimator interfaces are unchanged.
-/

set_option autoImplicit false
noncomputable section
open MeasureTheory ProbabilityTheory Set Filter
open scoped BigOperators ENNReal NNReal Topology
namespace PhysProof.MyrheimMeyerConcentration
open MyrheimMeyerTwoDimensional (Event Precedes)
open MyrheimMeyerDiamondTransport (Diamond)
open MyrheimMeyerDiamondTransport.Diamond

/-- The actual causal indicator for a directed pair of index coordinates. -/
def pairScore {n : ℕ} (ij : Fin n × Fin n) (ω : Fin n → Event) : ℝ :=
  {x : Fin n → Event | Precedes (x ij.1) (x ij.2)}.indicator (fun _ => 1) ω

@[fun_prop] theorem measurable_pairScore {n : ℕ} (ij : Fin n × Fin n) :
    Measurable (pairScore ij) := by
  apply measurable_const.indicator
  exact measurableSet_le (by fun_prop) (by fun_prop)

theorem pairScore_bounds {n : ℕ} (ij : Fin n × Fin n) (ω : Fin n → Event) :
    0 ≤ pairScore ij ω ∧ pairScore ij ω ≤ 1 := by
  classical
  simp only [pairScore, Set.indicator_apply]
  split_ifs <;> norm_num

theorem pairScore_memLp (D : Diamond) {n : ℕ} (ij : Fin n × Fin n) :
    MemLp (pairScore ij) 2 (D.iidLaw n) := by
  apply MemLp.of_bound (measurable_pairScore ij).aestronglyMeasurable 1
  exact ae_of_all _ fun ω => by
    rw [Real.norm_eq_abs,abs_of_nonneg (pairScore_bounds ij ω).1]
    exact (pairScore_bounds ij ω).2

/-- A deliberately uniform covariance bound, valid even when the pairs overlap. -/
theorem pairScore_covariance_le_one (D : Diamond) {n : ℕ}
    (ij kl : Fin n × Fin n) : cov[pairScore ij,pairScore kl;D.iidLaw n] ≤ 1 := by
  rw [covariance_eq_sub (pairScore_memLp D ij) (pairScore_memLp D kl)]
  have hi : 0 ≤ ∫ ω, pairScore ij ω ∂D.iidLaw n :=
    integral_nonneg (fun ω => (pairScore_bounds ij ω).1)
  have hj : 0 ≤ ∫ ω, pairScore kl ω ∂D.iidLaw n :=
    integral_nonneg (fun ω => (pairScore_bounds kl ω).1)
  have hm : (∫ ω, pairScore ij ω * pairScore kl ω ∂D.iidLaw n) ≤ 1 := by
    calc
      _ ≤ ∫ _ω, (1:ℝ) ∂D.iidLaw n := by
        apply integral_mono ((pairScore_memLp D ij).integrable_mul (pairScore_memLp D kl))
          (integrable_const _)
        intro ω
        have ha := pairScore_bounds ij ω
        have hb := pairScore_bounds kl ω
        change pairScore ij ω * pairScore kl ω ≤ 1
        calc
          _ ≤ 1 * pairScore kl ω := mul_le_mul_of_nonneg_right ha.2 hb.1
          _ ≤ 1 := by simpa using hb.2
      _ = 1 := by simp
  change (∫ ω, pairScore ij ω * pairScore kl ω ∂D.iidLaw n) - _ ≤ _
  nlinarith [mul_nonneg hi hj]

/-- Independence is earned only when the two pairs share no coordinate. -/
theorem pairScore_independent (D : Diamond) {n : ℕ} (ij kl : Fin n × Fin n)
    (h11 : ij.1 ≠ kl.1) (h12 : ij.1 ≠ kl.2)
    (h21 : ij.2 ≠ kl.1) (h22 : ij.2 ≠ kl.2) :
    IndepFun (pairScore ij) (pairScore kl) (D.iidLaw n) := by
  have h : iIndepFun (fun i : Fin n => fun ω : Fin n → Event => ω i) (D.iidLaw n) :=
    iIndepFun_pi (fun _ => measurable_id.aemeasurable)
  have hp := h.indepFun_prodMk_prodMk (fun i => measurable_pi_apply i)
    ij.1 ij.2 kl.1 kl.2 h11 h12 h21 h22
  let f : Event × Event → ℝ := {p | Precedes p.1 p.2}.indicator (fun _ => 1)
  have hf : Measurable f := by
    apply measurable_const.indicator
    exact measurableSet_le (by fun_prop) (by fun_prop)
  exact hp.comp hf hf

theorem pairScore_covariance_eq_zero (D : Diamond) {n : ℕ} (ij kl : Fin n × Fin n)
    (h11 : ij.1 ≠ kl.1) (h12 : ij.1 ≠ kl.2)
    (h21 : ij.2 ≠ kl.1) (h22 : ij.2 ≠ kl.2) :
    cov[pairScore ij,pairScore kl;D.iidLaw n] = 0 :=
  (pairScore_independent D ij kl h11 h12 h21 h22).covariance_eq_zero
    (pairScore_memLp D ij) (pairScore_memLp D kl)

/-- Four elementary coordinate coincidences dominate the covariance. -/
def overlapBound {n : ℕ} (ij kl : Fin n × Fin n) : ℝ :=
  (if ij.1 = kl.1 then 1 else 0) + (if ij.1 = kl.2 then 1 else 0) +
  (if ij.2 = kl.1 then 1 else 0) + (if ij.2 = kl.2 then 1 else 0)

theorem overlapBound_nonneg {n : ℕ} (ij kl : Fin n × Fin n) :
    0 ≤ overlapBound ij kl := by
  unfold overlapBound
  positivity

theorem pairScore_covariance_le_overlap (D : Diamond) {n : ℕ} (ij kl : Fin n × Fin n) :
    cov[pairScore ij,pairScore kl;D.iidLaw n] ≤ overlapBound ij kl := by
  by_cases h11 : ij.1 = kl.1
  · exact (pairScore_covariance_le_one D ij kl).trans (by
      unfold overlapBound; split_ifs <;> norm_num at *)
  by_cases h12 : ij.1 = kl.2
  · exact (pairScore_covariance_le_one D ij kl).trans (by
      unfold overlapBound; split_ifs <;> norm_num at *)
  by_cases h21 : ij.2 = kl.1
  · exact (pairScore_covariance_le_one D ij kl).trans (by
      unfold overlapBound; split_ifs <;> norm_num at *)
  by_cases h22 : ij.2 = kl.2
  · exact (pairScore_covariance_le_one D ij kl).trans (by
      unfold overlapBound; split_ifs; norm_num at *)
  rw [pairScore_covariance_eq_zero D ij kl h11 h12 h21 h22]
  exact overlapBound_nonneg ij kl

/-- Summing the coincidence majorant over all second index pairs is exactly 4n. -/
theorem sum_overlapBound {n : ℕ} (ij : Fin n × Fin n) :
    (∑ kl : Fin n × Fin n, overlapBound ij kl) = 4*(n:ℝ) := by
  rw [Fintype.sum_prod_type]
  simp only [overlapBound,Finset.sum_add_distrib]
  simp [apply_ite]
  ring

/-- The actual directed count is square-integrable, including empty samples. -/
theorem causalCount_memLp (D : Diamond) (n : ℕ) :
    MemLp (@causalCount n) 2 (D.iidLaw n) := by
  classical
  change MemLp (fun ω => ∑ ij ∈ (Finset.univ : Finset (Fin n)).offDiag,
    pairScore ij ω) 2 (D.iidLaw n)
  exact memLp_finset_sum _ (fun ij _ => pairScore_memLp D ij)

/-- At most a cubic number of pair-pair terms can have nonzero covariance. -/
theorem causalCount_variance_bound (D : Diamond) (n : ℕ) :
    Var[@causalCount n;D.iidLaw n] ≤ 4*(n:ℝ)^3 := by
  classical
  change Var[fun ω => ∑ ij ∈ (Finset.univ : Finset (Fin n)).offDiag,
    pairScore ij ω;D.iidLaw n] ≤ _
  rw [variance_fun_sum' (fun ij _ => pairScore_memLp D ij)]
  calc
    _ ≤ ∑ ij ∈ (Finset.univ : Finset (Fin n)).offDiag, 4*(n:ℝ) := by
      apply Finset.sum_le_sum
      intro ij _
      calc
        _ ≤ ∑ kl ∈ (Finset.univ : Finset (Fin n)).offDiag, overlapBound ij kl :=
          Finset.sum_le_sum (fun kl _ => pairScore_covariance_le_overlap D ij kl)
        _ ≤ ∑ kl : Fin n × Fin n, overlapBound ij kl :=
          Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
            (fun kl _ _ => overlapBound_nonneg ij kl)
        _ = _ := sum_overlapBound ij
    _ ≤ ∑ _ij : Fin n × Fin n, 4*(n:ℝ) :=
      Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
        (fun _ _ _ => by positivity)
    _ = 4*(n:ℝ)^3 := by simp; ring

/-- The real sample fraction is genuinely square-integrable. -/
theorem causalFraction_memLp (D : Diamond) (n : ℕ) :
    MemLp (@causalFraction n) 2 (D.iidLaw n) :=
  (causalCount_memLp D n).const_mul _

/-- A coarse quantitative variance estimate suffices for consistency. -/
theorem causalFraction_variance_bound (D : Diamond) (n : ℕ) (hn : 2 ≤ n) :
    Var[@causalFraction n;D.iidLaw n] ≤ 64/(n:ℝ) := by
  have hn2 : (2:ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : 0 < (n:ℝ) := by linarith
  have hn1 : 0 < (n:ℝ)-1 := by linarith
  change Var[fun ω => (2/((n:ℝ)*((n:ℝ)-1)))*causalCount ω;D.iidLaw n] ≤ _
  rw [variance_const_mul]
  calc
    _ ≤ (2/((n:ℝ)*((n:ℝ)-1)))^2 * (4*(n:ℝ)^3) :=
      mul_le_mul_of_nonneg_left (causalCount_variance_bound D n) (sq_nonneg _)
    _ ≤ 64/(n:ℝ) := by
      field_simp
      nlinarith [sq_nonneg ((n:ℝ)-2)]

/-- Chebyshev applied to the earned actual mean and variance. -/
theorem deviation_probability_bound (D : Diamond) (n : ℕ) (hn : 2 ≤ n)
    (ε : ℝ) (hε : 0 < ε) :
    (D.iidLaw n).real {ω | ε ≤ |causalFraction ω-1/2|} ≤ (64/(n:ℝ))/ε^2 := by
  have hc := meas_ge_le_variance_div_sq (causalFraction_memLp D n) hε
  rw [D.expected_causalFraction n hn] at hc
  calc
    _ ≤ (ENNReal.ofReal (Var[@causalFraction n;D.iidLaw n]/ε^2)).toReal :=
      ENNReal.toReal_mono ENNReal.ofReal_ne_top hc
    _ = Var[@causalFraction n;D.iidLaw n]/ε^2 :=
      ENNReal.toReal_ofReal (div_nonneg (variance_nonneg _ _) (sq_nonneg _))
    _ ≤ _ := div_le_div_of_nonneg_right (causalFraction_variance_bound D n hn) (sq_nonneg _)

/-- In every actual diamond, the observed fraction concentrates around one half. -/
theorem deviation_probability_tendsto_zero (D : Diamond) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun n : ℕ => (D.iidLaw n).real
      {ω | ε ≤ |causalFraction ω-1/2|}) atTop (𝓝 0) := by
  have hlim : Tendsto (fun n : ℕ => (64/(n:ℝ))/ε^2) atTop (𝓝 0) := by
    simpa using ((tendsto_natCast_atTop_atTop (R := ℝ)).const_div_atTop (64:ℝ)).div_const (ε^2)
  apply squeeze_zero' (Filter.Eventually.of_forall fun _ => measureReal_nonneg)
    (eventually_atTop.2 ⟨2,fun n hn => deviation_probability_bound D n hn ε hε⟩) hlim

/-- The prefix observable on one common infinite iid placement space. -/
def prefixFraction (n : ℕ) (ω : ℕ → Event) : ℝ :=
  causalFraction (MyrheimMeyerPoisson.samplePrefix n ω)

@[fun_prop] theorem measurable_causalFraction (n : ℕ) :
    Measurable (@causalFraction n) :=
  measurable_const.mul (measurable_causalCount n)

@[fun_prop] theorem measurable_prefixFraction (n : ℕ) : Measurable (prefixFraction n) :=
  (measurable_causalFraction n).comp (MyrheimMeyerPoisson.measurable_samplePrefix n)

/-- Prefix deviation probabilities agree with the actual finite iid laws. -/
theorem prefixFraction_deviation_law (D : Diamond) (n : ℕ) (ε : ℝ) :
    (Pregeometry.PoissonSpatial.placementLaw D.law).real
      {ω | ε ≤ |prefixFraction n ω-1/2|} =
        (D.iidLaw n).real {ω | ε ≤ |causalFraction ω-1/2|} := by
  have hm : MeasurableSet {ω : Fin n → Event | ε ≤ |causalFraction ω-1/2|} := by
    apply measurableSet_le measurable_const
    simpa only [Real.norm_eq_abs] using ((measurable_causalFraction n).sub_const (1/2)).norm
  rw [← (MyrheimMeyerPoisson.samplePrefix_preserving D n).map_eq,
    measureReal_def,measureReal_def,
    Measure.map_apply (MyrheimMeyerPoisson.measurable_samplePrefix n) hm]
  rfl

/-- Genuine convergence in probability on the common infinite placement law. -/
theorem prefixFraction_tendstoInMeasure (D : Diamond) :
    TendstoInMeasure (Pregeometry.PoissonSpatial.placementLaw D.law)
      prefixFraction atTop (fun _ => (1:ℝ)/2) := by
  rw [tendstoInMeasure_iff_measureReal_norm]
  intro ε hε
  simpa only [Real.norm_eq_abs,prefixFraction_deviation_law] using
    deviation_probability_tendsto_zero D ε hε

/-- The small samples retain their totalized zero fractions, not a fictitious half. -/
theorem small_sample_control :
    (∀ ω : Fin 0 → Event, causalFraction ω = 0) ∧
    (∀ ω : Fin 1 → Event, causalFraction ω = 0) := by
  constructor <;> intro ω <;> simp [causalFraction]

/-- Concentration is compatible with nonconstant finite observations in every diamond. -/
theorem realized_control (D : Diamond) :
    causalFraction (D.sampleMap MyrheimMeyerTwoDimensional.timelikeSample) = 1 ∧
    causalFraction (D.sampleMap MyrheimMeyerTwoDimensional.spacelikeSample) = 0 :=
  D.finite_sample_control

#check prefixFraction_tendstoInMeasure
#check deviation_probability_bound
assert_pure_kernel pairScore
assert_pure_kernel measurable_pairScore
assert_pure_kernel pairScore_bounds
assert_pure_kernel pairScore_memLp
assert_pure_kernel pairScore_covariance_le_one
assert_pure_kernel pairScore_independent
assert_pure_kernel pairScore_covariance_eq_zero
assert_pure_kernel overlapBound
assert_pure_kernel overlapBound_nonneg
assert_pure_kernel pairScore_covariance_le_overlap
assert_pure_kernel sum_overlapBound
assert_pure_kernel causalCount_memLp
assert_pure_kernel causalCount_variance_bound
assert_pure_kernel causalFraction_memLp
assert_pure_kernel causalFraction_variance_bound
assert_pure_kernel deviation_probability_bound
assert_pure_kernel deviation_probability_tendsto_zero
assert_pure_kernel prefixFraction
assert_pure_kernel measurable_causalFraction
assert_pure_kernel measurable_prefixFraction
assert_pure_kernel prefixFraction_deviation_law
assert_pure_kernel prefixFraction_tendstoInMeasure
assert_pure_kernel small_sample_control
assert_pure_kernel realized_control
#print axioms pairScore_independent
#print axioms pairScore_covariance_le_overlap
#print axioms sum_overlapBound
#print axioms causalCount_variance_bound
#print axioms causalFraction_variance_bound
#print axioms deviation_probability_bound
#print axioms deviation_probability_tendsto_zero
#print axioms prefixFraction_tendstoInMeasure
#print axioms realized_control
end PhysProof.MyrheimMeyerConcentration
