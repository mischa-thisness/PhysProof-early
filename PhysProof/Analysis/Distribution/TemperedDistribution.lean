/- @dashboard
id: tempered_dist
label: Tempered Distributions
phase: 1
difficulty: hard
blocks: ovd
blockedBy: schwartz
desc: Continuous linear functionals on Schwartz space; includes Dirac delta
relevance: Quantum fields in the Wightman framework are operator-valued tempered distributions: maps from S(R^n) to operators on Hilbert space. The Wightman axioms require fields to be tempered so their Fourier transforms exist.
diffRationale: 3 sorrys proved (delta, ofFunction, deriv). fourierTransform removed (type bug — real Schwartz domain incompatible with complex Fourier kernel). Sorry-free Fourier transform available via MathTemperedDistributionC.fourier using Mathlib's complex Schwartz framework.
ref: Reed & Simon Vol. I, Ch. V
url: https://en.wikipedia.org/wiki/Distribution_(mathematics)
links:
  - Tempered distribution (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics)#Tempered_distributions | wiki
  - Distribution (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics) | wiki
  - Distribution (nLab) | https://ncatlab.org/nlab/show/distribution | nlab
  - Mathlib: SchwartzMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Basic.html | mathlib
  - Mathlib: NormedSpace.Dual | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Normed/Module/Dual.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Rudin, Functional Analysis | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Hormander, Analysis of Linear PDOs | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Fourier transform (Wikipedia) | https://en.wikipedia.org/wiki/Fourier_transform | wiki
  - Doll 2025: Formalizing Schwartz functions and tempered distributions | https://arxiv.org/abs/2510.24060 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Tempered Distributions

A tempered distribution is a continuous linear functional on the Schwartz
space S(ℝⁿ). The space of tempered distributions S'(ℝⁿ) is the
topological dual of S(ℝⁿ).

## Main definitions

* `PhysProof.TemperedDistribution` -- S'(ℝⁿ), continuous linear functionals on S(ℝⁿ)
* `PhysProof.TemperedDistributionC` -- S'(ℝⁿ, ℂ), complex-valued tempered distributions
* `PhysProof.TemperedDistribution.delta` -- the Dirac delta distribution
* `PhysProof.TemperedDistribution.ofFunction` -- regular distributions from
  polynomially bounded functions
* `PhysProof.TemperedDistribution.deriv` -- distributional derivative
* `PhysProof.MathTemperedDistributionC.fourier` -- Fourier transform on S'(ℝⁿ, ℂ) via Mathlib

## Connection to Yang-Mills

Temperedness is essential for the spectral condition (Wightman axiom W4):
the Fourier transform of the Wightman functions must have support in the
forward light cone. This support condition constrains the energy-momentum
spectrum, and the mass gap is precisely the infimum of the support above
the vacuum energy.

## Physics context

Quantum fields in the Wightman axioms are operator-valued tempered
distributions: for each test function f in S(ℝ⁴), the quantum field
phi(f) is an (unbounded) operator on Hilbert space. The temperedness
ensures that Fourier transforms exist, which is needed for the
spectral condition (positive energy).
-/

/- PLAIN
Think of a **distribution** as a measuring device that only ever reports *averages*: you can't ask "how tall is this spike at exactly one point," but you can ask "what's its weighted average against a smooth, gently-fading probe," and the dial always settles on one clean number. This file builds two such devices — one that turns ordinary (even fast-growing) functions into these averagers, and one that takes a "rate of change" by cleverly handing the derivative over to the smooth probe instead of the spiky thing being measured.
confidence: 80
breaks: The gauge dial stands in for the integral pairing, and the SVG omits the module's Fourier-transform half entirely.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="52" x2="40" y2="52" stroke="var(--text2)"/>
  <path d="M8 52 C 15 52 18 24 23 24 C 28 24 31 52 38 52" stroke="var(--text2)"/>
  <line x1="23" y1="52" x2="23" y2="13" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="23" cy="12" r="2.4" stroke="var(--green)"/>
  <path d="M23 15 C 30 16 33 28 32 40" stroke="var(--green)" stroke-width="1.4"/>
  <circle cx="32" cy="40" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="42" y1="44" x2="50" y2="44" stroke="var(--text2)"/>
  <line x1="47" y1="41.5" x2="50" y2="44" stroke="var(--text2)"/>
  <line x1="47" y1="46.5" x2="50" y2="44" stroke="var(--text2)"/>
  <circle cx="63" cy="44" r="12" stroke="var(--text2)"/>
  <line x1="63" y1="44" x2="70.5" y2="37" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="63" cy="44" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="63" y1="32" x2="63" y2="35" stroke="var(--text2)"/>
