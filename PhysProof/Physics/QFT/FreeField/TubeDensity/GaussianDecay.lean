import PhysProof.Physics.QFT.FreeField.TubeDensity.Defs
/-! Vanishing on a cylinder plus transmutation gives Gaussian decay at the rate of the
time margin, for every exponential tilt. -/

noncomputable section
open MeasureTheory

namespace PhysProof.TubeDensity

theorem gaussian_decay_of_cylinder {κ : ℝ} {u : ℝ → E3 → ℝ}
    (hT : GaussianTransmutation κ u)
    {C : ℝ} (hC : ∀ t x, |u t x| ≤ C)
    {T' ε : ℝ} (hε : 0 < ε) {c₀ : E3}
    (hvan : ∀ t x, |t| < T' → ‖x - c₀‖ < ε → u t x = 0)
    {t : ℝ} (ht : |t| < T') (a : E3) :
    ∃ K l₀ : ℝ, 0 < l₀ ∧ ∀ l, l₀ ≤ l →
      |∫ y : E3, Real.exp (-l * ‖y‖ ^ 2) * (Real.exp (inner ℝ a y) * u t (c₀ + y))| ≤
        K * Real.exp (-l * (T' - |t|) ^ 2) := by
  have hC0 : 0 ≤ C := (abs_nonneg _).trans (hC 0 c₀)
  set Dm := T' - |t| with hDm
  have hDpos : 0 < Dm := by rw [hDm]; linarith
  refine ⟨Real.exp (‖a‖ ^ 2 / 4) * Real.pi * Real.exp |κ| *
      (C * Real.exp (Dm ^ 2) * √Real.pi), max 1 (‖a‖ / (2 * ε) + 1), by positivity, ?_⟩
  intro l hl
  have hl1 : 1 ≤ l := (le_max_left _ _).trans hl
  have hl2 : ‖a‖ / (2 * ε) + 1 ≤ l := (le_max_right _ _).trans hl
  have hl0 : 0 < l := by linarith
  set c : E3 := c₀ + (2 * l)⁻¹ • a with hc
  have hcnorm : ‖c - c₀‖ < ε := by
    have he : c - c₀ = (2 * l)⁻¹ • a := by rw [hc]; abel
    rw [he, norm_smul, Real.norm_eq_abs, abs_of_pos (by positivity)]
    have h1 : ‖a‖ / (2 * ε) < l := by linarith
    rw [div_lt_iff₀ (by positivity)] at h1
    rw [inv_mul_eq_div, div_lt_iff₀ (by positivity)]
    linarith
  -- recentre and complete the square
  have hshift : ∫ y : E3, Real.exp (-l * ‖y‖ ^ 2) * (Real.exp (inner ℝ a y) * u t (c₀ + y)) =
      Real.exp (‖a‖ ^ 2 / (4 * l)) * ∫ x : E3, Real.exp (-l * ‖x - c‖ ^ 2) * u t x := by
    have h := integral_add_left_eq_self (μ := (volume : Measure E3))
      (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2) * u t x) c₀
    rw [← h, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    simp only
    have hsplit : c₀ + y - c = y - (2 * l)⁻¹ • a := by rw [hc]; abel
    have hnorm : ‖y - (2 * l)⁻¹ • a‖ ^ 2 =
        ‖y‖ ^ 2 - 2 * (2 * l)⁻¹ * inner ℝ a y + ((2 * l)⁻¹) ^ 2 * ‖a‖ ^ 2 := by
      rw [norm_sub_sq_real, inner_smul_right, norm_smul, Real.norm_eq_abs,
        abs_of_pos (by positivity), real_inner_comm, mul_pow]
      ring
    rw [hsplit, hnorm, ← mul_assoc, ← mul_assoc, ← Real.exp_add, ← Real.exp_add]
    congr 2
    field_simp
    ring
  rw [hshift, hT t c l hl0]
  -- the time integral
  have htime : |∫ τ : ℝ, Real.exp (-l * τ ^ 2) * u (t + τ) c| ≤
      C * Real.exp (Dm ^ 2) * √Real.pi * Real.exp (-l * Dm ^ 2) := by
    have hbound : ∀ τ : ℝ, ‖Real.exp (-l * τ ^ 2) * u (t + τ) c‖ ≤
        (C * Real.exp (Dm ^ 2) * Real.exp (-l * Dm ^ 2)) * Real.exp (-1 * τ ^ 2) := by
      intro τ
      rw [norm_mul, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _), Real.norm_eq_abs]
      by_cases hτ : |t + τ| < T'
      · rw [hvan _ _ hτ hcnorm, abs_zero, mul_zero]
        positivity
      · have hτ2 : Dm ≤ |τ| := by
          have h3 : |t + τ| ≤ |t| + |τ| := abs_add_le _ _
          rw [hDm]
          linarith
        have hsq : Dm ^ 2 ≤ τ ^ 2 := by
          rw [← sq_abs τ]
          exact pow_le_pow_left₀ hDpos.le hτ2 2
        have hexp : Real.exp (-l * τ ^ 2) ≤
            Real.exp (Dm ^ 2) * Real.exp (-l * Dm ^ 2) * Real.exp (-1 * τ ^ 2) := by
          rw [← Real.exp_add, ← Real.exp_add]
          apply Real.exp_le_exp.mpr
          nlinarith [mul_nonneg (sub_nonneg.mpr hl1) (sub_nonneg.mpr hsq)]
        calc Real.exp (-l * τ ^ 2) * |u (t + τ) c|
            ≤ (Real.exp (Dm ^ 2) * Real.exp (-l * Dm ^ 2) * Real.exp (-1 * τ ^ 2)) * C :=
              mul_le_mul hexp (hC _ _) (abs_nonneg _) (by positivity)
          _ = _ := by ring
    have hint : Integrable fun τ : ℝ =>
        (C * Real.exp (Dm ^ 2) * Real.exp (-l * Dm ^ 2)) * Real.exp (-1 * τ ^ 2) :=
      (integrable_exp_neg_mul_sq (b := 1) one_pos).const_mul _
    have h := norm_integral_le_of_norm_le hint (Filter.Eventually.of_forall hbound)
    rw [Real.norm_eq_abs, integral_const_mul] at h
    refine h.trans (le_of_eq ?_)
    have hg : ∫ τ : ℝ, Real.exp (-1 * τ ^ 2) = √Real.pi := by
      rw [integral_gaussian]
      simp
    rw [hg]
    ring
  have hscal : 0 ≤ Real.pi / l * Real.exp (κ / l) := by positivity
  rw [abs_mul, abs_mul, abs_of_pos (Real.exp_pos _), abs_of_nonneg hscal]
  have h1 : Real.exp (‖a‖ ^ 2 / (4 * l)) ≤ Real.exp (‖a‖ ^ 2 / 4) := by
    apply Real.exp_le_exp.mpr
    apply div_le_div_of_nonneg_left (by positivity) (by norm_num) (by linarith)
  have h2 : Real.pi / l ≤ Real.pi := div_le_self Real.pi_pos.le hl1
  have h3 : Real.exp (κ / l) ≤ Real.exp |κ| := by
    apply Real.exp_le_exp.mpr
    calc κ / l ≤ |κ| / l := by gcongr; exact le_abs_self κ
      _ ≤ |κ| := div_le_self (abs_nonneg _) hl1
  have hprod : Real.pi / l * Real.exp (κ / l) ≤ Real.pi * Real.exp |κ| :=
    mul_le_mul h2 h3 (Real.exp_pos _).le Real.pi_pos.le
  calc Real.exp (‖a‖ ^ 2 / (4 * l)) * (Real.pi / l * Real.exp (κ / l) *
        |∫ τ : ℝ, Real.exp (-l * τ ^ 2) * u (t + τ) c|)
      ≤ Real.exp (‖a‖ ^ 2 / 4) * (Real.pi * Real.exp |κ| *
          (C * Real.exp (Dm ^ 2) * √Real.pi * Real.exp (-l * Dm ^ 2))) := by
        gcongr
    _ = _ := by ring

#print axioms gaussian_decay_of_cylinder

end PhysProof.TubeDensity
