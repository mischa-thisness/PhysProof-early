import PhysProof.Analysis.ComplexAnalysis.AnalyticCollarDecay
import Mathlib.Analysis.Complex.Hadamard
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ComplexDeriv

/-!
# Geometric-mean collar decay, the complex-analysis core of Fredenhagen 1985

`F` analytic on the plane cut along `(-∞,-r] ∪ [r,∞)`, bounded by `C₊ e^{-μ Im z}` above the real
axis and by `C₋ e^{μ Im z}` below it. Then `‖F 0‖ ≤ e^{-μ r} √(C₊ C₋)`.

Fredenhagen uses the disc map `z = 2 y r / (1 + y²)` and Jensen. The substitution `y = i tan (s/2)`
turns that map into `z = i r tan s` on the strip `|Re s| < π/2`, sending the upper half plane to
`Re s > 0` and the lower half plane to `Re s < 0`. Hadamard's three-line theorem then does the job of
Jensen: it produces the geometric mean because the two sides of the strip are the two half planes.
The weight `exp (μ r / cos s)` cancels the spectral envelope, with the exact identity
`Re (1/cos s) - |Re (tan s)| = cos a / (cosh b + |sin a|)` for `s = a + i b`.
-/

noncomputable section
open Complex Set Filter
open scoped Topology

namespace PhysProof.FredenhagenCore
open RealAxisGluing

/-- The uniformizer from the strip `|Re s| < π/2` onto the doubly cut plane. -/
def tanMap (r : ℝ) (s : ℂ) : ℂ := (r : ℂ) * I * Complex.tan s

/-- The spectral weight, whose modulus cancels the envelope `e^{-μ |Im z|}`. -/
def secWeight (r μ : ℝ) (s : ℂ) : ℂ := Complex.exp (((μ * r : ℝ) : ℂ) * (Complex.cos s)⁻¹)

/-- The function to which the three-line theorem is applied. -/
def strip (F : ℂ → ℂ) (r μ : ℝ) (s : ℂ) : ℂ := F (tanMap r s) * secWeight r μ s

theorem cos_re' (s : ℂ) : (Complex.cos s).re = Real.cos s.re * Real.cosh s.im :=
  AnalyticCollarDecay.cos_re s

theorem cos_im' (s : ℂ) : (Complex.cos s).im = -(Real.sin s.re * Real.sinh s.im) := by
  rw [Complex.cos_eq]
  simp [mul_re, mul_im, Complex.sin_ofReal_re, Complex.cos_ofReal_re, Complex.sinh_ofReal_re]

theorem sin_re' (s : ℂ) : (Complex.sin s).re = Real.sin s.re * Real.cosh s.im := by
  rw [Complex.sin_eq]
  simp [mul_re, mul_im, Complex.sin_ofReal_re, Complex.cos_ofReal_re, Complex.sinh_ofReal_re]

theorem sin_im' (s : ℂ) : (Complex.sin s).im = Real.cos s.re * Real.sinh s.im := by
  rw [Complex.sin_eq]
  simp [mul_re, mul_im, Complex.sin_ofReal_re, Complex.cos_ofReal_re, Complex.sinh_ofReal_re]

/-- The common denominator. -/
def den (s : ℂ) : ℝ := Real.cos s.re ^ 2 + Real.sinh s.im ^ 2

theorem normSq_cos (s : ℂ) : Complex.normSq (Complex.cos s) = den s := by
  rw [Complex.normSq_apply, cos_re', cos_im', den]
  have h1 := Real.cosh_sq s.im
  have h2 := Real.sin_sq_add_cos_sq s.re
  have : Real.sin s.re ^ 2 = 1 - Real.cos s.re ^ 2 := by linarith
  nlinarith

theorem cos_pos_of_strip {s : ℂ} (hs : |s.re| < Real.pi / 2) : 0 < Real.cos s.re :=
  Real.cos_pos_of_mem_Ioo (abs_lt.mp hs)

theorem den_pos {s : ℂ} (hs : |s.re| < Real.pi / 2) : 0 < den s := by
  have := cos_pos_of_strip hs
  have h2 := sq_nonneg (Real.sinh s.im)
  unfold den
  positivity

