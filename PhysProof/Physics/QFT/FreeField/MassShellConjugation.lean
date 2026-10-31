import PhysProof.Physics.QFT.FreeField.PauliJordan
import PhysProof.Analysis.UnboundedOperator.AntiunitaryConjugation

/-!
# Actual conjugation on the massive one-particle space

Pointwise complex conjugation lifts to the completed L² space of the actual
positive mass-shell measure. It is an antiunitary involution, reverses the
positive-phase coordinate translations, and sends the Fourier restriction of
a real spacetime test to the restriction of its spacetime reflection.

This is a concrete one-particle construction. It does not assume or construct
a generic Wightman reconstruction, a Fock antiunitary, or a Borchers net.
The positive inverse-Fourier convention and its `2π` frequency are unchanged.
-/

noncomputable section

open MeasureTheory
open scoped ComplexConjugate

namespace PhysProof.MassShellConjugation

-- Use the underlying L² representative only within this file.
local instance (m : ℝ) (hm : 0 < m) :
    CoeFun (OneParticleSpace m hm) (fun _ => PauliJordan.Momentum → ℂ) :=
  Lp.instCoeFun

/-- The actual continuous conjugate-linear L² lift of scalar conjugation. -/
def conjugate (m : ℝ) (hm : 0 < m) :
    OneParticleSpace m hm →L⋆[ℂ] OneParticleSpace m hm :=
  (starL ℂ : ℂ ≃L⋆[ℂ] ℂ).toContinuousLinearMap.compLpL 2 (massShellMeasure m hm)

