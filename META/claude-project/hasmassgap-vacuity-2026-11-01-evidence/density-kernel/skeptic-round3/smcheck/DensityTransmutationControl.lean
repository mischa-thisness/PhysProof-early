import DensityLeafTransmutation

/-! Verification controls for `regularizedCoefficient_transmutation`. Not part of the chain; nothing
imports this module. They answer two questions a green compile leaves open.

1. Is the law a junk `0 = 0`? Bochner integrals of non-integrable functions are `0`.
   `transmutation_integrable_*` show both integrands are integrable, and
   `exists_time_gaussian_ne_zero` shows the time side is nonzero when `u` is nonzero at the point.

2. Is the constant load-bearing? `transmutation_constant_unique` shows `κ` is forced by any nonzero
   solution, so the doubled-mass law is FALSE, by proof rather than by a failed compile. -/

noncomputable section
open MeasureTheory Filter
open scoped Topology

namespace PhysProof.DensityRoute
open FreeScalarKleinGordonRegularization

/-- The space integrand is integrable for bounded measurable `g`. -/
theorem space_integrable {g : E3 → ℝ} (hg : Continuous g) {C : ℝ} (hC : ∀ x, |g x| ≤ C)
    (c : E3) {l : ℝ} (hl : 0 < l) :
    Integrable (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2) * g x) := by
  have hgs : Integrable (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2)) := by
    have := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add (V := E3) (b := (l : ℂ))
      (by simpa using hl) (0 : ℂ) (0 : E3)
    have h2 := (this.re).comp_sub_right c
    refine h2.congr (Eventually.of_forall fun x => ?_)
    have he : Complex.exp (-(l : ℂ) * (‖x - c‖ : ℂ) ^ 2 + 0 * (inner ℝ (0 : E3) (x - c) : ℝ)) =
        ((Real.exp (-l * ‖x - c‖ ^ 2) : ℝ) : ℂ) := by
      push_cast
      simp
    simp only [RCLike.re_to_complex]
    rw [he, Complex.ofReal_re]
  refine hgs.mul_bdd (c := C) hg.aestronglyMeasurable
    (Eventually.of_forall fun x => ?_)
  simpa [Real.norm_eq_abs] using hC x

/-- The time integrand is integrable for bounded continuous `g`. -/
theorem time_integrable {g : ℝ → ℝ} (hg : Continuous g) {C : ℝ} (hC : ∀ τ, |g τ| ≤ C)
    {l : ℝ} (hl : 0 < l) :
    Integrable (fun τ : ℝ => Real.exp (-l * τ ^ 2) * g τ) :=
  (integrable_exp_neg_mul_sq hl).mul_bdd (c := C) hg.aestronglyMeasurable
    (Eventually.of_forall fun τ => by simpa [Real.norm_eq_abs] using hC τ)

