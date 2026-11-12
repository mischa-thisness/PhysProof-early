import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-! Lens 3: the collar gap is FALSE for the free net at rates above `6 π m`.
-/

noncomputable section
open MeasureTheory Set Filter Metric
open scoped Topology

namespace PhysProof.HKCollarClustering
open BoseFockSpace

abbrev E3 := EuclideanSpace ℝ (Fin 3)
abbrev E4 := EuclideanSpace ℝ (Fin 4)

theorem exp_neg_le_rpow {c : ℝ} (hc : 0 < c) :
    ∃ K : ℝ, 0 < K ∧ ∀ y : ℝ, 0 ≤ y → Real.exp (-(c * y)) ≤ K * (1 + y) ^ (-4 : ℝ) := by
  set κ := min 1 (c / 4) with hκ
  have hκ0 : 0 < κ := lt_min one_pos (by positivity)
  have hκ1 : κ ≤ 1 := min_le_left _ _
  have hκ2 : κ ≤ c / 4 := min_le_right _ _
  refine ⟨(κ ^ 4)⁻¹, by positivity, fun y hy => ?_⟩
  have h1p : 0 < 1 + y := by linarith
  have hbase : κ * (1 + y) ≤ Real.exp (c / 4 * y) := by
    have := Real.add_one_le_exp (c / 4 * y)
    nlinarith [mul_le_mul_of_nonneg_right hκ2 hy]
  have hpow : (κ * (1 + y)) ^ 4 ≤ Real.exp (c * y) := by
    calc (κ * (1 + y)) ^ 4 ≤ (Real.exp (c / 4 * y)) ^ 4 :=
          pow_le_pow_left₀ (by positivity) hbase 4
      _ = Real.exp (c * y) := by
        rw [← Real.exp_nat_mul]; congr 1; push_cast; ring
  rw [Real.exp_neg, Real.rpow_neg h1p.le]
  have h4 : (1 + y) ^ (4 : ℝ) = (1 + y) ^ 4 := by
    rw [← Real.rpow_natCast]; norm_num
  rw [h4, ← mul_inv]
  apply inv_anti₀ (by positivity)
  calc κ ^ 4 * (1 + y) ^ 4 = (κ * (1 + y)) ^ 4 := by ring
    _ ≤ _ := hpow

theorem integrable_exp_neg_norm {c : ℝ} (hc : 0 < c) :
    Integrable (fun ξ : E3 => Real.exp (-(c * ‖ξ‖))) := by
  obtain ⟨K, _, hK⟩ := exp_neg_le_rpow hc
  have hr : ((Module.finrank ℝ E3 : ℕ) : ℝ) < 4 := by
    simp
    norm_num
  have hint := (integrable_one_add_norm (E := E3) (μ := volume) hr).const_mul K
  refine hint.mono' ?_ (ae_of_all _ fun ξ => ?_)
  · exact (by fun_prop : Continuous fun ξ : E3 => Real.exp (-(c * ‖ξ‖))).aestronglyMeasurable
  · rw [Real.norm_of_nonneg (Real.exp_pos _).le]
    exact hK _ (norm_nonneg _)

theorem integrable_norm_mul_exp_neg_norm {c : ℝ} (hc : 0 < c) :
    Integrable (fun ξ : E3 => ‖ξ‖ * Real.exp (-(c * ‖ξ‖))) := by
  have hint := (integrable_exp_neg_norm (half_pos hc)).const_mul (2 / c)
  refine hint.mono' ?_ (ae_of_all _ fun ξ => ?_)
  · exact (by fun_prop : Continuous fun ξ : E3 => ‖ξ‖ * Real.exp (-(c * ‖ξ‖))).aestronglyMeasurable
  · rw [Real.norm_of_nonneg (by positivity)]
    set y := ‖ξ‖
    have hy : 0 ≤ y := norm_nonneg _
    have h1 : c / 2 * y ≤ Real.exp (c / 2 * y) := by
      have := Real.add_one_le_exp (c / 2 * y); linarith
    have h2 : Real.exp (-(c * y)) = Real.exp (-(c / 2 * y)) * Real.exp (-(c / 2 * y)) := by
      rw [← Real.exp_add]; congr 1; ring
    have h3 : Real.exp (c / 2 * y) * Real.exp (-(c / 2 * y)) = 1 := by
      rw [← Real.exp_add]; simp
    have hy2 : y = 2 / c * (c / 2 * y) := by field_simp
    calc y * Real.exp (-(c * y)) = 2 / c * (c / 2 * y * Real.exp (-(c / 2 * y))) *
          Real.exp (-(c / 2 * y)) := by
          rw [h2]; nth_rewrite 1 [hy2]; ring
      _ ≤ 2 / c * (Real.exp (c / 2 * y) * Real.exp (-(c / 2 * y))) *
          Real.exp (-(c / 2 * y)) := by
          apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
          apply mul_le_mul_of_nonneg_left _ (by positivity)
          exact mul_le_mul_of_nonneg_right h1 (Real.exp_pos _).le
      _ = 2 / c * Real.exp (-(c / 2 * y)) := by rw [h3, mul_one]

