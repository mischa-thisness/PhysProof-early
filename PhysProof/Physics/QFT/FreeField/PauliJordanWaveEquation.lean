import PhysProof.Physics.QFT.FreeField.PauliJordan
import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv

/-!
# Klein–Gordon equation for the concrete mass-shell distribution

The positive-frequency mass-shell functional and its Pauli–Jordan imaginary
part annihilate the actual real Schwartz Klein–Gordon operator. The proof
uses Fourier differentiation and the already constructed shell relation
`ω(p)² = ‖p‖² + m²`; it assumes no differential equation.

Mathlib's inverse Fourier transform has exponent `+2π i ⟪x, ξ⟫`, so the
operator here is `∂₀² - ∑ᵢ ∂ᵢ₊₁² + (2πm)²`. A first derivative contributes
`-2π i ξμ` and a second derivative contributes `-(2π)² ξμ²`.

This is an ingredient for a finite-propagation proof. A homogeneous equation
alone does not establish causal support: Cauchy data and the support/uniqueness
argument, including the Schwartz boundary and tail issues, remain necessary.
-/

noncomputable section

open MeasureTheory FourierTransform LineDeriv

namespace PhysProof.PauliJordan

/-- The actual coordinate derivative on the real Schwartz test space. -/
def coordinateDeriv (μ : Fin 4) : SchwartzSpace4 →L[ℝ] SchwartzSpace4 :=
  lineDerivOpCLM ℝ SchwartzSpace4 (EuclideanSpace.single μ (1 : ℝ))

/-- Evaluation of the bundled coordinate derivative is the ordinary Fréchet
derivative in the corresponding Euclidean coordinate direction. -/
@[simp] theorem coordinateDeriv_apply (μ : Fin 4) (f : SchwartzSpace4) (x : Position) :
    coordinateDeriv μ f x = fderiv ℝ f x (EuclideanSpace.single μ 1) := rfl

/-- Complexification commutes with the actual real directional derivative. -/
theorem toComplex_lineDeriv (v : Position) (f : SchwartzSpace4) :
    toComplexSchwartz (∂_{v} f) = ∂_{v} (toComplexSchwartz f) := by
  ext x
  change Complex.ofRealCLM (fderiv ℝ f x v) =
    fderiv ℝ (Complex.ofRealCLM ∘ (f : Position → ℝ)) x v
  rw [(Complex.ofRealCLM.hasFDerivAt.comp x (f.hasFDerivAt x)).fderiv]
  rfl

/-- Exact Fourier multiplier of a real test-function coordinate derivative. -/
theorem restriction_coordinateDeriv (m : ℝ) (hm : 0 < m) (μ : Fin 4)
    (f : SchwartzSpace4) (p : Momentum) :
    massShellRestrictionFn m hm (coordinateDeriv μ f) p =
      -(2 * (Real.pi : ℂ) * Complex.I) * (massShellEmbed m hm p μ : ℂ) *
        massShellRestrictionFn m hm f p := by
  have hg : (fun x : Position => inner ℝ x (EuclideanSpace.single μ (1 : ℝ))).HasTemperateGrowth :=
    ((innerSL ℝ).flip (EuclideanSpace.single μ (1 : ℝ))).hasTemperateGrowth
  unfold massShellRestrictionFn
  change fourierInv (toComplexSchwartz (∂_{EuclideanSpace.single μ (1 : ℝ)} f))
    (massShellEmbed m hm p) = _
  rw [toComplex_lineDeriv, SchwartzMap.fourierInv_lineDerivOp_eq]
  simp only [SchwartzMap.smul_apply, SchwartzMap.smulLeftCLM_apply_apply hg]
  have hinner : inner ℝ (massShellEmbed m hm p) (EuclideanSpace.single μ (1 : ℝ)) =
      massShellEmbed m hm p μ := by
    simpa only [one_mul, conj_trivial] using
      EuclideanSpace.inner_single_right μ (1 : ℝ) (massShellEmbed m hm p)
  rw [hinner]
  simp only [smul_eq_mul, mul_assoc]
  rfl

/-- Exact second-derivative multiplier, with its negative sign and `2π` scale. -/
theorem restriction_coordinateDeriv_twice (m : ℝ) (hm : 0 < m) (μ : Fin 4)
    (f : SchwartzSpace4) (p : Momentum) :
    massShellRestrictionFn m hm (coordinateDeriv μ (coordinateDeriv μ f)) p =
      (-((2 * Real.pi) ^ 2 * (massShellEmbed m hm p μ) ^ 2 : ℝ) : ℂ) *
        massShellRestrictionFn m hm f p := by
  rw [restriction_coordinateDeriv, restriction_coordinateDeriv]
  push_cast
  calc
    _ = (2 * (Real.pi : ℂ)) ^ 2 * (massShellEmbed m hm p μ : ℂ) ^ 2 *
        Complex.I ^ 2 * massShellRestrictionFn m hm f p := by ring
    _ = _ := by rw [Complex.I_sq]; ring