theorem cos_ne_zero_of_strip {s : ℂ} (hs : |s.re| < Real.pi / 2) : Complex.cos s ≠ 0 := by
  intro h
  have := normSq_cos s
  rw [h, map_zero] at this
  exact (den_pos hs).ne this

theorem inv_cos_re (s : ℂ) :
    ((Complex.cos s)⁻¹).re = Real.cos s.re * Real.cosh s.im / den s := by
  rw [Complex.inv_re, normSq_cos, cos_re']

theorem tan_re (s : ℂ) (hs : |s.re| < Real.pi / 2) :
    (Complex.tan s).re = Real.sin s.re * Real.cos s.re / den s := by
  rw [Complex.tan_eq_sin_div_cos, div_eq_mul_inv, mul_re, Complex.inv_re, Complex.inv_im,
    normSq_cos, sin_re', sin_im', cos_re', cos_im']
  have hd := (den_pos hs).ne'
  have h1 := Real.cosh_sq s.im
  field_simp
  rw [h1]
  ring

theorem tan_im (s : ℂ) (hs : |s.re| < Real.pi / 2) :
    (Complex.tan s).im = Real.sinh s.im * Real.cosh s.im / den s := by
  rw [Complex.tan_eq_sin_div_cos, div_eq_mul_inv, mul_im, Complex.inv_re, Complex.inv_im,
    normSq_cos, sin_re', sin_im', cos_re', cos_im']
  have hd := (den_pos hs).ne'
  have h2 := Real.sin_sq_add_cos_sq s.re
  field_simp
  have : Real.sin s.re ^ 2 = 1 - Real.cos s.re ^ 2 := by linarith
  rw [this]
  ring

theorem tanMap_re (r : ℝ) (s : ℂ) (hs : |s.re| < Real.pi / 2) :
    (tanMap r s).re = -(r * (Real.sinh s.im * Real.cosh s.im / den s)) := by
  have := tan_im s hs
  simp [tanMap, mul_re, mul_im, this]

theorem tanMap_im (r : ℝ) (s : ℂ) (hs : |s.re| < Real.pi / 2) :
    (tanMap r s).im = r * (Real.sin s.re * Real.cos s.re / den s) := by
  have := tan_re s hs
  simp [tanMap, mul_re, mul_im, this]

theorem tanMap_zero (r : ℝ) : tanMap r 0 = 0 := by simp [tanMap]

theorem tanMap_mem {r : ℝ} (hr : 0 < r) {s : ℂ} (hs : |s.re| < Real.pi / 2) :
    tanMap r s ∈ collarDomain r := by
  have hc := cos_pos_of_strip hs
  have hd := den_pos hs
  by_cases ha : s.re = 0
  · right
    rw [tanMap_re r s hs, abs_neg, abs_mul, abs_of_pos hr]
    have hc1 : Real.cos s.re = 1 := by simp [ha]
    have hdv : den s = Real.cosh s.im ^ 2 := by
      have := Real.cosh_sq s.im
      rw [den, hc1]
      linarith
    have hch := Real.cosh_pos s.im
    have hq : Real.sinh s.im * Real.cosh s.im / den s = Real.tanh s.im := by
      rw [hdv, Real.tanh_eq_sinh_div_cosh]
      field_simp
    rw [hq]
    have ht : |Real.tanh s.im| < 1 := by
      rw [abs_lt]
      exact ⟨Real.neg_one_lt_tanh _, Real.tanh_lt_one _⟩
    nlinarith
  · left
    rw [tanMap_im r s hs]
    have hsin : Real.sin s.re ≠ 0 := by
      intro h
      rcases (Real.sin_eq_zero_iff_of_lt_of_lt (by linarith [(abs_lt.mp hs).1, Real.pi_pos])
        (by linarith [(abs_lt.mp hs).2, Real.pi_pos])).mp h with h0
      exact ha h0
    exact mul_ne_zero hr.ne' (div_ne_zero (mul_ne_zero hsin hc.ne') hd.ne')