/-- Holomorphy of a parametric exponential integral. -/
theorem holo_param {X : Type*} [MeasurableSpace X] {μ : Measure X} (h : X → ℂ)
    (E E' : ℂ → X → ℂ) {z₀ : ℂ} {s : Set ℂ} (hs : s ∈ 𝓝 z₀) (A B : X → ℝ)
    (hEd : ∀ x, ∀ z ∈ s, HasDerivAt (fun w => E w x) (E' z x) z)
    (hmeas : ∀ᶠ z in 𝓝 z₀, AEStronglyMeasurable (fun x => h x * Complex.exp (E z x)) μ)
    (hmeas' : AEStronglyMeasurable (fun x => h x * (Complex.exp (E z₀ x) * E' z₀ x)) μ)
    (hRe : ∀ x, ∀ z ∈ s, (E z x).re ≤ A x)
    (hE' : ∀ x, ∀ z ∈ s, ‖E' z x‖ ≤ B x)
    (hint : Integrable (fun x => ‖h x‖ * (Real.exp (A x) * B x)) μ)
    (hint0 : Integrable (fun x => h x * Complex.exp (E z₀ x)) μ) :
    DifferentiableAt ℂ (fun z => ∫ x, h x * Complex.exp (E z x) ∂μ) z₀ := by
  have := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ) (𝕜 := ℂ)
    (F := fun z x => h x * Complex.exp (E z x))
    (F' := fun z x => h x * (Complex.exp (E z x) * E' z x))
    (x₀ := z₀) (s := s) (bound := fun x => ‖h x‖ * (Real.exp (A x) * B x))
    hs hmeas hint0 hmeas' ?_ hint ?_
  · exact this.2.differentiableAt
  · refine ae_of_all _ fun x z hz => ?_
    rw [norm_mul, norm_mul, Complex.norm_exp]
    apply mul_le_mul_of_nonneg_left _ (norm_nonneg _)
    exact mul_le_mul (Real.exp_le_exp.mpr (hRe x z hz)) (hE' x z hz) (norm_nonneg _)
      (Real.exp_pos _).le
  · refine ae_of_all _ fun x z hz => ?_
    have := (hEd x z hz).cexp.const_mul (h x)
    exact this

theorem sinh_im (z : ℂ) : (Complex.sinh z).im = Real.cosh z.re * Real.sin z.im := by
  conv_lhs => rw [← Complex.re_add_im z]
  rw [Complex.sinh_add, Complex.sinh_mul_I, Complex.cosh_mul_I]
  simp [Complex.mul_im, Complex.add_im, ← Complex.ofReal_sinh, ← Complex.ofReal_cosh,
    ← Complex.ofReal_cos, ← Complex.ofReal_sin, Complex.ofReal_im]


theorem abs_coord_le {n : ℕ} (x : EuclideanSpace ℝ (Fin n)) (i : Fin n) : |x i| ≤ ‖x‖ := by
  simpa only [Real.norm_eq_abs] using PiLp.norm_apply_le x i

section Phi
variable (m : ℝ) (f : E4 → ℝ)

/-- Exponent of the Fourier integral continued in rapidity. -/
def phiE (σ z : ℂ) (x : E4) : ℂ :=
  σ * (2 * Real.pi * Complex.I * (m * Complex.cosh z * (x 0 : ℂ) + m * Complex.sinh z * (x 1 : ℂ)))

def phiE' (σ z : ℂ) (x : E4) : ℂ :=
  σ * (2 * Real.pi * Complex.I * (m * Complex.sinh z * (x 0 : ℂ) + m * Complex.cosh z * (x 1 : ℂ)))

/-- The test function's Fourier integral continued in rapidity. -/
def Phi (σ z : ℂ) : ℂ := ∫ x : E4, (f x : ℂ) * Complex.exp (phiE m σ z x)

theorem Phi_differentiable (hm : 0 < m) (hfc : Continuous f) (hfk : HasCompactSupport f)
    {σ : ℂ} (hσ : ‖σ‖ = 1) : Differentiable ℂ (Phi m f σ) := by
  intro z₀
  set C₁ := max ‖Complex.cosh z₀‖ ‖Complex.sinh z₀‖ + 1 with hC₁
  have hC₁0 : 0 < C₁ := by positivity
  set s : Set ℂ := {z | ‖Complex.cosh z‖ < C₁ ∧ ‖Complex.sinh z‖ < C₁} with hsdef
  have hsopen : IsOpen s :=
    (isOpen_lt (Complex.continuous_cosh.norm) continuous_const).inter
      (isOpen_lt (Complex.continuous_sinh.norm) continuous_const)
  have hz₀ : z₀ ∈ s := by
    constructor
    · have := le_max_left ‖Complex.cosh z₀‖ ‖Complex.sinh z₀‖; linarith
    · have := le_max_right ‖Complex.cosh z₀‖ ‖Complex.sinh z₀‖; linarith
  set D : ℝ := 4 * Real.pi * m * C₁ with hD
  have hD0 : 0 ≤ D := by positivity
  have hcont (z : ℂ) : Continuous (phiE m σ z) := by
    unfold phiE
    have h0 : Continuous fun x : E4 => ((x 0 : ℝ) : ℂ) :=
      Complex.continuous_ofReal.comp (by fun_prop)
    have h1 : Continuous fun x : E4 => ((x 1 : ℝ) : ℂ) :=
      Complex.continuous_ofReal.comp (by fun_prop)
    exact continuous_const.mul (continuous_const.mul
      ((continuous_const.mul h0).add (continuous_const.mul h1)))
  have hcont' (z : ℂ) : Continuous (phiE' m σ z) := by
    unfold phiE'
    have h0 : Continuous fun x : E4 => ((x 0 : ℝ) : ℂ) :=
      Complex.continuous_ofReal.comp (by fun_prop)
    have h1 : Continuous fun x : E4 => ((x 1 : ℝ) : ℂ) :=
      Complex.continuous_ofReal.comp (by fun_prop)
    exact continuous_const.mul (continuous_const.mul
      ((continuous_const.mul h0).add (continuous_const.mul h1)))
  have hf' : Continuous fun x : E4 => (f x : ℂ) := Complex.continuous_ofReal.comp hfc
  have hbound (a b : ℂ) (ha : ‖a‖ < C₁) (hb : ‖b‖ < C₁) (x : E4) :
      ‖σ * (2 * Real.pi * Complex.I * (m * a * (x 0 : ℂ) + m * b * (x 1 : ℂ)))‖ ≤ D * ‖x‖ := by
    have h0 := abs_coord_le x 0
    have h1 := abs_coord_le x 1
    have hsum : ‖m * a * (x 0 : ℂ) + m * b * (x 1 : ℂ)‖ ≤ m * C₁ * ‖x‖ + m * C₁ * ‖x‖ := by
      refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
      · rw [norm_mul, norm_mul, Complex.norm_real, Complex.norm_real, Real.norm_eq_abs,
          Real.norm_eq_abs, abs_of_pos hm]
        exact mul_le_mul (mul_le_mul_of_nonneg_left ha.le hm.le) h0 (abs_nonneg _) (by positivity)
      · rw [norm_mul, norm_mul, Complex.norm_real, Complex.norm_real, Real.norm_eq_abs,
          Real.norm_eq_abs, abs_of_pos hm]
        exact mul_le_mul (mul_le_mul_of_nonneg_left hb.le hm.le) h1 (abs_nonneg _) (by positivity)
    rw [norm_mul, hσ, one_mul, norm_mul, norm_mul, norm_mul, Complex.norm_I, mul_one,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos Real.pi_pos, Complex.norm_ofNat]
    calc 2 * Real.pi * ‖m * a * (x 0 : ℂ) + m * b * (x 1 : ℂ)‖
        ≤ 2 * Real.pi * (m * C₁ * ‖x‖ + m * C₁ * ‖x‖) :=
          mul_le_mul_of_nonneg_left hsum (by positivity)
      _ = D * ‖x‖ := by rw [hD]; ring
  refine holo_param (μ := volume) (fun x : E4 => (f x : ℂ)) (phiE m σ) (phiE' m σ)
    (hsopen.mem_nhds hz₀) (fun x => D * ‖x‖) (fun x => D * ‖x‖) ?_ ?_ ?_ ?_ ?_ ?_ ?_
  · intro x z _
    have hc := (Complex.hasDerivAt_cosh z).const_mul ((m : ℂ))
    have hs' := (Complex.hasDerivAt_sinh z).const_mul ((m : ℂ))
    have := ((hc.mul_const ((x 0 : ℝ) : ℂ)).add (hs'.mul_const ((x 1 : ℝ) : ℂ))).const_mul
      (σ * (2 * Real.pi * Complex.I))
    refine HasDerivAt.congr_of_eventuallyEq (this.congr_deriv ?_) (Eventually.of_forall fun w => ?_)
    · simp only [phiE']; ring
    · simp only [phiE, Pi.add_apply]; ring
  · exact Eventually.of_forall fun z =>
      (hf'.mul (Complex.continuous_exp.comp (hcont z))).aestronglyMeasurable
  · exact (hf'.mul ((Complex.continuous_exp.comp (hcont z₀)).mul
      (hcont' z₀))).aestronglyMeasurable
  · intro x z hz
    exact (Complex.re_le_norm _).trans (hbound _ _ hz.1 hz.2 x)
  · intro x z hz
    exact hbound _ _ hz.2 hz.1 x
  · apply Continuous.integrable_of_hasCompactSupport
    · have hA : Continuous fun x : E4 => D * ‖x‖ := by fun_prop
      exact hf'.norm.mul ((Real.continuous_exp.comp hA).mul hA)
    · have : HasCompactSupport fun x : E4 => ‖(f x : ℂ)‖ := by
        apply hfk.comp_left (g := fun t : ℝ => ‖(t : ℂ)‖)
        simp
      exact this.mul_right
  · apply Continuous.integrable_of_hasCompactSupport
    · exact hf'.mul (Complex.continuous_exp.comp (hcont z₀))
    · have : HasCompactSupport fun x : E4 => (f x : ℂ) :=
        hfk.comp_left (g := Complex.ofReal) (by simp)
      exact this.mul_right

/-- At the point `z = i π / 2` the Fourier integral is a real exponential moment. -/
theorem Phi_at_top (σ : ℝ) :
    Phi m f (σ : ℂ) (Complex.I * (Real.pi / 2 : ℝ)) =
      ((∫ x : E4, f x * Real.exp (-(σ * (2 * Real.pi * m * x 1))) : ℝ) : ℂ) := by
  have hc : Complex.cosh (Complex.I * (Real.pi / 2 : ℝ)) = 0 := by
    rw [mul_comm, Complex.cosh_mul_I, ← Complex.ofReal_cos, Real.cos_pi_div_two, Complex.ofReal_zero]
  have hs : Complex.sinh (Complex.I * (Real.pi / 2 : ℝ)) = Complex.I := by
    rw [mul_comm, Complex.sinh_mul_I, ← Complex.ofReal_sin, Real.sin_pi_div_two,
      Complex.ofReal_one, one_mul]
  rw [Phi, ← integral_complex_ofReal]
  congr 1
  funext x
  simp only [phiE, hc, hs]
  push_cast
  congr 2
  have : σ * (2 * Real.pi * Complex.I * (m * 0 * x.ofLp 0 + m * Complex.I * x.ofLp 1)) =
      -(σ * (2 * Real.pi * m * x.ofLp 1)) * (Complex.I * Complex.I) * (-1 : ℂ) * (-1 : ℂ) * (-1 : ℂ) * (-1 : ℂ) * (-1 : ℂ) := by
    ring
  rw [this, Complex.I_mul_I]
  ring

end Phi


section Core
variable (m : ℝ) (G : E3 → ℂ)

def rE (z : ℂ) (ξ : E3) : ℂ := -(2 * Real.pi * Complex.I * (m * Complex.sinh z * (ξ 0 : ℂ)))
def rE' (z : ℂ) (ξ : E3) : ℂ := -(2 * Real.pi * Complex.I * (m * Complex.cosh z * (ξ 0 : ℂ)))

/-- The spatial Fourier-Laplace integral of the overlap, along the first axis, in rapidity. -/
def Rint (z : ℂ) : ℂ := ∫ ξ : E3, G ξ * Complex.exp (rE m z ξ)

theorem rE_re (z : ℂ) (ξ : E3) :
    (rE m z ξ).re = 2 * Real.pi * (m * (Real.cosh z.re * Real.sin z.im)) * ξ 0 := by
  have him : (Complex.sinh z).im = Real.cosh z.re * Real.sin z.im := sinh_im z
  simp only [rE, Complex.neg_re, Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im,
    Complex.ofReal_re, Complex.ofReal_im, him, Complex.re_ofNat, Complex.im_ofNat]
  ring

theorem Rint_differentiableOn (hm : 0 < m) {c β a₀ K : ℝ} (hβc : 2 * Real.pi * β < c)
    (hβ : m * Real.cosh a₀ ≤ β) (hGc : Continuous G) (hK : 0 ≤ K)
    (hGb : ∀ ξ, ‖G ξ‖ ≤ K * Real.exp (-(c * ‖ξ‖))) :
    DifferentiableOn ℂ (Rint m G) {z : ℂ | |z.re| < a₀} := by
  intro z₀ hz₀
  apply DifferentiableAt.differentiableWithinAt
  set C₁ := ‖Complex.cosh z₀‖ + 1 with hC₁
  have hC₁0 : 0 < C₁ := by positivity
  set s : Set ℂ := {z | |z.re| < a₀} ∩ {z | ‖Complex.cosh z‖ < C₁} with hsdef
  have hsopen : IsOpen s :=
    (isOpen_lt (Complex.continuous_re.abs) continuous_const).inter
      (isOpen_lt (Complex.continuous_cosh.norm) continuous_const)
  have hz₀s : z₀ ∈ s := ⟨hz₀, by simp [hC₁]⟩
  have hc' : 0 < c - 2 * Real.pi * β := by linarith
  have h0c : Continuous fun ξ : E3 => ((ξ 0 : ℝ) : ℂ) :=
    Complex.continuous_ofReal.comp (by fun_prop)
  have hcont (z : ℂ) : Continuous (rE m z) := by
    unfold rE
    exact (continuous_const.mul (continuous_const.mul h0c)).neg
  have hcont' (z : ℂ) : Continuous (rE' m z) := by
    unfold rE'
    exact (continuous_const.mul (continuous_const.mul h0c)).neg
  have hRe : ∀ ξ : E3, ∀ z ∈ s, (rE m z ξ).re ≤ 2 * Real.pi * β * ‖ξ‖ := by
    intro ξ z hz
    rw [rE_re]
    have h1 : m * (Real.cosh z.re * Real.sin z.im) ≤ β := by
      have hcz : Real.cosh z.re ≤ Real.cosh a₀ := by
        rw [Real.cosh_le_cosh]
        have hz1 : |z.re| < a₀ := hz.1
        exact hz1.le.trans (le_abs_self _)
      have hsin := Real.sin_le_one z.im
      have hcp := Real.cosh_pos z.re
      have : Real.cosh z.re * Real.sin z.im ≤ Real.cosh z.re := by nlinarith
      nlinarith
    have h2 : -β ≤ m * (Real.cosh z.re * Real.sin z.im) := by
      have hcz : Real.cosh z.re ≤ Real.cosh a₀ := by
        rw [Real.cosh_le_cosh]
        have hz1 : |z.re| < a₀ := hz.1
        exact hz1.le.trans (le_abs_self _)
      have hsin := Real.neg_one_le_sin z.im
      have hcp := Real.cosh_pos z.re
      have : -Real.cosh z.re ≤ Real.cosh z.re * Real.sin z.im := by nlinarith
      nlinarith
    have h3 := abs_coord_le ξ 0
    have h4 : (m * (Real.cosh z.re * Real.sin z.im)) * ξ 0 ≤ β * ‖ξ‖ := by
      have hb : |m * (Real.cosh z.re * Real.sin z.im)| ≤ β := abs_le.mpr ⟨h2, h1⟩
      calc _ ≤ |(m * (Real.cosh z.re * Real.sin z.im)) * ξ 0| := le_abs_self _
        _ = |m * (Real.cosh z.re * Real.sin z.im)| * |ξ 0| := abs_mul _ _
        _ ≤ β * ‖ξ‖ := mul_le_mul hb h3 (abs_nonneg _) ((abs_nonneg _).trans hb)
    have hpi := Real.pi_pos
    nlinarith
  have hE' : ∀ ξ : E3, ∀ z ∈ s, ‖rE' m z ξ‖ ≤ (2 * Real.pi * m * C₁) * ‖ξ‖ := by
    intro ξ z hz
    have h3 := abs_coord_le ξ 0
    have hzc : ‖Complex.cosh z‖ < C₁ := hz.2
    rw [rE', norm_neg, norm_mul, norm_mul, norm_mul, norm_mul, norm_mul, Complex.norm_I, mul_one,
      Complex.norm_real, Complex.norm_real, Complex.norm_real, Real.norm_eq_abs, Real.norm_eq_abs,
      Real.norm_eq_abs, abs_of_pos Real.pi_pos, abs_of_pos hm, Complex.norm_ofNat]
    have : m * ‖Complex.cosh z‖ * |ξ 0| ≤ m * C₁ * ‖ξ‖ :=
      mul_le_mul (mul_le_mul_of_nonneg_left hzc.le hm.le) h3 (abs_nonneg _) (by positivity)
    have hpi := Real.pi_pos
    nlinarith
  have hint : Integrable (fun ξ : E3 => ‖G ξ‖ * (Real.exp (2 * Real.pi * β * ‖ξ‖) *
      ((2 * Real.pi * m * C₁) * ‖ξ‖))) := by
    have hdom := (integrable_norm_mul_exp_neg_norm hc').const_mul (K * (2 * Real.pi * m * C₁))
    refine hdom.mono' ?_ (ae_of_all _ fun ξ => ?_)
    · have : Continuous fun ξ : E3 => ‖G ξ‖ * (Real.exp (2 * Real.pi * β * ‖ξ‖) *
          ((2 * Real.pi * m * C₁) * ‖ξ‖)) := by fun_prop
      exact this.aestronglyMeasurable
    · rw [Real.norm_of_nonneg (by positivity)]
      have he : Real.exp (-(c * ‖ξ‖)) * Real.exp (2 * Real.pi * β * ‖ξ‖) =
          Real.exp (-((c - 2 * Real.pi * β) * ‖ξ‖)) := by
        rw [← Real.exp_add]; congr 1; ring
      calc ‖G ξ‖ * (Real.exp (2 * Real.pi * β * ‖ξ‖) * ((2 * Real.pi * m * C₁) * ‖ξ‖))
          ≤ (K * Real.exp (-(c * ‖ξ‖))) * (Real.exp (2 * Real.pi * β * ‖ξ‖) *
              ((2 * Real.pi * m * C₁) * ‖ξ‖)) :=
            mul_le_mul_of_nonneg_right (hGb ξ) (by positivity)
        _ = K * (2 * Real.pi * m * C₁) * (‖ξ‖ * (Real.exp (-(c * ‖ξ‖)) *
              Real.exp (2 * Real.pi * β * ‖ξ‖))) := by ring
        _ = _ := by rw [he]
  have hint0 : Integrable (fun ξ : E3 => G ξ * Complex.exp (rE m z₀ ξ)) := by
    have hdom := (integrable_exp_neg_norm hc').const_mul K
    refine hdom.mono' ?_ (ae_of_all _ fun ξ => ?_)
    · exact (hGc.mul (Complex.continuous_exp.comp (hcont z₀))).aestronglyMeasurable
    · rw [norm_mul, Complex.norm_exp]
      have he : Real.exp (-(c * ‖ξ‖)) * Real.exp (2 * Real.pi * β * ‖ξ‖) =
          Real.exp (-((c - 2 * Real.pi * β) * ‖ξ‖)) := by
        rw [← Real.exp_add]; congr 1; ring
      calc ‖G ξ‖ * Real.exp (rE m z₀ ξ).re
          ≤ (K * Real.exp (-(c * ‖ξ‖))) * Real.exp (2 * Real.pi * β * ‖ξ‖) :=
            mul_le_mul (hGb ξ) (Real.exp_le_exp.mpr (hRe ξ z₀ hz₀s)) (Real.exp_pos _).le
              (by positivity)
        _ = K * Real.exp (-((c - 2 * Real.pi * β) * ‖ξ‖)) := by rw [mul_assoc, he]
  refine holo_param (μ := volume) G (rE m) (rE' m) (hsopen.mem_nhds hz₀s)
    (fun ξ => 2 * Real.pi * β * ‖ξ‖) (fun ξ => (2 * Real.pi * m * C₁) * ‖ξ‖) ?_ ?_ ?_ hRe hE' hint hint0
  · intro ξ z _
    have hs' := ((Complex.hasDerivAt_sinh z).const_mul ((m : ℂ))).mul_const ((ξ 0 : ℝ) : ℂ)
    have := (hs'.const_mul (2 * Real.pi * Complex.I)).neg
    exact this
  · exact Eventually.of_forall fun z =>
      (hGc.mul (Complex.continuous_exp.comp (hcont z))).aestronglyMeasurable
  · exact (hGc.mul ((Complex.continuous_exp.comp (hcont z₀)).mul
      (hcont' z₀))).aestronglyMeasurable

/-- **Analytic core.** If a continuous function has exponential decay at a rate beyond the mass
threshold, then the identity on the real rapidity line is impossible for a nonnegative bump. -/
theorem no_fast_decay (hm : 0 < m) {c K : ℝ} (hc : 2 * Real.pi * m < c)
    (hGc : Continuous G) (hK : 0 ≤ K) (hGb : ∀ ξ, ‖G ξ‖ ≤ K * Real.exp (-(c * ‖ξ‖)))
    (f : E4 → ℝ) (hfc : Continuous f) (hfk : HasCompactSupport f) (hf0 : ∀ x, 0 ≤ f x)
    (hfpos : 0 < f 0)
    (hid : ∀ θ : ℝ, 2 * (m : ℂ) * Complex.cosh θ * Rint m G θ =
      Phi m f 1 θ * Phi m f (-1) θ) : False := by
  -- rates
  set β := (m + c / (2 * Real.pi)) / 2 with hβdef
  have hpi := Real.pi_pos
  have hmc : m < c / (2 * Real.pi) := by
    rw [lt_div_iff₀ (by positivity)]; linarith
  have hmβ : m < β := by rw [hβdef]; linarith
  have hβc : 2 * Real.pi * β < c := by
    have : β < c / (2 * Real.pi) := by rw [hβdef]; linarith
    rw [lt_div_iff₀ (by positivity)] at this
    linarith
  -- a strip
  obtain ⟨a₀, ha₀, hcosh⟩ : ∃ a₀ : ℝ, 0 < a₀ ∧ m * Real.cosh a₀ ≤ β := by
    have hcont : Continuous fun a : ℝ => m * Real.cosh a := by fun_prop
    have ht := hcont.tendsto 0
    simp only [Real.cosh_zero, mul_one] at ht
    have hev := ht.eventually (gt_mem_nhds hmβ)
    obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff.mp hev
    refine ⟨ε / 2, half_pos hε, le_of_lt (hball ?_)⟩
    rw [Real.dist_eq, sub_zero, abs_of_pos (half_pos hε)]
    exact half_lt_self hε
  set U : Set ℂ := {z : ℂ | |z.re| < a₀} with hU
  have hUopen : IsOpen U := isOpen_lt Complex.continuous_re.abs continuous_const
  have hUconv : Convex ℝ U := by
    have : U = Complex.re ⁻¹' Ioo (-a₀) a₀ := by
      ext z; simp [hU, abs_lt]
    rw [this]
    exact (convex_Ioo _ _).linear_preimage Complex.reLm
  have hRd := Rint_differentiableOn m G hm hβc hcosh hGc hK hGb
  have hLd : DifferentiableOn ℂ (fun z => 2 * (m : ℂ) * Complex.cosh z * Rint m G z) U :=
    ((differentiable_const _).mul Complex.differentiable_cosh).differentiableOn.mul hRd
  have hσ1 : ‖(1 : ℂ)‖ = 1 := by simp
  have hσ2 : ‖(-1 : ℂ)‖ = 1 := by simp
  have hRrd : Differentiable ℂ (fun z => Phi m f 1 z * Phi m f (-1) z) :=
    (Phi_differentiable m f hm hfc hfk hσ1).mul (Phi_differentiable m f hm hfc hfk hσ2)
  have hLa := hLd.analyticOnNhd hUopen
  have hRa := hRrd.differentiableOn.analyticOnNhd (s := U) hUopen
  have h0U : (0 : ℂ) ∈ U := by simp [hU, ha₀]
  have hfreq : ∃ᶠ z in 𝓝[≠] (0 : ℂ),
      2 * (m : ℂ) * Complex.cosh z * Rint m G z = Phi m f 1 z * Phi m f (-1) z := by
    let g : ℕ → ℂ := fun n => (((1 : ℝ) / (n + 1) : ℝ) : ℂ)
    have hg : Tendsto g atTop (𝓝[≠] 0) := by
      rw [tendsto_nhdsWithin_iff]
      constructor
      · have := (Complex.continuous_ofReal.tendsto (0 : ℝ)).comp
          (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ))
        simpa [g, Function.comp_def] using this
      · refine Eventually.of_forall fun n => ?_
        simp only [mem_compl_iff, mem_singleton_iff, g]
        exact_mod_cast (by positivity : (1 : ℝ) / (n + 1) ≠ 0)
    exact hg.frequently (Frequently.of_forall fun n => hid _)
  have heq := hLa.eqOn_of_preconnected_of_frequently_eq hRa hUconv.isPreconnected h0U hfreq
  -- evaluation
  set zs : ℂ := Complex.I * (Real.pi / 2 : ℝ) with hzs
  have hzsU : zs ∈ U := by simp [hU, hzs, ha₀]
  have hval := heq hzsU
  have hc0 : Complex.cosh zs = 0 := by
    rw [hzs, mul_comm, Complex.cosh_mul_I, ← Complex.ofReal_cos, Real.cos_pi_div_two,
      Complex.ofReal_zero]
  simp only [hc0, mul_zero, zero_mul] at hval
  have hp1 : Phi m f 1 zs = ((∫ x : E4, f x * Real.exp (-((1 : ℝ) * (2 * Real.pi * m * x 1))) : ℝ) : ℂ) := by
    have h := Phi_at_top m f 1
    rw [Complex.ofReal_one] at h
    exact h
  have hp2 : Phi m f (-1) zs = ((∫ x : E4, f x * Real.exp (-((-1 : ℝ) * (2 * Real.pi * m * x 1))) : ℝ) : ℂ) := by
    have h := Phi_at_top m f (-1)
    rw [Complex.ofReal_neg, Complex.ofReal_one] at h
    exact h
  rw [hp1, hp2] at hval
  have hpos (σ : ℝ) : 0 < ∫ x : E4, f x * Real.exp (-(σ * (2 * Real.pi * m * x 1))) := by
    apply Continuous.integral_pos_of_hasCompactSupport_nonneg_ne_zero (x := 0)
    · exact hfc.mul (by fun_prop)
    · exact hfk.mul_right
    · intro x; exact mul_nonneg (hf0 x) (Real.exp_pos _).le
    · exact mul_ne_zero hfpos.ne' (Real.exp_pos _).ne'
  have hprod := mul_pos (hpos 1) (hpos (-1))
  have : ((∫ x : E4, f x * Real.exp (-((1 : ℝ) * (2 * Real.pi * m * x 1))) : ℝ) : ℂ) *
      ((∫ x : E4, f x * Real.exp (-((-1 : ℝ) * (2 * Real.pi * m * x 1))) : ℝ) : ℂ) ≠ 0 := by
    rw [← Complex.ofReal_mul]
    exact_mod_cast hprod.ne'
  exact this hval.symm

end Core

section Conn
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

/-- The connected sesquilinear form relative to a unit vector. -/
def connForm (Ω x y : E) : ℂ :=
  inner ℂ x y - inner ℂ x Ω * inner ℂ Ω y

theorem connForm_le {Ω : E} (hΩ : ‖Ω‖ = 1) (x y : E) :
    ‖connForm Ω x y‖ ≤ 2 * ‖x‖ * ‖y‖ := by
  have h1 : ‖inner ℂ x y‖ ≤ ‖x‖ * ‖y‖ := norm_inner_le_norm _ _
  have h2 : ‖inner ℂ x Ω‖ ≤ ‖x‖ := by simpa [hΩ] using norm_inner_le_norm (𝕜 := ℂ) x Ω
  have h3 : ‖inner ℂ Ω y‖ ≤ ‖y‖ := by simpa [hΩ] using norm_inner_le_norm (𝕜 := ℂ) Ω y
  calc ‖connForm Ω x y‖ ≤ ‖inner ℂ x y‖ + ‖inner ℂ x Ω * inner ℂ Ω y‖ := norm_sub_le _ _
    _ ≤ ‖x‖ * ‖y‖ + ‖x‖ * ‖y‖ := by
      rw [norm_mul]
      exact add_le_add h1 (mul_le_mul h2 h3 (norm_nonneg _) (norm_nonneg _))
    _ = _ := by ring

/-- Leading term extraction for the connected form. -/
theorem connForm_expand {Ω : E} (hΩ : inner ℂ Ω Ω = (1 : ℂ))
    (v₁ v₂ ξ₁ ξ₂ : E) (α₁ α₂ : ℂ)
    (h1 : inner ℂ v₁ Ω = (0 : ℂ)) :
    connForm Ω (Ω + α₁ • v₁ + ξ₁) (Ω + α₂ • v₂ + ξ₂) =
      (starRingEnd ℂ) α₁ * α₂ * (inner ℂ v₁ v₂) +
      (starRingEnd ℂ) α₁ * connForm Ω v₁ ξ₂ +
      α₂ * connForm Ω ξ₁ v₂ + connForm Ω ξ₁ ξ₂ := by
  simp only [connForm, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, hΩ, h1]
  ring


theorem star_weighted {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    {ι : Type*} (S : Finset ι) (c : ι → ℝ) (T : ι → E →L[ℂ] E) (x : E) :
    (star (∑ j ∈ S, ((c j : ℝ) : ℂ) • T j)) x = ∑ j ∈ S, c j • (star (T j)) x := by
  rw [star_sum, ContinuousLinearMap.sum_apply]
  apply Finset.sum_congr rfl
  intro j _
  rw [star_smul, ContinuousLinearMap.smul_apply]
  simp

theorem apply_weighted {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    {ι : Type*} (S : Finset ι) (c : ι → ℝ) (T : ι → E →L[ℂ] E) (x : E) :
    (∑ j ∈ S, ((c j : ℝ) : ℂ) • T j) x = ∑ j ∈ S, c j • (T j) x := by
  rw [ContinuousLinearMap.sum_apply]
  apply Finset.sum_congr rfl
  intro j _
  rw [ContinuousLinearMap.smul_apply]
  rfl

end Conn

section Abstract
variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

attribute [local instance] segalFockNontrivial

/-- First-order orbit bound on a finite-particle vector. -/
theorem orbit_sub_le (f : h) {w : BoseFockSpace h} (hw : w ∈ finiteParticle h) (τ : ℝ) :
    ‖((segalUnitaryGroup f).U τ).toClm w - w‖ ≤ ‖segalField f w‖ * |τ| := by
  have hd : ∀ x ∈ (univ : Set ℝ), HasDerivWithinAt
      (fun s : ℝ => ((segalUnitaryGroup f).U s).toClm w)
      (Complex.I • ((segalUnitaryGroup f).U x).toClm (segalField f w)) univ x :=
    fun x _ => (segalUnitaryGroup_hasDerivAt_core f hw x).hasDerivWithinAt
  have hb : ∀ x ∈ (univ : Set ℝ),
      ‖Complex.I • ((segalUnitaryGroup f).U x).toClm (segalField f w)‖ ≤ ‖segalField f w‖ := by
    intro x _
    rw [norm_smul, Complex.norm_I, one_mul, segalUnitaryGroup_norm]
  have h := convex_univ.norm_image_sub_le_of_norm_hasDerivWithin_le hd hb
    (mem_univ (0 : ℝ)) (mem_univ τ)
  simpa only [segalUnitaryGroup_zero, sub_zero, Real.norm_eq_abs] using h

/-- Second-order vacuum orbit bound. -/
theorem vacuum_orbit_second_order (f : h) (s : ℝ) :
    ‖((segalUnitaryGroup f).U s).toClm (vacuum h) - vacuum h -
        ((s : ℂ) * Complex.I) • segalField f (vacuum h)‖ ≤
      ‖segalField f (segalField f (vacuum h))‖ * s ^ 2 := by
  set v := segalField f (vacuum h) with hv
  have hvm : v ∈ finiteParticle h :=
    segalField_preserve_finiteParticles f (vacuum_mem_finiteParticle h)
  set L := ‖segalField f v‖ with hL
  let F : ℝ → BoseFockSpace h := fun τ =>
    ((segalUnitaryGroup f).U τ).toClm (vacuum h) - ((τ : ℂ) * Complex.I) • v
  have hd : ∀ x ∈ uIcc (0 : ℝ) s, HasDerivWithinAt F
      (Complex.I • ((segalUnitaryGroup f).U x).toClm v - Complex.I • v) (uIcc (0 : ℝ) s) x := by
    intro x _
    have h1 := segalUnitaryGroup_hasDerivAt_core f (vacuum_mem_finiteParticle h) x
    have h2 : HasDerivAt (fun τ : ℝ => ((τ : ℂ) * Complex.I) • v) (Complex.I • v) x := by
      have : HasDerivAt (fun τ : ℝ => (τ : ℝ) • (Complex.I • v)) ((1 : ℝ) • (Complex.I • v)) x :=
        (hasDerivAt_id x).smul_const _
      simp only [one_smul] at this
      refine this.congr_of_eventuallyEq (Filter.Eventually.of_forall fun τ => ?_)
      change ((τ : ℂ) * Complex.I) • v = τ • (Complex.I • v)
      rw [mul_smul]
      rfl
    exact (h1.sub h2).hasDerivWithinAt
  have hb : ∀ x ∈ uIcc (0 : ℝ) s,
      ‖Complex.I • ((segalUnitaryGroup f).U x).toClm v - Complex.I • v‖ ≤ L * |s| := by
    intro x hx
    rw [← smul_sub, norm_smul, Complex.norm_I, one_mul]
    refine (orbit_sub_le f hvm x).trans (mul_le_mul_of_nonneg_left ?_ (norm_nonneg _))
    rcases le_total 0 s with h0 | h0
    · rw [uIcc_of_le h0] at hx
      rw [abs_of_nonneg hx.1, abs_of_nonneg h0]; exact hx.2
    · rw [uIcc_of_ge h0] at hx
      rw [abs_of_nonpos hx.2, abs_of_nonpos h0]; linarith [hx.1]
  have hmv := (convex_uIcc (0 : ℝ) s).norm_image_sub_le_of_norm_hasDerivWithin_le hd hb
    left_mem_uIcc right_mem_uIcc
  have hF0 : F 0 = vacuum h := by simp [F, segalUnitaryGroup_zero]
  have he : ((segalUnitaryGroup f).U s).toClm (vacuum h) - vacuum h -
      ((s : ℂ) * Complex.I) • v = F s - F 0 := by
    rw [hF0]; simp only [F]; abel
  rw [he]
  refine hmv.trans (le_of_eq ?_)
  rw [sub_zero, Real.norm_eq_abs, mul_assoc, abs_mul_abs_self, sq]


/-- Taylor polynomial coefficients of the Segal orbit. -/
def taylorCoeff (f : h) (w : BoseFockSpace h) (n : ℕ) : BoseFockSpace h :=
  Complex.I ^ n • iteratedSegalField f w n

/-- **Arbitrary-order Taylor bound** for the Segal orbit of a finite-particle vector. -/
theorem taylor_bound (f : h) (N : ℕ) : ∀ w ∈ finiteParticle h, ∀ t : ℝ,
    ‖((segalUnitaryGroup f).U t).toClm w -
        ∑ n ∈ Finset.range (N + 1), (t ^ n / (n.factorial : ℝ)) • taylorCoeff f w n‖ ≤
      ‖iteratedSegalField f w (N + 1)‖ * |t| ^ (N + 1) := by
  induction N with
  | zero =>
    intro w hw t
    have h0 : ∑ n ∈ Finset.range (0 + 1), (t ^ n / (n.factorial : ℝ)) • taylorCoeff f w n = w := by
      simp [taylorCoeff, iteratedSegalField]
    rw [h0]
    simpa [iteratedSegalField] using orbit_sub_le f hw t
  | succ N ih =>
    intro w hw t
    set w' := segalField f w with hw'
    have hw'm : w' ∈ finiteParticle h := segalField_preserve_finiteParticles f hw
    set K := ‖iteratedSegalField f w' (N + 1)‖ with hK
    have hK0 : 0 ≤ K := norm_nonneg _
    have hshift : iteratedSegalField f w' (N + 1) = iteratedSegalField f w (N + 1 + 1) :=
      iteratedSegalField_shift f w (N + 1)
    let b := taylorCoeff f w
    let b' := taylorCoeff f w'
    have hbb (k : ℕ) : b (k + 1) = Complex.I • b' k := by
      simp only [b, b', taylorCoeff, hw']
      rw [iteratedSegalField_shift, pow_succ', mul_smul]
    let H : ℝ → BoseFockSpace h := fun τ =>
      ((segalUnitaryGroup f).U τ).toClm w -
        ∑ n ∈ Finset.range (N + 1 + 1), (τ ^ n / (n.factorial : ℝ)) • b n
    have hsplit (τ : ℝ) : ∑ n ∈ Finset.range (N + 1 + 1), (τ ^ n / (n.factorial : ℝ)) • b n =
        ∑ k ∈ Finset.range (N + 1), (τ ^ (k + 1) / ((k + 1).factorial : ℝ)) • b (k + 1) + b 0 := by
      rw [Finset.sum_range_succ']
      simp
    have hd : ∀ τ ∈ uIcc (0 : ℝ) t, HasDerivWithinAt H
        (Complex.I • (((segalUnitaryGroup f).U τ).toClm w' -
          ∑ k ∈ Finset.range (N + 1), (τ ^ k / (k.factorial : ℝ)) • b' k)) (uIcc (0 : ℝ) t) τ := by
      intro τ _
      have h1 := segalUnitaryGroup_hasDerivAt_core f hw τ
      have h2 : HasDerivAt (fun σ : ℝ => ∑ k ∈ Finset.range (N + 1),
          (σ ^ (k + 1) / ((k + 1).factorial : ℝ)) • b (k + 1))
          (∑ k ∈ Finset.range (N + 1), (τ ^ k / (k.factorial : ℝ)) • b (k + 1)) τ := by
        apply HasDerivAt.fun_sum
        intro k _
        have := ((hasDerivAt_pow (k + 1) τ).div_const (((k + 1).factorial : ℝ))).smul_const (b (k + 1))
        refine this.congr_deriv ?_
        congr 1
        rw [Nat.factorial_succ]
        push_cast
        have hk : (k.factorial : ℝ) ≠ 0 := by positivity
        have hk1 : ((k : ℝ) + 1) ≠ 0 := by positivity
        field_simp
      have h3 : HasDerivAt H (Complex.I • ((segalUnitaryGroup f).U τ).toClm (segalField f w) -
          (∑ k ∈ Finset.range (N + 1), (τ ^ k / (k.factorial : ℝ)) • b (k + 1))) τ := by
        have h4 := h1.sub (h2.add_const (b 0))
        refine h4.congr_of_eventuallyEq (Eventually.of_forall fun σ => ?_)
        change ((segalUnitaryGroup f).U σ).toClm w -
          ∑ n ∈ Finset.range (N + 1 + 1), (σ ^ n / (n.factorial : ℝ)) • b n = _
        rw [hsplit]
        rfl
      refine (h3.congr_deriv ?_).hasDerivWithinAt
      rw [smul_sub, Finset.smul_sum]
      congr 1
      apply Finset.sum_congr rfl
      intro k _
      rw [hbb, smul_comm]
    have hb : ∀ τ ∈ uIcc (0 : ℝ) t, ‖Complex.I • (((segalUnitaryGroup f).U τ).toClm w' -
          ∑ k ∈ Finset.range (N + 1), (τ ^ k / (k.factorial : ℝ)) • b' k)‖ ≤ K * |t| ^ (N + 1) := by
      intro τ hτ
      rw [norm_smul, Complex.norm_I, one_mul]
      refine (ih w' hw'm τ).trans (mul_le_mul_of_nonneg_left ?_ hK0)
      refine pow_le_pow_left₀ (abs_nonneg _) ?_ _
      rcases le_total 0 t with h0 | h0
      · rw [uIcc_of_le h0] at hτ
        rw [abs_of_nonneg hτ.1, abs_of_nonneg h0]; exact hτ.2
      · rw [uIcc_of_ge h0] at hτ
        rw [abs_of_nonpos hτ.2, abs_of_nonpos h0]; linarith [hτ.1]
    have hmv := (convex_uIcc (0 : ℝ) t).norm_image_sub_le_of_norm_hasDerivWithin_le hd hb
      left_mem_uIcc right_mem_uIcc
    have hH0 : H 0 = 0 := by
      change ((segalUnitaryGroup f).U 0).toClm w -
        ∑ n ∈ Finset.range (N + 1 + 1), ((0 : ℝ) ^ n / (n.factorial : ℝ)) • b n = 0
      rw [hsplit, segalUnitaryGroup_zero]
      simp [b, taylorCoeff, iteratedSegalField]
    rw [hH0, sub_zero, sub_zero, Real.norm_eq_abs] at hmv
    change ‖H t‖ ≤ _
    refine hmv.trans (le_of_eq ?_)
    rw [← hshift, pow_succ (|t|) (N + 1), mul_assoc]

/-- Differentiation weights from an invertible Vandermonde matrix. -/
theorem exists_weights (N : ℕ) : ∃ w : Fin (N + 1) → ℝ, ∀ n : Fin (N + 1),
    ∑ j : Fin (N + 1), w j * (((j : ℕ) : ℝ) + 1) ^ (n : ℕ) = if (n : ℕ) = 1 then 1 else 0 := by
  let a : Fin (N + 1) → ℝ := fun j => ((j : ℕ) : ℝ) + 1
  have hinj : Function.Injective a := by
    intro i j hij
    have : ((i : ℕ) : ℝ) = ((j : ℕ) : ℝ) := by simpa [a] using hij
    exact Fin.ext (by exact_mod_cast this)
  let V := (Matrix.vandermonde a).transpose
  have hdet : V.det ≠ 0 := by
    rw [Matrix.det_transpose]
    exact Matrix.det_vandermonde_ne_zero_iff.mpr hinj
  let e : Fin (N + 1) → ℝ := fun n => if (n : ℕ) = 1 then 1 else 0
  refine ⟨V⁻¹.mulVec e, fun n => ?_⟩
  have hu : IsUnit V.det := isUnit_iff_ne_zero.mpr hdet
  have hmul : V.mulVec (V⁻¹.mulVec e) = e := by
    rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv V hu, Matrix.one_mulVec]
  have := congrFun hmul n
  change ∑ j, V n j * (V⁻¹.mulVec e) j = e n at this
  rw [← show e n = (if (n : ℕ) = 1 then (1 : ℝ) else 0) from rfl, ← this]
  apply Finset.sum_congr rfl
  intro j _
  simp only [V, a, Matrix.transpose_apply, Matrix.vandermonde_apply]
  ring

/-- The weighted orbit isolates the first Taylor coefficient. -/
theorem weighted_orbit (f : h) {N : ℕ} (hN : 1 ≤ N) (w : Fin (N + 1) → ℝ)
    (hw : ∀ n : Fin (N + 1),
      ∑ j : Fin (N + 1), w j * (((j : ℕ) : ℝ) + 1) ^ (n : ℕ) = if (n : ℕ) = 1 then 1 else 0)
    (σ s : ℝ) (hσ : |σ| = 1) (hs : 0 ≤ s) :
    ‖(∑ j : Fin (N + 1), w j • ((segalUnitaryGroup f).U (σ * (((j : ℕ) : ℝ) + 1) * s)).toClm
        (vacuum h)) - (σ * s) • taylorCoeff f (vacuum h) 1‖ ≤
      (‖iteratedSegalField f (vacuum h) (N + 1)‖ *
        ∑ j : Fin (N + 1), |w j| * (((j : ℕ) : ℝ) + 1) ^ (N + 1)) * s ^ (N + 1) := by
  set Ω := vacuum h with hΩ
  have hΩm : Ω ∈ finiteParticle h := vacuum_mem_finiteParticle h
  let τ : Fin (N + 1) → ℝ := fun j => σ * (((j : ℕ) : ℝ) + 1) * s
  let T : Fin (N + 1) → BoseFockSpace h := fun j =>
    ∑ n ∈ Finset.range (N + 1), (τ j ^ n / (n.factorial : ℝ)) • taylorCoeff f Ω n
  have hsum : ∑ j : Fin (N + 1), w j • T j = (σ * s) • taylorCoeff f Ω 1 := by
    simp only [T, Finset.smul_sum]
    rw [Finset.sum_comm]
    rw [Finset.sum_range]
    have hn : ∀ n : Fin (N + 1), ∑ j : Fin (N + 1),
        w j • ((τ j ^ (n : ℕ) / ((n : ℕ).factorial : ℝ)) • taylorCoeff f Ω (n : ℕ)) =
        (((σ * s) ^ (n : ℕ) / ((n : ℕ).factorial : ℝ)) *
          (if (n : ℕ) = 1 then 1 else 0)) • taylorCoeff f Ω (n : ℕ) := by
      intro n
      rw [← hw n, Finset.mul_sum, Finset.sum_smul]
      apply Finset.sum_congr rfl
      intro j _
      rw [smul_smul]
      congr 1
      simp only [τ]
      rw [show σ * (((j : ℕ) : ℝ) + 1) * s = (σ * s) * (((j : ℕ) : ℝ) + 1) by ring, mul_pow]
      ring
    rw [Finset.sum_congr rfl fun n _ => hn n]
    have h1 : (1 : ℕ) < N + 1 := by omega
    rw [Finset.sum_eq_single (⟨1, h1⟩ : Fin (N + 1))]
    · simp
    · intro b _ hb
      have : ((b : ℕ)) ≠ 1 := fun h => hb (Fin.ext h)
      simp [this]
    · simp
  have heq : (∑ j : Fin (N + 1), w j • ((segalUnitaryGroup f).U (τ j)).toClm Ω) -
      (σ * s) • taylorCoeff f Ω 1 =
      ∑ j : Fin (N + 1), w j • (((segalUnitaryGroup f).U (τ j)).toClm Ω - T j) := by
    rw [← hsum, ← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro j _
    rw [smul_sub]
  change ‖(∑ j : Fin (N + 1), w j • ((segalUnitaryGroup f).U (τ j)).toClm Ω) -
    (σ * s) • taylorCoeff f Ω 1‖ ≤ _
  rw [heq]
  refine (norm_sum_le _ _).trans ?_
  rw [mul_assoc, Finset.sum_mul, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro j _
  rw [norm_smul, Real.norm_eq_abs]
  have hb := taylor_bound f N Ω hΩm (τ j)
  have hτ : |τ j| = (((j : ℕ) : ℝ) + 1) * s := by
    simp only [τ, abs_mul, hσ, one_mul, abs_of_nonneg hs]
    rw [abs_of_nonneg (by positivity)]
  rw [hτ, mul_pow] at hb
  calc |w j| * ‖((segalUnitaryGroup f).U (τ j)).toClm Ω - T j‖
      ≤ |w j| * (‖iteratedSegalField f Ω (N + 1)‖ * ((((j : ℕ) : ℝ) + 1) ^ (N + 1) * s ^ (N + 1))) :=
        mul_le_mul_of_nonneg_left hb (abs_nonneg _)
    _ = _ := by ring


/-- Packaged expansion of the weighted orbit vector. -/
theorem weighted_vector (f : h) {N : ℕ} (hN : 1 ≤ N) (w : Fin (N + 1) → ℝ)
    (hw : ∀ n : Fin (N + 1),
      ∑ j : Fin (N + 1), w j * (((j : ℕ) : ℝ) + 1) ^ (n : ℕ) = if (n : ℕ) = 1 then 1 else 0)
    (σ s : ℝ) (hσ : |σ| = 1) (hs : 0 ≤ s) :
    ∃ ξ : BoseFockSpace h,
      (∑ j : Fin (N + 1), w j • ((segalUnitaryGroup f).U (σ * (((j : ℕ) : ℝ) + 1) * s)).toClm
        (vacuum h)) = (((σ * s : ℝ) : ℂ) * Complex.I) • segalField f (vacuum h) + ξ ∧
      ‖ξ‖ ≤ (‖iteratedSegalField f (vacuum h) (N + 1)‖ *
        ∑ j : Fin (N + 1), |w j| * (((j : ℕ) : ℝ) + 1) ^ (N + 1)) * s ^ (N + 1) := by
  have hb : (σ * s) • taylorCoeff f (vacuum h) 1 =
      (((σ * s : ℝ) : ℂ) * Complex.I) • segalField f (vacuum h) := by
    simp only [taylorCoeff, iteratedSegalField, pow_one]
    have h1 : (((σ * s : ℝ) : ℂ) * Complex.I) • segalField f (vacuum h) =
        ((σ * s : ℝ) : ℂ) • (Complex.I • segalField f (vacuum h)) := mul_smul _ _ _
    rw [h1]
    rfl
  have hor := weighted_orbit f hN w hw σ s hσ hs
  refine ⟨_, ?_, hor⟩
  rw [hb]
  abel

end Abstract

section Concrete
open FreeScalarVacuumAlgebraNet FreeScalarUniformCovarianceTransfer
open FreeScalarFiniteTubeCovarianceReduction FreeScalarLorentzFrameClustering
open FreeScalarLocalityBoundaryMatching FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering FreeScalarTimeWidthClustering
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarTubeBoundaryGluing FreeScalarLocalityNeighborhood
open FreeScalarLocalAlgebras FockAntiunitary

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

attribute [local instance] segalFockNontrivial

variable (m : ℝ) (hm : 0 < m)

/-- The unitary local observable of a real test supported in `box`. -/
def localU (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) (s : ℝ) :
    regionAlgebra m hm box :=
  ⟨((segalUnitaryGroup (massShellRestriction m hm f)).U s).toClm,
    generator_mem m hm _ f hf s⟩

theorem localU_norm_le (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) (s : ℝ) :
    ‖((localU m hm f hf s : regionAlgebra m hm box) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
  intro Ψ
  rw [one_mul]
  exact le_of_eq (segalUnitaryGroup_norm _ s Ψ)

/-- The covariance of the unitary and its translate, as the connected form of orbit vectors. -/
theorem covariance_eq_connForm (f : SchwartzSpace4)
    (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) (g : PoincareCover) (s t : ℝ) :
    let Ψ := massShellRestriction m hm f
    let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
    vacuumCovariance m hm (localU m hm f hf s : regionAlgebra m hm box)
        (transform m hm g box (localU m hm f hf t) : regionAlgebra m hm _) =
      connForm Ω (((segalUnitaryGroup Ψ).U (-s)).toClm Ω)
        (poincare m hm g (((segalUnitaryGroup Ψ).U t).toClm Ω)) := by
  intro Ψ Ω
  rw [vacuumCovariance_eq_inner_star]
  have hstar : star ((localU m hm f hf s : regionAlgebra m hm box) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) = ((segalUnitaryGroup Ψ).U (-s)).toClm :=
    segalUnitaryGroup_star Ψ s
  have hB : ((transform m hm g box (localU m hm f hf t) : regionAlgebra m hm _) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω =
      poincare m hm g (((segalUnitaryGroup Ψ).U t).toClm Ω) := by
    change poincare m hm g (((segalUnitaryGroup Ψ).U t).toClm (poincare m hm g⁻¹ Ω)) = _
    have hΩ : poincare m hm g⁻¹ Ω = Ω := secondQuantization_vacuum _ _
    rw [hΩ]
  have hA : @inner ℂ (ScalarFockSpace m hm) _ Ω
      (((localU m hm f hf s : regionAlgebra m hm box) :
        ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) =
      inner ℂ (((segalUnitaryGroup Ψ).U (-s)).toClm Ω) Ω := by
    rw [← hstar, ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
  rw [hstar, hB, hA]
  rfl


/-- `s² ‖⟨v, P v⟩‖` is controlled by the covariance plus explicit Taylor remainders. -/
theorem leading_bound (f : SchwartzSpace4)
    (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) (g : PoincareCover) {s : ℝ} (hs : 0 < s) :
    let Ψ := massShellRestriction m hm f
    let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
    let v : ScalarFockSpace m hm := segalField Ψ Ω
    let L : ℝ := ‖(segalField Ψ v : ScalarFockSpace m hm)‖
    s ^ 2 * ‖@inner ℂ (ScalarFockSpace m hm) _ v (poincare m hm g v)‖ ≤
      ‖vacuumCovariance m hm (localU m hm f hf s : regionAlgebra m hm box)
        (transform m hm g box (localU m hm f hf s) : regionAlgebra m hm _)‖ +
        4 * ‖v‖ * L * s ^ 3 + 2 * L ^ 2 * s ^ 4 := by
  intro Ψ Ω v L
  have hΩ1 : ‖Ω‖ = 1 := vacuum_norm (OneParticleSpace m hm)
  have hΩi : @inner ℂ (ScalarFockSpace m hm) _ Ω Ω = (1 : ℂ) := vacuum_inner_self
  let P : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := poincare m hm g
  have hPΩ : P Ω = Ω := secondQuantization_vacuum _ _
  have hPn (w : ScalarFockSpace m hm) : ‖P w‖ = ‖w‖ :=
    (secondQuantization_isometry (OneParticleSpace m hm)
      (poincareOneParticle m hm g)).norm_map_of_map_zero (map_zero _) w
  -- Taylor vectors
  let ξ₁ : ScalarFockSpace m hm := ((segalUnitaryGroup Ψ).U (-s)).toClm Ω - Ω -
    (((-s : ℝ) : ℂ) * Complex.I) • v
  let ξ₂ : ScalarFockSpace m hm := ((segalUnitaryGroup Ψ).U s).toClm Ω - Ω -
    ((s : ℂ) * Complex.I) • v
  have hξ₁ : ‖ξ₁‖ ≤ L * s ^ 2 := by
    have := vacuum_orbit_second_order Ψ (-s)
    simpa only [neg_sq] using this
  have hξ₂ : ‖ξ₂‖ ≤ L * s ^ 2 := vacuum_orbit_second_order Ψ s
  have hL : 0 ≤ L := norm_nonneg _
  have e₁ : ((segalUnitaryGroup Ψ).U (-s)).toClm Ω = Ω + (((-s : ℝ) : ℂ) * Complex.I) • v + ξ₁ := by
    simp only [ξ₁]; abel
  have e₂ : P (((segalUnitaryGroup Ψ).U s).toClm Ω) =
      Ω + ((s : ℂ) * Complex.I) • P v + P ξ₂ := by
    have : ((segalUnitaryGroup Ψ).U s).toClm Ω = Ω + ((s : ℂ) * Complex.I) • v + ξ₂ := by
      simp only [ξ₂]; abel
    rw [this, map_add, map_add, map_smul, hPΩ]
  have hv0 : @inner ℂ (ScalarFockSpace m hm) _ v Ω = 0 := segalField_vacuum_inner_zero Ψ
  have hcov := covariance_eq_connForm m hm f hf g s s
  simp only at hcov
  rw [hcov]
  change _ ≤ ‖connForm Ω (((segalUnitaryGroup Ψ).U (-s)).toClm Ω)
    (P (((segalUnitaryGroup Ψ).U s).toClm Ω))‖ + _ + _
  rw [e₁, e₂, connForm_expand hΩi v (P v) ξ₁ (P ξ₂) _ _ hv0]
  set a₁ : ℂ := (starRingEnd ℂ) (((-s : ℝ) : ℂ) * Complex.I) with ha₁
  set a₂ : ℂ := (s : ℂ) * Complex.I with ha₂
  have ha₁n : ‖a₁‖ = s := by
    simp [ha₁, abs_of_pos hs]
  have ha₂n : ‖a₂‖ = s := by
    simp [ha₂, abs_of_pos hs]
  have hprod : a₁ * a₂ = -((s ^ 2 : ℝ) : ℂ) := by
    rw [ha₁, ha₂, map_mul, Complex.conj_I, Complex.conj_ofReal]
    push_cast
    linear_combination ((s : ℂ) ^ 2) * Complex.I_sq * (1 : ℂ)
  set X := @inner ℂ (ScalarFockSpace m hm) _ v (P v) with hX
  have c1 := connForm_le hΩ1 v (P ξ₂)
  have c2 := connForm_le hΩ1 ξ₁ (P v)
  have c3 := connForm_le hΩ1 ξ₁ (P ξ₂)
  rw [hPn] at c1 c2 c3
  set R := a₁ * connForm Ω v (P ξ₂) + a₂ * connForm Ω ξ₁ (P v) + connForm Ω ξ₁ (P ξ₂) with hR
  have hnorm : s ^ 2 * ‖X‖ ≤ ‖a₁ * a₂ * X + a₁ * connForm Ω v (P ξ₂) +
      a₂ * connForm Ω ξ₁ (P v) + connForm Ω ξ₁ (P ξ₂)‖ + ‖R‖ := by
    have h1 : a₁ * a₂ * X = (a₁ * a₂ * X + a₁ * connForm Ω v (P ξ₂) +
      a₂ * connForm Ω ξ₁ (P v) + connForm Ω ξ₁ (P ξ₂)) - R := by
      rw [hR]; ring
    have h2 : ‖a₁ * a₂ * X‖ = s ^ 2 * ‖X‖ := by
      rw [hprod, norm_mul, norm_neg, Complex.norm_real, Real.norm_eq_abs,
        abs_of_nonneg (by positivity)]
    have h3 := congrArg norm h1
    rw [← h2, h3]
    exact norm_sub_le _ _
  have hRle : ‖R‖ ≤ 4 * ‖v‖ * L * s ^ 3 + 2 * L ^ 2 * s ^ 4 := by
    have hR1 : ‖a₁ * connForm Ω v (P ξ₂)‖ ≤ s * (2 * ‖v‖ * (L * s ^ 2)) := by
      rw [norm_mul, ha₁n]
      refine mul_le_mul_of_nonneg_left (c1.trans ?_) hs.le
      exact mul_le_mul_of_nonneg_left hξ₂ (by positivity)
    have hR2 : ‖a₂ * connForm Ω ξ₁ (P v)‖ ≤ s * (2 * (L * s ^ 2) * ‖v‖) := by
      rw [norm_mul, ha₂n]
      refine mul_le_mul_of_nonneg_left (c2.trans ?_) hs.le
      exact mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_left hξ₁ (by norm_num)) (norm_nonneg _)
    have hR3 : ‖connForm Ω ξ₁ (P ξ₂)‖ ≤ 2 * (L * s ^ 2) * (L * s ^ 2) := by
      refine c3.trans ?_
      exact mul_le_mul (mul_le_mul_of_nonneg_left hξ₁ (by norm_num)) hξ₂
        (norm_nonneg _) (by positivity)
    calc ‖R‖ ≤ ‖a₁ * connForm Ω v (P ξ₂)‖ + ‖a₂ * connForm Ω ξ₁ (P v)‖ +
          ‖connForm Ω ξ₁ (P ξ₂)‖ := norm_add₃_le
      _ ≤ _ := add_le_add (add_le_add hR1 hR2) hR3
      _ = _ := by ring
  linarith


/-- verbatim from P1_P2.lean -/
def HasCollarClustering (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
    ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
      (a : hk.net.algebra (poincareActOnRegion g O))
      (b : hk.net.algebra (poincareActOnRegion g V)) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r →
        directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
          causalComplement (poincareActOnRegion g O)) →
      ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
        - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
        ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r)

theorem pointAction_inv_cancel (g : PoincareCover) (x : MinkowskiSpace) :
    pointAction g (pointAction g⁻¹ x) = x := by
  obtain ⟨a, A⟩ := g
  change lorentzAction (sl2c_to_lorentz A)
      (lorentzAction (sl2c_to_lorentz A⁻¹) x + -lorentzAction (sl2c_to_lorentz A⁻¹) a) + a = x
  simp only [lorentzAction, Matrix.mulVec_add, Matrix.mulVec_neg, Matrix.mulVec_mulVec,
    ← RestrictedLorentzGroup.mul_val, ← map_mul, mul_inv_cancel, map_one,
    RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  abel

theorem region_cancel (g : PoincareCover) (O : Set MinkowskiSpace) :
    poincareActOnRegion g (poincareActOnRegion g⁻¹ O) = O := by
  rw [region_eq_image, region_eq_image, image_image]
  have : (fun x => pointAction g (pointAction g⁻¹ x)) = id := funext (pointAction_inv_cancel g)
  simp [this]

theorem collar_direct {hk : HKTheory} {Δ : ℝ} (h : HasCollarClustering hk Δ) :
    ∃ C : ℝ, 0 < C ∧
        ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
          (a : hk.net.algebra O) (b : hk.net.algebra V) (r : ℝ), 0 < r →
          (∀ t : ℝ, |t| < r → directionTranslate (frameTime g) t V ⊆ causalComplement O) →
          ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
            - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
            ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by
  obtain ⟨_, C, hC, hb⟩ := h
  refine ⟨C, hC, fun g O V a b r hr hc => ?_⟩
  obtain ⟨O', rfl⟩ : ∃ O', O = poincareActOnRegion g O' :=
    ⟨poincareActOnRegion g⁻¹ O, (region_cancel g O).symm⟩
  obtain ⟨V', rfl⟩ : ∃ V', V = poincareActOnRegion g V' :=
    ⟨poincareActOnRegion g⁻¹ V, (region_cancel g V).symm⟩
  exact hb g O' V' a b r hr hc

theorem frameTime_one : frameTime (1 : PoincareCover) = Pi.single 0 1 := by
  change lorentzAction (sl2c_to_lorentz 1) _ = _
  rw [lorentzAction, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]

/-- Purely spatial translation. -/
def spatial (ξ : EuclideanSpace ℝ (Fin 3)) : MinkowskiSpace := ![0, ξ 0, ξ 1, ξ 2]

/-- Euclidean-distance collar between the unit box and its spatial translate. -/
theorem spatial_collar (ξ : EuclideanSpace ℝ (Fin 3)) (t : ℝ) (ht : |t| < ‖ξ‖ - 6) :
    directionTranslate (frameTime 1) t (poincareActOnRegion (translationElement (spatial ξ)) box) ⊆
      causalComplement box := by
  rw [frameTime_one, translationElement, translation_region]
  rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩ a ha
  have ha' := fun i => abs_lt.mp (ha i)
  have hw' := fun i => abs_lt.mp (hw i)
  let D : EuclideanSpace ℝ (Fin 3) :=
    WithLp.toLp 2 ![ξ 0 + (w 1 - a 1), ξ 1 + (w 2 - a 2), ξ 2 + (w 3 - a 3)]
  let δ : EuclideanSpace ℝ (Fin 3) :=
    WithLp.toLp 2 ![w 1 - a 1, w 2 - a 2, w 3 - a 3]
  have hD : ξ = D - δ := by
    ext i; fin_cases i <;> simp [D, δ]
  have hδ2 : ‖δ‖ ^ 2 = (w 1 - a 1) ^ 2 + (w 2 - a 2) ^ 2 + (w 3 - a 3) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp [δ, Fin.sum_univ_three]
  have hD2 : ‖D‖ ^ 2 = (ξ 0 + (w 1 - a 1)) ^ 2 + (ξ 1 + (w 2 - a 2)) ^ 2 +
      (ξ 2 + (w 3 - a 3)) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp [D, Fin.sum_univ_three]
  have hd1 : (w 1 - a 1) ^ 2 < 4 := by
    have := hw' 1; have := ha' 1; nlinarith
  have hd2 : (w 2 - a 2) ^ 2 < 4 := by
    have := hw' 2; have := ha' 2; nlinarith
  have hd3 : (w 3 - a 3) ^ 2 < 4 := by
    have := hw' 3; have := ha' 3; nlinarith
  have hδ : ‖δ‖ < 4 := by
    have : ‖δ‖ ^ 2 < 4 ^ 2 := by rw [hδ2]; linarith
    exact lt_of_pow_lt_pow_left₀ 2 (by norm_num) this
  have htri : ‖ξ‖ ≤ ‖D‖ + ‖δ‖ := by
    rw [hD]; exact norm_sub_le _ _
  have hDbig : |t| + 2 < ‖D‖ := by linarith
  have htime : |w 0 + (0 : ℝ) + t - a 0| ≤ |t| + 2 := by
    have h0 := hw' 0
    have h1 := ha' 0
    have ht1 := le_abs_self t
    have ht2 := neg_abs_le t
    rw [abs_le]
    constructor <;> linarith [h0.1, h0.2, h1.1, h1.2]
  have h1 : (w 0 + (0 : ℝ) + t - a 0) ^ 2 < ‖D‖ ^ 2 := by
    rw [← sq_abs]
    exact pow_lt_pow_left₀ (htime.trans_lt hDbig) (abs_nonneg _) (by norm_num)
  rw [gt_iff_lt, lorentz_square]
  have hs0 : (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 0 = 1 := Pi.single_eq_same _ _
  have hs1 : (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 1 = 0 :=
    Pi.single_eq_of_ne (by decide) _
  have hs2 : (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 2 = 0 :=
    Pi.single_eq_of_ne (by decide) _
  have hs3 : (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 3 = 0 :=
    Pi.single_eq_of_ne (by decide) _
  have e0 : ((w + spatial ξ + t • (Pi.single 0 1 : MinkowskiSpace)) - a) 0 =
      w 0 + (0 : ℝ) + t - a 0 := by
    change w 0 + spatial ξ 0 + t * (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 0 - a 0 = _
    rw [hs0, show spatial ξ 0 = 0 from rfl, mul_one]
  have e1 : ((w + spatial ξ + t • (Pi.single 0 1 : MinkowskiSpace)) - a) 1 =
      ξ 0 + (w 1 - a 1) := by
    change w 1 + spatial ξ 1 + t * (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 1 - a 1 = _
    rw [hs1, show spatial ξ 1 = ξ 0 from rfl]; ring
  have e2 : ((w + spatial ξ + t • (Pi.single 0 1 : MinkowskiSpace)) - a) 2 =
      ξ 1 + (w 2 - a 2) := by
    change w 2 + spatial ξ 2 + t * (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 2 - a 2 = _
    rw [hs2, show spatial ξ 2 = ξ 1 from rfl]; ring
  have e3 : ((w + spatial ξ + t • (Pi.single 0 1 : MinkowskiSpace)) - a) 3 =
      ξ 2 + (w 3 - a 3) := by
    change w 3 + spatial ξ 3 + t * (Pi.single (0 : Fin 4) (1 : ℝ) : MinkowskiSpace) 3 - a 3 = _
    rw [hs3, show spatial ξ 3 = ξ 2 from rfl]; ring
  rw [e0, e1, e2, e3]
  linarith

/-- The Fock leading coefficient is the one-particle inner product. -/
theorem fock_inner_eq (Ψ : OneParticleSpace m hm) (g : PoincareCover) :
    @inner ℂ (ScalarFockSpace m hm) _ (segalField Ψ (vacuum (OneParticleSpace m hm)))
        (poincare m hm g (segalField Ψ (vacuum (OneParticleSpace m hm)))) =
      inner ℂ Ψ (poincareOneParticle m hm g Ψ) := by
  have h : poincare m hm g (segalField Ψ (vacuum (OneParticleSpace m hm))) =
      segalField (poincareOneParticle m hm g Ψ) (vacuum (OneParticleSpace m hm)) := by
    have := secondQuantization_segalField (OneParticleSpace m hm) (poincareOneParticle m hm g) Ψ
      (vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [secondQuantization_vacuum] at this
    exact this
  rw [h]
  exact segalField_vacuum_inner_eq Ψ _

/-- **Stage B.** A collar gap at rate `Δ` forces the one-particle overlap with a spatial
translate to decay at rate `Δ / 3` in Euclidean distance. -/
theorem one_particle_decay {Δ : ℝ} (hgap : HasCollarClustering (theory m hm) Δ) (f : SchwartzSpace4)
    (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ ξ : EuclideanSpace ℝ (Fin 3),
      ‖@inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
        (poincareOneParticle m hm (spatial ξ, 1) (massShellRestriction m hm f))‖ ≤
      K * Real.exp (-(Δ / 3) * ‖ξ‖) := by
  have hΔ : 0 < Δ := hgap.1
  obtain ⟨C, hC, hb⟩ := collar_direct hgap
  set Ψ := massShellRestriction m hm f with hΨ
  set Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm) with hΩ
  set v : ScalarFockSpace m hm := segalField Ψ Ω with hv
  set L : ℝ := ‖(segalField Ψ v : ScalarFockSpace m hm)‖ with hL
  have hL0 : 0 ≤ L := norm_nonneg _
  have hv0 : 0 ≤ ‖v‖ := norm_nonneg _
  set K₀ := C + 4 * ‖v‖ * L + 2 * L ^ 2 with hK₀
  have hK₀0 : 0 ≤ K₀ := by positivity
  refine ⟨K₀ * Real.exp (2 * Δ) + ‖Ψ‖ ^ 2 * Real.exp (7 * (Δ / 3)), by positivity, fun ξ => ?_⟩
  by_cases hξ : 7 < ‖ξ‖
  · -- far regime
    set r := ‖ξ‖ - 6 with hr
    have hr1 : 1 < r := by rw [hr]; linarith
    have hr0 : 0 < r := by linarith
    set s := Real.exp (-(Δ / 3) * r) with hs
    have hs0 : 0 < s := Real.exp_pos _
    have hs1 : s ≤ 1 := Real.exp_le_one_iff.mpr (by nlinarith)
    set g : PoincareCover := translationElement (spatial ξ) with hg
    have hcol : ∀ t : ℝ, |t| < r →
        directionTranslate (frameTime 1) t (poincareActOnRegion g box) ⊆ causalComplement box :=
      fun t ht => spatial_collar ξ t ht
    have hbound := hb 1 box (poincareActOnRegion g box)
      (localU m hm f hf s) (transform m hm g box (localU m hm f hf s)) r hr0 hcol
    have hna : ‖(theory m hm).net.embed box (localU m hm f hf s)‖ ≤ 1 :=
      localU_norm_le m hm f hf s
    have hnb : ‖(theory m hm).net.embed (poincareActOnRegion g box)
        (transform m hm g box (localU m hm f hf s))‖ ≤ 1 := by
      refine (le_of_eq (norm_transform m hm g box (localU m hm f hf s))).trans
        (localU_norm_le m hm f hf s)
    have hcov : ‖vacuumCovariance m hm (localU m hm f hf s : regionAlgebra m hm box)
        (transform m hm g box (localU m hm f hf s) : regionAlgebra m hm _)‖ ≤ C * s ^ 3 := by
      refine hbound.trans ?_
      have he : Real.exp (-Δ * r) = s ^ 3 := by
        rw [hs, ← Real.exp_nat_mul]
        congr 1
        push_cast
        ring
      rw [he]
      have h1 : C * ‖(theory m hm).net.embed box (localU m hm f hf s)‖ *
          ‖(theory m hm).net.embed (poincareActOnRegion g box)
        (transform m hm g box (localU m hm f hf s))‖ ≤ C * 1 * 1 := by
        apply mul_le_mul _ hnb (norm_nonneg _) (by positivity)
        exact mul_le_mul_of_nonneg_left hna hC.le
      nlinarith [pow_pos hs0 3]
    have hlead := leading_bound m hm f hf g hs0
    simp only at hlead
    have hX : @inner ℂ (ScalarFockSpace m hm) _ v (poincare m hm g v) =
        inner ℂ Ψ (poincareOneParticle m hm g Ψ) := fock_inner_eq m hm Ψ g
    rw [hX] at hlead
    set X := @inner ℂ (OneParticleSpace m hm) _ Ψ (poincareOneParticle m hm g Ψ) with hXdef
    have hs2 : 0 < s ^ 2 := by positivity
    have hmain : s ^ 2 * ‖X‖ ≤ s ^ 2 * (K₀ * s) := by
      have h4 : L ^ 2 * s ^ 4 ≤ L ^ 2 * s ^ 3 := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        have := pow_le_pow_of_le_one hs0.le hs1 (by norm_num : 3 ≤ 4)
        exact this
      have : s ^ 2 * (K₀ * s) = C * s ^ 3 + 4 * ‖v‖ * L * s ^ 3 + 2 * L ^ 2 * s ^ 3 := by
        rw [hK₀]; ring
      rw [this]
      linarith
    have hX' : ‖X‖ ≤ K₀ * s := le_of_mul_le_mul_left hmain hs2
    have hexp : s = Real.exp (2 * Δ) * Real.exp (-(Δ / 3) * ‖ξ‖) := by
      rw [hs, ← Real.exp_add, hr]
      congr 1
      ring
    calc ‖X‖ ≤ K₀ * s := hX'
      _ = K₀ * Real.exp (2 * Δ) * Real.exp (-(Δ / 3) * ‖ξ‖) := by rw [hexp]; ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
        have : 0 ≤ ‖Ψ‖ ^ 2 * Real.exp (7 * (Δ / 3)) := by positivity
        linarith
  · -- near regime
    have hξ' : ‖ξ‖ ≤ 7 := not_lt.mp hξ
    have hT : ‖poincareOneParticle m hm (spatial ξ, 1) Ψ‖ = ‖Ψ‖ :=
      (poincareOneParticle m hm (spatial ξ, 1)).norm_map Ψ
    have hin : ‖@inner ℂ (OneParticleSpace m hm) _ Ψ (poincareOneParticle m hm (spatial ξ, 1) Ψ)‖ ≤
        ‖Ψ‖ ^ 2 := by
      refine (norm_inner_le_norm _ _).trans (le_of_eq ?_)
      rw [hT]; ring
    have he : 1 ≤ Real.exp (7 * (Δ / 3)) * Real.exp (-(Δ / 3) * ‖ξ‖) := by
      rw [← Real.exp_add]
      apply Real.one_le_exp
      nlinarith
    calc _ ≤ ‖Ψ‖ ^ 2 * 1 := by rw [mul_one]; exact hin
      _ ≤ ‖Ψ‖ ^ 2 * (Real.exp (7 * (Δ / 3)) * Real.exp (-(Δ / 3) * ‖ξ‖)) :=
        mul_le_mul_of_nonneg_left he (by positivity)
      _ = ‖Ψ‖ ^ 2 * Real.exp (7 * (Δ / 3)) * Real.exp (-(Δ / 3) * ‖ξ‖) := by ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
        have : 0 ≤ K₀ * Real.exp (2 * Δ) := by positivity
        linarith


/-! ## Stage C: the overlap is the spatial Fourier transform of the mass-shell density -/

/-- Mass-shell density of the test `f`. -/
def rho (f : SchwartzSpace4) (p : E3) : ℂ :=
  ((1 / (2 * onShellEnergy m hm p) * ‖massShellRestrictionFn m hm f p‖ ^ 2 : ℝ) : ℂ)

theorem rho_continuous (f : SchwartzSpace4) : Continuous (rho m hm f) := by
  unfold rho
  apply Complex.continuous_ofReal.comp
  have hω : Continuous (onShellEnergy m hm) := (onShellEnergy_contDiff m hm).continuous
  have hne : ∀ p, 2 * onShellEnergy m hm p ≠ 0 := fun p =>
    (mul_pos two_pos (onShellEnergy_pos m hm p)).ne'
  exact (continuous_const.div (continuous_const.mul hω) hne).mul
    ((massShellRestrictionFn_continuous m hm f).norm.pow 2)

theorem rho_integrable (f : SchwartzSpace4) : Integrable (rho m hm f) := by
  set g := massShellRestrictionSchwartz m hm f with hg
  have heq : ∀ p, massShellRestrictionFn m hm f p = g p := fun p =>
    (massShellRestrictionSchwartz_eq m hm f p).symm
  have hsq : Integrable (fun p => ‖g p‖ ^ 2) := by
    have := (g.memLp 2 volume).integrable_norm_pow (by norm_num)
    simpa using this
  refine (hsq.const_mul (1 / (2 * m))).mono' (rho_continuous m hm f).aestronglyMeasurable
    (ae_of_all _ fun p => ?_)
  rw [rho, Complex.norm_real, Real.norm_of_nonneg (by
    have := onShellEnergy_pos m hm p; positivity), heq]
  exact mul_le_mul_of_nonneg_right (massShellDensity_le m hm p) (by positivity)

theorem spatial_shell_inner (ξ p : E3) :
    inner ℝ (WithLp.toLp 2 (spatial ξ) : E4) (massShellEmbed m hm p) = inner ℝ p ξ := by
  change (∑ i : Fin 4, massShellEmbed m hm p i * spatial ξ i) = _
  rw [Fin.sum_univ_succ]
  change onShellEnergy m hm p * 0 + ∑ i : Fin 3, p i * ξ i = _
  rw [mul_zero, zero_add]
  change _ = ∑ i : Fin 3, ξ i * p i
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- The translated restriction's pointwise phase. -/
theorem restriction_translate (f : SchwartzSpace4) (ξ p : E3) :
    massShellRestrictionFn m hm (poincareActTestFn (spatial ξ, (1 : SL2C)) f) p =
      Complex.exp (((2 * Real.pi * inner ℝ p ξ : ℝ) : ℂ) * Complex.I) *
        massShellRestrictionFn m hm f p := by
  have hFourier (q : SchwartzSpace4) (x : E4) :
      FourierTransform.fourierInv (toComplexSchwartz q) x =
        FourierTransform.fourierInv (fun y => (q y : ℂ)) x :=
    congrFun (SchwartzMap.fourierInv_coe (toComplexSchwartz q)) x
  unfold massShellRestrictionFn
  rw [hFourier, PoincareFourierAction.fourierInv_translation, hFourier, spatial_shell_inner]

/-- **The overlap equals the inverse Fourier transform of the density.** -/
theorem overlap_eq_fourierInv (f : SchwartzSpace4) (ξ : E3) :
    @inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
        (poincareOneParticle m hm (spatial ξ, 1) (massShellRestriction m hm f)) =
      FourierTransform.fourierInv (rho m hm f) ξ := by
  have hres := poincareOneParticle_restriction m hm (spatial ξ, 1) f
  refine (congrArg (@inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)) hres).trans ?_
  let u : Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let w : Lp ℂ 2 (massShellMeasure m hm) :=
    massShellRestriction m hm (poincareActTestFn (spatial ξ, 1) f)
  have hinner : @inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
      (massShellRestriction m hm (poincareActTestFn (spatial ξ, 1) f)) =
      ∫ p, @inner ℂ ℂ _ (u p) (w p) ∂massShellMeasure m hm :=
    L2.inner_def u w
  rw [hinner]
  have hae : (fun p => @inner ℂ ℂ _ (u p) (w p)) =ᵐ[massShellMeasure m hm]
      fun p => Complex.exp (((2 * Real.pi * inner ℝ p ξ : ℝ) : ℂ) * Complex.I) *
        ((‖massShellRestrictionFn m hm f p‖ ^ 2 : ℝ) : ℂ) := by
    filter_upwards [(massShellRestrictionFn_memLp m hm f).coeFn_toLp,
      (massShellRestrictionFn_memLp m hm (poincareActTestFn (spatial ξ, 1) f)).coeFn_toLp]
      with p h1 h2
    change u p = _ at h1
    change w p = _ at h2
    rw [h1, h2, restriction_translate, RCLike.inner_apply]
    have hn : (starRingEnd ℂ) (massShellRestrictionFn m hm f p) * massShellRestrictionFn m hm f p =
        ((‖massShellRestrictionFn m hm f p‖ ^ 2 : ℝ) : ℂ) := by
      rw [Complex.conj_mul']; push_cast; rfl
    linear_combination (Complex.exp (((2 * Real.pi * inner ℝ p ξ : ℝ) : ℂ) * Complex.I)) * hn
  have hmeasd : Measurable (fun p : E3 => ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))) :=
    ENNReal.measurable_ofReal.comp (measurable_const.div
      (measurable_const.mul (onShellEnergy_contDiff m hm).continuous.measurable))
  have hwd := integral_withDensity_eq_integral_toReal_smul (μ := (volume : Measure E3)) hmeasd
    (ae_of_all _ fun p => ENNReal.ofReal_lt_top)
    (fun p => Complex.exp (((2 * Real.pi * inner ℝ p ξ : ℝ) : ℂ) * Complex.I) *
        ((‖massShellRestrictionFn m hm f p‖ ^ 2 : ℝ) : ℂ))
  rw [integral_congr_ae hae]
  refine hwd.trans ?_
  rw [Real.fourierInv_eq']
  congr 1
  funext p
  have hpos : 0 ≤ 1 / (2 * onShellEnergy m hm p) := by
    have := onShellEnergy_pos m hm p; positivity
  rw [ENNReal.toReal_ofReal hpos, rho, smul_eq_mul, real_inner_comm ξ p]
  simp only [Complex.real_smul]
  push_cast
  ring

/-! ## The refutation -/

/-- The nonnegative compact bump. -/
def bumpTest : SchwartzSpace4 := test (0 : E4)

theorem bumpTest_apply (x : E4) : bumpTest x = bump x := by
  simp [bumpTest, test_apply, phase]

/-- On the rapidity line, density times `2 m cosh θ` is the product of the continued integrals. -/
theorem rapidity_identity (f : SchwartzSpace4) (θ : ℝ) :
    let v : E3 := WithLp.toLp 2 ![m * Real.sinh θ, 0, 0]
    2 * (m : ℂ) * Complex.cosh θ * rho m hm f v =
      Phi m (fun x => f x) 1 θ * Phi m (fun x => f x) (-1) θ := by
  intro v
  have hnv : ‖v‖ ^ 2 = (m * Real.sinh θ) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp [v, Fin.sum_univ_three]
  have hω : onShellEnergy m hm v = m * Real.cosh θ := by
    rw [onShellEnergy, hnv]
    have : (m * Real.sinh θ) ^ 2 + m ^ 2 = (m * Real.cosh θ) ^ 2 := by
      have h := Real.cosh_sq θ
      nlinarith
    rw [this, Real.sqrt_sq (by have := Real.cosh_pos θ; positivity)]
  have hFourier (x : E4) :
      FourierTransform.fourierInv (toComplexSchwartz f) x =
        FourierTransform.fourierInv (fun y => (f y : ℂ)) x :=
    congrFun (SchwartzMap.fourierInv_coe (toComplexSchwartz f)) x
  have hin (x : E4) : inner ℝ x (massShellEmbed m hm v) =
      x 0 * (m * Real.cosh θ) + x 1 * (m * Real.sinh θ) := by
    change (∑ i : Fin 4, massShellEmbed m hm v i * x i) = _
    rw [Fin.sum_univ_succ]
    change onShellEnergy m hm v * x 0 + ∑ i : Fin 3, v i * x i.succ = _
    rw [hω, Fin.sum_univ_three]
    change m * Real.cosh θ * x 0 + (m * Real.sinh θ * x 1 + 0 * x 2 + 0 * x 3) = _
    ring
  have hΨ : massShellRestrictionFn m hm f v = Phi m (fun x => f x) 1 θ := by
    unfold massShellRestrictionFn
    rw [hFourier, Real.fourierInv_eq', Phi]
    congr 1
    funext x
    rw [hin, phiE, smul_eq_mul, mul_comm]
    congr 2
    push_cast
    ring
  have hΨc : (starRingEnd ℂ) (massShellRestrictionFn m hm f v) = Phi m (fun x => f x) (-1) θ := by
    unfold massShellRestrictionFn
    rw [hFourier, Real.fourierInv_eq', Phi, ← integral_conj]
    congr 1
    funext x
    rw [hin, phiE, smul_eq_mul, map_mul, ← Complex.exp_conj, Complex.conj_ofReal, mul_comm]
    congr 2
    rw [map_mul, Complex.conj_I, Complex.conj_ofReal]
    push_cast
    ring
  have hcosh : Complex.cosh θ = ((Real.cosh θ : ℝ) : ℂ) := (Complex.ofReal_cosh θ).symm
  rw [← hΨ, ← hΨc, rho, hω, hcosh]
  have hsq : ((‖massShellRestrictionFn m hm f v‖ ^ 2 : ℝ) : ℂ) =
      massShellRestrictionFn m hm f v * (starRingEnd ℂ) (massShellRestrictionFn m hm f v) := by
    rw [Complex.mul_conj']; push_cast; rfl
  have hval : ((1 / (2 * (m * Real.cosh θ)) * ‖massShellRestrictionFn m hm f v‖ ^ 2 : ℝ) : ℂ) =
      ((1 / (2 * (m * Real.cosh θ)) : ℝ) : ℂ) * ((‖massShellRestrictionFn m hm f v‖ ^ 2 : ℝ) : ℂ) :=
    Complex.ofReal_mul _ _
  have hone : 2 * (m : ℂ) * ((Real.cosh θ : ℝ) : ℂ) * ((1 / (2 * (m * Real.cosh θ)) : ℝ) : ℂ) = 1 := by
    have hreal : 2 * m * Real.cosh θ * (1 / (2 * (m * Real.cosh θ))) = 1 := by
      have := Real.cosh_pos θ
      field_simp
    exact_mod_cast hreal
  rw [hval, hsq, ← mul_assoc, hone, one_mul]

/-- **Rate discrimination on the actual net.** The collar gap is false at every rate above
`6 π m`. The argument: a too-fast decay would make the spatial Fourier transform of the mass-shell
density holomorphic past the branch point `|p|² = -m²`, where the density blows up like `1/ω`. -/
theorem not_hasCollarClustering_above {Δ : ℝ} (hΔ : 6 * Real.pi * m < Δ) :
    ¬ HasCollarClustering (theory m hm) Δ := by
  intro hgap
  have hsupp : Function.support bumpTest ⊆ WithLp.ofLp ⁻¹' box := test_support 0
  obtain ⟨K, hK, hdecay⟩ := one_particle_decay m hm hgap bumpTest hsupp
  set G : E3 → ℂ := FourierTransform.fourierInv (rho m hm bumpTest) with hG
  have hGcont : Continuous G := by
    have h1 : G = fun w => FourierTransform.fourier (rho m hm bumpTest) (-w) := by
      funext w
      exact Real.fourierInv_eq_fourier_neg _ _
    rw [h1]
    exact (VectorFourier.fourierIntegral_continuous Real.continuous_fourierChar
      (by exact continuous_inner) (rho_integrable m hm bumpTest)).comp continuous_neg
  have hc : 2 * Real.pi * m < Δ / 3 := by
    have := Real.pi_pos; linarith
  have hc0 : 0 < Δ / 3 := by have := Real.pi_pos; nlinarith
  have hGb : ∀ ξ, ‖G ξ‖ ≤ K * Real.exp (-((Δ / 3) * ‖ξ‖)) := by
    intro ξ
    have h := hdecay ξ
    rw [overlap_eq_fourierInv] at h
    simpa only [neg_mul] using h
  have hGint : Integrable G := by
    refine ((integrable_exp_neg_norm hc0).const_mul K).mono' hGcont.aestronglyMeasurable
      (ae_of_all _ hGb)
  have hinv : FourierTransform.fourier G = rho m hm bumpTest :=
    (rho_continuous m hm bumpTest).fourier_fourierInv_eq (rho_integrable m hm bumpTest) (by
      have hfun : FourierTransform.fourier (rho m hm bumpTest) = fun w => G (-w) := by
        funext w
        rw [hG, Real.fourierInv_eq_fourier_neg, neg_neg]
      rw [hfun]
      exact hGint.comp_neg)
  have hfc : Continuous fun x : E4 => (bumpTest x : ℝ) := bumpTest.continuous
  refine no_fast_decay m G hm hc hGcont hK hGb (fun x => bumpTest x) hfc (test_compact 0) ?_ ?_ ?_
  · intro x
    rw [bumpTest_apply]
    exact bump.nonneg
  · rw [bumpTest_apply, bump_zero]
    exact one_pos
  · intro θ
    have hrid := rapidity_identity m hm bumpTest θ
    simp only at hrid
    rw [← hrid]
    congr 1
    set v : E3 := WithLp.toLp 2 ![m * Real.sinh θ, 0, 0] with hv
    have hval : rho m hm bumpTest v = FourierTransform.fourier G v := by rw [hinv]
    rw [hval, Real.fourier_eq', Rint]
    congr 1
    funext ξ
    rw [smul_eq_mul, mul_comm, rE]
    congr 2
    have hin : inner ℝ ξ v = ξ 0 * (m * Real.sinh θ) := by
      change (∑ i : Fin 3, v i * ξ i) = _
      rw [Fin.sum_univ_three]
      change m * Real.sinh θ * ξ 0 + 0 * ξ 1 + 0 * ξ 2 = _
      ring
    rw [hin]
    push_cast
    ring

#print axioms one_particle_decay
#print axioms no_fast_decay
#print axioms overlap_eq_fourierInv
#print axioms rapidity_identity
#print axioms not_hasCollarClustering_above


/-! ## Sharp threshold: arbitrary-order weights give every rate below `Δ` -/

theorem connForm_expand0 {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    {Ω : E} (v₁ v₂ ξ₁ ξ₂ : E) (α₁ α₂ : ℂ)
    (h1 : inner ℂ v₁ Ω = (0 : ℂ)) :
    connForm Ω (α₁ • v₁ + ξ₁) (α₂ • v₂ + ξ₂) =
      (starRingEnd ℂ) α₁ * α₂ * (inner ℂ v₁ v₂) +
      (starRingEnd ℂ) α₁ * connForm Ω v₁ ξ₂ +
      α₂ * connForm Ω ξ₁ v₂ + connForm Ω ξ₁ ξ₂ := by
  simp only [connForm, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, h1]
  ring

/-- The weighted local observable. -/
def weightedU (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box)
    {N : ℕ} (w : Fin (N + 1) → ℝ) (s : ℝ) : regionAlgebra m hm box :=
  ∑ j : Fin (N + 1), ((w j : ℝ) : ℂ) • localU m hm f hf ((((j : ℕ) : ℝ) + 1) * s)

theorem weightedU_coe (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box)
    {N : ℕ} (w : Fin (N + 1) → ℝ) (s : ℝ) :
    ((weightedU m hm f hf w s : regionAlgebra m hm box) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) =
    ∑ j : Fin (N + 1), ((w j : ℝ) : ℂ) •
      ((segalUnitaryGroup (massShellRestriction m hm f)).U ((((j : ℕ) : ℝ) + 1) * s)).toClm := by
  have h := map_sum (StarSubalgebra.subtype (regionAlgebra m hm box))
    (fun j : Fin (N + 1) => ((w j : ℝ) : ℂ) • localU m hm f hf ((((j : ℕ) : ℝ) + 1) * s))
    Finset.univ
  exact h

theorem weightedU_norm_le (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box)
    {N : ℕ} (w : Fin (N + 1) → ℝ) (s : ℝ) :
    ‖((weightedU m hm f hf w s : regionAlgebra m hm box) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ≤ ∑ j : Fin (N + 1), |w j| := by
  rw [weightedU_coe]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ => ?_)
  rw [norm_smul, Complex.norm_real, Real.norm_eq_abs]
  refine mul_le_of_le_one_right (abs_nonneg _) ?_
  exact localU_norm_le m hm f hf _

/-- General vector form of the covariance with a transported observable. -/
theorem covariance_transform_eq (Y : regionAlgebra m hm box) (g : PoincareCover) :
    let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
    let A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := Y
    vacuumCovariance m hm A (transform m hm g box Y : regionAlgebra m hm _) =
      connForm Ω (star A Ω) (poincare m hm g (A Ω)) := by
  intro Ω A
  rw [vacuumCovariance_eq_inner_star]
  have hB : ((transform m hm g box Y : regionAlgebra m hm _) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω = poincare m hm g (A Ω) := by
    change poincare m hm g (A (poincare m hm g⁻¹ Ω)) = _
    have hΩ : poincare m hm g⁻¹ Ω = Ω := secondQuantization_vacuum _ _
    rw [hΩ]
  have hA : @inner ℂ (ScalarFockSpace m hm) _ Ω (A Ω) = inner ℂ (star A Ω) Ω := by
    rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
  rw [hB, hA]
  rfl

/-- Leading coefficient bound for the weighted observable. -/
theorem weighted_leading (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box)
    {N : ℕ} (hN : 1 ≤ N) (w : Fin (N + 1) → ℝ)
    (hw : ∀ n : Fin (N + 1),
      ∑ j : Fin (N + 1), w j * (((j : ℕ) : ℝ) + 1) ^ (n : ℕ) = if (n : ℕ) = 1 then 1 else 0)
    (g : PoincareCover) {s : ℝ} (hs : 0 < s) :
    let Ψ := massShellRestriction m hm f
    let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
    let v : ScalarFockSpace m hm := segalField Ψ Ω
    let K' : ℝ := ‖(iteratedSegalField Ψ Ω (N + 1) : ScalarFockSpace m hm)‖ *
        ∑ j : Fin (N + 1), |w j| * (((j : ℕ) : ℝ) + 1) ^ (N + 1)
    s ^ 2 * ‖@inner ℂ (ScalarFockSpace m hm) _ v (poincare m hm g v)‖ ≤
      ‖vacuumCovariance m hm (weightedU m hm f hf w s : regionAlgebra m hm box)
        (transform m hm g box (weightedU m hm f hf w s) : regionAlgebra m hm _)‖ +
        4 * ‖v‖ * K' * s ^ (N + 2) + 2 * K' ^ 2 * s ^ (2 * N + 2) := by
  intro Ψ Ω v K'
  have hΩ1 : ‖Ω‖ = 1 := vacuum_norm (OneParticleSpace m hm)
  let P : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := poincare m hm g
  have hPn (u : ScalarFockSpace m hm) : ‖P u‖ = ‖u‖ :=
    (secondQuantization_isometry (OneParticleSpace m hm)
      (poincareOneParticle m hm g)).norm_map_of_map_zero (map_zero _) u
  set A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm :=
    (weightedU m hm f hf w s).val with hAdef
  have hAcoe : A = ∑ j : Fin (N + 1), ((w j : ℝ) : ℂ) •
      ((segalUnitaryGroup Ψ).U ((((j : ℕ) : ℝ) + 1) * s)).toClm := weightedU_coe m hm f hf w s
  have hAsΩ : star A Ω = ∑ j : Fin (N + 1), w j •
      ((segalUnitaryGroup Ψ).U ((-1) * (((j : ℕ) : ℝ) + 1) * s)).toClm Ω := by
    rw [hAcoe]
    refine (star_weighted (E := BoseFockSpace (OneParticleSpace m hm)) Finset.univ w _ Ω).trans ?_
    apply Finset.sum_congr rfl
    intro j _
    have hstar := segalUnitaryGroup_star Ψ ((((j : ℕ) : ℝ) + 1) * s)
    have harg : (-1 : ℝ) * (((j : ℕ) : ℝ) + 1) * s = -((((j : ℕ) : ℝ) + 1) * s) := by ring
    rw [harg, ← hstar]
    rfl
  have hAΩ : A Ω = ∑ j : Fin (N + 1), w j •
      ((segalUnitaryGroup Ψ).U ((1 : ℝ) * (((j : ℕ) : ℝ) + 1) * s)).toClm Ω := by
    rw [hAcoe]
    refine (apply_weighted (E := BoseFockSpace (OneParticleSpace m hm)) Finset.univ w _ Ω).trans ?_
    apply Finset.sum_congr rfl
    intro j _
    rw [one_mul]
    rfl
  obtain ⟨ξ₁, he₁, hξ₁⟩ := weighted_vector Ψ hN w hw (-1) s (by norm_num) hs.le
  obtain ⟨ξ₂, he₂, hξ₂⟩ := weighted_vector Ψ hN w hw 1 s (by norm_num) hs.le
  have hK'0 : 0 ≤ K' := by
    apply mul_nonneg (norm_nonneg _)
    exact Finset.sum_nonneg fun j _ => by positivity
  have e₁ : star A Ω = (((-1 * s : ℝ) : ℂ) * Complex.I) • v + ξ₁ := hAsΩ.trans he₁
  have e₂ : P (A Ω) = (((1 * s : ℝ) : ℂ) * Complex.I) • P v + P ξ₂ := by
    have h2 : A Ω = (((1 * s : ℝ) : ℂ) * Complex.I) • v + ξ₂ := hAΩ.trans he₂
    rw [h2, map_add, map_smul]
  have hv0 : @inner ℂ (ScalarFockSpace m hm) _ v Ω = 0 := segalField_vacuum_inner_zero Ψ
  have hcov := covariance_transform_eq m hm (weightedU m hm f hf w s) g
  simp only at hcov
  rw [hcov]
  change _ ≤ ‖connForm Ω (star A Ω) (P (A Ω))‖ + _ + _
  rw [e₁, e₂, connForm_expand0 v (P v) ξ₁ (P ξ₂) _ _ hv0]
  set a₁ : ℂ := (starRingEnd ℂ) (((-1 * s : ℝ) : ℂ) * Complex.I) with ha₁
  set a₂ : ℂ := ((1 * s : ℝ) : ℂ) * Complex.I with ha₂
  have ha₁n : ‖a₁‖ = s := by
    simp [ha₁, abs_of_pos hs]
  have ha₂n : ‖a₂‖ = s := by
    simp [ha₂, abs_of_pos hs]
  have hprod : a₁ * a₂ = -((s ^ 2 : ℝ) : ℂ) := by
    rw [ha₁, ha₂, map_mul, Complex.conj_I, Complex.conj_ofReal]
    push_cast
    linear_combination ((s : ℂ) ^ 2) * Complex.I_sq * (1 : ℂ)
  set X := @inner ℂ (ScalarFockSpace m hm) _ v (P v) with hX
  have c1 := connForm_le hΩ1 v (P ξ₂)
  have c2 := connForm_le hΩ1 ξ₁ (P v)
  have c3 := connForm_le hΩ1 ξ₁ (P ξ₂)
  rw [hPn] at c1 c2 c3
  set R := a₁ * connForm Ω v (P ξ₂) + a₂ * connForm Ω ξ₁ (P v) + connForm Ω ξ₁ (P ξ₂) with hR
  have hnorm : s ^ 2 * ‖X‖ ≤ ‖a₁ * a₂ * X + a₁ * connForm Ω v (P ξ₂) +
      a₂ * connForm Ω ξ₁ (P v) + connForm Ω ξ₁ (P ξ₂)‖ + ‖R‖ := by
    have h1 : a₁ * a₂ * X = (a₁ * a₂ * X + a₁ * connForm Ω v (P ξ₂) +
      a₂ * connForm Ω ξ₁ (P v) + connForm Ω ξ₁ (P ξ₂)) - R := by
      rw [hR]; ring
    have h2 : ‖a₁ * a₂ * X‖ = s ^ 2 * ‖X‖ := by
      rw [hprod, norm_mul, norm_neg, Complex.norm_real, Real.norm_eq_abs,
        abs_of_nonneg (by positivity)]
    have h3 := congrArg norm h1
    rw [← h2, h3]
    exact norm_sub_le _ _
  have hRle : ‖R‖ ≤ 4 * ‖v‖ * K' * s ^ (N + 2) + 2 * K' ^ 2 * s ^ (2 * N + 2) := by
    have hR1 : ‖a₁ * connForm Ω v (P ξ₂)‖ ≤ s * (2 * ‖v‖ * (K' * s ^ (N + 1))) := by
      rw [norm_mul, ha₁n]
      refine mul_le_mul_of_nonneg_left (c1.trans ?_) hs.le
      exact mul_le_mul_of_nonneg_left hξ₂ (by positivity)
    have hR2 : ‖a₂ * connForm Ω ξ₁ (P v)‖ ≤ s * (2 * (K' * s ^ (N + 1)) * ‖v‖) := by
      rw [norm_mul, ha₂n]
      refine mul_le_mul_of_nonneg_left (c2.trans ?_) hs.le
      exact mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_left hξ₁ (by norm_num)) (norm_nonneg _)
    have hR3 : ‖connForm Ω ξ₁ (P ξ₂)‖ ≤ 2 * (K' * s ^ (N + 1)) * (K' * s ^ (N + 1)) := by
      refine c3.trans ?_
      exact mul_le_mul (mul_le_mul_of_nonneg_left hξ₁ (by norm_num)) hξ₂
        (norm_nonneg _) (by positivity)
    calc ‖R‖ ≤ ‖a₁ * connForm Ω v (P ξ₂)‖ + ‖a₂ * connForm Ω ξ₁ (P v)‖ +
          ‖connForm Ω ξ₁ (P ξ₂)‖ := norm_add₃_le
      _ ≤ _ := add_le_add (add_le_add hR1 hR2) hR3
      _ = _ := by ring
  linarith


/-- Order `N` decay: rate `Δ N / (N + 2)`. -/
theorem one_particle_decay_order {Δ : ℝ} (hgap : HasCollarClustering (theory m hm) Δ)
    (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) {N : ℕ} (hN : 1 ≤ N) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ ξ : EuclideanSpace ℝ (Fin 3),
      ‖@inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
        (poincareOneParticle m hm (spatial ξ, 1) (massShellRestriction m hm f))‖ ≤
      K * Real.exp (-((Δ * N / (N + 2)) * ‖ξ‖)) := by
  have hΔ : 0 < Δ := hgap.1
  obtain ⟨C, hC, hb⟩ := collar_direct hgap
  obtain ⟨w, hw⟩ := exists_weights N
  set Ψ := massShellRestriction m hm f with hΨ
  set Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm) with hΩ
  set v : ScalarFockSpace m hm := segalField Ψ Ω with hv
  set K' : ℝ := ‖(iteratedSegalField Ψ Ω (N + 1) : ScalarFockSpace m hm)‖ *
        ∑ j : Fin (N + 1), |w j| * (((j : ℕ) : ℝ) + 1) ^ (N + 1) with hK'
  have hK'0 : 0 ≤ K' := by
    apply mul_nonneg (norm_nonneg _)
    exact Finset.sum_nonneg fun j _ => by positivity
  set W : ℝ := ∑ j : Fin (N + 1), |w j| with hW
  have hW0 : 0 ≤ W := Finset.sum_nonneg fun j _ => abs_nonneg _
  have hv0 : 0 ≤ ‖v‖ := norm_nonneg _
  set K₀ := C * (W * W) + 4 * ‖v‖ * K' + 2 * K' ^ 2 with hK₀
  have hK₀0 : 0 ≤ K₀ := by positivity
  have hNr : (0 : ℝ) < (N : ℝ) + 2 := by positivity
  set c := Δ * N / (N + 2) with hc
  have hc0 : 0 ≤ c := by positivity
  refine ⟨K₀ * Real.exp (6 * c) + ‖Ψ‖ ^ 2 * Real.exp (7 * c), by positivity, fun ξ => ?_⟩
  by_cases hξ : 7 < ‖ξ‖
  · set r := ‖ξ‖ - 6 with hr
    have hr1 : 1 < r := by rw [hr]; linarith
    have hr0 : 0 < r := by linarith
    set s := Real.exp (-(Δ / (N + 2)) * r) with hs
    have hs0 : 0 < s := Real.exp_pos _
    have hs1 : s ≤ 1 := Real.exp_le_one_iff.mpr (by
      have : 0 < Δ / ((N : ℝ) + 2) := by positivity
      nlinarith)
    set g : PoincareCover := translationElement (spatial ξ) with hg
    have hcol : ∀ t : ℝ, |t| < r →
        directionTranslate (frameTime 1) t (poincareActOnRegion g box) ⊆ causalComplement box :=
      fun t ht => spatial_collar ξ t ht
    have hbound := hb 1 box (poincareActOnRegion g box)
      (weightedU m hm f hf w s) (transform m hm g box (weightedU m hm f hf w s)) r hr0 hcol
    have hna : ‖(theory m hm).net.embed box (weightedU m hm f hf w s)‖ ≤ W :=
      weightedU_norm_le m hm f hf w s
    have hnb : ‖(theory m hm).net.embed (poincareActOnRegion g box)
        (transform m hm g box (weightedU m hm f hf w s))‖ ≤ W :=
      (le_of_eq (norm_transform m hm g box (weightedU m hm f hf w s))).trans
        (weightedU_norm_le m hm f hf w s)
    have he : Real.exp (-Δ * r) = s ^ (N + 2) := by
      rw [hs, ← Real.exp_nat_mul]
      congr 1
      push_cast
      field_simp
    have hcov : ‖vacuumCovariance m hm (weightedU m hm f hf w s : regionAlgebra m hm box)
        (transform m hm g box (weightedU m hm f hf w s) : regionAlgebra m hm _)‖ ≤
        C * (W * W) * s ^ (N + 2) := by
      refine hbound.trans ?_
      rw [he]
      apply mul_le_mul_of_nonneg_right _ (by positivity)
      rw [mul_assoc]
      apply mul_le_mul_of_nonneg_left _ hC.le
      exact mul_le_mul hna hnb (norm_nonneg _) hW0
    have hlead := weighted_leading m hm f hf hN w hw g hs0
    simp only at hlead
    have hX : @inner ℂ (ScalarFockSpace m hm) _ v (poincare m hm g v) =
        inner ℂ Ψ (poincareOneParticle m hm g Ψ) := fock_inner_eq m hm Ψ g
    rw [hX] at hlead
    set X := @inner ℂ (OneParticleSpace m hm) _ Ψ (poincareOneParticle m hm g Ψ) with hXdef
    have hs2 : 0 < s ^ 2 := by positivity
    have hmain : s ^ 2 * ‖X‖ ≤ s ^ 2 * (K₀ * s ^ N) := by
      have hpow : s ^ (2 * N + 2) ≤ s ^ (N + 2) :=
        pow_le_pow_of_le_one hs0.le hs1 (by omega)
      have h4 : 2 * K' ^ 2 * s ^ (2 * N + 2) ≤ 2 * K' ^ 2 * s ^ (N + 2) :=
        mul_le_mul_of_nonneg_left hpow (by positivity)
      have : s ^ 2 * (K₀ * s ^ N) = C * (W * W) * s ^ (N + 2) + 4 * ‖v‖ * K' * s ^ (N + 2) +
          2 * K' ^ 2 * s ^ (N + 2) := by
        rw [hK₀, pow_add s N 2]; ring
      rw [this]
      linarith
    have hX' : ‖X‖ ≤ K₀ * s ^ N := le_of_mul_le_mul_left hmain hs2
    have hsN : s ^ N = Real.exp (6 * c) * Real.exp (-(c * ‖ξ‖)) := by
      rw [hs, ← Real.exp_nat_mul, ← Real.exp_add, hr, hc]
      congr 1
      field_simp
      ring
    calc ‖X‖ ≤ K₀ * s ^ N := hX'
      _ = K₀ * Real.exp (6 * c) * Real.exp (-(c * ‖ξ‖)) := by rw [hsN]; ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
        have : 0 ≤ ‖Ψ‖ ^ 2 * Real.exp (7 * c) := by positivity
        linarith
  · have hξ' : ‖ξ‖ ≤ 7 := not_lt.mp hξ
    have hT : ‖poincareOneParticle m hm (spatial ξ, 1) Ψ‖ = ‖Ψ‖ :=
      (poincareOneParticle m hm (spatial ξ, 1)).norm_map Ψ
    have hin : ‖@inner ℂ (OneParticleSpace m hm) _ Ψ (poincareOneParticle m hm (spatial ξ, 1) Ψ)‖ ≤
        ‖Ψ‖ ^ 2 := by
      refine (norm_inner_le_norm _ _).trans (le_of_eq ?_)
      rw [hT]; ring
    have he : 1 ≤ Real.exp (7 * c) * Real.exp (-(c * ‖ξ‖)) := by
      rw [← Real.exp_add]
      apply Real.one_le_exp
      nlinarith
    calc _ ≤ ‖Ψ‖ ^ 2 * 1 := by rw [mul_one]; exact hin
      _ ≤ ‖Ψ‖ ^ 2 * (Real.exp (7 * c) * Real.exp (-(c * ‖ξ‖))) :=
        mul_le_mul_of_nonneg_left he (by positivity)
      _ = ‖Ψ‖ ^ 2 * Real.exp (7 * c) * Real.exp (-(c * ‖ξ‖)) := by ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
        have : 0 ≤ K₀ * Real.exp (6 * c) := by positivity
        linarith

/-- The refutation from any one-particle decay rate above the mass. -/
theorem false_of_overlap_decay {c K : ℝ} (hc : 2 * Real.pi * m < c) (hK : 0 ≤ K)
    (hdecay : ∀ ξ : EuclideanSpace ℝ (Fin 3),
      ‖@inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm bumpTest)
        (poincareOneParticle m hm (spatial ξ, 1) (massShellRestriction m hm bumpTest))‖ ≤
      K * Real.exp (-(c * ‖ξ‖))) : False := by
  set G : E3 → ℂ := FourierTransform.fourierInv (rho m hm bumpTest) with hG
  have hGcont : Continuous G := by
    have h1 : G = fun w => FourierTransform.fourier (rho m hm bumpTest) (-w) := by
      funext w
      exact Real.fourierInv_eq_fourier_neg _ _
    rw [h1]
    exact (VectorFourier.fourierIntegral_continuous Real.continuous_fourierChar
      (by exact continuous_inner) (rho_integrable m hm bumpTest)).comp continuous_neg
  have hc0 : 0 < c := lt_trans (by have := Real.pi_pos; positivity) hc
  have hGb : ∀ ξ, ‖G ξ‖ ≤ K * Real.exp (-(c * ‖ξ‖)) := by
    intro ξ
    have h := hdecay ξ
    rw [overlap_eq_fourierInv] at h
    exact h
  have hGint : Integrable G :=
    ((integrable_exp_neg_norm hc0).const_mul K).mono' hGcont.aestronglyMeasurable (ae_of_all _ hGb)
  have hinv : FourierTransform.fourier G = rho m hm bumpTest :=
    (rho_continuous m hm bumpTest).fourier_fourierInv_eq (rho_integrable m hm bumpTest) (by
      have hfun : FourierTransform.fourier (rho m hm bumpTest) = fun w => G (-w) := by
        funext w
        rw [hG, Real.fourierInv_eq_fourier_neg, neg_neg]
      rw [hfun]
      exact hGint.comp_neg)
  have hfc : Continuous fun x : E4 => (bumpTest x : ℝ) := bumpTest.continuous
  refine no_fast_decay m G hm hc hGcont hK hGb (fun x => bumpTest x) hfc (test_compact 0) ?_ ?_ ?_
  · intro x
    rw [bumpTest_apply]
    exact bump.nonneg
  · rw [bumpTest_apply, bump_zero]
    exact one_pos
  · intro θ
    have hrid := rapidity_identity m hm bumpTest θ
    simp only at hrid
    rw [← hrid]
    congr 1
    set v : E3 := WithLp.toLp 2 ![m * Real.sinh θ, 0, 0] with hv
    have hval : rho m hm bumpTest v = FourierTransform.fourier G v := by rw [hinv]
    rw [hval, Real.fourier_eq', Rint]
    congr 1
    funext ξ
    rw [smul_eq_mul, mul_comm, rE]
    congr 2
    have hin : inner ℝ ξ v = ξ 0 * (m * Real.sinh θ) := by
      change (∑ i : Fin 3, v i * ξ i) = _
      rw [Fin.sum_univ_three]
      change m * Real.sinh θ * ξ 0 + 0 * ξ 1 + 0 * ξ 2 = _
      ring
    rw [hin]
    push_cast
    ring

/-- **Sharp rate discrimination.** The collar gap of the actual free net is FALSE at every rate
strictly above `2 π m`. -/
theorem not_hasCollarClustering_above_mass {Δ : ℝ} (hΔ : 2 * Real.pi * m < Δ) :
    ¬ HasCollarClustering (theory m hm) Δ := by
  intro hgap
  have hpi := Real.pi_pos
  have hgapPos : 0 < Δ - 2 * Real.pi * m := by linarith
  obtain ⟨N₀, hN₀⟩ := exists_nat_gt (4 * Real.pi * m / (Δ - 2 * Real.pi * m))
  set N := N₀ + 1 with hNdef
  have hN : 1 ≤ N := by omega
  have hNgt : 4 * Real.pi * m / (Δ - 2 * Real.pi * m) < (N : ℝ) := by
    rw [hNdef]; push_cast; linarith
  have hNr : (0 : ℝ) < (N : ℝ) + 2 := by positivity
  have hc : 2 * Real.pi * m < Δ * N / (N + 2) := by
    rw [lt_div_iff₀ hNr]
    rw [div_lt_iff₀ hgapPos] at hNgt
    nlinarith
  have hsupp : Function.support bumpTest ⊆ WithLp.ofLp ⁻¹' box := test_support 0
  obtain ⟨K, hK, hdecay⟩ := one_particle_decay_order m hm hgap bumpTest hsupp hN
  exact false_of_overlap_decay m hm hc hK hdecay

/-- `theory_hasCollarClustering` from P1_P2, re-proved here. -/
theorem lab_collar_of_frame_collar (g : PoincareCover) (O V : Set MinkowskiSpace) {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r →
      directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O)) :
    ∀ t : ℝ, |t| < r → poincareActOnRegion (timeElement t) V ⊆ causalComplement O := by
  intro t ht
  rw [timeElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  have hmem : pointAction g (x) ∈ poincareActOnRegion g O := by
    rw [region_eq_image]; exact mem_image_of_mem _ hx
  have hshift : pointAction g y + t • frameTime g ∈
      directionTranslate (frameTime g) t (poincareActOnRegion g V) := by
    refine ⟨pointAction g y, ?_, rfl⟩
    rw [region_eq_image]; exact mem_image_of_mem _ hy
  have h := hc t ht hshift _ hmem
  rw [← pointAction_add_time, pointAction_square] at h
  exact h

/-- **The exact gap set of the free net under the collar predicate.** -/
theorem hasCollarClustering_iff {Δ : ℝ} :
    HasCollarClustering (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m := by
  constructor
  · intro h
    exact ⟨h.1, not_lt.mp fun hlt => not_hasCollarClustering_above_mass m hm hlt h⟩
  · rintro ⟨hΔ, hle⟩
    refine ⟨hΔ, 1, one_pos, ?_⟩
    intro g O V a b r hr hc
    have hlab := lab_collar_of_frame_collar g O V hc
    obtain ⟨a₀, rfl⟩ := transform_surjective m hm g O a
    obtain ⟨b₀, rfl⟩ := transform_surjective m hm g V b
    have hbase := FreeScalarLocalityDecay.vacuum_covariance_le_norms m hm O V hr hlab a₀ b₀
    have hcov := localCovariance_transform m hm g O V a₀ b₀
    have hna := norm_transform m hm g O a₀
    have hnb := norm_transform m hm g V b₀
    have hgoal : ‖localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V)
        (transform m hm g O a₀) (transform m hm g V b₀)‖ ≤
        ‖((transform m hm g O a₀ : regionAlgebra m hm _) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖((transform m hm g V b₀ : regionAlgebra m hm _) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          Real.exp (-Δ * r) := by
      rw [hcov, hna, hnb]
      refine hbase.trans ?_
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      apply Real.exp_le_exp.mpr
      nlinarith
    rw [one_mul]
    exact hgoal

#print axioms not_hasCollarClustering_above_mass
#print axioms hasCollarClustering_iff


/-! ## Corollaries for the two stored predicates -/

theorem sq_ge_of_collar {q u : MinkowskiSpace} (hu : lorentzInner u u = -1) {r : ℝ} (hr : 0 < r)
    (h : ∀ t : ℝ, |t| < r → 0 < lorentzInner (q + t • u) (q + t • u)) :
    r ^ 2 ≤ lorentzInner q q := by
  by_contra hlt
  push Not at hlt
  have hsq (t : ℝ) (ht : |t| < r) :
      0 < lorentzInner q q + 2 * t * lorentzInner q u - t ^ 2 := by
    have := h t ht
    rw [square_add_direction, hu] at this
    linarith
  set Q := lorentzInner q q
  set P := lorentzInner q u
  have hQ0 : 0 < Q := by simpa using hsq 0 (by simpa using hr)
  set s := Real.sqrt ((Q + r ^ 2) / 2) with hs
  have hs2 : s ^ 2 = (Q + r ^ 2) / 2 := Real.sq_sqrt (by positivity)
  have hs0 : 0 ≤ s := Real.sqrt_nonneg _
  have hsr : s < r := by
    apply lt_of_pow_lt_pow_left₀ 2 hr.le
    rw [hs2]; linarith
  have habs : |s| < r := by rwa [abs_of_nonneg hs0]
  have habs' : |-s| < r := by rwa [abs_neg]
  by_cases hP : 0 ≤ P
  · have := hsq (-s) habs'
    nlinarith
  · push Not at hP
    have := hsq s habs
    nlinarith

theorem completed_pairs_of_collar {O V : Set MinkowskiSpace} {u : MinkowskiSpace}
    (hu : lorentzInner u u = -1) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O) :
    ∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V,
      lorentzInner (x - y) (x - y) ≥ r ^ 2 := by
  intro x hx y hy
  have hq : ∀ t : ℝ, |t| < r →
      0 < lorentzInner ((y - x) + t • u) ((y - x) + t • u) := by
    intro t ht
    have hO : O ⊆ causalComplement (directionTranslate u t V) := by
      intro w hw z hz
      rw [lorentzInner_sub_self_comm]
      exact hc t ht hz w hw
    have hO'' : x ∈ causalComplement (directionTranslate u t V) := by
      have h1 := causalCompletion_mono hO hx
      have h2 := causalComplement_causalCompletion (directionTranslate u t V)
      unfold causalCompletion at h1 h2
      rwa [h2] at h1
    have hV' : x - t • u ∈ causalComplement V := by
      intro v hv
      have hmem : v + t • u ∈ directionTranslate u t V := ⟨v, hv, rfl⟩
      have := hO'' _ hmem
      have heq : x - t • u - v = x - (v + t • u) := by abel
      rwa [heq]
    have := hy (x - t • u) hV'
    have heq : y - (x - t • u) = (y - x) + t • u := by abel
    rwa [heq] at this
  have := sq_ge_of_collar hu hr hq
  rw [lorentzInner_sub_self_comm] at this
  exact this

theorem hasCollarClustering_of_hasCausallyCompleteMassGap (hk : HKTheory) {Δ : ℝ}
    (h : hk.hasCausallyCompleteMassGap Δ) : HasCollarClustering hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨hΔ, C, hC, fun g O V a b r hr hc => ?_⟩
  have hu := frameTime_unit g
  have h0 := hc 0 (by simpa using hr)
  have hloc : poincareActOnRegion g V ⊆ causalComplement (poincareActOnRegion g O) := by
    intro y hy
    apply h0
    exact ⟨y, hy, by simp⟩
  exact hb _ _ a b hloc r hr (completed_pairs_of_collar hu hr hc)

/-- **Unconditional rate cap on the stored predicates.** No tube premise is used. -/
theorem hasCausallyCompleteMassGap_rate_cap {Δ : ℝ}
    (h : (theory m hm).hasCausallyCompleteMassGap Δ) : Δ ≤ 2 * Real.pi * m :=
  ((hasCollarClustering_iff m hm).mp (hasCollarClustering_of_hasCausallyCompleteMassGap _ h)).2

theorem hasMassGap_rate_cap {Δ : ℝ} (h : (theory m hm).hasMassGap Δ) : Δ ≤ 2 * Real.pi * m :=
  hasCausallyCompleteMassGap_rate_cap m hm ((theory m hm).hasCausallyCompleteMassGap_of_hasMassGap h)

#print axioms hasCausallyCompleteMassGap_rate_cap
#print axioms hasMassGap_rate_cap

end Concrete
end PhysProof.HKCollarClustering