</svg>
-/

import PhysProof.Analysis.Distribution.SchwartzSpace
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Analysis.Normed.Module.Dual
import Mathlib.Analysis.Distribution.SchwartzSpace.Fourier
import Mathlib.Analysis.Distribution.TemperateGrowth
import Mathlib.Analysis.Distribution.TemperedDistribution
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. V: tempered distributions S'(R^n) as continuous linear \"

TEXTBOOK: Rudin, Functional Analysis (2nd ed.), McGraw-Hill 1991
  url: https://doi.org/10.1017/s002555720005333x
  doi: 10.1017/s002555720005333x
  "Ch. 7: tempered distributions; Dirac delta; distributional derivatives; Fourier transform"

TEXTBOOK: Hormander, The Analysis of Linear Partial Differential \
  url: https://doi.org/10.1007/978-3-642-61497-2
  doi: 10.2307/2323245
  cited_by: 1
  "Ch. 7.1: tempered distributions and their Fourier transforms; nuclear topology on S"

PAPER: Schwartz, Theorie des distributions, Hermann 1950-1951
  url: https://doi.org/10.1515/9783110948325.59
  doi: 10.1515/9783110948325.59
  cited_by: 1
  "Original definition of distributions as continuous linear functionals on test function spaces"

TEXTBOOK: Strichartz, A Guide to Distribution Theory and Fourier Transforms, World Scientific 2003
  url: https://doi.org/10.1142/5314
  doi: 10.1142/5314
  cited_by: 116
  "Accessible treatment of tempered distributions and their Fourier transforms in R^n"