/-- The key algebraic identity, in inequality form. -/
theorem weight_gain {s : ℂ} (hs : |s.re| < Real.pi / 2) :
    Real.cos s.re * Real.cosh s.im / den s -
        |Real.sin s.re * Real.cos s.re / den s| ≤ Real.cos s.re := by
  have hc := cos_pos_of_strip hs
  have hd := den_pos hs
  rw [abs_div, abs_mul, abs_of_pos hc, abs_of_pos hd, ← sub_div, div_le_iff₀ hd]
  have hch := Real.one_le_cosh s.im
  have hsn := Real.abs_sin_le_one s.re
  have hsq : |Real.sin s.re| ^ 2 = Real.sin s.re ^ 2 := sq_abs _
  have h1 := Real.cosh_sq s.im
  have h2 := Real.sin_sq_add_cos_sq s.re
  have hdv : den s = (Real.cosh s.im - |Real.sin s.re|) * (Real.cosh s.im + |Real.sin s.re|) := by
    rw [den]
    nlinarith
  have hsn0 := abs_nonneg (Real.sin s.re)
  rw [hdv]
  have hp : 0 ≤ Real.cosh s.im - |Real.sin s.re| := by linarith
  have : (Real.cosh s.im - |Real.sin s.re|) ≤
      (Real.cosh s.im - |Real.sin s.re|) * (Real.cosh s.im + |Real.sin s.re|) := by
    nlinarith
  nlinarith

theorem norm_secWeight (r μ : ℝ) (s : ℂ) :
    ‖secWeight r μ s‖ = Real.exp (μ * r * (Real.cos s.re * Real.cosh s.im / den s)) := by
  rw [secWeight, Complex.norm_exp]
  congr 1
  rw [mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero, inv_cos_re]

/-- On the half of the strip mapped to the closed upper half plane. -/
theorem norm_strip_le_upper {F : ℂ → ℂ} {r μ Cp : ℝ} (hr : 0 < r) (hμ : 0 ≤ μ)
    (hup : ∀ z ∈ collarDomain r, 0 ≤ z.im → ‖F z‖ ≤ Cp * Real.exp (-μ * z.im))
    {s : ℂ} (hs : |s.re| < Real.pi / 2) (h0 : 0 ≤ s.re) (hCp : 0 ≤ Cp) :
    ‖strip F r μ s‖ ≤ Cp * Real.exp (μ * r * Real.cos s.re) := by
  have hc := cos_pos_of_strip hs
  have hd := den_pos hs
  have hsn : 0 ≤ Real.sin s.re :=
    Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith [(abs_lt.mp hs).2, Real.pi_pos])
  have hq : 0 ≤ Real.sin s.re * Real.cos s.re / den s := by positivity
  have him := tanMap_im r s hs
  have hup' := hup _ (tanMap_mem hr hs) (by rw [him]; positivity)
  have hg := weight_gain hs
  rw [abs_of_nonneg hq] at hg
  rw [strip, norm_mul, norm_secWeight]
  calc _ ≤ (Cp * Real.exp (-μ * (tanMap r s).im)) *
        Real.exp (μ * r * (Real.cos s.re * Real.cosh s.im / den s)) :=
        mul_le_mul_of_nonneg_right hup' (Real.exp_pos _).le
    _ = Cp * Real.exp (μ * r * (Real.cos s.re * Real.cosh s.im / den s -
          Real.sin s.re * Real.cos s.re / den s)) := by
        rw [mul_assoc, ← Real.exp_add, him]
        congr 2
        ring
    _ ≤ _ := by
        apply mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr _) hCp
        exact mul_le_mul_of_nonneg_left hg (mul_nonneg hμ hr.le)

