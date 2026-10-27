/- @dashboard
id: poisson_minkowski_finite_volume_law
label: Finite-Volume Joint Poisson Laws
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_first_moment
desc: Arbitrary measurable finite-volume regions have actual independent joint Poisson counts.
relevance: Removes boundedness without losing finite-mass and noncollision obligations.
diffRationale: Dominated characteristic limits and unbounded positive-volume tail controls.
ref: Actual Minkowski Poisson law and characteristic-function determination
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Integral/DominatedConvergence.html
-/

/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiFirstMoment
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# Joint Poisson laws on measurable finite-volume Minkowski regions

Finite geometric volume replaces boundedness. Actual random mass is finite almost
surely before any conversion to real counts; dominated convergence of the genuine
joint characteristic integrals then extends the bounded-family law. No independence
between overlapping successive exhaustions is assumed. The original opaque
sprinkling interface and arbitrary-manifold specifications remain unchanged.

Three disjoint countable unions of shrinking coordinate boxes each have volume
one, with positive volume outside every ball. Their actual count law gives a
positive chance of an observed point beyond any radius. Each window still has
only finitely many retained points almost surely; unbounded probability support
is not a claim of infinitely many realized points in a finite-volume window.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set Filter
open scoped NNReal ENNReal Topology

namespace PhysProof.PoissonMinkowskiFiniteVolumeLaw
open PoissonMinkowskiLocallyFinite PoissonMinkowskiBoundedLaw PoissonMinkowskiLorentzLaw
open PoissonMinkowskiFirstMoment PoissonMinkowskiDistinctCount PoissonMinkowskiSimplicity

/-- The real evaluation limit is taken only at finite actual mass. -/
theorem real_eval_exhaustion (ν : Measure Spacetime) (A : Set Spacetime) (hν : ν A ≠ ∞) :
    Tendsto (fun n : ℕ => ν.real (A ∩ Metric.closedBall (0 : Spacetime) n))
      atTop (𝓝 (ν.real A)) := by
  have hm : Monotone (fun n : ℕ => ν (A ∩ Metric.closedBall (0 : Spacetime) n)) := by
    intro m n hmn
    exact measure_mono (Set.inter_subset_inter_right _
      (Metric.closedBall_subset_closedBall (by exact_mod_cast hmn)))
  have ht := tendsto_atTop_iSup hm
  rw [← measure_eq_iSup_bounded ν A] at ht
  exact (ENNReal.tendsto_toReal hν).comp ht

/-- Finite intensity earns finite actual sample mass almost surely. -/
theorem finiteVolume_mass_finite_ae (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hv : volume A ≠ ∞) :
    ∀ᵐ ω ∂samplingLaw ρ, sampleMeasure ω A < ∞ := by
  apply ae_lt_top' ((Measure.measurable_coe hA).comp sampleMeasure_measurable).aemeasurable
  change (∫⁻ ω, sampleMeasure ω A ∂samplingLaw ρ) ≠ ∞
  rw [expected_mass ρ A hA]
  exact ENNReal.mul_ne_top ENNReal.coe_ne_top hv

section Family
variable {ι : Type*} [Fintype ι]

