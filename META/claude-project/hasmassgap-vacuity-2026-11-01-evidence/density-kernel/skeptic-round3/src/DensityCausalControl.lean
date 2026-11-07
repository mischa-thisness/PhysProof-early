import DensityReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarKleinGordonRegularization

/-! **Causal control.** The closure of the tube's real-test vectors contains the remote box's
vectors (`oneParticleTubeDensity`), but it does not contain the time translates of the unit-box
mode, which lie outside the tube's diamond. So the density theorem cannot be read as "the closure
is everything", and the geometry of the diamond matters. Nothing in the chain imports this file.

The input is that the Pauli-Jordan symplectic form does not vanish on the mode at small time shift:
its derivative at shift zero is the first energy moment of `|f̂|²`, which is positive. -/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.DensityRoute

open PauliJordan FreeScalarKleinGordonRegularization FreeScalarLocalRealKleinGordon
open FreeScalarFiniteTubeGeometry FreeScalarCompactLocalMode DensityProbe

variable (m : ℝ) (hm : 0 < m)

/-- The nonnegative shell density of the mode: `|f̂|²` written through the pairing. -/
def modeDensity (p : Momentum) : ℝ :=
  ‖inner ℂ (representative m hm (modeVector m hm) p)
    (massShellRestrictionSchwartz m hm (modeTest m hm) p)‖

theorem modeDensity_nonneg (p : Momentum) : 0 ≤ modeDensity m hm p := norm_nonneg _

theorem modeDensity_moment_integrable (n : ℕ) :
    Integrable (fun p => onShellEnergy m hm p ^ n * modeDensity m hm p) (massShellMeasure m hm) :=
  shell_moment_integrable m hm (modeVector m hm) (modeTest m hm) n

theorem modeDensity_integrable : Integrable (modeDensity m hm) (massShellMeasure m hm) := by
  simpa using modeDensity_moment_integrable m hm 0

/-- On the mode itself, the pairing equals its norm almost everywhere. -/
theorem inner_eq_modeDensity_ae :
    (fun p => inner ℂ (representative m hm (modeVector m hm) p)
      (massShellRestrictionSchwartz m hm (modeTest m hm) p)) =ᵐ[massShellMeasure m hm]
      fun p => ((modeDensity m hm p : ℝ) : ℂ) := by
  filter_upwards [(massShellRestrictionFn_memLp m hm (modeTest m hm)).coeFn_toLp] with p hp
  have hrep : representative m hm (modeVector m hm) p =
      massShellRestrictionSchwartz m hm (modeTest m hm) p := by
    change representative m hm (massShellRestriction m hm (modeTest m hm)) p = _ at hp
    change representative m hm (massShellRestriction m hm (modeTest m hm)) p = _
    rw [hp, massShellRestrictionSchwartz_eq]
  simp only [modeDensity, hrep]
  exact (inner_self_ofReal_norm (𝕜 := ℂ) (E := ℂ) _).symm

/-- The complex coefficient of the mode along the time axis, as a shell integral of the density. -/
theorem coefficient_time_axis (a : ℝ) :
    coefficientFourier m hm (modeVector m hm) (modeTest m hm) (a, 0) =
      ∫ p, Complex.exp (((2 * Real.pi * (onShellEnergy m hm p * a) : ℝ) : ℂ) * Complex.I) *
        ((modeDensity m hm p : ℝ) : ℂ) ∂massShellMeasure m hm := by
  rw [coefficientFourier_apply]
  apply integral_congr_ae
  filter_upwards [inner_eq_modeDensity_ae m hm] with p hp
  rw [hp, inner_zero_right, add_zero]

theorem coefficient_integrand_integrable (a : ℝ) :
    Integrable (fun p => Complex.exp (((2 * Real.pi * (onShellEnergy m hm p * a) : ℝ) : ℂ) *
      Complex.I) * ((modeDensity m hm p : ℝ) : ℂ)) (massShellMeasure m hm) := by
  refine (modeDensity_integrable m hm).ofReal.bdd_mul (c := 1) ?_ ?_
  · have hc : Continuous fun p : Momentum =>
        Complex.exp (((2 * Real.pi * (onShellEnergy m hm p * a) : ℝ) : ℂ) * Complex.I) := by
      have hω : Continuous (onShellEnergy m hm) := (onShellEnergy_contDiff m hm).continuous
      fun_prop
    exact hc.aestronglyMeasurable
  · exact Eventually.of_forall fun p => by
      rw [Complex.norm_exp_ofReal_mul_I]

