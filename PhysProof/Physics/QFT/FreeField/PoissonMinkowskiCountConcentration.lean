/- @dashboard
id: poisson_minkowski_count_concentration
label: Statistical Minkowski Volume Recovery
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_embedding_boundary
desc: Actual Poisson counts have variance equal to intensity and concentrate in growing windows.
relevance: Proves statistical count-to-volume matching while preserving the legacy exact interface.
diffRationale: Earns square integrability, probability bounds, and actual exhaustive cube geometry.
ref: Mathlib Poisson measure and integral Markov inequality
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Probability/Moments/Variance.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiEmbeddingBoundary
import Mathlib.Probability.Moments.Variance
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# Statistical count-to-volume matching for the actual process

The full earned regional Poisson law supplies square integrability and variance.
Chebyshev bounds then control density and relative-count errors for bounded
measurable windows. Actual distinct-location counts agree almost surely, so the
bounds apply to them too. Growing windows of diverging geometric volume give
convergence in probability, instantiated by nested exhaustive centered cubes.

This is a stochastic statement for fixed windows, not exact volume of finite
point images or an expectation for sample-dependent endpoints. Positive density
is needed only for normalization by the mean; density estimation also includes
zero density. The original interfaces and all opaque axioms remain unchanged.
-/

/- PLAIN
Counting points in a larger spacetime window gives a more reliable estimate of
the average density. The squared fluctuation is computed from the actual Poisson
law, and the chance of a fixed relative error shrinks as the window grows.
Finite windows still fluctuate, so this does not assert exact count-volume equality.
confidence: 97
breaks: Convergence is in probability for fixed growing windows, not an almost-sure
limit for every possible window or a general curved-spacetime reconstruction.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Filter Set
open scoped ENNReal NNReal Topology

namespace PhysProof.PoissonMinkowskiCountConcentration
open PoissonMinkowskiLocallyFinite PoissonMinkowskiBoundedLaw
open PoissonMinkowskiDistinctCount PoissonMinkowskiSimplicity