omit [Fintype ι] in
/-- A single probability-one event supplies finiteness in all family coordinates. -/
theorem finiteVolume_family_finite_ae [Finite ι] (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ i, sampleMeasure ω (A i) < ∞ :=
  ae_all_iff.mpr (fun i => finiteVolume_mass_finite_ae ρ (A i) (hA i) (hv i))

/-- Bounded characteristic integrands converge under the actual probability law. -/
theorem family_charFun_exhaustion_tendsto (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞)
    (L : StrongDual ℝ (ι → ℝ)) :
    Tendsto (fun n : ℕ => charFunDual ((samplingLaw ρ).map (fun ω i =>
      (sampleMeasure ω).real (A i ∩ Metric.closedBall (0 : Spacetime) n))) L)
      atTop (𝓝 (charFunDual ((samplingLaw ρ).map (fun ω i =>
        (sampleMeasure ω).real (A i))) L)) := by
  let F (n : ℕ) (ω : Sample) : ι → ℝ := fun i =>
    (sampleMeasure ω).real (A i ∩ Metric.closedBall (0 : Spacetime) n)
  let X (ω : Sample) : ι → ℝ := fun i => (sampleMeasure ω).real (A i)
  let e (v : ι → ℝ) : ℂ := Complex.exp ((L v : ℂ) * Complex.I)
  have he : Continuous e := by fun_prop
  have hF (n : ℕ) : Measurable (F n) := measurable_pi_lambda _ (fun i =>
    bounded_count_measurable _ ((hA i).inter measurableSet_closedBall))
  have hX : Measurable X := measurable_pi_lambda _ (fun i =>
    bounded_count_measurable _ (hA i))
  have hlim : ∀ᵐ ω ∂samplingLaw ρ,
      Tendsto (fun n => e (F n ω)) atTop (𝓝 (e (X ω))) := by
    filter_upwards [finiteVolume_family_finite_ae ρ A hA hv] with ω hω
    apply (he.tendsto (X ω)).comp
    apply tendsto_pi_nhds.mpr
    intro i
    exact real_eval_exhaustion (sampleMeasure ω) (A i) (hω i).ne
  have hi := tendsto_integral_of_dominated_convergence (fun _ : Sample => (1 : ℝ))
    (fun n => (he.measurable.comp (hF n)).aestronglyMeasurable)
    (integrable_const (1 : ℝ))
    (fun n => Filter.Eventually.of_forall fun ω => by
      exact (Complex.norm_exp_ofReal_mul_I (L (F n ω))).le) hlim
  have hc (f : Sample → ι → ℝ) (hf : Measurable f) :
      charFunDual ((samplingLaw ρ).map f) L = ∫ ω, e (f ω) ∂samplingLaw ρ := by
    rw [charFunDual_apply, integral_map hf.aemeasurable he.measurable.aestronglyMeasurable]
  have hseq : (fun n => charFunDual ((samplingLaw ρ).map (F n)) L) =
      (fun n => ∫ ω, e (F n ω) ∂samplingLaw ρ) := funext fun n => hc _ (hF n)
  change Tendsto (fun n => charFunDual ((samplingLaw ρ).map (F n)) L) atTop
    (𝓝 (charFunDual ((samplingLaw ρ).map X) L))
  rw [hseq, hc X hX]
  exact hi

/-- Actual joint characteristic function without a boundedness hypothesis. -/
theorem finiteVolume_family_charFun [DecidableEq ι] (ρ : ℝ≥0)
    (A : ι → Set Spacetime) (hA : ∀ i, MeasurableSet (A i))
    (hv : ∀ i, volume (A i) ≠ ∞)
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) (L : StrongDual ℝ (ι → ℝ)) :
    charFunDual ((samplingLaw ρ).map (fun ω i => (sampleMeasure ω).real (A i))) L =
      Complex.exp (∑ i, (ρ : ℂ) * (volume.real (A i) : ℂ) *
        (Complex.exp ((L (Pi.single i 1) : ℂ) * Complex.I) - 1)) := by
  let g (v : ι → ℝ) : ℂ := Complex.exp (∑ i, (ρ : ℂ) * (v i : ℂ) *
    (Complex.exp ((L (Pi.single i 1) : ℂ) * Complex.I) - 1))
  have hg : Continuous g := by fun_prop
  have hvlim := (hg.tendsto (fun i => volume.real (A i))).comp
    (tendsto_pi_nhds.mpr (fun i => real_eval_exhaustion volume (A i) (hv i)))
  apply tendsto_nhds_unique (family_charFun_exhaustion_tendsto ρ A hA hv L)
  have heq : (fun n : ℕ => charFunDual ((samplingLaw ρ).map (fun ω i =>
      (sampleMeasure ω).real (A i ∩ Metric.closedBall (0 : Spacetime) n))) L) =
      fun n : ℕ => g (fun i => volume.real (A i ∩ Metric.closedBall (0 : Spacetime) n)) := by
    funext n
    exact bounded_family_charFun ρ _ (fun i => (hA i).inter measurableSet_closedBall)
      (fun _ => Metric.isBounded_closedBall.subset Set.inter_subset_right)
      (fun i j hij => (hd hij).mono Set.inter_subset_left Set.inter_subset_left) L
  rw [heq]
  exact hvlim