/-- The imaginary part of the coefficient is the sine transform of the density. -/
theorem coefficient_im (a : ℝ) :
    (coefficientFourier m hm (modeVector m hm) (modeTest m hm) (a, 0)).im =
      ∫ p, Real.sin (2 * Real.pi * (onShellEnergy m hm p * a)) * modeDensity m hm p
        ∂massShellMeasure m hm := by
  rw [coefficient_time_axis]
  have h := Complex.imCLM.integral_comp_comm (coefficient_integrand_integrable m hm a)
  simp only [Complex.imCLM_apply] at h
  rw [← h]
  apply integral_congr_ae
  filter_upwards with p
  rw [Complex.mul_im, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
  simp

/-- The zeroth moment of the density is the positive squared norm of the mode. -/
theorem modeDensity_mass_pos :
    0 < ∫ p, modeDensity m hm p ∂massShellMeasure m hm := by
  have h0 := (positive_mode_control m hm).2.2
  rw [regularizedCoefficient_eq_re] at h0
  have hz : (0 : ClassicalParameter) = (0, 0) := rfl
  rw [hz, coefficient_time_axis] at h0
  have h := Complex.reCLM.integral_comp_comm (coefficient_integrand_integrable m hm 0)
  simp only [Complex.reCLM_apply] at h
  rw [← h] at h0
  refine h0.trans_eq (integral_congr_ae ?_)
  filter_upwards with p
  simp

/-- The first energy moment of the density is positive, since the energy is at least `m`. -/
theorem modeDensity_first_moment_pos :
    0 < ∫ p, onShellEnergy m hm p ^ 1 * modeDensity m hm p ∂massShellMeasure m hm := by
  have hle : ∫ p, m * modeDensity m hm p ∂massShellMeasure m hm ≤
      ∫ p, onShellEnergy m hm p ^ 1 * modeDensity m hm p ∂massShellMeasure m hm := by
    refine integral_mono ((modeDensity_integrable m hm).const_mul m)
      (modeDensity_moment_integrable m hm 1) fun p => ?_
    have := onShellEnergy_ge_mass m hm p
    simp only [pow_one]
    exact mul_le_mul_of_nonneg_right (by linarith) (modeDensity_nonneg m hm p)
  rw [integral_const_mul] at hle
  exact lt_of_lt_of_le (mul_pos hm (modeDensity_mass_pos m hm)) hle

/-- **The symplectic form does not vanish on the mode at some small positive time shift.** -/
theorem mode_symplectic_ne :
    ∃ a : ℝ, 0 < a ∧ a ≤ 1 ∧
      (inner ℂ (modeVector m hm) (massShellRestriction m hm
        (poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm)))).im ≠ 0 := by
  set M₁ := ∫ p, onShellEnergy m hm p ^ 1 * modeDensity m hm p ∂massShellMeasure m hm with hM₁
  set M₃ := ∫ p, onShellEnergy m hm p ^ 3 * modeDensity m hm p ∂massShellMeasure m hm with hM₃
  have hM₁pos : 0 < M₁ := modeDensity_first_moment_pos m hm
  have hM₃nn : 0 ≤ M₃ := integral_nonneg fun p =>
    mul_nonneg (pow_nonneg (onShellEnergy_pos m hm p).le 3) (modeDensity_nonneg m hm p)
  set A : ℝ := min 1 (M₁ / (M₃ + 1)) with hA
  have hApos : 0 < A := lt_min one_pos (div_pos hM₁pos (by linarith))
  have hA1 : A ≤ 1 := min_le_left _ _
  have hAM : A * M₃ ≤ M₁ := by
    have h : A ≤ M₁ / (M₃ + 1) := min_le_right _ _
    have h' : A * (M₃ + 1) ≤ M₁ := (le_div_iff₀ (by linarith)).mp h
    nlinarith
  have hpi : 0 < 2 * Real.pi := by positivity
  have hpi1 : 1 ≤ 2 * Real.pi := by linarith [Real.pi_gt_three]
  set a : ℝ := A / (2 * Real.pi) with ha
  have haA (ω : ℝ) : 2 * Real.pi * (ω * a) = A * ω := by
    rw [ha]; field_simp
  refine ⟨a, div_pos hApos hpi, (div_le_one hpi).mpr (hA1.trans hpi1), ?_⟩
  rw [← coefficientFourier_eq_inner, coefficient_im]
  apply ne_of_gt
  have hint : Integrable (fun p => A * (onShellEnergy m hm p ^ 1 * modeDensity m hm p) -
      A ^ 3 / 6 * (onShellEnergy m hm p ^ 3 * modeDensity m hm p)) (massShellMeasure m hm) :=
    ((modeDensity_moment_integrable m hm 1).const_mul A).sub
      ((modeDensity_moment_integrable m hm 3).const_mul (A ^ 3 / 6))
  have hsinint : Integrable (fun p => Real.sin (2 * Real.pi * (onShellEnergy m hm p * a)) *
      modeDensity m hm p) (massShellMeasure m hm) := by
    refine (modeDensity_integrable m hm).bdd_mul (c := 1) ?_ ?_
    · have hω : Continuous (onShellEnergy m hm) := (onShellEnergy_contDiff m hm).continuous
      exact (by fun_prop : Continuous fun p : Momentum =>
        Real.sin (2 * Real.pi * (onShellEnergy m hm p * a))).aestronglyMeasurable
    · exact Eventually.of_forall fun p => by
        simpa using Real.abs_sin_le_one _
  have hle : ∫ p, (A * (onShellEnergy m hm p ^ 1 * modeDensity m hm p) -
      A ^ 3 / 6 * (onShellEnergy m hm p ^ 3 * modeDensity m hm p)) ∂massShellMeasure m hm ≤
      ∫ p, Real.sin (2 * Real.pi * (onShellEnergy m hm p * a)) * modeDensity m hm p
        ∂massShellMeasure m hm := by
    refine integral_mono hint hsinint fun p => ?_
    have hθ : 0 < A * onShellEnergy m hm p := mul_pos hApos (onShellEnergy_pos m hm p)
    have hs := (Real.sin_gt_sub_cube hθ).le
    simp only [haA]
    have hd := modeDensity_nonneg m hm p
    calc _ = (A * onShellEnergy m hm p - (A * onShellEnergy m hm p) ^ 3 / 6) *
          modeDensity m hm p := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hs hd
  rw [integral_sub ((modeDensity_moment_integrable m hm 1).const_mul A)
    ((modeDensity_moment_integrable m hm 3).const_mul (A ^ 3 / 6)), integral_const_mul,
    integral_const_mul, ← hM₁, ← hM₃] at hle
  refine lt_of_lt_of_le ?_ hle
  have hA3 : A ^ 3 * M₃ ≤ A ^ 2 * M₁ := by
    have : A ^ 3 * M₃ = A ^ 2 * (A * M₃) := by ring
    rw [this]
    exact mul_le_mul_of_nonneg_left hAM (by positivity)
  have hA2 : A ^ 2 * M₁ ≤ A * M₁ := by
    refine mul_le_mul_of_nonneg_right ?_ hM₁pos.le
    nlinarith
  have hAM₁ : 0 < A * M₁ := mul_pos hApos hM₁pos
  nlinarith

