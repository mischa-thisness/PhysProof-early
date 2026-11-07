import DensityDefs
import PhysProof.Physics.QFT.FreeField.FreeScalarKleinGordonRegularization

noncomputable section
open MeasureTheory

namespace PhysProof.DensityRoute
open FreeScalarKleinGordonRegularization

/-! LEAF T. The exact Gaussian transmutation law for the actual regularized coefficient. -/

/-- Fubini core: a real integrable weight against the real part of a phase-times-`A` integral. -/
theorem fubini_core {X P : Type*} [MeasurableSpace X] [MeasurableSpace P]
    {ν : Measure X} [SFinite ν] {μ : Measure P} [SFinite μ]
    {w : X → ℝ} (hw : Integrable w ν) {ph : X × P → ℂ} (hph : Measurable ph)
    (hnorm : ∀ z, ‖ph z‖ = 1) {A : P → ℂ} (hA : Integrable A μ) :
    ∫ x, w x * (∫ p, ph (x, p) * A p ∂μ).re ∂ν =
      (∫ p, (∫ x, (w x : ℂ) * ph (x, p) ∂ν) * A p ∂μ).re := by
  let F : X × P → ℂ := fun z => (w z.1 : ℂ) * (ph z * A z.2)
  have hw' : Integrable (fun x => (w x : ℂ)) ν := hw.ofReal
  have hprod : Integrable (fun z : X × P => (w z.1 : ℂ) * A z.2) (ν.prod μ) := hw'.mul_prod hA
  have hF : Integrable F (ν.prod μ) := by
    have h := hprod.bdd_mul (c := 1) hph.aestronglyMeasurable
      (Filter.Eventually.of_forall fun z => (hnorm z).le)
    refine h.congr (Filter.Eventually.of_forall fun z => ?_)
    simp only [F]
    ring
  have hF' : Integrable (Function.uncurry fun x p => F (x, p)) (ν.prod μ) := by
    have he : (Function.uncurry fun x p => F (x, p)) = F := by
      ext z
      rfl
    rw [he]
    exact hF
  have hswap := integral_integral_swap (f := fun x p => F (x, p)) hF'
  have h1 : ∀ x, ∫ p, F (x, p) ∂μ = (w x : ℂ) * ∫ p, ph (x, p) * A p ∂μ := fun x => by
    simp only [F]
    rw [integral_const_mul]
  have h2 : ∀ p, ∫ x, F (x, p) ∂ν = (∫ x, (w x : ℂ) * ph (x, p) ∂ν) * A p := fun p => by
    simp only [F]
    rw [← integral_mul_const]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    simp only
    ring
  have hint : Integrable (fun x => ∫ p, F (x, p) ∂μ) ν := hF.integral_prod_left
  simp_rw [h1] at hswap hint
  simp_rw [h2] at hswap
  rw [← hswap]
  have hre := Complex.reCLM.integral_comp_comm hint
  simp only [Complex.reCLM_apply, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul,
    sub_zero] at hre
  exact hre

/-- The space Gaussian transform of a plane wave. -/
theorem space_gaussian (l : ℝ) (hl : 0 < l) (c p : E3) (w₀ : ℝ) :
    ∫ x : E3, ((Real.exp (-l * ‖x - c‖ ^ 2) : ℝ) : ℂ) *
        Complex.exp (((2 * Real.pi * (w₀ + inner ℝ p x) : ℝ) : ℂ) * Complex.I) =
      Complex.exp (((2 * Real.pi * (w₀ + inner ℝ p c) : ℝ) : ℂ) * Complex.I) *
        (((Real.pi / l : ℝ) : ℂ) ^ (3 / 2 : ℂ) *
          Complex.exp ((-(Real.pi ^ 2 * ‖p‖ ^ 2 / l) : ℝ) : ℂ)) := by
  have hsub := integral_sub_right_eq_self (μ := (volume : Measure E3)) (fun y : E3 =>
    ((Real.exp (-l * ‖y‖ ^ 2) : ℝ) : ℂ) *
      Complex.exp (((2 * Real.pi * (w₀ + inner ℝ p (y + c)) : ℝ) : ℂ) * Complex.I)) c
  simp only [sub_add_cancel] at hsub
  rw [hsub]
  have hg := GaussianFourier.integral_cexp_neg_mul_sq_norm_add (V := E3) (b := (l : ℂ))
    (by simpa using hl) (2 * Real.pi * Complex.I) p
  have hfin : ((Module.finrank ℝ E3 : ℕ) : ℂ) / 2 = 3 / 2 := by
    simp
  rw [hfin] at hg
  have hdiv : ((Real.pi : ℂ) / (l : ℂ)) = ((Real.pi / l : ℝ) : ℂ) := by push_cast; rfl
  rw [hdiv] at hg
  have hexp : (2 * (Real.pi : ℂ) * Complex.I) ^ 2 * (‖p‖ : ℂ) ^ 2 / (4 * (l : ℂ)) =
      ((-(Real.pi ^ 2 * ‖p‖ ^ 2 / l) : ℝ) : ℂ) := by
    have hl' : (l : ℂ) ≠ 0 := by exact_mod_cast hl.ne'
    push_cast
    field_simp
    rw [Complex.I_sq]
    ring
  rw [hexp] at hg
  rw [← hg, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  simp only
  rw [Complex.ofReal_exp, ← Complex.exp_add, ← Complex.exp_add]
  congr 1
  rw [inner_add_right]
  push_cast
  ring

/-- The time Gaussian transform of a plane wave. -/
theorem time_gaussian (l : ℝ) (hl : 0 < l) (ω w₀ : ℝ) :
    ∫ τ : ℝ, ((Real.exp (-l * τ ^ 2) : ℝ) : ℂ) *
        Complex.exp (((2 * Real.pi * (ω * τ + w₀) : ℝ) : ℂ) * Complex.I) =
      Complex.exp (((2 * Real.pi * w₀ : ℝ) : ℂ) * Complex.I) *
        (((Real.pi / l : ℝ) : ℂ) ^ (1 / 2 : ℂ) *
          Complex.exp ((-(Real.pi ^ 2 * ω ^ 2 / l) : ℝ) : ℂ)) := by
  have hb : ((-(l : ℂ))).re < 0 := by simpa using hl
  have hg := integral_cexp_quadratic hb (2 * Real.pi * ω * Complex.I) 0
  have hdiv : ((Real.pi : ℂ) / (- -(l : ℂ))) = ((Real.pi / l : ℝ) : ℂ) := by push_cast; rw [neg_neg]
  rw [hdiv] at hg
  have hexp : (0 : ℂ) - (2 * Real.pi * ω * Complex.I) ^ 2 / (4 * -(l : ℂ)) =
      ((-(Real.pi ^ 2 * ω ^ 2 / l) : ℝ) : ℂ) := by
    have hl' : (l : ℂ) ≠ 0 := by exact_mod_cast hl.ne'
    push_cast
    field_simp
    rw [Complex.I_sq]
    ring
  rw [hexp] at hg
  rw [← hg, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun τ => ?_)
  simp only
  rw [Complex.ofReal_exp, ← Complex.exp_add, ← Complex.exp_add]
  congr 1
  push_cast
  ring

theorem regularizedCoefficient_transmutation (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    GaussianTransmutation (Real.pi ^ 2 * m ^ 2)
      (fun t x => regularizedCoefficient m hm v f (t, x)) := by
  sorry

#print axioms regularizedCoefficient_transmutation

end PhysProof.DensityRoute
