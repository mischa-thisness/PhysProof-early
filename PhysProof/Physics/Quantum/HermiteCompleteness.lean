/- @dashboard
id: hermite_completeness
label: Hermite completeness
phase: 3
difficulty: hard
status: done
blocks:
blockedBy: harmonic_osc
desc: The Hermite functions phi_n of HarmonicOscillator.lean (the ladder-built oscillator eigenfunctions) form a Hilbert basis of L2(R, C) for Lebesgue measure. Proved: phi_n is in L2 (hermiteFunction_memLp_two), the L2 classes hermiteL2 n are orthonormal, x^k e^{-x^2/2} lies in span{phi_0..phi_k} (pow_mul_gaussian_mem_span), an L2 function orthogonal to every phi_n is 0 (eq_zero_of_forall_inner_hermite_eq_zero), hence hermiteBasis : HilbertBasis N C (L2(R)) with hermiteBasis n = hermiteL2 n, the expansion f = sum <phi_n, f> phi_n in L2 and Parseval. The analytic core (moments to Fourier transform by dominated convergence, Fourier uniqueness for L1 via characteristic functions) is proved here, not assumed.
relevance: The oscillator eigenfunctions span every square-integrable wave function on the line, so the number-operator eigenbasis is a genuine orthonormal basis of the single-mode Hilbert space. Each free-field momentum mode is such an oscillator, so this is the one-mode completeness statement behind Fock-space constructions.
diffRationale: Orthonormality was already in the tree. Completeness needs analysis: the polynomial span from the three-term recurrence, an exchange of a power series with an integral (dominated convergence with an exponential-moment bound from Young's inequality), and Fourier uniqueness for integrable functions, built from Mathlib's Measure.ext_of_charFun on positive and negative parts.
ref: Reed & Simon, Methods of Modern Mathematical Physics I, Sec. V.3 (the citation HarmonicOscillator.lean uses); Thangavelu, Lectures on Hermite and Laguerre expansions, Ch. 1
url: https://en.wikipedia.org/wiki/Hermite_polynomials#Hermite_functions
links:
  - Hermite functions (Wikipedia) | https://en.wikipedia.org/wiki/Hermite_polynomials#Hermite_functions | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | textbook
  - Thangavelu, Lectures on Hermite and Laguerre expansions | https://doi.org/10.2307/j.ctv10crg8w | textbook
  - Mathlib: HilbertBasis | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/l2Space.html | mathlib
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-11-15
---
# Hermite functions form a Hilbert basis of `L²(ℝ)`

`HarmonicOscillator.lean` defines the Hermite functions `hermiteFunction n`
recursively by the creation operator (`φ₀(x) = π^{-1/4} e^{-x²/2}`,
`φ_{n+1} = a†φ_n / √(n+1)`) and proves they are orthonormal as integrals
(`hermiteFunction_orthonormal`). Its module header also calls them an orthonormal
basis of `L²(ℝ)`; no theorem there proves completeness. This module proves it.

## What is proved

All statements concern `L²(ℝ, ℂ)` with Lebesgue measure, `Lp ℂ 2 (volume : Measure ℝ)`,
and the in-tree `hermiteFunction` (unit oscillator frequency, `ℏ = m = ω = 1`).

* `hermiteFunction_memLp_two` — each `φ_n` is square integrable. The proof uses the
  in-tree normalization `∫ conj(φ_n) φ_n = 1`: Lean's Bochner integral of a
  non-integrable function is `0`, so a value `1` forces integrability of `|φ_n|²`.
* `hermiteL2 n` — the class of `φ_n` in `L²`; `hermiteL2_coeFn` says it agrees with
  `φ_n` a.e.; `inner_hermiteL2` writes the `L²` inner product as the integral;
  `orthonormal_hermiteL2` — the family is orthonormal in `L²`.
* `pow_mul_gaussian_mem_span` — `x^k e^{-x²/2}` lies in the complex span of
  `φ₀, …, φ_k`, as functions `ℝ → ℂ` (exact pointwise identity, not a.e.). The proof
  uses `φ₁ = √2 x φ₀` (from `φ₀' = -x φ₀`, re-derived here because the in-tree lemma
  is private) and the public three-term recurrence `hermiteFunction_three_term_succ`.
* `HermiteCompleteness.ae_eq_zero_of_fourier` — Fourier uniqueness on `L¹(ℝ)`: an
  integrable `g : ℝ → ℂ` with `∫ e^{itx} g(x) dx = 0` for every real `t` is `0` a.e.
  Proved from Mathlib's `Measure.ext_of_charFun` applied to the finite measures with
  densities `max(u, 0)` and `max(-u, 0)` for `u = Re g` and `u = Im g`.
* `HermiteCompleteness.fourier_eq_zero_of_moments` — the series/integral exchange:
  if `g` is a.e. strongly measurable, `e^{c|x|} |g(x)|` is integrable for every real
  `c`, and every moment `∫ x^k g(x) dx` is `0`, then `∫ e^{itx} g(x) dx = 0` for every
  `t`. Proved by `hasSum_integral_of_dominated_convergence` with the summable bound
  `|tx|^k / k! · |g(x)|`, whose sum `e^{|t||x|} |g(x)|` is integrable by hypothesis.
* `HermiteCompleteness.integrable_exp_mul_norm_gaussian` — for `f ∈ L²` and every
  real `c`, `e^{c|x|} |f(x)| e^{-x²/2}` is integrable (Young's inequality
  `ab ≤ (a² + b²)/2` and `2c|x| - x² ≤ 2c² - x²/2`).
* `eq_zero_of_forall_inner_hermite_eq_zero` — completeness: `f ∈ L²` with
  `⟪φ_n, f⟫ = 0` for **every** `n` is `0`.
* `hermiteBasis : HilbertBasis ℕ ℂ (Lp ℂ 2 volume)` with `hermiteBasis_apply`
  (`⇑hermiteBasis = hermiteL2`), `hermiteBasis_repr_apply` (the coefficients are
  `⟪φ_n, f⟫`), `hasSum_hermite_expansion` (`f = Σ ⟪φ_n, f⟫ φ_n` in `L²`),
  `hasSum_hermite_parseval` (`Σ ⟪f, φ_n⟫⟪φ_n, g⟫ = ⟪f, g⟫`) and
  `dense_span_hermiteL2`.

## Controls (`HermiteControls`)

* `tail_not_complete` — the mutant with `n = 0` dropped is false: the shifted family
  `n ↦ hermiteL2 (n + 1)` is orthonormal (`tail_orthonormal`), yet `hermiteL2 0` is a
  nonzero vector orthogonal to all of it. So orthonormality alone (what the tree had)
  does not give a basis, and the hypothesis "for every `n`" in
  `eq_zero_of_forall_inner_hermite_eq_zero` cannot be weakened to `n ≥ 1`.
* `fourier_uniqueness_fails_without_integrable` — dropping `Integrable g` from Fourier
  uniqueness is false in Lean: the constant `1` has `∫ e^{itx} · 1 dx = 0` for every
  `t` (the integrand is not integrable, so Lean returns `0`), yet `1` is not `0` a.e.
* Positive instances: `x e^{-x²/2}` and `x² e^{-x²/2}` in the spans of `{φ₀, φ₁}` and
  `{φ₀, φ₁, φ₂}`; the coefficient of `φ_n` in `φ_n` is `1`; the vector `hermiteL2 0`
  is nonzero (so the basis is not a statement about a trivial space).

## What is not proved

* Nothing here identifies the spectrum of a self-adjoint oscillator Hamiltonian on
  `L²(ℝ)`; `HO_Hamiltonian` in the tree is a map on functions `ℝ → ℂ`, not an
  operator on `Lp`. Completeness is the ingredient such a statement would use, but
  the operator-theoretic statement (pure point spectrum `{n + 1/2}`) is not made here.
* The Hermite isomorphism `𝓢(ℝ) ≅ s` (rapid decay of Hermite coefficients of Schwartz
  functions, needed for white noise on `𝓢'(ℝ)`) is not proved here; this module gives
  only the `L²` basis.
* No explicit formula `φ_n = (2^n n! √π)^{-1/2} H_n e^{-x²/2}` relating
  `hermiteFunction` to Mathlib's `Polynomial.hermite` is proved; the span lemma uses
  only the recurrence.
* Only one dimension, unit frequency, Lebesgue measure.
* Vanishing moments alone do not force `g = 0`: there are nonzero integrable functions
  on `(0, ∞)` with every moment zero (Stieltjes' lognormal example). The
  exponential-moment hypothesis of `fourier_eq_zero_of_moments` rules them out and is
  what makes the series/integral exchange valid. That counterexample is not
  formalized here.
* The header of `HarmonicOscillator.lean` (line 41, "forming an ONB of L^2(R)") is now
  backed by `hermiteBasis`; this module does not edit that file.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics I*, Sec. V.3 (the citation
  `HarmonicOscillator.lean` gives for the Hermite basis of `L²(ℝ)`).
* S. Thangavelu, *Lectures on Hermite and Laguerre Expansions*, Ch. 1.
-/

/- PLAIN
Every possible wave shape a particle on a line can have, as long as its total probability is finite, can be built by stacking the oscillator's standing waves, one per energy rung, with the right amounts of each. The proof works by elimination: if some shape had no overlap with any rung, it would have no overlap with "polynomial times bell curve" either, and then its frequency spectrum would be flat zero; a shape with no frequencies at all is nothing. So no shape escapes the ladder.
confidence: 72
breaks: "Stacking" hides that the sum is an infinite series converging in the L2 (mean-square) sense, not pointwise; "no frequencies" stands for a vanishing Fourier transform of the shape times a Gaussian, and the step from vanishing moments to vanishing Fourier transform needs the Gaussian's fast decay, which the picture does not show.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <path d="M10 66 C 28 66, 32 46, 40 46 C 48 46, 52 66, 70 66" stroke="var(--green)"/>
  <path d="M10 56 C 24 56, 30 40, 36 48 C 42 56, 46 38, 52 44 C 58 50, 62 56, 70 56" stroke="var(--green)" stroke-width="1.2"/>
  <path d="M10 46 C 20 46, 26 30, 32 38 C 38 46, 42 26, 48 34 C 54 42, 58 34, 70 46" stroke="var(--green)" stroke-width="1"/>
  <path d="M14 22 C 26 10, 40 30, 52 16 C 58 10, 64 14, 68 18" stroke="var(--amber)" stroke-width="2"/>
  <line x1="40" y1="24" x2="40" y2="32" stroke="var(--amber)"/>
  <polyline points="37,29 40,32 43,29" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6
  "Sec. V.3: Hermite functions on the line (the section HarmonicOscillator.lean cites for the Hermite basis of L^2(R))"

TEXTBOOK: Thangavelu, Lectures on Hermite and Laguerre expansions
  url: https://doi.org/10.2307/j.ctv10crg8w
  doi: 10.2307/j.ctv10crg8w
  "Ch. 1: Hermite functions and Hermite expansions on the line"
-/

import PhysProof.Physics.Quantum.HarmonicOscillator
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.AEEqOfLIntegral
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

open MeasureTheory Complex

/-! ### `φ_n` in `L²` and orthonormality of the `L²` classes -/

namespace PhysProof

/-- `|φ_n|²` is integrable. The in-tree normalization says `∫ conj(φ_n) φ_n = 1`;
Lean's Bochner integral of a non-integrable function is `0`, so the integrand is
integrable, and it equals `‖φ_n‖²`. -/
theorem hermiteFunction_integrable_normSq (n : ℕ) :
    Integrable (fun x : ℝ => ‖hermiteFunction n x‖ ^ 2) := by
  have h := hermiteFunction_orthonormal n n
  simp only [ite_true] at h
  have hint : Integrable
      (fun x : ℝ => starRingEnd ℂ (hermiteFunction n x) * hermiteFunction n x) :=
    Integrable.of_integral_ne_zero (by rw [h]; exact one_ne_zero)
  have h2 : Integrable (fun x : ℝ => ((‖hermiteFunction n x‖ ^ 2 : ℝ) : ℂ)) := by
    refine hint.congr (Filter.Eventually.of_forall fun x => ?_)
    simp only
    rw [Complex.conj_mul']
    push_cast; ring
  exact h2.re.congr (Filter.Eventually.of_forall fun x => by
    simp only [RCLike.re_to_complex, Complex.ofReal_re])

/-- Each Hermite function is square integrable on `ℝ`. -/
theorem hermiteFunction_memLp_two (n : ℕ) :
    MemLp (hermiteFunction n) 2 (volume : Measure ℝ) :=
  (memLp_two_iff_integrable_sq_norm
    (hermiteFunction_smooth n).continuous.aestronglyMeasurable).2
    (hermiteFunction_integrable_normSq n)

/-- The `n`-th Hermite function as an element of `L²(ℝ, ℂ)`. -/
noncomputable def hermiteL2 (n : ℕ) : Lp ℂ 2 (volume : Measure ℝ) :=
  (hermiteFunction_memLp_two n).toLp (hermiteFunction n)

/-- The `L²` class `hermiteL2 n` agrees with `hermiteFunction n` almost everywhere. -/
theorem hermiteL2_coeFn (n : ℕ) :
    (hermiteL2 n : ℝ → ℂ) =ᵐ[volume] hermiteFunction n :=
  (hermiteFunction_memLp_two n).coeFn_toLp

/-- The `L²` inner product of two Hermite classes is the integral
`∫ conj(φ_m) φ_n`. -/
theorem inner_hermiteL2 (m n : ℕ) :
    inner ℂ (hermiteL2 m) (hermiteL2 n) =
      ∫ x : ℝ, starRingEnd ℂ (hermiteFunction m x) * hermiteFunction n x := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [hermiteL2_coeFn m, hermiteL2_coeFn n] with x hm hn
  rw [hm, hn, RCLike.inner_apply, mul_comm]

/-- The Hermite classes are orthonormal in `L²(ℝ, ℂ)`. -/
theorem orthonormal_hermiteL2 : Orthonormal ℂ hermiteL2 := by
  rw [orthonormal_iff_ite]
  intro m n
  rw [inner_hermiteL2, hermiteFunction_orthonormal]

end PhysProof

/-! ### Polynomial structure: `x^k e^{-x²/2}` in the span of `φ₀, …, φ_k` -/

namespace PhysProof.HermiteCompleteness

/-- Multiplication by the coordinate, `ψ ↦ (x ↦ x ψ(x))`, as a `ℂ`-linear map on
functions `ℝ → ℂ`. -/
def mulX : (ℝ → ℂ) →ₗ[ℂ] (ℝ → ℂ) where
  toFun ψ x := (x : ℂ) * ψ x
  map_add' ψ χ := by funext x; simp [mul_add]
  map_smul' c ψ := by funext x; simp; ring

theorem mulX_apply (ψ : ℝ → ℂ) (x : ℝ) : mulX ψ x = (x : ℂ) * ψ x := rfl

/-- The ground state as a closed formula (the defining equation of `hermiteFunction 0`). -/
theorem hermiteFunction_zero_eq :
    hermiteFunction 0 = fun y : ℝ =>
      ((Real.pi ^ (-(1 : ℝ) / 4) : ℝ) : ℂ) * Complex.exp (-((y : ℂ) ^ 2 / 2)) := rfl

/-- `φ₀' = -x φ₀`. (The in-tree version `hermiteFunction_zero_deriv` is private.) -/
theorem hasDerivAt_hermiteFunction_zero (x : ℝ) :
    HasDerivAt (hermiteFunction 0) (-(x : ℂ) * hermiteFunction 0 x) x := by
  have h2 : HasDerivAt (fun y : ℝ => -((y : ℂ) ^ 2 / 2))
      (-((2 : ℕ) * (x : ℂ) ^ (2 - 1) / 2)) x :=
    ((hasDerivAt_pow 2 (x : ℂ)).comp_ofReal.div_const 2).neg
  have h3 := h2.cexp.const_mul ((Real.pi ^ (-(1 : ℝ) / 4) : ℝ) : ℂ)
  rw [hermiteFunction_zero_eq]
  convert h3 using 1
  push_cast
  ring

/-- `φ₁ = √2 x φ₀`. -/
theorem hermiteFunction_one_eq (x : ℝ) :
    hermiteFunction 1 x = (Real.sqrt 2 : ℂ) * (x : ℂ) * hermiteFunction 0 x := by
  have hd : deriv (hermiteFunction 0) x = -(x : ℂ) * hermiteFunction 0 x :=
    (hasDerivAt_hermiteFunction_zero x).deriv
  show (↑(1 / Real.sqrt (↑(0 + 1 : ℕ) : ℝ)) : ℂ) * creationOp (hermiteFunction 0) x = _
  have h1 : (↑(1 / Real.sqrt (↑(0 + 1 : ℕ) : ℝ)) : ℂ) = 1 := by simp
  rw [h1, one_mul]
  unfold creationOp positionOp momentumOp
  rw [hd, Complex.real_smul]
  have hs2 : (Real.sqrt 2 : ℂ) * Real.sqrt 2 = 2 := by
    rw [← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]; norm_num
  have hs2ne : (Real.sqrt 2 : ℂ) ≠ 0 := by
    have : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
    exact_mod_cast this.ne'
  rw [show ((1 / Real.sqrt 2 : ℝ) : ℂ) = (Real.sqrt 2 : ℂ)⁻¹ by push_cast; ring]
  rw [inv_mul_eq_iff_eq_mul₀ hs2ne]
  linear_combination (-(x : ℂ) * hermiteFunction 0 x) * Complex.I_sq -
    (x : ℂ) * hermiteFunction 0 x * hs2

/-- `x φ₀ = φ₁ / √2`. -/
theorem mulX_hermiteFunction_zero :
    mulX (hermiteFunction 0) = ((Real.sqrt 2 : ℂ)⁻¹) • hermiteFunction 1 := by
  funext x
  rw [mulX_apply, Pi.smul_apply, smul_eq_mul, hermiteFunction_one_eq]
  have hs2ne : (Real.sqrt 2 : ℂ) ≠ 0 := by
    have : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
    exact_mod_cast this.ne'
  field_simp

/-- `x φ_{n+1} = (√(n+1) φ_n + √(n+2) φ_{n+2}) / √2`, from the in-tree three-term
recurrence. -/
theorem mulX_hermiteFunction_succ (n : ℕ) :
    mulX (hermiteFunction (n + 1)) =
      ((Real.sqrt (↑(n + 1) : ℝ) / Real.sqrt 2 : ℝ) : ℂ) • hermiteFunction n +
      ((Real.sqrt (↑(n + 2) : ℝ) / Real.sqrt 2 : ℝ) : ℂ) • hermiteFunction (n + 2) := by
  funext x
  have h := hermiteFunction_three_term_succ n x
  rw [mulX_apply, Pi.add_apply, Pi.smul_apply, Pi.smul_apply, smul_eq_mul, smul_eq_mul]
  have hs2ne : (Real.sqrt 2 : ℂ) ≠ 0 := by
    have : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
    exact_mod_cast this.ne'
  push_cast at h ⊢
  field_simp
  linear_combination -h

/-- Multiplication by `x` maps `span{φ₀, …, φ_k}` into `span{φ₀, …, φ_{k+1}}`. -/
theorem mulX_mem_span_succ (k : ℕ) {ψ : ℝ → ℂ}
    (hψ : ψ ∈ Submodule.span ℂ (hermiteFunction '' Set.Iic k)) :
    mulX ψ ∈ Submodule.span ℂ (hermiteFunction '' Set.Iic (k + 1)) := by
  have key : Submodule.span ℂ (hermiteFunction '' Set.Iic k) ≤
      (Submodule.span ℂ (hermiteFunction '' Set.Iic (k + 1))).comap mulX := by
    rw [Submodule.span_le]
    rintro _ ⟨j, hj, rfl⟩
    simp only [Set.mem_Iic] at hj
    rw [SetLike.mem_coe, Submodule.mem_comap]
    cases j with
    | zero =>
      rw [mulX_hermiteFunction_zero]
      exact Submodule.smul_mem _ _
        (Submodule.subset_span ⟨1, by simp only [Set.mem_Iic]; omega, rfl⟩)
    | succ n =>
      rw [mulX_hermiteFunction_succ]
      exact Submodule.add_mem _
        (Submodule.smul_mem _ _
          (Submodule.subset_span ⟨n, by simp only [Set.mem_Iic]; omega, rfl⟩))
        (Submodule.smul_mem _ _
          (Submodule.subset_span ⟨n + 2, by simp only [Set.mem_Iic]; omega, rfl⟩))
  exact key hψ

end PhysProof.HermiteCompleteness

namespace PhysProof

open HermiteCompleteness

/-- `x^k e^{-x²/2}` is a complex linear combination of `φ₀, …, φ_k`, as an exact
identity of functions `ℝ → ℂ`. -/
theorem pow_mul_gaussian_mem_span (k : ℕ) :
    (fun x : ℝ => (x : ℂ) ^ k * Complex.exp (-((x : ℂ) ^ 2 / 2))) ∈
      Submodule.span ℂ (hermiteFunction '' Set.Iic k) := by
  induction k with
  | zero =>
    have hne : ((Real.pi ^ (-(1 : ℝ) / 4) : ℝ) : ℂ) ≠ 0 := by
      exact_mod_cast (Real.rpow_pos_of_pos Real.pi_pos _).ne'
    have : (fun x : ℝ => (x : ℂ) ^ 0 * Complex.exp (-((x : ℂ) ^ 2 / 2))) =
        ((((Real.pi ^ (-(1 : ℝ) / 4) : ℝ) : ℂ))⁻¹) • hermiteFunction 0 := by
      funext x
      rw [Pi.smul_apply, smul_eq_mul, pow_zero, one_mul]
      show _ = _ * ((↑(Real.pi ^ (-(1 : ℝ) / 4)) : ℂ) * Complex.exp (-(↑x ^ 2 / 2)))
      field_simp
    rw [this]
    exact Submodule.smul_mem _ _ (Submodule.subset_span
      (Set.mem_image_of_mem hermiteFunction (show (0 : ℕ) ∈ Set.Iic 0 from le_refl 0)))
  | succ k ih =>
    have : (fun x : ℝ => (x : ℂ) ^ (k + 1) * Complex.exp (-((x : ℂ) ^ 2 / 2))) =
        mulX (fun x : ℝ => (x : ℂ) ^ k * Complex.exp (-((x : ℂ) ^ 2 / 2))) := by
      funext x; rw [mulX_apply]; ring
    rw [this]
    exact mulX_mem_span_succ k ih

end PhysProof

/-! ### Fourier uniqueness on `L¹(ℝ)` -/

namespace PhysProof.HermiteCompleteness

theorem norm_cexp_mul_I (t x : ℝ) : ‖Complex.exp (t * x * Complex.I)‖ = 1 := by
  rw [← Complex.ofReal_mul]; exact Complex.norm_exp_ofReal_mul_I _

theorem integrable_cexp_mul {g : ℝ → ℂ} (hg : Integrable g) (t : ℝ) :
    Integrable (fun x : ℝ => Complex.exp (t * x * Complex.I) * g x) := by
  refine hg.norm.mono' ((Continuous.aestronglyMeasurable (by fun_prop)).mul
    hg.aestronglyMeasurable) (Filter.Eventually.of_forall fun x => ?_)
  rw [norm_mul, norm_cexp_mul_I, one_mul]

/-- The characteristic function of `volume.withDensity (ofReal ∘ u)` is the Fourier
integral of the positive part `max(u, 0)`. -/
theorem charFun_withDensity_ofReal {u : ℝ → ℝ} (hu : AEMeasurable u) (t : ℝ) :
    charFun ((volume : Measure ℝ).withDensity (fun x => ENNReal.ofReal (u x))) t =
      ∫ x : ℝ, Complex.exp (t * x * Complex.I) * ((max (u x) 0 : ℝ) : ℂ) := by
  rw [charFun_apply_real, integral_withDensity_eq_integral_toReal_smul₀ hu.ennreal_ofReal
    (Filter.Eventually.of_forall fun x => ENNReal.ofReal_lt_top)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  simp only
  rw [ENNReal.toReal_ofReal', Complex.real_smul, mul_comm]

/-- Fourier uniqueness for real integrable functions: if `∫ e^{itx} h(x) dx = 0`
for every real `t`, then `h = 0` a.e. The finite measures with densities
`max(h, 0)` and `max(-h, 0)` have the same characteristic function, so they are
equal (`Measure.ext_of_charFun`), and then the densities agree a.e. -/
theorem ae_eq_zero_of_fourier_real {h : ℝ → ℝ} (hint : Integrable h)
    (hF : ∀ t : ℝ, ∫ x : ℝ, Complex.exp (t * x * Complex.I) * (h x : ℂ) = 0) :
    h =ᵐ[volume] 0 := by
  have hmeas : AEMeasurable h := hint.aemeasurable
  have hmeas' : AEMeasurable (fun x => -h x) := hmeas.neg
  have : IsFiniteMeasure ((volume : Measure ℝ).withDensity (fun x => ENNReal.ofReal (h x))) :=
    isFiniteMeasure_withDensity_ofReal hint.hasFiniteIntegral
  have : IsFiniteMeasure
      ((volume : Measure ℝ).withDensity (fun x => ENNReal.ofReal (-h x))) :=
    isFiniteMeasure_withDensity_ofReal hint.neg.hasFiniteIntegral
  have hpos : ∀ u : ℝ → ℝ, Integrable u → ∀ t : ℝ,
      Integrable (fun x : ℝ => Complex.exp (t * x * Complex.I) * ((max (u x) 0 : ℝ) : ℂ)) := by
    intro u hu t
    refine integrable_cexp_mul ?_ t
    refine hu.norm.mono' ?_ (Filter.Eventually.of_forall fun x => ?_)
    · exact (Complex.measurable_ofReal.comp_aemeasurable
        (hu.aemeasurable.max aemeasurable_const)).aestronglyMeasurable
    · rw [Complex.norm_real, Real.norm_eq_abs, Real.norm_eq_abs,
        abs_of_nonneg (le_max_right _ _)]
      exact max_le (le_abs_self _) (abs_nonneg _)
  have hchar : charFun ((volume : Measure ℝ).withDensity (fun x => ENNReal.ofReal (h x))) =
      charFun ((volume : Measure ℝ).withDensity (fun x => ENNReal.ofReal (-h x))) := by
    funext t
    rw [charFun_withDensity_ofReal hmeas t, charFun_withDensity_ofReal hmeas' t,
      ← sub_eq_zero, ← integral_sub (hpos h hint t) (hpos (fun x => -h x) hint.neg t)]
    rw [← hF t]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    simp only
    rw [← mul_sub, ← Complex.ofReal_sub]
    congr 2
    rcases le_total (h x) 0 with hx | hx
    · rw [max_eq_right hx, max_eq_left (by linarith)]; ring
    · rw [max_eq_left hx, max_eq_right (by linarith)]; ring
  have heq := Measure.ext_of_charFun hchar
  rw [withDensity_eq_iff_of_sigmaFinite hmeas.ennreal_ofReal hmeas'.ennreal_ofReal] at heq
  filter_upwards [heq] with x hx
  simp only [Pi.zero_apply]
  rcases le_total (h x) 0 with hle | hle
  · rw [ENNReal.ofReal_eq_zero.2 hle, eq_comm, ENNReal.ofReal_eq_zero] at hx
    linarith
  · rw [ENNReal.ofReal_eq_zero.2 (by linarith : -h x ≤ 0), ENNReal.ofReal_eq_zero] at hx
    linarith

/-- Fourier uniqueness on `L¹(ℝ, ℂ)`: an integrable `g` with `∫ e^{itx} g(x) dx = 0`
for every real `t` is `0` almost everywhere. Reduces to the real case for `Re g`
and `Im g`, using `t ↦ -t` and complex conjugation. -/
theorem ae_eq_zero_of_fourier {g : ℝ → ℂ} (hint : Integrable g)
    (hF : ∀ t : ℝ, ∫ x : ℝ, Complex.exp (t * x * Complex.I) * g x = 0) :
    g =ᵐ[volume] 0 := by
  have hFc : ∀ t : ℝ,
      ∫ x : ℝ, Complex.exp (t * x * Complex.I) * starRingEnd ℂ (g x) = 0 := by
    intro t
    have h1 : (∫ x : ℝ, Complex.exp (t * x * Complex.I) * starRingEnd ℂ (g x)) =
        starRingEnd ℂ (∫ x : ℝ, Complex.exp ((-t : ℝ) * x * Complex.I) * g x) := by
      rw [← integral_conj]
      refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
      simp only
      rw [map_mul, ← Complex.exp_conj]
      congr 2
      simp only [map_mul, map_neg, Complex.conj_ofReal, Complex.conj_I, Complex.ofReal_neg]
      ring
    rw [h1, hF (-t), map_zero]
  have hcint : ∀ t : ℝ,
      Integrable (fun x : ℝ => Complex.exp (t * x * Complex.I) * starRingEnd ℂ (g x)) :=
    fun t => integrable_cexp_mul (hint.norm.mono'
      (Complex.continuous_conj.comp_aestronglyMeasurable hint.aestronglyMeasurable)
      (Filter.Eventually.of_forall fun x => by simp)) t
  have hre : (fun x => (g x).re) =ᵐ[volume] 0 := by
    refine ae_eq_zero_of_fourier_real hint.re fun t => ?_
    have : (fun x : ℝ => Complex.exp (t * x * Complex.I) * (((g x).re : ℝ) : ℂ)) =
        fun x : ℝ => (1 / 2 : ℂ) * (Complex.exp (t * x * Complex.I) * g x +
          Complex.exp (t * x * Complex.I) * starRingEnd ℂ (g x)) := by
      funext x; rw [Complex.re_eq_add_conj]; ring
    rw [this, integral_const_mul, integral_add (integrable_cexp_mul hint t) (hcint t),
      hF t, hFc t, add_zero, mul_zero]
  have him : (fun x => (g x).im) =ᵐ[volume] 0 := by
    refine ae_eq_zero_of_fourier_real hint.im fun t => ?_
    have : (fun x : ℝ => Complex.exp (t * x * Complex.I) * (((g x).im : ℝ) : ℂ)) =
        fun x : ℝ => (1 / (2 * Complex.I)) * (Complex.exp (t * x * Complex.I) * g x -
          Complex.exp (t * x * Complex.I) * starRingEnd ℂ (g x)) := by
      funext x; rw [Complex.im_eq_sub_conj]; ring
    rw [this, integral_const_mul, integral_sub (integrable_cexp_mul hint t) (hcint t),
      hF t, hFc t, sub_zero, mul_zero]
  filter_upwards [hre, him] with x h1 h2
  exact Complex.ext h1 h2

/-! ### From vanishing moments to a vanishing Fourier transform -/

/-- The series/integral exchange. If `e^{c|x|} |g(x)|` is integrable for every real
`c` and every moment `∫ x^k g(x) dx` vanishes, then `∫ e^{itx} g(x) dx = 0` for every
real `t`. Dominated convergence for the series `e^{itx} = Σ (itx)^k / k!` with the
summable bound `|tx|^k / k! · |g(x)|`, whose sum `e^{|t||x|} |g(x)|` is integrable. -/
theorem fourier_eq_zero_of_moments {g : ℝ → ℂ} (hg : AEStronglyMeasurable g volume)
    (hexp : ∀ c : ℝ, Integrable (fun x : ℝ => Real.exp (c * |x|) * ‖g x‖))
    (hmom : ∀ k : ℕ, ∫ x : ℝ, (x : ℂ) ^ k * g x = 0) (t : ℝ) :
    ∫ x : ℝ, Complex.exp (t * x * Complex.I) * g x = 0 := by
  have hsum : HasSum
      (fun k : ℕ => ∫ x : ℝ, ((t * Complex.I) ^ k / (k.factorial : ℂ)) * ((x : ℂ) ^ k * g x))
      (∫ x : ℝ, Complex.exp (t * x * Complex.I) * g x) := by
    refine hasSum_integral_of_dominated_convergence
      (fun k x => |t * x| ^ k / (k.factorial : ℝ) * ‖g x‖) (fun k => ?_) (fun k => ?_) ?_ ?_ ?_
    · exact aestronglyMeasurable_const.mul
        ((Continuous.aestronglyMeasurable (by fun_prop)).mul hg)
    · refine Filter.Eventually.of_forall fun x => le_of_eq ?_
      simp only [norm_mul, norm_div, norm_pow, Complex.norm_I, Complex.norm_real,
        Real.norm_eq_abs, Complex.norm_natCast, mul_one]
      rw [abs_mul, mul_pow]
      ring
    · exact Filter.Eventually.of_forall fun x => (Real.summable_pow_div_factorial _).mul_right _
    · have : (fun x : ℝ => ∑' k : ℕ, |t * x| ^ k / (k.factorial : ℝ) * ‖g x‖) =
          fun x : ℝ => Real.exp (|t| * |x|) * ‖g x‖ := by
        funext x
        rw [tsum_mul_right, ← abs_mul, Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
      rw [this]
      exact hexp |t|
    · refine Filter.Eventually.of_forall fun x => ?_
      have h := (NormedSpace.expSeries_div_hasSum_exp ((t : ℂ) * x * Complex.I)).mul_right (g x)
      rw [← Complex.exp_eq_exp_ℂ] at h
      convert h using 1
      funext k
      ring
  have h0 : (fun k : ℕ =>
      ∫ x : ℝ, ((t * Complex.I) ^ k / (k.factorial : ℂ)) * ((x : ℂ) ^ k * g x)) =
        fun _ => 0 := by
    funext k
    rw [integral_const_mul, hmom k, mul_zero]
  rw [h0] at hsum
  exact hsum.unique hasSum_zero

theorem cexp_neg_sq_half_eq (x : ℝ) :
    Complex.exp (-((x : ℂ) ^ 2 / 2)) = ((Real.exp (-(x ^ 2 / 2)) : ℝ) : ℂ) := by
  rw [Complex.ofReal_exp]; push_cast; rfl

/-- For `f ∈ L²` and every real `c`, `e^{c|x|} |conj(f(x)) e^{-x²/2}|` is integrable:
`ab ≤ (a² + b²)/2` with `a = |f(x)|`, `b = e^{c|x| - x²/2}`, and
`b² ≤ e^{2c²} e^{-x²/2}`. -/
theorem integrable_exp_mul_norm_gaussian {f : ℝ → ℂ} (hf : MemLp f 2 volume) (c : ℝ) :
    Integrable (fun x : ℝ =>
      Real.exp (c * |x|) * ‖starRingEnd ℂ (f x) * Complex.exp (-((x : ℂ) ^ 2 / 2))‖) := by
  have hf2 : Integrable (fun x => ‖f x‖ ^ 2) :=
    (memLp_two_iff_integrable_sq_norm hf.aestronglyMeasurable).1 hf
  have hgauss : Integrable (fun x : ℝ => Real.exp (2 * c ^ 2) * Real.exp (-(1 / 2) * x ^ 2)) :=
    (integrable_exp_neg_mul_sq (by norm_num : (0 : ℝ) < 1 / 2)).const_mul _
  refine ((hf2.add hgauss).div_const 2).mono' ?_ (Filter.Eventually.of_forall fun x => ?_)
  · refine (Continuous.aestronglyMeasurable (by fun_prop)).mul ?_
    exact ((Complex.continuous_conj.comp_aestronglyMeasurable hf.aestronglyMeasurable).mul
      (Continuous.aestronglyMeasurable (by fun_prop))).norm
  · simp only [Pi.add_apply, norm_mul, norm_norm, Complex.norm_conj]
    rw [cexp_neg_sq_half_eq, Complex.norm_real,
      Real.norm_of_nonneg (Real.exp_pos _).le, Real.norm_of_nonneg (Real.exp_pos _).le]
    set a := ‖f x‖
    set b := Real.exp (c * |x|) * Real.exp (-(x ^ 2 / 2))
    have hb2 : b ^ 2 ≤ Real.exp (2 * c ^ 2) * Real.exp (-(1 / 2) * x ^ 2) := by
      simp only [b]
      rw [mul_pow, ← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add, ← Real.exp_add]
      apply Real.exp_le_exp.2
      have habs : |x| ^ 2 = x ^ 2 := sq_abs x
      nlinarith [sq_nonneg (2 * c - |x|), abs_nonneg x]
    have hab : a * b ≤ (a ^ 2 + b ^ 2) / 2 := by nlinarith [sq_nonneg (a - b)]
    calc Real.exp (c * |x|) * (a * Real.exp (-(x ^ 2 / 2))) = a * b := by simp only [b]; ring
      _ ≤ (a ^ 2 + b ^ 2) / 2 := hab
      _ ≤ (a ^ 2 + Real.exp (2 * c ^ 2) * Real.exp (-(1 / 2) * x ^ 2)) / 2 := by linarith
      _ = _ := rfl

/-! ### Orthogonality to every `φ_n` kills every Gaussian moment -/

/-- For `f ∈ L²`, `conj(f) φ_n` is integrable and its integral is `⟪f, φ_n⟫`. -/
theorem integral_conj_mul_hermite (f : Lp ℂ 2 (volume : Measure ℝ)) (n : ℕ) :
    Integrable (fun x : ℝ => starRingEnd ℂ (f x) * hermiteFunction n x) ∧
      ∫ x : ℝ, starRingEnd ℂ (f x) * hermiteFunction n x = inner ℂ f (hermiteL2 n) := by
  have hae : (fun x : ℝ => inner ℂ (f x) (hermiteL2 n x)) =ᵐ[volume]
      fun x : ℝ => starRingEnd ℂ (f x) * hermiteFunction n x := by
    filter_upwards [hermiteL2_coeFn n] with x hx
    rw [hx, RCLike.inner_apply, mul_comm]
  refine ⟨(L2.integrable_inner f (hermiteL2 n)).congr hae, ?_⟩
  rw [← integral_congr_ae hae, ← L2.inner_def]

/-- If `⟪φ_n, f⟫ = 0` for every `n`, then `∫ conj(f) ψ = 0` (with `conj(f) ψ`
integrable) for every `ψ` in the span of `φ₀, …, φ_k`. -/
theorem integral_conj_mul_span_eq_zero (f : Lp ℂ 2 (volume : Measure ℝ))
    (hf : ∀ n, inner ℂ (hermiteL2 n) f = 0) (k : ℕ) {ψ : ℝ → ℂ}
    (hψ : ψ ∈ Submodule.span ℂ (hermiteFunction '' Set.Iic k)) :
    Integrable (fun x : ℝ => starRingEnd ℂ (f x) * ψ x) ∧
      ∫ x : ℝ, starRingEnd ℂ (f x) * ψ x = 0 := by
  induction hψ using Submodule.span_induction with
  | mem ψ hψ =>
    obtain ⟨n, -, rfl⟩ := hψ
    obtain ⟨hi, he⟩ := integral_conj_mul_hermite f n
    exact ⟨hi, by rw [he, inner_eq_zero_symm.1 (hf n)]⟩
  | zero => simp
  | add ψ χ _ _ h1 h2 =>
    have e : (fun x : ℝ => starRingEnd ℂ (f x) * (ψ + χ) x) =
        fun x => starRingEnd ℂ (f x) * ψ x + starRingEnd ℂ (f x) * χ x := by
      funext x; rw [Pi.add_apply, mul_add]
    rw [e]
    exact ⟨h1.1.add h2.1, by rw [integral_add h1.1 h2.1, h1.2, h2.2, add_zero]⟩
  | smul c ψ _ h =>
    have e : (fun x : ℝ => starRingEnd ℂ (f x) * (c • ψ) x) =
        fun x => c * (starRingEnd ℂ (f x) * ψ x) := by
      funext x; rw [Pi.smul_apply, smul_eq_mul]; ring
    rw [e]
    exact ⟨h.1.const_mul c, by rw [integral_const_mul, h.2, mul_zero]⟩

end PhysProof.HermiteCompleteness

/-! ### Completeness and the Hilbert basis -/

namespace PhysProof

open HermiteCompleteness

/-- **Completeness of the Hermite functions.** An `L²(ℝ, ℂ)` function orthogonal to
every Hermite function `φ_n`, `n ∈ ℕ`, is zero. -/
theorem eq_zero_of_forall_inner_hermite_eq_zero (f : Lp ℂ 2 (volume : Measure ℝ))
    (hf : ∀ n, inner ℂ (hermiteL2 n) f = 0) : f = 0 := by
  set g : ℝ → ℂ := fun x => starRingEnd ℂ (f x) * Complex.exp (-((x : ℂ) ^ 2 / 2)) with hg
  have hmom : ∀ k : ℕ, ∫ x : ℝ, (x : ℂ) ^ k * g x = 0 := by
    intro k
    rw [← (integral_conj_mul_span_eq_zero f hf k (pow_mul_gaussian_mem_span k)).2]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    simp only [hg]; ring
  have hexp : ∀ c : ℝ, Integrable (fun x : ℝ => Real.exp (c * |x|) * ‖g x‖) :=
    integrable_exp_mul_norm_gaussian (Lp.memLp f)
  have hg_meas : AEStronglyMeasurable g volume :=
    (Complex.continuous_conj.comp_aestronglyMeasurable (Lp.aestronglyMeasurable f)).mul
      (Continuous.aestronglyMeasurable (by fun_prop))
  have hg_int : Integrable g := by
    refine (integrable_norm_iff hg_meas).1 ?_
    simpa using hexp 0
  have hg0 := ae_eq_zero_of_fourier hg_int (fourier_eq_zero_of_moments hg_meas hexp hmom)
  rw [Lp.eq_zero_iff_ae_eq_zero]
  filter_upwards [hg0] with x hx
  simp only [hg, Pi.zero_apply, mul_eq_zero, Complex.exp_ne_zero, or_false,
    map_eq_zero] at hx
  simpa using hx

/-- The Hermite functions form a Hilbert basis of `L²(ℝ, ℂ)`. -/
noncomputable def hermiteBasis : HilbertBasis ℕ ℂ (Lp ℂ 2 (volume : Measure ℝ)) :=
  HilbertBasis.mkOfOrthogonalEqBot orthonormal_hermiteL2 (by
    rw [Submodule.eq_bot_iff]
    intro f hf
    refine eq_zero_of_forall_inner_hermite_eq_zero f fun n => ?_
    exact (Submodule.mem_orthogonal _ _).1 hf _ (Submodule.subset_span ⟨n, rfl⟩))

/-- The basis vectors of `hermiteBasis` are the Hermite classes. -/
theorem hermiteBasis_apply : ⇑hermiteBasis = hermiteL2 :=
  HilbertBasis.coe_mkOfOrthogonalEqBot _ _

/-- The `n`-th coordinate of `f` in `hermiteBasis` is `⟪φ_n, f⟫`. -/
theorem hermiteBasis_repr_apply (f : Lp ℂ 2 (volume : Measure ℝ)) (n : ℕ) :
    hermiteBasis.repr f n = inner ℂ (hermiteL2 n) f := by
  rw [HilbertBasis.repr_apply_apply, hermiteBasis_apply]

/-- Hermite expansion: `f = Σ_n ⟪φ_n, f⟫ φ_n`, converging in `L²`. -/
theorem hasSum_hermite_expansion (f : Lp ℂ 2 (volume : Measure ℝ)) :
    HasSum (fun n => inner ℂ (hermiteL2 n) f • hermiteL2 n) f := by
  have h := hermiteBasis.hasSum_repr f
  simp only [hermiteBasis_repr_apply, hermiteBasis_apply] at h
  exact h

/-- Parseval for the Hermite basis: `Σ_n ⟪f, φ_n⟫ ⟪φ_n, g⟫ = ⟪f, g⟫`. -/
theorem hasSum_hermite_parseval (f g : Lp ℂ 2 (volume : Measure ℝ)) :
    HasSum (fun n => inner ℂ f (hermiteL2 n) * inner ℂ (hermiteL2 n) g) (inner ℂ f g) := by
  have h := hermiteBasis.hasSum_inner_mul_inner f g
  simp only [hermiteBasis_apply] at h
  exact h

/-- Finite linear combinations of Hermite functions are dense in `L²(ℝ, ℂ)`. -/
theorem dense_span_hermiteL2 :
    (Submodule.span ℂ (Set.range hermiteL2)).topologicalClosure = ⊤ := by
  have h := hermiteBasis.dense_span
  rw [hermiteBasis_apply] at h
  exact h

end PhysProof

/-! ### Controls -/

namespace PhysProof.HermiteControls

open HermiteCompleteness

/-- The vector `hermiteL2 0` is nonzero (it has norm `1`), so the basis statement is not
about a trivial space. -/
theorem hermiteL2_zero_ne_zero : hermiteL2 0 ≠ 0 := by
  intro h
  have h1 := orthonormal_hermiteL2.1 0
  rw [h, norm_zero] at h1
  exact zero_ne_one h1

/-- The shifted family `n ↦ φ_{n+1}` is still orthonormal. -/
theorem tail_orthonormal : Orthonormal ℂ (fun n : ℕ => hermiteL2 (n + 1)) :=
  orthonormal_hermiteL2.comp _ (fun _ _ h => Nat.succ_injective h)

/-- **Mutant (drop `φ₀`).** Completeness with "for every `n`" weakened to `n ≥ 1` is
false: `hermiteL2 0` is a nonzero vector orthogonal to every `φ_{n+1}`. So an
orthonormal family need not be complete, and the hypothesis of
`eq_zero_of_forall_inner_hermite_eq_zero` cannot be weakened this way. -/
theorem tail_not_complete :
    ¬ ∀ f : Lp ℂ 2 (volume : Measure ℝ),
      (∀ n, inner ℂ (hermiteL2 (n + 1)) f = 0) → f = 0 := by
  intro H
  refine hermiteL2_zero_ne_zero (H (hermiteL2 0) fun n => ?_)
  rw [orthonormal_iff_ite.1 orthonormal_hermiteL2]
  simp

/-- The shifted family does not span a dense subspace: its orthogonal complement
contains `hermiteL2 0 ≠ 0`. -/
theorem tail_orthogonal_ne_bot :
    (Submodule.span ℂ (Set.range fun n : ℕ => hermiteL2 (n + 1)))ᗮ ≠ ⊥ := by
  intro h
  have hmem : hermiteL2 0 ∈
      (Submodule.span ℂ (Set.range fun n : ℕ => hermiteL2 (n + 1)))ᗮ := by
    rw [Submodule.mem_orthogonal]
    intro u hu
    refine Submodule.span_induction (p := fun u _ => inner ℂ u (hermiteL2 0) = 0)
      ?_ ?_ ?_ ?_ hu
    · rintro _ ⟨n, rfl⟩
      rw [orthonormal_iff_ite.1 orthonormal_hermiteL2]; simp
    · simp
    · intro x y _ _ hx hy; rw [inner_add_left, hx, hy, add_zero]
    · intro a x _ hx; rw [inner_smul_left, hx, mul_zero]
  rw [h, Submodule.mem_bot] at hmem
  exact hermiteL2_zero_ne_zero hmem

/-- **Mutant (drop integrability).** Fourier uniqueness without `Integrable g` is false
in Lean: for the constant `1`, `x ↦ e^{itx} · 1` is not integrable on `ℝ`, so its
Bochner integral is `0` for every `t`, yet `1` is not `0` a.e. -/
theorem fourier_uniqueness_fails_without_integrable :
    ¬ ∀ h : ℝ → ℝ,
      (∀ t : ℝ, ∫ x : ℝ, Complex.exp (t * x * Complex.I) * (h x : ℂ) = 0) →
        h =ᵐ[volume] 0 := by
  intro H
  have hF : ∀ t : ℝ,
      ∫ x : ℝ, Complex.exp (t * x * Complex.I) * (((fun _ : ℝ => (1 : ℝ)) x : ℝ) : ℂ) = 0 := by
    intro t
    refine integral_undef fun hi => ?_
    have h1 : Integrable (fun _ : ℝ => (1 : ℝ)) := by
      refine hi.norm.congr (Filter.Eventually.of_forall fun x => ?_)
      simp only [Complex.ofReal_one, mul_one, norm_cexp_mul_I]
    rw [integrable_const_iff] at h1
    rcases h1 with h1 | h1
    · exact one_ne_zero h1
    · exact absurd (measure_lt_top (volume : Measure ℝ) Set.univ) (by simp)
  have h0 := H _ hF
  obtain ⟨x, hx⟩ := h0.exists
  exact one_ne_zero hx

/-! #### Positive instances -/

/-- `x e^{-x²/2}` lies in `span{φ₀, φ₁}`. -/
example : (fun x : ℝ => (x : ℂ) ^ 1 * Complex.exp (-((x : ℂ) ^ 2 / 2))) ∈
    Submodule.span ℂ (hermiteFunction '' Set.Iic 1) :=
  pow_mul_gaussian_mem_span 1

/-- `x² e^{-x²/2}` lies in `span{φ₀, φ₁, φ₂}`. -/
example : (fun x : ℝ => (x : ℂ) ^ 2 * Complex.exp (-((x : ℂ) ^ 2 / 2))) ∈
    Submodule.span ℂ (hermiteFunction '' Set.Iic 2) :=
  pow_mul_gaussian_mem_span 2

/-- Explicitly, `φ₁(x) = √2 x φ₀(x)`. -/
example (x : ℝ) : hermiteFunction 1 x = (Real.sqrt 2 : ℂ) * (x : ℂ) * hermiteFunction 0 x :=
  hermiteFunction_one_eq x

/-- The coordinate of `φ₃` along `φ₃` in the Hermite basis is `1`, along `φ₂` it is `0`. -/
example : hermiteBasis.repr (hermiteL2 3) 3 = 1 ∧ hermiteBasis.repr (hermiteL2 3) 2 = 0 := by
  rw [hermiteBasis_repr_apply, hermiteBasis_repr_apply,
    orthonormal_iff_ite.1 orthonormal_hermiteL2, orthonormal_iff_ite.1 orthonormal_hermiteL2]
  simp

/-- The basis is genuinely indexed by `hermiteL2`. -/
example (n : ℕ) : hermiteBasis n = hermiteL2 n := by rw [hermiteBasis_apply]

end PhysProof.HermiteControls

#check @PhysProof.hermiteFunction_memLp_two
#check @PhysProof.orthonormal_hermiteL2
#check @PhysProof.pow_mul_gaussian_mem_span
#check @PhysProof.eq_zero_of_forall_inner_hermite_eq_zero
#check @PhysProof.hermiteBasis
#check @PhysProof.hermiteBasis_apply
#check @PhysProof.hasSum_hermite_expansion
#check @PhysProof.HermiteCompleteness.ae_eq_zero_of_fourier
#check @PhysProof.HermiteCompleteness.fourier_eq_zero_of_moments

-- ============================================================
-- Kernel guards
-- ============================================================

namespace PhysProof
assert_no_sorry hermiteFunction_memLp_two
assert_no_sorry orthonormal_hermiteL2
assert_no_sorry pow_mul_gaussian_mem_span
assert_no_sorry eq_zero_of_forall_inner_hermite_eq_zero
assert_no_sorry hermiteBasis
assert_pure_kernel hermiteFunction_integrable_normSq
assert_pure_kernel hermiteFunction_memLp_two
assert_pure_kernel hermiteL2
assert_pure_kernel hermiteL2_coeFn
assert_pure_kernel inner_hermiteL2
assert_pure_kernel orthonormal_hermiteL2
assert_pure_kernel pow_mul_gaussian_mem_span
assert_pure_kernel eq_zero_of_forall_inner_hermite_eq_zero
assert_pure_kernel hermiteBasis
assert_pure_kernel hermiteBasis_apply
assert_pure_kernel hermiteBasis_repr_apply
assert_pure_kernel hasSum_hermite_expansion
assert_pure_kernel hasSum_hermite_parseval
assert_pure_kernel dense_span_hermiteL2
end PhysProof

namespace PhysProof.HermiteCompleteness
assert_pure_kernel mulX
assert_pure_kernel mulX_apply
assert_pure_kernel hermiteFunction_zero_eq
assert_pure_kernel norm_cexp_mul_I
assert_pure_kernel cexp_neg_sq_half_eq
assert_pure_kernel hasDerivAt_hermiteFunction_zero
assert_pure_kernel hermiteFunction_one_eq
assert_pure_kernel mulX_hermiteFunction_zero
assert_pure_kernel mulX_hermiteFunction_succ
assert_pure_kernel mulX_mem_span_succ
assert_pure_kernel integrable_cexp_mul
assert_pure_kernel charFun_withDensity_ofReal
assert_pure_kernel ae_eq_zero_of_fourier_real
assert_pure_kernel ae_eq_zero_of_fourier
assert_pure_kernel fourier_eq_zero_of_moments
assert_pure_kernel integrable_exp_mul_norm_gaussian
assert_pure_kernel integral_conj_mul_hermite
assert_pure_kernel integral_conj_mul_span_eq_zero
end PhysProof.HermiteCompleteness

namespace PhysProof.HermiteControls
assert_pure_kernel hermiteL2_zero_ne_zero
assert_pure_kernel tail_orthonormal
assert_pure_kernel tail_not_complete
assert_pure_kernel tail_orthogonal_ne_bot
assert_pure_kernel fourier_uniqueness_fails_without_integrable
end PhysProof.HermiteControls