/-- Every disjoint finite-volume family has its genuine independent product Poisson law. -/
theorem finiteVolume_count_family_law (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞)
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    (samplingLaw ρ).map (fun ω i => (sampleMeasure ω).real (A i)) =
      Measure.pi (fun i => (poissonMeasure (ρ * (volume (A i)).toNNReal)).map
        (fun n : ℕ => (n : ℝ))) := by
  classical
  haveI : IsProbabilityMeasure ((samplingLaw ρ).map
      (fun ω i => (sampleMeasure ω).real (A i))) :=
    Measure.isProbabilityMeasure_map
      (measurable_pi_lambda _ (fun i => bounded_count_measurable _ (hA i))).aemeasurable
  apply Measure.ext_of_charFunDual
  funext L
  rw [finiteVolume_family_charFun ρ A hA hv hd L, Complex.exp_sum, charFunDual_pi]
  apply Finset.prod_congr rfl
  intro i _
  rw [Pregeometry.PoissonSpatial.charFunDual_real_eq_charFun,
    Pregeometry.PoissonSpatial.charFun_poisson_count]
  simp only [NNReal.coe_mul, Complex.ofReal_mul, measureReal_def]
  rfl

omit [Fintype ι] in
/-- Each actual marginal is obtained from the joint probability law. -/
theorem finiteVolume_count_marginal [Finite ι] (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞)
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) (i : ι) :
    (samplingLaw ρ).map (fun ω => (sampleMeasure ω).real (A i)) =
      (poissonMeasure (ρ * (volume (A i)).toNNReal)).map (fun n : ℕ => (n : ℝ)) := by
  classical
  letI := Fintype.ofFinite ι
  haveI : ∀ i : ι, IsProbabilityMeasure ((poissonMeasure
      (ρ * (volume (A i)).toNNReal)).map (fun n : ℕ => (n : ℝ))) :=
    fun _ => Measure.isProbabilityMeasure_map (measurable_of_countable _).aemeasurable
  have h := congrArg (Measure.map (Function.eval i)) (finiteVolume_count_family_law ρ A hA hv hd)
  rw [Measure.map_map (measurable_pi_apply i)
    (measurable_pi_lambda _ (fun i => bounded_count_measurable _ (hA i))),
    (measurePreserving_eval _ i).map_eq] at h
  exact h

omit [Fintype ι] in
/-- Mutual independence comes from the full joint law, not separate marginal claims. -/
theorem finiteVolume_counts_iIndepFun [Finite ι] (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞)
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    iIndepFun (fun i ω => (sampleMeasure ω).real (A i)) (samplingLaw ρ) := by
  classical
  letI := Fintype.ofFinite ι
  apply (iIndepFun_iff_map_fun_eq_pi_map
    (fun i => (bounded_count_measurable _ (hA i)).aemeasurable)).2
  simp_rw [finiteVolume_count_marginal ρ A hA hv hd]
  exact finiteVolume_count_family_law ρ A hA hv hd