/-- The actual massive shell dispersion relation, written in the four
coordinates used by the Schwartz Fourier transform. -/
theorem massShell_coordinate_dispersion (m : ℝ) (hm : 0 < m) (p : Momentum) :
    (massShellEmbed m hm p 0) ^ 2 -
      ∑ i : Fin 3, (massShellEmbed m hm p i.succ) ^ 2 = m ^ 2 := by
  change (onShellEnergy m hm p) ^ 2 - ∑ i : Fin 3, (p i) ^ 2 = m ^ 2
  rw [onShellEnergy_sq]
  have hnorm : ‖p‖ ^ 2 = ∑ i : Fin 3, (p i) ^ 2 := by
    rw [PiLp.norm_sq_eq_of_L2]
    simp only [Real.norm_eq_abs, sq_abs]
  rw [hnorm]
  ring

/-- The Klein–Gordon operator on real Schwartz tests, in the existing Fourier
normalization. It is a continuous real-linear differential operator. -/
def kleinGordon (m : ℝ) : SchwartzSpace4 →L[ℝ] SchwartzSpace4 :=
  (coordinateDeriv 0).comp (coordinateDeriv 0) -
    (∑ i : Fin 3, (coordinateDeriv i.succ).comp (coordinateDeriv i.succ)) +
    (2 * Real.pi * m) ^ 2 • ContinuousLinearMap.id ℝ SchwartzSpace4

/-- The Klein–Gordon operator has zero restriction to the actual positive
mass shell. This is the analytic reason both mass-shell distributions solve
the homogeneous equation. -/
theorem restriction_kleinGordon (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestrictionFn m hm (kleinGordon m f) = 0 := by
  funext p
  change massShellRestrictionFn m hm (kleinGordon m f) p = 0
  simp only [kleinGordon, Fin.sum_univ_three, ContinuousLinearMap.add_apply,
    ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply,
    massShellRestrictionFn_add, massShellRestrictionFn_sub, massShellRestrictionFn_smul,
    Pi.add_apply, Pi.sub_apply, Pi.smul_apply, restriction_coordinateDeriv_twice, smul_eq_mul]
  have hdisp := massShell_coordinate_dispersion m hm p
  simp only [Fin.sum_univ_three] at hdisp
  have hdispC := congrArg (fun x : ℝ => (x : ℂ)) hdisp
  push_cast at hdispC ⊢
  linear_combination -(2 * (Real.pi : ℂ)) ^ 2 *
    massShellRestrictionFn m hm f p * hdispC

/-- The positive-frequency distribution satisfies the Klein–Gordon equation. -/
theorem positiveFrequency_kleinGordon (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    positiveFrequency m hm (kleinGordon m f) = 0 := by
  rw [positiveFrequency_apply, restriction_kleinGordon]
  simp

/-- The concrete Pauli–Jordan distribution satisfies the Klein–Gordon equation.
The twice-imaginary-part definition is preserved without an additional PDE assumption. -/
theorem distribution_kleinGordon (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    distribution m hm (kleinGordon m f) = 0 := by
  change 2 * (positiveFrequency m hm (kleinGordon m f)).im = 0
  rw [positiveFrequency_kleinGordon]
  norm_num

#check coordinateDeriv
#check kleinGordon
#check distribution_kleinGordon

example (f : SchwartzSpace4) : distribution 1 one_pos (kleinGordon 1 f) = 0 :=
  distribution_kleinGordon 1 one_pos f

example (p : Momentum) :
    (massShellEmbed 1 one_pos p 0) ^ 2 -
      ∑ i : Fin 3, (massShellEmbed 1 one_pos p i.succ) ^ 2 = 1 := by
  simpa using massShell_coordinate_dispersion 1 one_pos p

assert_pure_kernel coordinateDeriv
assert_pure_kernel coordinateDeriv_apply
assert_pure_kernel toComplex_lineDeriv
assert_pure_kernel restriction_coordinateDeriv
assert_pure_kernel restriction_coordinateDeriv_twice
assert_pure_kernel massShell_coordinate_dispersion
assert_pure_kernel kleinGordon
assert_pure_kernel restriction_kleinGordon
assert_pure_kernel positiveFrequency_kleinGordon
assert_pure_kernel distribution_kleinGordon

#print axioms restriction_coordinateDeriv
#print axioms restriction_kleinGordon
#print axioms distribution_kleinGordon

end PhysProof.PauliJordan