PAPER: [Rudin, Functional Analysis, Ch. 7](https://www.mheducation.com/highered/product/functional-analysis-rudin/M9780070542365.html)
  url: https://www.mheducation.com/highered/product/functional-analysis-rudin/M9780070542365.html
  doi: 10.1006/jfan.1995.1121
  cited_by: 6

PAPER: [Reed & Simon Vol. I, Thm V.10](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: [Rudin, Functional Analysis, Thm 6.27](https://www.mheducation.com/highered/product/functional-analysis-rudin/M9780070542365.html)
  url: https://www.mheducation.com/highered/product/functional-analysis-rudin/M9780070542365.html
  doi: 10.1006/jfan.1995.1121
  cited_by: 6

PAPER: [Reed & Simon Vol. I, Thm IX.2](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes tempered distributions -- the mathematical language physicists use
to make sense of objects like the Dirac delta "function" and quantum fields, which are
too singular to be ordinary functions but can be rigorously defined as continuous linear
functionals on rapidly decreasing test functions. Following Reed and Simon (Vol. I, Ch.
V) and Schwartz's original framework, the formalization defines S'(R^n) as the continuous
dual of Schwartz space, constructs the Dirac delta via Mathlib's bounded continuous
function evaluation, and builds regular distributions from polynomially bounded functions
with a detailed integrability proof that factors (1+|x|)^N growth against Schwartz decay
using the add_pow_le bound and Lebesgue dominated convergence. The distributional
derivative is defined by the classical transpose formula (dT/dx_i)(phi) = -T(d phi/dx_i),
using Mathlib's lineDerivOpCLM. A notable design decision, discovered during
formalization, was that the Fourier transform cannot preserve real-valued Schwartz space
since the kernel e^{-2 pi i <x,xi>} is complex-valued; the file corrects this by
delegating Fourier analysis to Mathlib's complex TemperedDistribution framework, where
both the forward and inverse transforms and their involutivity are obtained sorry-free.
In quantum field theory, fields in the Wightman axioms are operator-valued tempered
distributions: phi(f) maps each test function f in S(R^4) to an unbounded operator, and
temperedness is precisely what guarantees the Fourier transforms needed for the spectral
condition -- the constraint that energy-momentum support lies in the forward light cone,
whose infimum above vacuum defines the mass gap. All eight public declarations in this
file, including the polynomial-growth integrability lemma and the Fourier involution
theorems, are fully proved and protected by assert_no_sorry regression guards.
-/

namespace PhysProof

/-- A tempered distribution on ℝⁿ is a continuous linear functional
    on the Schwartz space S(ℝⁿ).

    S'(ℝⁿ) = { T : S(ℝⁿ) → ℝ | T is continuous and linear } -/
abbrev TemperedDistribution (n : ℕ) : Type :=
  SchwartzSpace n →L[ℝ] ℝ

/-- Complex-valued tempered distributions S'(ℝⁿ, ℂ).

These are continuous ℝ-linear maps from the real Schwartz space S(ℝⁿ) to ℂ.
They arise naturally in quantum field theory: for an operator-valued
distribution φ and domain vectors x, y, the map f ↦ ⟨x, φ(f)y⟩ is a
complex-valued tempered distribution. The Wightman n-point functions
W_n(f₁, ..., fₙ) = ⟨Ω, φ(f₁)...φ(fₙ)Ω⟩ are built from these.

-- gemini-suggest: investigate using `SchwartzMap.TemperedDistribution` directly if it provides more robust support for complex distributions and Fourier transforms, avoiding the need for the `MathTemperedDistributionC` alias.
-- STATUS: ACCEPTED — Mathlib path confirmed: Mathlib.Analysis.Distribution.TemperedDistribution.

Note: This is ℝ-linear (not ℂ-linear) because our Schwartz space is
real-valued. For the fully complex theory with Fourier transform support,
use Mathlib's `TemperedDistribution E F` which maps 𝓢(E, ℂ) →Lₚₜ[ℂ] F.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Ch. V. -/
abbrev TemperedDistributionC (n : ℕ) : Type :=
  SchwartzSpace n →L[ℝ] ℂ

namespace TemperedDistribution

variable {n : ℕ}

/-- The Dirac delta distribution at x₀: δ_{x₀}(f) = f(x₀).

Point evaluation is continuous on Schwartz space because Schwartz seminorms
control pointwise values: ‖f(x)‖ ≤ seminorm 0 0 f for all x. -/
noncomputable def delta (x₀ : EuclideanSpace ℝ (Fin n)) : TemperedDistribution n :=
  (BoundedContinuousFunction.evalCLM ℝ x₀).comp
    (SchwartzMap.toBoundedContinuousFunctionCLM ℝ _ _)

/-- Every locally integrable function f defines a tempered distribution
    T_f(φ) = ∫ f(x) φ(x) dx, provided f has at most polynomial growth.

The integral converges because φ ∈ S(ℝⁿ) decreases faster than any
polynomial while f grows at most polynomially. Continuity follows from
seminorm estimates on S(ℝⁿ). -/
private lemma ofFunction_integrable
    {f : EuclideanSpace ℝ (Fin n) → ℝ} (hcont : Continuous f)
    {C : ℝ} {N : ℕ} (hC : 0 ≤ C) (hf : ∀ x, ‖f x‖ ≤ C * (1 + ‖x‖) ^ N)
    (φ : SchwartzSpace n) :
    MeasureTheory.Integrable (fun x => f x * φ x) := by
  -- Dominate |f x * φ x| by C * (1+‖x‖)^N * ‖φ x‖, then show this is integrable.
  -- Since (1+‖x‖)^N ≤ 2^N * (1 + ‖x‖^N) and ‖x‖^N * ‖φ x‖ is integrable for
  -- Schwartz φ (integrable_pow_mul), the result follows.
  set μ := (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin n)))
  apply MeasureTheory.Integrable.mono'
    (g := fun x => C * 2 ^ N * ‖φ x‖ + C * 2 ^ N * (‖x‖ ^ N * ‖φ x‖))
  · exact ((φ.integrable.norm.const_mul _).add
      ((φ.integrable_pow_mul μ N).const_mul _))
  · exact (hcont.mul φ.continuous).aestronglyMeasurable
  · filter_upwards with x
    rw [norm_mul]
    calc ‖f x‖ * ‖(φ : SchwartzSpace n) x‖
        ≤ C * (1 + ‖x‖) ^ N * ‖φ x‖ :=
          mul_le_mul_of_nonneg_right (hf x) (norm_nonneg _)
      _ ≤ C * 2 ^ N * ‖φ x‖ + C * 2 ^ N * (‖x‖ ^ N * ‖φ x‖) := by
          -- Use: (a+b)^n ≤ 2^(n-1) * (a^n + b^n) ≤ 2^n * (a^n + b^n)
          have h_add_pow := add_pow_le (zero_le_one : (0:ℝ) ≤ 1) (norm_nonneg x) N
          simp only [one_pow] at h_add_pow
          have h2 : (2 : ℝ) ^ (N - 1) ≤ 2 ^ N :=
            pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (Nat.sub_le N 1)
          have hφ := norm_nonneg (φ x)
          have hxN := pow_nonneg (norm_nonneg x) N
          -- Chain: (1+‖x‖)^N ≤ 2^(N-1)*(1+‖x‖^N) ≤ 2^N*(1+‖x‖^N)
          have h3 : (1 + ‖x‖) ^ N ≤ 2 ^ N * (1 + ‖x‖ ^ N) :=
            h_add_pow.trans (mul_le_mul_of_nonneg_right h2 (by linarith))
          -- So C*(1+‖x‖)^N*‖φ x‖ ≤ C*2^N*(1+‖x‖^N)*‖φ x‖
          -- = C*2^N*‖φ x‖ + C*2^N*‖x‖^N*‖φ x‖
          nlinarith [mul_le_mul_of_nonneg_right
            (mul_le_mul_of_nonneg_left h3 hC) hφ]

/-- Every continuous function of at most polynomial growth defines a tempered distribution
    T_f(φ) = ∫ f(x) φ(x) dx.

The integral converges because φ ∈ S(ℝⁿ) decreases faster than any
polynomial while f grows at most polynomially. Continuity follows from
seminorm estimates on S(ℝⁿ). -/
noncomputable def ofFunction (f : EuclideanSpace ℝ (Fin n) → ℝ) (hcont : Continuous f)
    (hgrowth : ∃ (C : ℝ) (N : ℕ), ∀ x, ‖f x‖ ≤ C * (1 + ‖x‖) ^ N) :
    TemperedDistribution n :=
  let C := hgrowth.choose
  let N := hgrowth.choose_spec.choose
  let hf := hgrowth.choose_spec.choose_spec
  have hC : 0 ≤ C := by
    have h0 := (norm_nonneg (f 0)).trans (hf 0)
    have hpow : (0 : ℝ) < (1 + ‖(0 : EuclideanSpace ℝ (Fin n))‖) ^ N := by positivity
    exact nonneg_of_mul_nonneg_left h0 hpow
  SchwartzMap.mkCLMtoNormedSpace
    (fun φ => ∫ x, f x * φ x)
    (fun φ ψ => by
      simp only [SchwartzMap.add_apply, mul_add]
      exact MeasureTheory.integral_add
        (ofFunction_integrable hcont hC hf φ) (ofFunction_integrable hcont hC hf ψ))
    (fun a φ => by
      simp only [SchwartzMap.smul_apply, smul_eq_mul, RingHom.id_apply]
      rw [show (fun x => f x * (a * φ x)) = (fun x => a * (f x * φ x)) from by
        ext x; ring]
      exact MeasureTheory.integral_const_mul a _)
    (by
      -- Need: ∃ s C', 0 ≤ C' ∧ ∀ φ, ‖∫ f φ‖ ≤ C' * s.sup seminorm φ.
      -- We follow the integralCLM pattern (Basic.lean:1109-1124) with extra
      -- (1+‖x‖)^N factor from the polynomial growth of f.
      -- Key bound: ‖f x * φ x‖ ≤ C * (1+‖x‖)^N * ‖φ x‖
      --   ≤ C * (1+‖x‖)^(-l) * 2^(N+l) * sup seminorm φ
      -- where l = integrablePower(volume).
      set μ : MeasureTheory.Measure (EuclideanSpace ℝ (Fin n)) := MeasureTheory.volume
      set l := μ.integrablePower
      set m : ℕ × ℕ := (N + l, 0)
      use Finset.Iic m
      use C * 2 ^ (N + l) *
        ∫ x : EuclideanSpace ℝ (Fin n), (1 + ‖x‖) ^ (-(l : ℝ)) ∂μ
      refine ⟨by positivity, fun φ => ?_⟩
      -- Pointwise bound: each ‖f x * φ x‖ is controlled by seminorms times
      -- an integrable factor (1+‖x‖)^(-l).
      have h' : ∀ x : EuclideanSpace ℝ (Fin n),
          ‖f x * φ x‖ ≤ (1 + ‖x‖) ^ (-(l : ℝ)) *
            (C * 2 ^ (N + l) *
              ((Finset.Iic m).sup (fun p => SchwartzMap.seminorm ℝ p.1 p.2) φ)) := by
        intro x
        have hx_pos : (0 : ℝ) < 1 + ‖x‖ := by positivity
        rw [norm_mul]
        -- ‖f x‖ * ‖φ x‖ ≤ C * (1+‖x‖)^N * ‖φ x‖
        have hfx : ‖f x‖ * ‖φ x‖ ≤ C * (1 + ‖x‖) ^ N * ‖φ x‖ :=
          mul_le_mul_of_nonneg_right (hf x) (norm_nonneg _)
        -- (1+‖x‖)^(N+l) * ‖φ x‖ ≤ 2^(N+l) * sup seminorm φ
        have h_sem := SchwartzMap.one_add_le_sup_seminorm_apply (𝕜 := ℝ)
          (m := m) (k := N + l) (n := 0) le_rfl le_rfl φ x
        rw [norm_iteratedFDeriv_zero] at h_sem
        -- Factor: (1+‖x‖)^N = (1+‖x‖)^(N+l) * (1+‖x‖)^(-l)
        have h_factor : (1 + ‖x‖) ^ N =
            (1 + ‖x‖) ^ (N + l) * (1 + ‖x‖) ^ (-(l : ℝ)) := by
          rw [← Real.rpow_natCast (1 + ‖x‖) (N + l), ← Real.rpow_natCast (1 + ‖x‖) N,
            ← Real.rpow_add hx_pos]
          congr 1; push_cast; ring
        calc ‖f x‖ * ‖φ x‖ ≤ C * (1 + ‖x‖) ^ N * ‖φ x‖ := hfx
          _ = C * ((1 + ‖x‖) ^ (N + l) * (1 + ‖x‖) ^ (-(l : ℝ))) * ‖φ x‖ := by
              rw [h_factor]
          _ = (1 + ‖x‖) ^ (-(l : ℝ)) * (C * ((1 + ‖x‖) ^ (N + l) * ‖φ x‖)) := by
              ring
          _ ≤ (1 + ‖x‖) ^ (-(l : ℝ)) *
                (C * (2 ^ (N + l) *
                  (Finset.Iic m).sup (fun p => SchwartzMap.seminorm ℝ p.1 p.2) φ)) := by
              apply mul_le_mul_of_nonneg_left _ (by positivity)
              exact mul_le_mul_of_nonneg_left h_sem hC
          _ = (1 + ‖x‖) ^ (-(l : ℝ)) *
                (C * 2 ^ (N + l) *
                  (Finset.Iic m).sup (fun p => SchwartzMap.seminorm ℝ p.1 p.2) φ) := by
              ring
      -- Now integrate
      calc ‖∫ x, f x * φ x‖
          ≤ ∫ x, ‖f x * φ x‖ := MeasureTheory.norm_integral_le_integral_norm _
        _ ≤ ∫ x, (1 + ‖x‖) ^ (-(l : ℝ)) *
              (C * 2 ^ (N + l) *
                (Finset.Iic m).sup (fun p => SchwartzMap.seminorm ℝ p.1 p.2) φ) := by
            apply MeasureTheory.integral_mono
            · exact (ofFunction_integrable hcont hC hf φ).norm
            · exact (μ.integrable_pow_neg_integrablePower).mul_const _
            · exact h'
        _ = C * 2 ^ (N + l) *
              (∫ x : EuclideanSpace ℝ (Fin n), (1 + ‖x‖) ^ (-(l : ℝ)) ∂μ) *
              (Finset.Iic m).sup (fun p => SchwartzMap.seminorm ℝ p.1 p.2) φ := by
            rw [MeasureTheory.integral_mul_const]
            ring
        _ = _ := by
            change _ = C * 2 ^ (N + l) *
              (∫ x : EuclideanSpace ℝ (Fin n), (1 + ‖x‖) ^ (-(l : ℝ)) ∂μ) *
              (Finset.Iic m).sup (fun p => SchwartzMap.seminorm ℝ p.1 p.2) φ
            ring)

/-- The derivative of a tempered distribution: (∂T/∂xᵢ)(φ) = -T(∂φ/∂xᵢ).

Differentiation in the i-th coordinate direction is a continuous linear map
on Schwartz space (Mathlib's `lineDerivOpCLM`), so the distributional derivative
is defined by precomposition with its negation. -/
noncomputable def deriv (T : TemperedDistribution n) (i : Fin n) : TemperedDistribution n :=
  T.comp (-(LineDeriv.lineDerivOpCLM ℝ (SchwartzSpace n)
    (EuclideanSpace.single i (1 : ℝ))))

end TemperedDistribution

/-! ## Complex Tempered Distributions via Mathlib

The Fourier transform on tempered distributions requires complex-valued Schwartz
functions as test functions, because the Fourier kernel e^{-2πi⟨x,ξ⟩} is complex.
Mathlib provides the correct framework:

  `TemperedDistribution E F = 𝓢(E, ℂ) →Lₚₜ[ℂ] F`

with Fourier transform as an automorphism (`instFourierTransform`, `instFourierPair`).

The PhysProof types `TemperedDistribution n` and `TemperedDistributionC n` use
real-valued Schwartz functions `𝓢(ℝⁿ, ℝ)` as domain, which is incompatible
with the Fourier transform (it does not preserve `𝓢(ℝⁿ, ℝ)`). For Fourier
analysis, downstream code (WightmanAxioms, ScalarField) should use Mathlib's
`TemperedDistribution (EuclideanSpace ℝ (Fin n)) ℂ` directly.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
  Thm IX.2 (Fourier transform as automorphism of S'). -/

open scoped SchwartzMap

/-- Complex tempered distributions on ℝⁿ via Mathlib's framework.

This is the mathematically correct type for Fourier analysis on distributions:
  𝓢'(ℝⁿ, ℂ) = 𝓢(ℝⁿ, ℂ) →Lₚₜ[ℂ] ℂ

The Fourier transform is an automorphism of this space via Mathlib's
`TemperedDistribution.instFourierTransform`. -/
abbrev MathTemperedDistributionC (n : ℕ) : Type :=
  _root_.TemperedDistribution (EuclideanSpace ℝ (Fin n)) ℂ

/-- The Fourier transform on complex tempered distributions.

Defined by duality: ⟨𝓕T, φ⟩ = ⟨T, 𝓕φ⟩ for φ ∈ 𝓢(ℝⁿ, ℂ).
This is sorry-free, using Mathlib's `instFourierTransform` instance. -/
noncomputable def MathTemperedDistributionC.fourier {n : ℕ}
    (T : MathTemperedDistributionC n) : MathTemperedDistributionC n :=
  FourierTransform.fourier T

/-- The inverse Fourier transform on complex tempered distributions.
Sorry-free via Mathlib. -/
noncomputable def MathTemperedDistributionC.fourierInv {n : ℕ}
    (T : MathTemperedDistributionC n) : MathTemperedDistributionC n :=
  FourierTransform.fourierInv T

/-- The Fourier transform is involutive on tempered distributions:
𝓕⁻¹(𝓕 T) = T. Sorry-free via Mathlib's `instFourierPair`. -/
theorem MathTemperedDistributionC.fourierInv_fourier {n : ℕ}
    (T : MathTemperedDistributionC n) :
    FourierTransform.fourierInv (FourierTransform.fourier T) = T :=
  FourierTransform.fourierInv_fourier_eq T

/-- 𝓕(𝓕⁻¹ T) = T. Sorry-free via Mathlib's `instFourierInvPair`. -/
theorem MathTemperedDistributionC.fourier_fourierInv {n : ℕ}
    (T : MathTemperedDistributionC n) :
    FourierTransform.fourier (FourierTransform.fourierInv T) = T :=
  FourierTransform.fourier_fourierInv_eq T

/-! ## Note on TemperedDistribution.fourierTransform (removed)

The original `TemperedDistribution.fourierTransform` had type
`TemperedDistribution n → TemperedDistribution n`, but this is
mathematically wrong: the Fourier kernel e^{-2πi⟨x,ξ⟩} is complex-valued,
so 𝓕 does NOT preserve `𝓢(ℝⁿ, ℝ)`. The duality pairing
`⟨𝓕T, φ⟩ = ⟨T, 𝓕φ⟩` cannot type-check when T acts on real Schwartz
functions and 𝓕φ is complex-valued.

**Use `MathTemperedDistributionC.fourier`** (defined above) instead,
which uses Mathlib's `TemperedDistribution E F` with complex Schwartz
functions as test functions and has a sorry-free Fourier transform.

Reference: Reed & Simon Vol. I, Thm IX.2. -/

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry TemperedDistribution.delta
assert_no_sorry TemperedDistribution.deriv
assert_no_sorry TemperedDistribution.ofFunction
assert_no_sorry TemperedDistribution.ofFunction_integrable
assert_no_sorry MathTemperedDistributionC.fourier
assert_no_sorry MathTemperedDistributionC.fourierInv
assert_no_sorry MathTemperedDistributionC.fourierInv_fourier
assert_no_sorry MathTemperedDistributionC.fourier_fourierInv
end PhysProof
-- ============================================================