/-- Distinct retained-point counts have the same actual joint law after earned AE finiteness. -/
theorem finiteVolume_distinct_family_law (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞)
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    (samplingLaw ρ).map (fun ω i => (distinctCount (A i) ω : ℝ)) =
      Measure.pi (fun i => (poissonMeasure (ρ * (volume (A i)).toNNReal)).map
        (fun n : ℕ => (n : ℝ))) := by
  have hf : ∀ᵐ ω ∂samplingLaw ρ, ∀ i, (retainedLocations ω ∩ A i).Finite :=
    ae_all_iff.mpr (fun i => samplingLaw_ae_finite_region ρ (A i) (hA i) (hv i))
  have he : (fun ω i => (distinctCount (A i) ω : ℝ)) =ᵐ[samplingLaw ρ]
      (fun ω i => (sampleMeasure ω).real (A i)) := by
    filter_upwards [samplingLaw_ae_goodSample ρ, hf] with ω hω hfin
    funext i
    rw [distinctCount_eq_extended_toReal ω (A i) (hfin i),
      extendedDistinctCount_eq_sampleMeasure ω hω (A i), measureReal_def]
  rw [Measure.map_congr he]
  exact finiteVolume_count_family_law ρ A hA hv hd

/-- Transport to the actual Giry law uses measurable evaluations of the actual measure. -/
theorem countingMeasureLaw_finiteVolume_family (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hv : ∀ i, volume (A i) ≠ ∞)
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => fun i => ν.real (A i)) =
      Measure.pi (fun i => (poissonMeasure (ρ * (volume (A i)).toNNReal)).map
        (fun n : ℕ => (n : ℝ))) := by
  have hm : Measurable (fun ν : Measure Spacetime => fun i => ν.real (A i)) :=
    measurable_pi_lambda _ (fun i => (Measure.measurable_coe (hA i)).ennreal_toReal)
  rw [countingMeasureLaw, Measure.map_map hm sampleMeasure_measurable]
  exact finiteVolume_count_family_law ρ A hA hv hd

end Family

/-- A single arbitrary measurable finite-volume region has the stated Poisson count law. -/
theorem finiteVolume_count_law (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hv : volume A ≠ ∞) :
    (samplingLaw ρ).map (fun ω => (sampleMeasure ω).real A) =
      (poissonMeasure (ρ * (volume A).toNNReal)).map (fun n : ℕ => (n : ℝ)) :=
  finiteVolume_count_marginal ρ (fun _ : Unit => A) (fun _ => hA) (fun _ => hv)
    (fun i j hij => (hij (Subsingleton.elim i j)).elim) ()

/-- Separated rectangles whose positive four-volumes form a summable geometric sequence. -/
def thinBox (i : Fin 3) (n : ℕ) : Set Spacetime :=
  (MeasurableEquiv.toLp 2 (Fin 4 → ℝ)) ''
    Set.Icc ![((3 * n + i.val : ℕ) : ℝ), 0, 0, 0]
      ![((3 * n + i.val : ℕ) : ℝ) + 1 / 2, ((1 : ℝ) / 2) ^ n, 1, 1]

theorem thinBox_measurable (i : Fin 3) (n : ℕ) : MeasurableSet (thinBox i n) :=
  (MeasurableEquiv.toLp 2 (Fin 4 → ℝ)).measurableSet_image.mpr measurableSet_Icc

theorem thinBox_compact (i : Fin 3) (n : ℕ) : IsCompact (thinBox i n) :=
  isCompact_Icc.image (PiLp.continuous_toLp 2 (fun _ : Fin 4 => ℝ))