/-- Transport actual square integrability through the earned regional distribution. -/
theorem centeredSquare_integrable (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    Integrable (fun ω => ((sampleMeasure ω).real A - (ρ : ℝ) * volume.real A) ^ 2)
      (samplingLaw ρ) := by
  let r : ℝ≥0 := ρ * (volume A).toNNReal
  have hn := Pregeometry.PoissonCount.integrable_centeredSquare r
  have hr : (r : ℝ) = (ρ : ℝ) * volume.real A := rfl
  have hm : Integrable (fun x : ℝ => (x - (r : ℝ)) ^ 2)
      ((poissonMeasure r).map (fun n : ℕ => (n : ℝ))) :=
    (integrable_map_measure (by fun_prop) (measurable_of_countable _).aemeasurable).2 hn
  rw [← bounded_count_law ρ A hA hb] at hm
  simpa only [hr, Function.comp_def] using
    hm.comp_measurable (bounded_count_measurable A hA)

/-- The actual centered second moment is the geometric intensity. -/
theorem integral_centeredSquare (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (∫ ω, ((sampleMeasure ω).real A - (ρ : ℝ) * volume.real A) ^ 2 ∂samplingLaw ρ) =
      (ρ : ℝ) * volume.real A := by
  let r : ℝ≥0 := ρ * (volume A).toNNReal
  have hr : (r : ℝ) = (ρ : ℝ) * volume.real A := rfl
  rw [← hr]
  calc
    _ = ∫ x : ℝ, (x - (r : ℝ)) ^ 2 ∂((samplingLaw ρ).map
        (fun ω => (sampleMeasure ω).real A)) :=
      (integral_map (bounded_count_measurable A hA).aemeasurable (by fun_prop)).symm
    _ = ∫ x : ℝ, (x - (r : ℝ)) ^ 2 ∂((poissonMeasure r).map (fun n : ℕ => (n : ℝ))) := by
      rw [bounded_count_law ρ A hA hb]
    _ = ∫ n : ℕ, ((n : ℝ) - (r : ℝ)) ^ 2 ∂poissonMeasure r :=
      integral_map (measurable_of_countable _).aemeasurable (by fun_prop)
    _ = (r : ℝ) := Pregeometry.PoissonCount.integral_centeredSquare r

/-- Square integrability is earned before interpreting the real-valued variance. -/
theorem bounded_count_memLp_two (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    MemLp (fun ω => (sampleMeasure ω).real A) 2 (samplingLaw ρ) := by
  have hm : MemLp (fun ω => (sampleMeasure ω).real A - (ρ : ℝ) * volume.real A)
      2 (samplingLaw ρ) :=
    (memLp_two_iff_integrable_sq
      ((bounded_count_measurable A hA).sub_const _).aestronglyMeasurable).2
      (centeredSquare_integrable ρ A hA hb)
  exact MemLp.ae_eq (Filter.Eventually.of_forall (fun ω => sub_add_cancel _ _))
    (hm.add (memLp_const ((ρ : ℝ) * volume.real A)))

theorem bounded_count_variance (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    ProbabilityTheory.variance (fun ω => (sampleMeasure ω).real A) (samplingLaw ρ) =
      (ρ : ℝ) * volume.real A := by
  rw [variance_eq_integral (bounded_count_measurable A hA).aemeasurable,
    expected_bounded_count ρ A hA hb]
  exact integral_centeredSquare ρ A hA hb

/-- Square integrability also holds for the actual distinct retained count. -/
theorem distinct_count_memLp_two (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    MemLp (fun ω => (distinctCount A ω : ℝ)) 2 (samplingLaw ρ) := by
  apply MemLp.ae_eq _ (bounded_count_memLp_two ρ A hA hb)
  filter_upwards [samplingLaw_ae_distinctCount ρ] with ω hω
  exact (hω A hb).symm

theorem distinct_count_variance (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    ProbabilityTheory.variance (fun ω => (distinctCount A ω : ℝ)) (samplingLaw ρ) =
      (ρ : ℝ) * volume.real A := by
  have he : (fun ω => (distinctCount A ω : ℝ)) =ᵐ[samplingLaw ρ]
      (fun ω => (sampleMeasure ω).real A) := by
    filter_upwards [samplingLaw_ae_distinctCount ρ] with ω hω
    exact hω A hb
  rw [variance_congr he]
  exact bounded_count_variance ρ A hA hb

/-- A real-probability Chebyshev bound from an actually integrable square. -/
theorem probability_abs_le (ρ : ℝ≥0) (f : Sample → ℝ)
    (hf : Integrable (fun ω => f ω ^ 2) (samplingLaw ρ))
    (ε : ℝ) (hε : 0 < ε) :
    (samplingLaw ρ).real {ω | ε ≤ |f ω|} ≤
      (∫ ω, f ω ^ 2 ∂samplingLaw ρ) / ε ^ 2 := by
  have hm := mul_meas_ge_le_integral_of_nonneg
    (Filter.Eventually.of_forall (fun ω => sq_nonneg (f ω))) hf (ε ^ 2)
  have he : {ω | ε ^ 2 ≤ f ω ^ 2} = {ω | ε ≤ |f ω|} := by
    ext ω
    simpa only [mem_setOf_eq, sq_abs] using (sq_le_sq₀ hε.le (abs_nonneg (f ω)))
  rw [he] at hm
  exact (le_div_iff₀ (sq_pos_of_pos hε)).2 (by simpa only [mul_comm] using hm)

noncomputable def densityError (ρ : ℝ≥0) (A : Set Spacetime) (ω : Sample) : ℝ :=
  (sampleMeasure ω).real A / volume.real A - ρ

noncomputable def relativeError (ρ : ℝ≥0) (A : Set Spacetime) (ω : Sample) : ℝ :=
  (sampleMeasure ω).real A / ((ρ : ℝ) * volume.real A) - 1

/-- Positive finite window volume is the actual denominator. -/
theorem densityError_square (ρ : ℝ≥0) (A : Set Spacetime) (hV : 0 < volume.real A)
    (ω : Sample) :
    densityError ρ A ω ^ 2 =
      ((sampleMeasure ω).real A - (ρ : ℝ) * volume.real A) ^ 2 / volume.real A ^ 2 := by
  unfold densityError
  field_simp [ne_of_gt hV]

theorem densityError_square_integrable (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A) :
    Integrable (fun ω => densityError ρ A ω ^ 2) (samplingLaw ρ) := by
  simp_rw [densityError_square ρ A hV]
  exact (centeredSquare_integrable ρ A hA hb).div_const _

theorem densityError_secondMoment (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A) :
    (∫ ω, densityError ρ A ω ^ 2 ∂samplingLaw ρ) = (ρ : ℝ) / volume.real A := by
  simp_rw [densityError_square ρ A hV]
  rw [integral_div, integral_centeredSquare ρ A hA hb]
  field_simp

theorem density_error_bound (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A)
    (ε : ℝ) (hε : 0 < ε) :
    (samplingLaw ρ).real {ω | ε ≤ |densityError ρ A ω|} ≤
      (ρ : ℝ) / (ε ^ 2 * volume.real A) := by
  have h := probability_abs_le ρ (densityError ρ A)
    (densityError_square_integrable ρ A hA hb hV) ε hε
  rw [densityError_secondMoment ρ A hA hb hV, div_div, mul_comm (volume.real A)] at h
  exact h

theorem relativeError_square (ρ : ℝ≥0) (hρ : 0 < ρ) (A : Set Spacetime)
    (hV : 0 < volume.real A) (ω : Sample) :
    relativeError ρ A ω ^ 2 =
      ((sampleMeasure ω).real A - (ρ : ℝ) * volume.real A) ^ 2 /
        ((ρ : ℝ) * volume.real A) ^ 2 := by
  have hp : 0 < (ρ : ℝ) := hρ
  unfold relativeError
  field_simp [ne_of_gt hV, ne_of_gt hp]

theorem relativeError_square_integrable (ρ : ℝ≥0) (hρ : 0 < ρ) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A) :
    Integrable (fun ω => relativeError ρ A ω ^ 2) (samplingLaw ρ) := by
  simp_rw [relativeError_square ρ hρ A hV]
  exact (centeredSquare_integrable ρ A hA hb).div_const _

theorem relativeError_secondMoment (ρ : ℝ≥0) (hρ : 0 < ρ) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A) :
    (∫ ω, relativeError ρ A ω ^ 2 ∂samplingLaw ρ) =
      1 / ((ρ : ℝ) * volume.real A) := by
  have hp : 0 < (ρ : ℝ) := hρ
  simp_rw [relativeError_square ρ hρ A hV]
  rw [integral_div, integral_centeredSquare ρ A hA hb]
  field_simp

theorem relative_error_bound (ρ : ℝ≥0) (hρ : 0 < ρ) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A)
    (ε : ℝ) (hε : 0 < ε) :
    (samplingLaw ρ).real {ω | ε ≤ |relativeError ρ A ω|} ≤
      1 / (ε ^ 2 * (ρ : ℝ) * volume.real A) := by
  have h := probability_abs_le ρ (relativeError ρ A)
    (relativeError_square_integrable ρ hρ A hA hb hV) ε hε
  rw [relativeError_secondMoment ρ hρ A hA hb hV, div_div] at h
  simpa only [mul_assoc, mul_comm, mul_left_comm] using h

/-- Actual distinct counts inherit the same bound through the earned simultaneous AE equality. -/
theorem distinct_density_error_bound (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A)
    (ε : ℝ) (hε : 0 < ε) :
    (samplingLaw ρ).real {ω | ε ≤ |(distinctCount A ω : ℝ) / volume.real A - ρ|} ≤
      (ρ : ℝ) / (ε ^ 2 * volume.real A) := by
  have he : {ω | ε ≤ |(distinctCount A ω : ℝ) / volume.real A - ρ|} =ᵐ[samplingLaw ρ]
      {ω | ε ≤ |densityError ρ A ω|} := by
    filter_upwards [samplingLaw_ae_distinctCount ρ] with ω hω
    change (ε ≤ |(distinctCount A ω : ℝ) / volume.real A - ρ|) =
      (ε ≤ |(sampleMeasure ω).real A / volume.real A - ρ|)
    rw [hω A hb]
  rw [measureReal_congr he]
  exact density_error_bound ρ A hA hb hV ε hε

theorem distinct_relative_error_bound (ρ : ℝ≥0) (hρ : 0 < ρ) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (hV : 0 < volume.real A)
    (ε : ℝ) (hε : 0 < ε) :
    (samplingLaw ρ).real
      {ω | ε ≤ |(distinctCount A ω : ℝ) / ((ρ : ℝ) * volume.real A) - 1|} ≤
      1 / (ε ^ 2 * (ρ : ℝ) * volume.real A) := by
  have he : {ω | ε ≤ |(distinctCount A ω : ℝ) / ((ρ : ℝ) * volume.real A) - 1|}
      =ᵐ[samplingLaw ρ] {ω | ε ≤ |relativeError ρ A ω|} := by
    filter_upwards [samplingLaw_ae_distinctCount ρ] with ω hω
    change (ε ≤ |(distinctCount A ω : ℝ) / ((ρ : ℝ) * volume.real A) - 1|) =
      (ε ≤ |(sampleMeasure ω).real A / ((ρ : ℝ) * volume.real A) - 1|)
    rw [hω A hb]
  rw [measureReal_congr he]
  exact relative_error_bound ρ hρ A hA hb hV ε hε

/-- Any actual bounded measurable windows whose volumes diverge give convergence in probability. -/
theorem density_error_tendsto (ρ : ℝ≥0) (W : ℕ → Set Spacetime)
    (hm : ∀ n, MeasurableSet (W n)) (hb : ∀ n, Bornology.IsBounded (W n))
    (hp : ∀ n, 0 < volume.real (W n))
    (hvol : Tendsto (fun n => volume.real (W n)) atTop atTop)
    (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun n => (samplingLaw ρ).real {ω | ε ≤ |densityError ρ (W n) ω|})
      atTop (𝓝 0) := by
  apply squeeze_zero (fun _ => measureReal_nonneg)
    (fun n => density_error_bound ρ (W n) (hm n) (hb n) (hp n) ε hε)
  exact tendsto_const_nhds.div_atTop (hvol.const_mul_atTop (sq_pos_of_pos hε))

theorem relative_error_tendsto (ρ : ℝ≥0) (hρ : 0 < ρ) (W : ℕ → Set Spacetime)
    (hm : ∀ n, MeasurableSet (W n)) (hb : ∀ n, Bornology.IsBounded (W n))
    (hp : ∀ n, 0 < volume.real (W n))
    (hvol : Tendsto (fun n => volume.real (W n)) atTop atTop)
    (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun n => (samplingLaw ρ).real {ω | ε ≤ |relativeError ρ (W n) ω|})
      atTop (𝓝 0) := by
  have hr : 0 < (ρ : ℝ) := hρ
  apply squeeze_zero (fun _ => measureReal_nonneg)
    (fun n => relative_error_bound ρ hρ (W n) (hm n) (hb n) (hp n) ε hε)
  exact tendsto_const_nhds.div_atTop
    (hvol.const_mul_atTop (mul_pos (sq_pos_of_pos hε) hr))

/-- Centered closed coordinate cubes, with positive side length already at index zero. -/
def growingCube (n : ℕ) : Set Spacetime :=
  (MeasurableEquiv.toLp 2 (Fin 4 → ℝ)) ''
    Set.Icc (fun _ => -((n : ℝ) + 1)) (fun _ => (n : ℝ) + 1)

theorem growingCube_mem (n : ℕ) (x : Spacetime) :
    x ∈ growingCube n ↔ ∀ i, -((n : ℝ) + 1) ≤ x i ∧ x i ≤ (n : ℝ) + 1 := by
  constructor
  · rintro ⟨y, hy, rfl⟩ i
    exact ⟨hy.1 i, hy.2 i⟩
  · intro h
    exact ⟨WithLp.ofLp x, ⟨fun i => (h i).1, fun i => (h i).2⟩, rfl⟩

theorem growingCube_measurable (n : ℕ) : MeasurableSet (growingCube n) :=
  (MeasurableEquiv.toLp 2 (Fin 4 → ℝ)).measurableSet_image.mpr measurableSet_Icc

theorem growingCube_compact (n : ℕ) : IsCompact (growingCube n) :=
  isCompact_Icc.image (PiLp.continuous_toLp 2 (fun _ : Fin 4 => ℝ))

theorem growingCube_bounded (n : ℕ) : Bornology.IsBounded (growingCube n) :=
  (growingCube_compact n).isBounded

theorem growingCube_mono : Monotone growingCube := by
  intro m n hmn x hx
  rw [growingCube_mem] at hx ⊢
  have h : (m : ℝ) ≤ (n : ℝ) := by exact_mod_cast hmn
  intro i
  constructor <;> linarith [(hx i).1, (hx i).2]

/-- Every actual Minkowski point enters the nested cube exhaustion. -/
theorem growingCube_exhaustive : (⋃ n, growingCube n) = Set.univ := by
  apply Set.eq_univ_of_forall
  intro x
  obtain ⟨n, hn⟩ := exists_nat_gt ‖WithLp.ofLp x‖
  apply Set.mem_iUnion.2 ⟨n, (growingCube_mem n x).2 ?_⟩
  intro i
  have hi : |x i| ≤ ‖WithLp.ofLp x‖ := norm_le_pi_norm (WithLp.ofLp x) i
  have hi' := abs_le.1 hi
  constructor <;> linarith

/-- Four-dimensional Lebesgue volume, computed through the actual volume-preserving equivalence. -/
theorem growingCube_volume (n : ℕ) :
    volume (growingCube n) = ENNReal.ofReal ((2 * ((n : ℝ) + 1)) ^ 4) := by
  have hT := PiLp.volume_preserving_toLp (Fin 4)
  calc
    volume (growingCube n) = (volume.map (WithLp.toLp 2)) (growingCube n) :=
      congrArg (fun μ : Measure Spacetime => μ (growingCube n)) hT.map_eq.symm
    _ = volume ((WithLp.toLp 2) ⁻¹' growingCube n) :=
      Measure.map_apply hT.measurable (growingCube_measurable n)
    _ = volume (Set.Icc (fun _ : Fin 4 => -((n : ℝ) + 1)) (fun _ => (n : ℝ) + 1)) := by
      congr 1
      exact Set.preimage_image_eq _ (WithLp.equiv 2 (Fin 4 → ℝ)).symm.injective
    _ = ENNReal.ofReal ((2 * ((n : ℝ) + 1)) ^ 4) := by
      rw [Real.volume_Icc_pi]
      have h : (n : ℝ) + 1 - -((n : ℝ) + 1) = 2 * ((n : ℝ) + 1) := by ring
      simp only [h, Finset.prod_const, Finset.card_univ, Fintype.card_fin]
      rw [ENNReal.ofReal_pow (by positivity)]

theorem growingCube_real_volume (n : ℕ) :
    volume.real (growingCube n) = (2 * ((n : ℝ) + 1)) ^ 4 := by
  rw [measureReal_def, growingCube_volume, ENNReal.toReal_ofReal (by positivity)]

theorem growingCube_volume_pos (n : ℕ) : 0 < volume.real (growingCube n) := by
  rw [growingCube_real_volume]
  positivity

theorem growingCube_volume_tendsto :
    Tendsto (fun n => volume.real (growingCube n)) atTop atTop := by
  simp_rw [growingCube_real_volume]
  exact (tendsto_pow_atTop (by decide : 4 ≠ 0)).comp
    ((tendsto_atTop_add_const_right atTop 1 (tendsto_natCast_atTop_atTop (R := ℝ))).const_mul_atTop
      (by norm_num : (0 : ℝ) < 2))

theorem growingCube_density_tendsto (ρ : ℝ≥0) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun n => (samplingLaw ρ).real {ω | ε ≤ |densityError ρ (growingCube n) ω|})
      atTop (𝓝 0) :=
  density_error_tendsto ρ growingCube growingCube_measurable growingCube_bounded
    growingCube_volume_pos growingCube_volume_tendsto ε hε

theorem growingCube_relative_tendsto (ρ : ℝ≥0) (hρ : 0 < ρ) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun n => (samplingLaw ρ).real {ω | ε ≤ |relativeError ρ (growingCube n) ω|})
      atTop (𝓝 0) :=
  relative_error_tendsto ρ hρ growingCube growingCube_measurable growingCube_bounded
    growingCube_volume_pos growingCube_volume_tendsto ε hε

/-- Statistical volume recovery also holds for actual distinct retained locations. -/
theorem growingCube_distinct_density_tendsto (ρ : ℝ≥0) (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun n => (samplingLaw ρ).real
      {ω | ε ≤ |(distinctCount (growingCube n) ω : ℝ) / volume.real (growingCube n) - ρ|})
      atTop (𝓝 0) := by
  apply squeeze_zero (fun _ => measureReal_nonneg)
    (fun n => distinct_density_error_bound ρ (growingCube n) (growingCube_measurable n)
      (growingCube_bounded n) (growingCube_volume_pos n) ε hε)
  exact tendsto_const_nhds.div_atTop
    (growingCube_volume_tendsto.const_mul_atTop (sq_pos_of_pos hε))

/-- The exact zero-event probability is positive, so finite windows really fluctuate. -/
theorem bounded_zero_probability (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (samplingLaw ρ).real {ω | (sampleMeasure ω).real A = 0} =
      Real.exp (-((ρ : ℝ) * volume.real A)) := by
  have hmap := congrArg (fun μ : Measure ℝ => μ.real {0}) (bounded_count_law ρ A hA hb)
  dsimp only at hmap
  rw [measureReal_def, Measure.map_apply (bounded_count_measurable A hA)
    (measurableSet_singleton _)] at hmap
  rw [measureReal_def, Measure.map_apply (measurable_of_countable _)
    (measurableSet_singleton _)] at hmap
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {0} = {0} := by ext n; simp
  rw [he] at hmap
  exact hmap.trans ((poissonMeasure_real_singleton (ρ * (volume A).toNNReal) 0).trans
    (by simp [measureReal_def, ENNReal.coe_toNNReal_eq_toReal]))

/-- A concrete nonzero error probability in volume sixteen, with a nonvacuous bound below one. -/
theorem positive_cube_fluctuation :
    0 < (samplingLaw 1).real {ω | 1 ≤ |relativeError 1 (growingCube 0) ω|} ∧
    (samplingLaw 1).real {ω | 1 ≤ |relativeError 1 (growingCube 0) ω|} ≤ 1 / 16 := by
  constructor
  · have hpos : 0 < (samplingLaw 1).real {ω | (sampleMeasure ω).real (growingCube 0) = 0} := by
      rw [bounded_zero_probability 1 _ (growingCube_measurable 0) (growingCube_bounded 0)]
      exact Real.exp_pos _
    apply hpos.trans_le (measureReal_mono ?_)
    intro ω hω
    simp only [mem_setOf_eq] at hω ⊢
    simp [relativeError, hω]
  · have h := relative_error_bound 1 (by norm_num) (growingCube 0)
      (growingCube_measurable 0) (growingCube_bounded 0) (growingCube_volume_pos 0) 1
      (by norm_num)
    norm_num [growingCube_real_volume] at h ⊢
    exact h

/-- Null windows have zero count almost surely; no division by null volume is used. -/
theorem null_window_count (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) (h0 : volume A = 0) :
    (fun ω => (sampleMeasure ω).real A) =ᵐ[samplingLaw ρ] 0 := by
  apply (integral_eq_zero_iff_of_nonneg_ae
    (Filter.Eventually.of_forall (fun _ => measureReal_nonneg))
    (bounded_count_integrable ρ A hA hb)).1
  rw [expected_bounded_count ρ A hA hb]
  simp [measureReal_def, h0]

theorem nonempty_null_control (ρ : ℝ≥0) :
    ({0} : Set Spacetime).Nonempty ∧
    (∀ᵐ ω ∂samplingLaw ρ, (sampleMeasure ω).real {0} = 0) ∧
    ProbabilityTheory.variance (fun ω => (sampleMeasure ω).real {0}) (samplingLaw ρ) = 0 := by
  refine ⟨⟨0, rfl⟩, null_window_count ρ {0} (measurableSet_singleton _)
    Bornology.isBounded_singleton (measure_singleton _), ?_⟩
  rw [bounded_count_variance ρ {0} (measurableSet_singleton _) Bornology.isBounded_singleton]
  simp [measureReal_def]

/-- At zero density the density estimator is zero almost surely, including in every cube. -/
theorem zero_density_control :
    ∀ᵐ ω ∂samplingLaw 0, ∀ A : Set Spacetime, densityError 0 A ω = 0 := by
  filter_upwards [samplingLaw_zero_measure] with ω hω
  intro A
  simp [densityError, hω, measureReal_def]

/-- Relative error is not a density-zero statistic: totalized division gives minus one.
This is a definitional boundary calculation, with no probabilistic limit asserted. -/
theorem zero_relative_boundary (A : Set Spacetime) (ω : Sample) :
    relativeError 0 A ω = -1 := by simp [relativeError]

#check bounded_count_variance
#check growingCube_distinct_density_tendsto
example : volume.real (growingCube 0) = 16 := by norm_num [growingCube_real_volume]

assert_pure_kernel centeredSquare_integrable
assert_pure_kernel integral_centeredSquare
assert_pure_kernel bounded_count_memLp_two
assert_pure_kernel bounded_count_variance
assert_pure_kernel distinct_count_memLp_two
assert_pure_kernel distinct_count_variance
assert_pure_kernel densityError_square_integrable
assert_pure_kernel densityError_secondMoment
assert_pure_kernel relativeError_square_integrable
assert_pure_kernel relativeError_secondMoment
assert_pure_kernel density_error_bound
assert_pure_kernel relative_error_bound
assert_pure_kernel distinct_density_error_bound
assert_pure_kernel distinct_relative_error_bound
assert_pure_kernel density_error_tendsto
assert_pure_kernel relative_error_tendsto

assert_pure_kernel growingCube_mono
assert_pure_kernel growingCube_exhaustive
assert_pure_kernel growingCube_volume
assert_pure_kernel growingCube_volume_tendsto
assert_pure_kernel growingCube_density_tendsto
assert_pure_kernel growingCube_relative_tendsto
assert_pure_kernel growingCube_distinct_density_tendsto
assert_pure_kernel bounded_zero_probability
assert_pure_kernel positive_cube_fluctuation
assert_pure_kernel null_window_count
assert_pure_kernel nonempty_null_control
assert_pure_kernel zero_density_control
assert_pure_kernel zero_relative_boundary

#print axioms bounded_count_variance
#print axioms distinct_count_variance
#print axioms density_error_bound
#print axioms distinct_relative_error_bound
#print axioms growingCube_exhaustive
#print axioms growingCube_volume_tendsto
#print axioms growingCube_distinct_density_tendsto
#print axioms positive_cube_fluctuation
#print axioms nonempty_null_control
#print axioms zero_density_control
#print axioms zero_relative_boundary

end PhysProof.PoissonMinkowskiCountConcentration