/-- Rescaling: `√l ∫ exp(-l τ²) g(τ) dτ = ∫ exp(-s²) g(s/√l) ds`. -/
theorem time_rescale (g : ℝ → ℝ) {l : ℝ} (hl : 0 < l) :
    Real.sqrt l * ∫ τ : ℝ, Real.exp (-l * τ ^ 2) * g τ =
      ∫ s : ℝ, Real.exp (-s ^ 2) * g (s / Real.sqrt l) := by
  have hsl : 0 < Real.sqrt l := Real.sqrt_pos.2 hl
  have h := Measure.integral_comp_mul_right
    (fun s : ℝ => Real.exp (-s ^ 2) * g (s / Real.sqrt l)) (Real.sqrt l)
  have hpt : ∀ τ : ℝ, Real.exp (-(τ * Real.sqrt l) ^ 2) * g (τ * Real.sqrt l / Real.sqrt l) =
      Real.exp (-l * τ ^ 2) * g τ := fun τ => by
    rw [mul_div_assoc, div_self hsl.ne', mul_one, mul_pow, Real.sq_sqrt hl.le]
    congr 2
    ring
  simp only [hpt] at h
  rw [h, smul_eq_mul, abs_of_pos (inv_pos.2 hsl), ← mul_assoc, mul_inv_cancel₀ hsl.ne', one_mul]

/-- The approximate identity: `√l ∫ exp(-l τ²) g(τ) dτ → √π g(0)`. -/
theorem time_gaussian_tendsto {g : ℝ → ℝ} (hg : Continuous g) {C : ℝ} (hC : ∀ τ, |g τ| ≤ C) :
    Tendsto (fun l : ℝ => ∫ s : ℝ, Real.exp (-s ^ 2) * g (s / Real.sqrt l)) atTop
      (𝓝 (Real.sqrt Real.pi * g 0)) := by
  have hE : ∫ s : ℝ, Real.exp (-s ^ 2) = Real.sqrt Real.pi := by
    have := integral_gaussian 1
    simpa using this
  have hgs : Integrable (fun s : ℝ => Real.exp (-s ^ 2)) := by
    have := integrable_exp_neg_mul_sq (b := 1) one_pos
    simpa using this
  have hlim : ∫ s : ℝ, Real.exp (-s ^ 2) * g 0 = Real.sqrt Real.pi * g 0 := by
    rw [integral_mul_const, hE]
  rw [← hlim]
  refine tendsto_integral_filter_of_dominated_convergence (fun s => Real.exp (-s ^ 2) * C) ?_ ?_
    (hgs.mul_const C) ?_
  · exact Eventually.of_forall fun l => by
      refine (Continuous.aestronglyMeasurable ?_)
      fun_prop (disch := skip)
  · refine Eventually.of_forall fun l => Eventually.of_forall fun s => ?_
    rw [norm_mul, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _), Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (hC _) (Real.exp_pos _).le
  · refine Eventually.of_forall fun s => ?_
    refine Tendsto.const_mul _ ?_
    refine (hg.tendsto' 0 (g 0) rfl).comp ?_
    rw [show (0 : ℝ) = s * 0 by ring]
    simp only [div_eq_mul_inv]
    refine Tendsto.const_mul s ?_
    exact tendsto_inv_atTop_zero.comp Real.tendsto_sqrt_atTop

/-- A nonzero value forces the time Gaussian integral to be nonzero at all large `l`. -/
theorem exists_time_gaussian_ne_zero {g : ℝ → ℝ} (hg : Continuous g) {C : ℝ}
    (hC : ∀ τ, |g τ| ≤ C) (h0 : g 0 ≠ 0) :
    ∀ᶠ l : ℝ in atTop, 0 < l ∧ ∫ τ : ℝ, Real.exp (-l * τ ^ 2) * g τ ≠ 0 := by
  have hlim := time_gaussian_tendsto hg hC
  have hne : Real.sqrt Real.pi * g 0 ≠ 0 :=
    mul_ne_zero (Real.sqrt_pos.2 Real.pi_pos).ne' h0
  filter_upwards [hlim.eventually_ne hne, eventually_gt_atTop 0] with l hl hpos
  refine ⟨hpos, fun hzero => hl ?_⟩
  rw [← time_rescale g hpos, hzero, mul_zero]

/-- **The constant is forced.** If a bounded solution, continuous in time, satisfies the law with
`κ` and with `κ'`, and is nonzero anywhere, then `κ = κ'`. -/
theorem transmutation_constant_unique {u : ℝ → E3 → ℝ}
    (hcont : ∀ c, Continuous fun t => u t c) {C : ℝ} (hC : ∀ t x, |u t x| ≤ C)
    {κ κ' : ℝ} (h : GaussianTransmutation κ u) (h' : GaussianTransmutation κ' u)
    {t : ℝ} {c : E3} (hne : u t c ≠ 0) : κ = κ' := by
  have hgc : Continuous fun τ => u (t + τ) c :=
    (hcont c).comp (continuous_const.add continuous_id)
  have hev := exists_time_gaussian_ne_zero hgc (C := C) (fun τ => hC _ _)
    (by simpa using hne)
  obtain ⟨l, hl, hI⟩ := hev.exists
  have e1 := h t c l hl
  have e2 := h' t c l hl
  rw [e1] at e2
  have hpi : Real.pi / l ≠ 0 := (div_pos Real.pi_pos hl).ne'
  have e3 : Real.exp (κ / l) = Real.exp (κ' / l) := by
    have := mul_right_cancel₀ hI e2
    exact mul_left_cancel₀ hpi this
  have e4 := Real.exp_injective e3
  field_simp at e4
  exact e4

/-- The doubled-mass law, the planted mutant, is false for the actual control solution. -/
theorem transmutation_mutant_false (m : ℝ) (hm : 0 < m) :
    ¬ GaussianTransmutation (2 * (Real.pi ^ 2 * m ^ 2))
      (fun t x => regularizedCoefficient m hm (FreeScalarLocalRealKleinGordon.modeVector m hm)
        (FreeScalarLocalRealKleinGordon.modeTest m hm) (t, x)) := by
  intro hmut
  have hcont : ∀ c : E3, Continuous fun t : ℝ =>
      regularizedCoefficient m hm (FreeScalarLocalRealKleinGordon.modeVector m hm)
        (FreeScalarLocalRealKleinGordon.modeTest m hm) (t, c) := fun c =>
    (contDiff_regularizedCoefficient m hm _ _).continuous.comp (by fun_prop)
  have hbd : ∀ (t : ℝ) (x : E3), |regularizedCoefficient m hm
      (FreeScalarLocalRealKleinGordon.modeVector m hm)
      (FreeScalarLocalRealKleinGordon.modeTest m hm) (t, x)| ≤ _ := fun t x =>
    regularizedCoefficient_bound m hm _ _ (t, x)
  have hne : regularizedCoefficient m hm (FreeScalarLocalRealKleinGordon.modeVector m hm)
      (FreeScalarLocalRealKleinGordon.modeTest m hm) ((0 : ℝ), (0 : E3)) ≠ 0 :=
    (positive_mode_control m hm).2.2.ne'
  have h := transmutation_constant_unique (u := fun t x =>
      regularizedCoefficient m hm (FreeScalarLocalRealKleinGordon.modeVector m hm)
        (FreeScalarLocalRealKleinGordon.modeTest m hm) (t, x)) hcont hbd
    (regularizedCoefficient_transmutation m hm _ _) hmut hne
  have hpos : 0 < Real.pi ^ 2 * m ^ 2 := by positivity
  linarith

/-- Both sides of the actual law are honest integrals: the integrands are integrable. -/
theorem transmutation_integrable (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    (f : SchwartzSpace4) (t : ℝ) (c : E3) {l : ℝ} (hl : 0 < l) :
    Integrable (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2) * regularizedCoefficient m hm v f (t, x)) ∧
    Integrable (fun τ : ℝ => Real.exp (-l * τ ^ 2) * regularizedCoefficient m hm v f (t + τ, c)) := by
  have hc := (contDiff_regularizedCoefficient m hm v f).continuous
  exact ⟨space_integrable (hc.comp (by fun_prop)) (fun x => regularizedCoefficient_bound m hm v f _)
      c hl,
    time_integrable (hc.comp (by fun_prop)) (fun τ => regularizedCoefficient_bound m hm v f _) hl⟩

/-- The law is not `0 = 0` on the control solution: at some `l` the left side is nonzero. -/
theorem transmutation_not_junk (m : ℝ) (hm : 0 < m) :
    ∃ l : ℝ, 0 < l ∧
      ∫ x : E3, Real.exp (-l * ‖x‖ ^ 2) * regularizedCoefficient m hm
        (FreeScalarLocalRealKleinGordon.modeVector m hm)
        (FreeScalarLocalRealKleinGordon.modeTest m hm) ((0 : ℝ), x) ≠ 0 := by
  set u : ℝ → E3 → ℝ := fun t x => regularizedCoefficient m hm
    (FreeScalarLocalRealKleinGordon.modeVector m hm)
    (FreeScalarLocalRealKleinGordon.modeTest m hm) (t, x) with hu
  have hc : Continuous fun τ : ℝ => u τ 0 :=
    (contDiff_regularizedCoefficient m hm _ _).continuous.comp (by fun_prop)
  have hne : u 0 0 ≠ 0 := (positive_mode_control m hm).2.2.ne'
  obtain ⟨l, hl, hI⟩ := (exists_time_gaussian_ne_zero hc
    (fun τ => regularizedCoefficient_bound m hm _ _ _) hne).exists
  refine ⟨l, hl, ?_⟩
  have hT := regularizedCoefficient_transmutation m hm
    (FreeScalarLocalRealKleinGordon.modeVector m hm)
    (FreeScalarLocalRealKleinGordon.modeTest m hm) 0 0 l hl
  simp only [sub_zero, zero_add] at hT
  rw [hT]
  exact mul_ne_zero (mul_ne_zero (div_pos Real.pi_pos hl).ne' (Real.exp_pos _).ne') hI

#print axioms transmutation_constant_unique
#print axioms transmutation_mutant_false
#print axioms transmutation_integrable
#print axioms transmutation_not_junk

end PhysProof.DensityRoute