/-- On the half of the strip mapped to the open lower half plane. -/
theorem norm_strip_le_lower {F : ℂ → ℂ} {r μ Cm : ℝ} (hr : 0 < r) (hμ : 0 ≤ μ)
    (hlo : ∀ z ∈ collarDomain r, z.im < 0 → ‖F z‖ ≤ Cm * Real.exp (μ * z.im))
    {s : ℂ} (hs : |s.re| < Real.pi / 2) (h0 : s.re < 0) (hCm : 0 ≤ Cm) :
    ‖strip F r μ s‖ ≤ Cm * Real.exp (μ * r * Real.cos s.re) := by
  have hc := cos_pos_of_strip hs
  have hd := den_pos hs
  have hsn : Real.sin s.re < 0 :=
    Real.sin_neg_of_neg_of_neg_pi_lt h0 (by linarith [(abs_lt.mp hs).1, Real.pi_pos])
  have hq : Real.sin s.re * Real.cos s.re / den s < 0 :=
    div_neg_of_neg_of_pos (mul_neg_of_neg_of_pos hsn hc) hd
  have him := tanMap_im r s hs
  have hlo' := hlo _ (tanMap_mem hr hs) (by rw [him]; exact mul_neg_of_pos_of_neg hr hq)
  have hg := weight_gain hs
  rw [abs_of_neg hq] at hg
  rw [strip, norm_mul, norm_secWeight]
  calc _ ≤ (Cm * Real.exp (μ * (tanMap r s).im)) *
        Real.exp (μ * r * (Real.cos s.re * Real.cosh s.im / den s)) :=
        mul_le_mul_of_nonneg_right hlo' (Real.exp_pos _).le
    _ = Cm * Real.exp (μ * r * (Real.cos s.re * Real.cosh s.im / den s -
          -(Real.sin s.re * Real.cos s.re / den s))) := by
        rw [mul_assoc, ← Real.exp_add, him]
        congr 2
        ring
    _ ≤ _ := by
        apply mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr _) hCm
        exact mul_le_mul_of_nonneg_left hg (mul_nonneg hμ hr.le)

theorem differentiableAt_strip {F : ℂ → ℂ} {r μ : ℝ} (hr : 0 < r)
    (hF : AnalyticOnNhd ℂ F (collarDomain r)) {s : ℂ} (hs : |s.re| < Real.pi / 2) :
    DifferentiableAt ℂ (strip F r μ) s := by
  have hcos := cos_ne_zero_of_strip hs
  have ht : DifferentiableAt ℂ (tanMap r) s :=
    (differentiableAt_const _).mul (Complex.differentiableAt_tan.mpr hcos)
  have hFd : DifferentiableAt ℂ F (tanMap r s) := (hF _ (tanMap_mem hr hs)).differentiableAt
  have hw : DifferentiableAt ℂ (secWeight r μ) s := by
    unfold secWeight
    exact ((differentiableAt_const _).mul
      (Complex.differentiableAt_cos.inv hcos)).cexp
  exact (hFd.comp s ht).mul hw

theorem strip_zero (F : ℂ → ℂ) (r μ : ℝ) :
    strip F r μ 0 = F 0 * (Real.exp (μ * r) : ℂ) := by
  simp [strip, tanMap_zero, secWeight]