/-- The selected L² representatives agree with pointwise conjugation almost everywhere. -/
theorem conjugate_coeFn (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
    (conjugate m hm u : Lp ℂ 2 (massShellMeasure m hm)) =ᵐ[massShellMeasure m hm]
      fun p => conj ((u : Lp ℂ 2 (massShellMeasure m hm)) p) :=
  (starL ℂ : ℂ ≃L⋆[ℂ] ℂ).toContinuousLinearMap.coeFn_compLpL u

theorem conjugate_eq_star (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
    conjugate m hm u = star u := by
  apply Lp.ext
  filter_upwards [conjugate_coeFn m hm u, Lp.coeFn_star u] with p hp hs
  exact hp.trans hs.symm

/-- Conjugation swaps the actual integrated L² inner product. -/
theorem conjugate_inner (m : ℝ) (hm : 0 < m) (u v : OneParticleSpace m hm) :
    @inner ℂ (OneParticleSpace m hm) _ (conjugate m hm u) (conjugate m hm v) =
      @inner ℂ (OneParticleSpace m hm) _ v u := by
  let u' : Lp ℂ 2 (massShellMeasure m hm) := conjugate m hm u
  let v' : Lp ℂ 2 (massShellMeasure m hm) := conjugate m hm v
  let u0 : Lp ℂ 2 (massShellMeasure m hm) := u
  let v0 : Lp ℂ 2 (massShellMeasure m hm) := v
  change inner ℂ u' v' = inner ℂ v0 u0
  rw [L2.inner_def, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [conjugate_coeFn m hm u, conjugate_coeFn m hm v] with p hu hv
  simp [u', v', u0, v0, hu, hv, RCLike.inner_apply, mul_comm]

@[simp] theorem conjugate_conjugate (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
    conjugate m hm (conjugate m hm u) = u := by
  rw [conjugate_eq_star, conjugate_eq_star]
  exact star_star _

/-- A constructed antiunitary involution, with no symmetry premise. -/
def involution (m : ℝ) (hm : 0 < m) : AntiunitaryInvolution (OneParticleSpace m hm) where
  toFun := conjugate m hm
  antilinear := by intros; simp only [map_add, map_smulₛₗ]
  antiunitary := conjugate_inner m hm
  involution := conjugate_conjugate m hm

@[simp] theorem involution_apply (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
    (involution m hm).toFun u = conjugate m hm u := rfl

theorem conjugate_norm (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
    ‖conjugate m hm u‖ = ‖u‖ := (involution m hm).norm_map u

private theorem conjugate_phaseSymbol (ω : PauliJordan.Momentum → ℝ) (t : ℝ)
    (p : PauliJordan.Momentum) :
    conj (UnboundedOperator.phaseSymbol ω t p) =
      UnboundedOperator.phaseSymbol ω (-t) p := by
  simp only [UnboundedOperator.phaseSymbol, ← Complex.exp_conj, map_mul,
    Complex.conj_I, Complex.conj_ofReal]
  congr 1
  push_cast
  ring

/-- Actual measurable phase multiplication is reversed at every real time. -/
theorem conjugate_phaseL2 (m : ℝ) (hm : 0 < m) (ω : PauliJordan.Momentum → ℝ)
    (hω : Measurable ω) (t : ℝ) (u : OneParticleSpace m hm) :
    conjugate m hm (UnboundedOperator.phaseL2 ω hω t u) =
      UnboundedOperator.phaseL2 ω hω (-t) (conjugate m hm u) := by
  apply Lp.ext
  filter_upwards [conjugate_coeFn m hm (UnboundedOperator.phaseL2 ω hω t u),
    UnboundedOperator.phaseL2_coeFn ω hω t u,
    UnboundedOperator.phaseL2_coeFn ω hω (-t) (conjugate m hm u),
    conjugate_coeFn m hm u] with p h1 h2 h3 h4
  simp only [h1, h2, h3, h4, map_mul, conjugate_phaseSymbol]

/-- Positive `2π` times the actual mass-shell coordinate, on completed L². -/
def coordinateTranslation (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ) :
    OneParticleSpace m hm →L[ℂ] OneParticleSpace m hm :=
  UnboundedOperator.phaseL2 (massShellCoordinateFrequency m hm μ)
    (massShellCoordinateFrequency_measurable m hm μ) t

theorem coordinateTranslation_coeFn (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ)
    (u : OneParticleSpace m hm) :
    (coordinateTranslation m hm μ t u : Lp ℂ 2 (massShellMeasure m hm))
      =ᵐ[massShellMeasure m hm] fun p =>
        Complex.exp (Complex.I * ((t * (2 * Real.pi * massShellEmbed m hm p μ) : ℝ) : ℂ)) *
          (u : Lp ℂ 2 (massShellMeasure m hm)) p :=
  UnboundedOperator.phaseL2_coeFn _ _ t u

theorem coordinateTranslation_restriction (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ)
    (f : SchwartzSpace4) :
    coordinateTranslation m hm μ t (massShellRestriction m hm f) =
      massShellRestriction m hm
        (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) :=
  (massShellRestriction_coordinateTranslation_eq_phaseL2 m hm μ t f).symm

theorem conjugate_coordinateTranslation (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ)
    (u : OneParticleSpace m hm) :
    conjugate m hm (coordinateTranslation m hm μ t u) =
      coordinateTranslation m hm μ (-t) (conjugate m hm u) :=
  conjugate_phaseL2 m hm _ _ t u

/-- Fourier reflection of an actual real test agrees with L² conjugation. -/
theorem conjugate_restriction (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    conjugate m hm (massShellRestriction m hm f) =
      massShellRestriction m hm (PauliJordan.reflect f) := by
  apply Lp.ext
  filter_upwards [conjugate_coeFn m hm (massShellRestriction m hm f),
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp,
    (massShellRestrictionFn_memLp m hm (PauliJordan.reflect f)).coeFn_toLp] with p h1 h2 h3
  change (massShellRestriction m hm f : Lp ℂ 2 (massShellMeasure m hm)) p =
    massShellRestrictionFn m hm f p at h2
  change (massShellRestriction m hm (PauliJordan.reflect f) :
    Lp ℂ 2 (massShellMeasure m hm)) p =
    massShellRestrictionFn m hm (PauliJordan.reflect f) p at h3
  rw [h1, h2, h3]
  exact (PauliJordan.restriction_reflect m hm f p).symm

/-- Coordinate translation reversal is also tied to the original test action. -/
theorem conjugate_translated_restriction (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ)
    (f : SchwartzSpace4) :
    conjugate m hm (massShellRestriction m hm
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) =
    massShellRestriction m hm
      (poincareActTestFn ((Pi.single μ (-t) : MinkowskiSpace), (1 : SL2C))
        (PauliJordan.reflect f)) := by
  rw [← coordinateTranslation_restriction, conjugate_coordinateTranslation,
    conjugate_restriction, coordinateTranslation_restriction]

/-- A compact real bump is a genuinely nonzero mass-shell L² vector; conjugation
fixes it and negates its imaginary multiple. Open-positive measure supplies the
nonzero L² conclusion, rather than a value at a singleton alone. -/
theorem compact_imaginary_control (m : ℝ) (hm : 0 < m) :
    ∃ h : SchwartzMap PauliJordan.Momentum ℂ,
      HasCompactSupport (h : PauliJordan.Momentum → ℂ) ∧ h 0 = 1 ∧
      let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
      u ≠ 0 ∧ conjugate m hm u = u ∧
        Complex.I • u ≠ 0 ∧ conjugate m hm (Complex.I • u) = -(Complex.I • u) ∧
        conjugate m hm (Complex.I • u) ≠ Complex.I • u := by
  let b : ContDiffBump (0 : PauliJordan.Momentum) := ⟨1, 2, by norm_num, by norm_num⟩
  let h : SchwartzMap PauliJordan.Momentum ℂ :=
    SchwartzMap.postcompCLM Complex.ofRealCLM (b.hasCompactSupport.toSchwartzMap b.contDiff)
  have hh (p : PauliJordan.Momentum) : h p = (b p : ℂ) := rfl
  have h0 : h 0 = 1 := by
    rw [hh, b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])]
    norm_num
  let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
  have hu : (u : Lp ℂ 2 (massShellMeasure m hm)) =ᵐ[massShellMeasure m hm] h :=
    (h.memLp 2 (massShellMeasure m hm)).coeFn_toLp
  have hne : u ≠ 0 := by
    intro hz
    have hae : (h : PauliJordan.Momentum → ℂ) =ᵐ[massShellMeasure m hm] 0 := by
      have hu0 := hu
      rw [hz] at hu0
      exact hu0.symm.trans (Lp.coeFn_zero _ _ _)
    have hall := (Continuous.ae_eq_iff_eq (massShellMeasure m hm)
      h.continuous continuous_const).mp hae
    have hz0 := congrFun hall 0
    rw [h0] at hz0
    exact one_ne_zero hz0
  have hfix : conjugate m hm u = u := by
    apply Lp.ext
    filter_upwards [conjugate_coeFn m hm u, hu] with p hc hp
    rw [hc, hp, hh]
    exact Complex.conj_ofReal _
  have hI : Complex.I • u ≠ 0 := smul_ne_zero Complex.I_ne_zero hne
  have hneg : conjugate m hm (Complex.I • u) = -(Complex.I • u) := by
    rw [map_smulₛₗ, hfix]
    simp
  refine ⟨h, b.hasCompactSupport.comp_left (g := Complex.ofReal) (by simp), h0,
    hne, hfix, hI, hneg, ?_⟩
  intro heq
  have hz : (2 : ℂ) • (Complex.I • u) = 0 := by
    have hn := hneg.symm.trans heq
    have hs := congrArg (fun w => w + Complex.I • u) hn
    simpa [two_smul] using hs.symm
  exact hI ((smul_eq_zero.mp hz).resolve_left (by norm_num))

#check involution
#check conjugate_coordinateTranslation
#check conjugate_restriction
#check compact_imaginary_control

example (f : SchwartzSpace4) :
    conjugate 1 one_pos (massShellRestriction 1 one_pos f) =
      massShellRestriction 1 one_pos (PauliJordan.reflect f) :=
  conjugate_restriction 1 one_pos f

assert_pure_kernel conjugate
assert_pure_kernel conjugate_coeFn
assert_pure_kernel conjugate_inner
assert_pure_kernel conjugate_conjugate
assert_pure_kernel involution
assert_pure_kernel conjugate_norm
assert_pure_kernel conjugate_phaseL2
assert_pure_kernel coordinateTranslation_coeFn
assert_pure_kernel coordinateTranslation_restriction
assert_pure_kernel conjugate_coordinateTranslation
assert_pure_kernel conjugate_restriction
assert_pure_kernel conjugate_translated_restriction
assert_pure_kernel compact_imaginary_control

#print axioms involution
#print axioms conjugate_translated_restriction
#print axioms compact_imaginary_control

end PhysProof.MassShellConjugation