/-- The unit box is spacelike to every tube of the sequence. -/
theorem box_subset_causalComplement_tube (n : ℕ) :
    box ⊆ causalComplement (tubeSequence n) := by
  intro x hx y hy
  have hn : (8 : ℝ) ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  have h := tube_locality hn hy x hx
  rw [FreeScalarLocalityNeighborhood.lorentz_sub_comm]
  exact h

/-- **Causal control: density fails for a nearby target outside the diamond.** There is a small
positive time shift such that the shifted unit-box mode lies outside the closure of the real-test
vectors of every tube. -/
theorem density_fails_for_shifted_mode :
    ∃ a : ℝ, 0 < a ∧ a ≤ 1 ∧ ∀ n : ℕ,
      massShellRestriction m hm
          (poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm)) ∉
        closure (shellVectors m hm (tubeSequence n)) := by
  obtain ⟨a, ha, ha1, hne⟩ := mode_symplectic_ne m hm
  refine ⟨a, ha, ha1, fun n => ?_⟩
  exact not_mem_closure_of_symplectic_ne m hm (box_subset_causalComplement_tube n)
    (g := modeVector m hm) ⟨modeTest m hm, test_support _, rfl⟩ hne

/-- The shifted mode really is outside the diamond of every tube: at each point of its support,
the diamond inequality `|t| + ‖x - c‖ < T` fails. So this control is on the far side of the
hypothesis of `coefficient_vanishes_on_diamond`, not a counterexample to it. -/
theorem shifted_mode_outside_diamond (T a : ℝ)
    (y : EuclideanSpace ℝ (Fin 4))
    (hy : poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm) y ≠ 0) :
    T ≤ |y 0| + ‖FreeScalarMassiveJointSupport.spatialPart (WithLp.ofLp y - tubeCenter T)‖ := by
  rw [poincareActTestFn_translation_apply] at hy
  have hbox := test_support (massShellEmbed m hm 0) (Function.mem_support.mpr hy)
  have h1 := abs_lt.mp (hbox 1)
  have h1' : y 1 - spacetime (a, 0) 1 < 1 := h1.2
  have he : spacetime (a, 0) 1 = 0 := rfl
  rw [he, sub_zero] at h1'
  have hn := PiLp.norm_apply_le
    (FreeScalarMassiveJointSupport.spatialPart (WithLp.ofLp y - tubeCenter T)) 0
  have hv : FreeScalarMassiveJointSupport.spatialPart (WithLp.ofLp y - tubeCenter T) 0 =
      y 1 - (T + 16) := rfl
  rw [hv, Real.norm_eq_abs] at hn
  have hab := neg_abs_le (y 1 - (T + 16))
  have h0 := abs_nonneg (y 0)
  linarith

#print axioms mode_symplectic_ne
#print axioms density_fails_for_shifted_mode
#print axioms shifted_mode_outside_diamond

end PhysProof.DensityRoute