/-- The three-line theorem on a closed substrip inside the analytic domain. -/
theorem substrip_estimate {F : ℂ → ℂ} {r μ Cp Cm a : ℝ}
    (hr : 0 < r) (hμ : 0 ≤ μ) (hCp : 0 ≤ Cp) (hCm : 0 ≤ Cm)
    (hF : AnalyticOnNhd ℂ F (collarDomain r))
    (hup : ∀ z ∈ collarDomain r, 0 ≤ z.im → ‖F z‖ ≤ Cp * Real.exp (-μ * z.im))
    (hlo : ∀ z ∈ collarDomain r, z.im < 0 → ‖F z‖ ≤ Cm * Real.exp (μ * z.im))
    (ha : 0 < a) (haπ : a < Real.pi / 2) :
    ‖F 0‖ * Real.exp (μ * r) ≤
      Real.sqrt (Cp * Cm) * Real.exp (μ * r * Real.cos a) := by
  have inside {w : ℂ} (hw : w.re ∈ Icc (-a) a) : |w.re| < Real.pi / 2 :=
    lt_of_le_of_lt (abs_le.mpr hw) haπ
  have hcl : closure (Complex.HadamardThreeLines.verticalStrip (-a) a) ⊆
      Complex.HadamardThreeLines.verticalClosedStrip (-a) a :=
    closure_minimal (fun _ hw => ⟨hw.1.le, hw.2.le⟩) (isClosed_Icc.preimage Complex.continuous_re)
  have hd : DiffContOnCl ℂ (strip F r μ) (Complex.HadamardThreeLines.verticalStrip (-a) a) := by
    apply DifferentiableOn.diffContOnCl
    intro w hw
    exact (differentiableAt_strip hr hF (inside (hcl hw))).differentiableWithinAt
  let κ := μ * r * Real.cos a
  have hκ1 {w : ℂ} (hw : |w.re| < Real.pi / 2) :
      ‖strip F r μ w‖ ≤ max Cp Cm * Real.exp (μ * r) := by
    have hm : 0 ≤ max Cp Cm := le_max_of_le_left hCp
    have hmr := mul_nonneg hμ hr.le
    have hexp : Real.exp (μ * r * Real.cos w.re) ≤ Real.exp (μ * r) := by
      apply Real.exp_le_exp.mpr
      exact mul_le_of_le_one_right hmr (Real.cos_le_one _)
    by_cases h0 : 0 ≤ w.re
    · exact (norm_strip_le_upper hr hμ hup hw h0 hCp).trans
        (mul_le_mul (le_max_left _ _) hexp (Real.exp_pos _).le hm)
    · exact (norm_strip_le_lower hr hμ hlo hw (lt_of_not_ge h0) hCm).trans
        (mul_le_mul (le_max_right _ _) hexp (Real.exp_pos _).le hm)
  have hB : BddAbove ((norm ∘ strip F r μ) '' Complex.HadamardThreeLines.verticalClosedStrip (-a) a) := by
    refine ⟨max Cp Cm * Real.exp (μ * r), ?_⟩
    rintro _ ⟨w, hw, rfl⟩
    exact hκ1 (inside hw)
  have hleft : ∀ w ∈ Complex.re ⁻¹' {-a}, ‖strip F r μ w‖ ≤ Cm * Real.exp κ := by
    intro w hw
    have hw' : w.re = -a := hw
    have := norm_strip_le_lower hr hμ hlo (inside (by rw [hw']; exact ⟨le_rfl, by linarith⟩))
      (by rw [hw']; linarith) hCm
    simpa [hw', κ] using this
  have hright : ∀ w ∈ Complex.re ⁻¹' {a}, ‖strip F r μ w‖ ≤ Cp * Real.exp κ := by
    intro w hw
    have hw' : w.re = a := hw
    have := norm_strip_le_upper hr hμ hup (inside (by rw [hw']; exact ⟨by linarith, le_rfl⟩))
      (by rw [hw']; exact ha.le) hCp
    simpa [hw', κ] using this
  have hz : (0 : ℂ) ∈ Complex.HadamardThreeLines.verticalClosedStrip (-a) a := by
    change (0 : ℂ).re ∈ Icc (-a) a
    simp [ha.le]
  have h := Complex.HadamardThreeLines.norm_le_interp_of_mem_verticalClosedStrip'
    (by linarith : -a < a) hz hd hB hleft hright
  have he1 : ((0 : ℂ).re - -a) / (a - -a) = 1 / 2 := by
    simp only [Complex.zero_re, sub_neg_eq_add]
    field_simp
    ring
  rw [he1, show (1 : ℝ) - 1 / 2 = 1 / 2 by norm_num, ← Real.sqrt_eq_rpow, ← Real.sqrt_eq_rpow,
    strip_zero, norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)] at h
  refine h.trans_eq ?_
  rw [Real.sqrt_mul hCm, Real.sqrt_mul hCp, Real.sqrt_mul hCp]
  have hs : Real.sqrt (Real.exp κ) * Real.sqrt (Real.exp κ) = Real.exp κ :=
    Real.mul_self_sqrt (Real.exp_pos _).le
  calc _ = Real.sqrt Cp * Real.sqrt Cm * (Real.sqrt (Real.exp κ) * Real.sqrt (Real.exp κ)) := by ring
    _ = _ := by rw [hs]

/-- **Geometric-mean collar decay.** The two half planes may carry different constants. -/
theorem collar_decay_geom {F : ℂ → ℂ} {r μ Cp Cm : ℝ}
    (hr : 0 < r) (hμ : 0 ≤ μ) (hCp : 0 ≤ Cp) (hCm : 0 ≤ Cm)
    (hF : AnalyticOnNhd ℂ F (collarDomain r))
    (hup : ∀ z ∈ collarDomain r, 0 ≤ z.im → ‖F z‖ ≤ Cp * Real.exp (-μ * z.im))
    (hlo : ∀ z ∈ collarDomain r, z.im < 0 → ‖F z‖ ≤ Cm * Real.exp (μ * z.im)) :
    ‖F 0‖ ≤ Real.exp (-μ * r) * Real.sqrt (Cp * Cm) := by
  have hlim : ‖F 0‖ * Real.exp (μ * r) ≤ Real.sqrt (Cp * Cm) := by
    have he : ∀ᶠ a : ℝ in 𝓝[<] (Real.pi / 2),
        ‖F 0‖ * Real.exp (μ * r) ≤ Real.sqrt (Cp * Cm) * Real.exp (μ * r * Real.cos a) := by
      filter_upwards [Ioo_mem_nhdsLT (half_pos Real.pi_pos)] with a ha
      exact substrip_estimate hr hμ hCp hCm hF hup hlo ha.1 ha.2
    have hc : Tendsto (fun a : ℝ => Real.sqrt (Cp * Cm) * Real.exp (μ * r * Real.cos a))
        (𝓝[<] (Real.pi / 2)) (𝓝 (Real.sqrt (Cp * Cm))) := by
      have : ContinuousAt (fun a : ℝ => Real.sqrt (Cp * Cm) * Real.exp (μ * r * Real.cos a))
          (Real.pi / 2) := by fun_prop
      simpa using this.tendsto.mono_left nhdsWithin_le_nhds
    exact ge_of_tendsto hc he
  have h := mul_le_mul_of_nonneg_left hlim (Real.exp_pos (-μ * r)).le
  have he : Real.exp (-μ * r) * (‖F 0‖ * Real.exp (μ * r)) = ‖F 0‖ := by
    rw [mul_comm ‖F 0‖, ← mul_assoc, ← Real.exp_add, show -μ * r + μ * r = 0 by ring,
      Real.exp_zero, one_mul]
  rwa [he] at h

/-- Control: the theorem applies to the scalar witness of the repo and is attained there, so the
exponent cannot be improved and the premise can fire with `F 0 ≠ 0`. -/
theorem collar_decay_geom_attained {r μ : ℝ} (hr : 0 < r) (hμ : 0 ≤ μ) :
    AnalyticOnNhd ℂ (AnalyticCollarDecay.sharp r μ) (collarDomain r) ∧
      (∀ z ∈ collarDomain r, 0 ≤ z.im →
        ‖AnalyticCollarDecay.sharp r μ z‖ ≤ 1 * Real.exp (-μ * z.im)) ∧
      (∀ z ∈ collarDomain r, z.im < 0 →
        ‖AnalyticCollarDecay.sharp r μ z‖ ≤ 1 * Real.exp (μ * z.im)) ∧
      ‖AnalyticCollarDecay.sharp r μ 0‖ = Real.exp (-μ * r) * Real.sqrt (1 * 1) := by
  obtain ⟨h1, h2, _, h4⟩ := AnalyticCollarDecay.sharp_control hr hμ
  refine ⟨h1, ?_, ?_, ?_⟩
  · intro z _ hz
    have := h2 z
    rwa [abs_of_nonneg hz, ← one_mul (Real.exp _)] at this
  · intro z _ hz
    have := h2 z
    rw [abs_of_neg hz, show -μ * -z.im = μ * z.im by ring, ← one_mul (Real.exp _)] at this
    exact this
  · rw [h4]; simp

/-- Control: analyticity is load-bearing. The nonanalytic envelope of the repo meets both bounds on
the whole plane and violates the conclusion. -/
theorem collar_decay_geom_needs_analyticity :
    (∀ z : ℂ, 0 ≤ z.im →
      ‖AnalyticCollarDecay.nonanalyticProfile z‖ ≤ 1 * Real.exp (-1 * z.im)) ∧
    (∀ z : ℂ, z.im < 0 →
      ‖AnalyticCollarDecay.nonanalyticProfile z‖ ≤ 1 * Real.exp (1 * z.im)) ∧
    ¬ ‖AnalyticCollarDecay.nonanalyticProfile 0‖ ≤
      Real.exp (-1 * 1) * Real.sqrt (1 * 1) := by
  obtain ⟨_, he, hn, _⟩ := AnalyticCollarDecay.nonanalytic_control
  refine ⟨?_, ?_, ?_⟩
  · intro z hz
    rw [he, abs_of_nonneg hz]; simp
  · intro z hz
    rw [he, abs_of_neg hz]; simp
  · simpa using hn

#print axioms weight_gain
#print axioms substrip_estimate
#print axioms collar_decay_geom
#print axioms collar_decay_geom_attained
#print axioms collar_decay_geom_needs_analyticity

end PhysProof.FredenhagenCore