/-- The volume is calculated with the actual coordinate volume equivalence. -/
theorem thinBox_volume (i : Fin 3) (n : ℕ) :
    volume (thinBox i n) = (2⁻¹ : ℝ≥0∞) ^ (n + 1) := by
  have hT := PiLp.volume_preserving_toLp (Fin 4)
  calc
    volume (thinBox i n) = (volume.map (WithLp.toLp 2)) (thinBox i n) :=
      congrArg (fun μ : Measure Spacetime => μ (thinBox i n)) hT.map_eq.symm
    _ = volume ((WithLp.toLp 2) ⁻¹' thinBox i n) :=
      Measure.map_apply hT.measurable (thinBox_measurable i n)
    _ = volume (Set.Icc ![((3 * n + i.val : ℕ) : ℝ), 0, 0, 0]
        ![((3 * n + i.val : ℕ) : ℝ) + 1 / 2, ((1 : ℝ) / 2) ^ n, 1, 1]) := by
      congr 1
      exact Set.preimage_image_eq _ (WithLp.equiv 2 (Fin 4 → ℝ)).symm.injective
    _ = (2⁻¹ : ℝ≥0∞) ^ (n + 1) := by
      rw [Real.volume_Icc_pi]
      norm_num [Fin.prod_univ_succ, ENNReal.ofReal_pow, pow_succ', add_sub_cancel_left,
        ENNReal.ofReal_div_of_pos (by norm_num : 0 < (2 : ℝ))]

theorem thinBox_volume_pos (i : Fin 3) (n : ℕ) : 0 < volume (thinBox i n) := by
  rw [thinBox_volume]
  exact ENNReal.pow_pos (ENNReal.inv_pos.mpr (by norm_num)) _

theorem thinBox_time_bounds (i : Fin 3) (n : ℕ) (x : Spacetime) (hx : x ∈ thinBox i n) :
    ((3 * n + i.val : ℕ) : ℝ) ≤ x 0 ∧ x 0 ≤ ((3 * n + i.val : ℕ) : ℝ) + 1 / 2 := by
  rcases hx with ⟨y, hy, rfl⟩
  exact ⟨hy.1 0, hy.2 0⟩

theorem thinBox_disjoint {i j : Fin 3} {m n : ℕ}
    (hne : 3 * m + i.val ≠ 3 * n + j.val) : Disjoint (thinBox i m) (thinBox j n) := by
  apply Set.disjoint_left.mpr
  intro x hx hy
  have hxi := thinBox_time_bounds i m x hx
  have hxj := thinBox_time_bounds j n x hy
  rcases lt_or_gt_of_ne hne with h | h
  · have hh : ((3 * m + i.val : ℕ) : ℝ) + 1 ≤ ((3 * n + j.val : ℕ) : ℝ) := by
      exact_mod_cast Nat.succ_le_iff.mpr h
    linarith
  · have hh : ((3 * n + j.val : ℕ) : ℝ) + 1 ≤ ((3 * m + i.val : ℕ) : ℝ) := by
      exact_mod_cast Nat.succ_le_iff.mpr h
    linarith

/-- Each window has genuinely positive geometric volume arbitrarily far away. -/
def positiveTailWindow (i : Fin 3) : Set Spacetime := ⋃ n : ℕ, thinBox i n

theorem positiveTailWindow_measurable (i : Fin 3) : MeasurableSet (positiveTailWindow i) :=
  MeasurableSet.iUnion (thinBox_measurable i)

theorem positiveTailWindow_volume (i : Fin 3) : volume (positiveTailWindow i) = 1 := by
  rw [positiveTailWindow, measure_iUnion (fun m n hmn => thinBox_disjoint (by omega))
    (thinBox_measurable i)]
  simp_rw [thinBox_volume]
  rw [ENNReal.tsum_geometric_add_one, ENNReal.one_sub_inv_two, inv_inv]
  exact ENNReal.inv_mul_cancel (by norm_num) (by norm_num)

theorem positiveTailWindows_disjoint :
    Pairwise (fun i j => Disjoint (positiveTailWindow i) (positiveTailWindow j)) := by
  intro i j hij
  apply Set.disjoint_iUnion_left.mpr
  intro m
  apply Set.disjoint_iUnion_right.mpr
  intro n
  apply thinBox_disjoint
  intro he
  apply hij
  apply Fin.ext
  omega

/-- The tail cannot disappear by modifying a null set: every radius leaves positive volume. -/
theorem positiveTailWindow_tail_pos (i : Fin 3) (R : ℝ) :
    0 < volume (positiveTailWindow i \ Metric.closedBall (0 : Spacetime) R) := by
  obtain ⟨n, hn⟩ := exists_nat_gt R
  have hR : R < ((3 * n + i.val : ℕ) : ℝ) := hn.trans_le (by
    exact_mod_cast (show n ≤ 3 * n + i.val by omega))
  apply (thinBox_volume_pos i n).trans_le
  apply measure_mono
  intro x hx
  refine ⟨Set.mem_iUnion.mpr ⟨n, hx⟩, ?_⟩
  intro hb
  have hnrm : ‖x‖ ≤ R := by simpa [Metric.mem_closedBall, dist_zero_right] using hb
  have ht := (thinBox_time_bounds i n x hx).1
  have hxnorm : x 0 ≤ ‖x‖ := (le_abs_self _).trans (by
    simpa only [Real.norm_eq_abs] using PiLp.norm_apply_le x (0 : Fin 4))
  linarith

theorem positiveTailWindow_unbounded (i : Fin 3) :
    ¬ Bornology.IsBounded (positiveTailWindow i) := by
  intro hb
  obtain ⟨C, hC⟩ := hb.exists_norm_le
  have he : positiveTailWindow i \ Metric.closedBall (0 : Spacetime) C = ∅ := by
    apply Set.eq_empty_iff_forall_notMem.mpr
    intro x hx
    exact hx.2 (by simpa [Metric.mem_closedBall, dist_zero_right] using hC x hx.1)
  have hp := positiveTailWindow_tail_pos i C
  rw [he, measure_empty] at hp
  exact (lt_irrefl _ hp)

/-- Positive density gives positive probability of one point in each unbounded window. -/
theorem three_positiveTailWindows_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ((samplingLaw ρ).map (fun ω => fun i : Fin 3 =>
      (sampleMeasure ω).real (positiveTailWindow i))).real {fun _ => (1 : ℝ)} := by
  rw [finiteVolume_count_family_law ρ positiveTailWindow positiveTailWindow_measurable
    (fun i => by rw [positiveTailWindow_volume]; exact ENNReal.one_ne_top)
    positiveTailWindows_disjoint, measureReal_def, Measure.pi_singleton, ENNReal.toReal_prod]
  apply Finset.prod_pos
  intro i _
  rw [Measure.map_apply (measurable_of_countable _) (measurableSet_singleton (1 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {1} = {1} := by ext n; simp
  rw [he, positiveTailWindow_volume, ENNReal.toNNReal_one, mul_one]
  exact poissonMeasure_real_singleton_pos 1 hρ

/-- No radius bounds the probability support: a tail point has positive probability. -/
theorem positiveTailWindow_tail_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) (i : Fin 3) (R : ℝ) :
    0 < ((samplingLaw ρ).map (fun ω => (sampleMeasure ω).real
      (positiveTailWindow i \ Metric.closedBall (0 : Spacetime) R))).real {1} := by
  have hm : MeasurableSet (positiveTailWindow i \ Metric.closedBall (0 : Spacetime) R) :=
    (positiveTailWindow_measurable i).diff measurableSet_closedBall
  have hf : volume (positiveTailWindow i \ Metric.closedBall (0 : Spacetime) R) ≠ ∞ :=
    ne_top_of_le_ne_top (by rw [positiveTailWindow_volume]; exact ENNReal.one_ne_top)
      (measure_mono Set.diff_subset)
  rw [finiteVolume_count_law ρ _ hm hf, measureReal_def,
    Measure.map_apply (measurable_of_countable _) (measurableSet_singleton (1 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {1} = {1} := by ext n; simp
  rw [he]
  exact poissonMeasure_real_singleton_pos 1 (mul_pos hρ
    (ENNReal.toNNReal_pos (positiveTailWindow_tail_pos i R).ne' hf))

/-- A zero-density process is empty in all three positive-volume unbounded windows. -/
theorem zero_density_positiveTailWindows :
    ((samplingLaw 0).map (fun ω => fun i : Fin 3 =>
      (sampleMeasure ω).real (positiveTailWindow i))).real {fun _ => (0 : ℝ)} = 1 := by
  rw [finiteVolume_count_family_law 0 positiveTailWindow positiveTailWindow_measurable
    (fun i => by rw [positiveTailWindow_volume]; exact ENNReal.one_ne_top)
    positiveTailWindows_disjoint, measureReal_def, Measure.pi_singleton, ENNReal.toReal_prod]
  apply Finset.prod_eq_one
  intro i _
  rw [Measure.map_apply (measurable_of_countable _) (measurableSet_singleton (0 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {0} = {0} := by ext n; simp
  rw [he, zero_mul]
  exact (poissonMeasure_real_singleton 0 0).trans (by norm_num)

/-- A nonempty unbounded null region has the zero-count law even at positive density. -/
theorem nonempty_null_control (ρ : ℝ≥0) :
    timeLattice.Nonempty ∧
      ((samplingLaw ρ).map (fun ω => (sampleMeasure ω).real timeLattice)).real {0} = 1 := by
  refine ⟨⟨PoissonMinkowskiCausalSet.timeEvent 0, ⟨0, by simp⟩⟩, ?_⟩
  rw [finiteVolume_count_law ρ timeLattice timeLattice_measurable
    (by rw [timeLattice_volume]; exact ENNReal.zero_ne_top), measureReal_def,
    Measure.map_apply (measurable_of_countable _) (measurableSet_singleton (0 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {0} = {0} := by ext n; simp
  rw [he, timeLattice_volume, ENNReal.toNNReal_zero, mul_zero]
  exact (poissonMeasure_real_singleton 0 0).trans (by norm_num)

#check @finiteVolume_count_family_law
#check thinBox
#check positiveTailWindow

assert_pure_kernel real_eval_exhaustion
assert_pure_kernel finiteVolume_mass_finite_ae
assert_pure_kernel finiteVolume_family_finite_ae
assert_pure_kernel family_charFun_exhaustion_tendsto
assert_pure_kernel finiteVolume_family_charFun
assert_pure_kernel finiteVolume_count_family_law
assert_pure_kernel finiteVolume_count_marginal
assert_pure_kernel finiteVolume_counts_iIndepFun
assert_pure_kernel finiteVolume_distinct_family_law
assert_pure_kernel countingMeasureLaw_finiteVolume_family
assert_pure_kernel finiteVolume_count_law
assert_pure_kernel thinBox
assert_pure_kernel thinBox_measurable
assert_pure_kernel thinBox_compact
assert_pure_kernel thinBox_volume
assert_pure_kernel thinBox_volume_pos
assert_pure_kernel thinBox_time_bounds
assert_pure_kernel thinBox_disjoint
assert_pure_kernel positiveTailWindow
assert_pure_kernel positiveTailWindow_measurable
assert_pure_kernel positiveTailWindow_volume
assert_pure_kernel positiveTailWindows_disjoint
assert_pure_kernel positiveTailWindow_tail_pos
assert_pure_kernel positiveTailWindow_unbounded
assert_pure_kernel three_positiveTailWindows_one_pos
assert_pure_kernel positiveTailWindow_tail_one_pos
assert_pure_kernel zero_density_positiveTailWindows
assert_pure_kernel nonempty_null_control
#print axioms family_charFun_exhaustion_tendsto
#print axioms finiteVolume_count_family_law
#print axioms finiteVolume_counts_iIndepFun
#print axioms finiteVolume_distinct_family_law
#print axioms countingMeasureLaw_finiteVolume_family
#print axioms thinBox_volume
#print axioms positiveTailWindow_tail_pos
#print axioms three_positiveTailWindows_one_pos
#print axioms positiveTailWindow_tail_one_pos
#print axioms zero_density_positiveTailWindows
#print axioms nonempty_null_control
end PhysProof.PoissonMinkowskiFiniteVolumeLaw
