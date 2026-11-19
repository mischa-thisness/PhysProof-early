/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1062).
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import Mathlib.Analysis.Calculus.BumpFunction.InnerProduct
import Mathlib.Analysis.Calculus.Deriv.Star
import Mathlib.Analysis.InnerProductSpace.Orthonormal
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import PhysProof.Physics.Quantum.HarmonicOscillator
import PhysProof.Analysis.Measure.RapidDecreaseNuclear
import PhysProof.Util.AssertPureKernel

/-!
# Hermite coefficients of a Schwartz function decay rapidly

Expand a test function in the eigenstates `φₙ = hermiteFunction n` of the quantum harmonic
oscillator (`HarmonicOscillator.lean`). This module proves that the coefficients
`cₙ(f) = ∫ conj (φₙ x) f x dx` of a Schwartz function `f` fall faster than every power of `n`,
and that they do so continuously in `f`: the coefficient map is a continuous linear map from
real Schwartz space `𝓢(ℝ, ℝ)` into the rapidly decreasing sequence space `s` of
`RapidDecreaseNuclear.lean`. This is the forward half of the classical identification
`𝓢(ℝ) ≅ s`; the backward half is not proved here (see "Scope").

## The mechanism

The annihilation operator `A f = (x f + f′)/√2` is a continuous linear map of `𝓢(ℝ, ℂ)`
(`annihilationCLM`, built from Mathlib's `smulLeftCLM` and `derivCLM`), and so is the creation
operator `A† f = (x f − f′)/√2` (`creationCLM`). One integration by parts moves the ladder from
the eigenstate onto the test function:

* `hermiteCoeff_succ`: `√(n+1) · c_{n+1}(f) = cₙ(A f)`;
* `hermiteCoeff_creation`: `cₙ(A† f) = √n · c_{n−1}(f)` (for `n = 0` the factor `√0 = 0`).

Hence the number operator `N = A†A` acts on coefficients by multiplication,
`cₙ(N f) = n · cₙ(f)` (`hermiteCoeff_number`), and for `L = N + 1` (`numberPlusOneCLM`, which
equals `f ↦ (x² f − f″ + f)/2`, the oscillator Hamiltonian plus `1/2`, by `numberPlusOneCLM_apply`)

  `cₙ(Lᵏ f) = (n+1)ᵏ · cₙ(f)`   (`hermiteCoeff_numberPlusOne_pow`).

Bessel's inequality for the orthonormal family `φₙ` in `L²(ℝ)` (`bessel_hermiteCoeff`) applied
to `Lᵏ f` then gives

  `∑ₙ ((n+1)ᵏ |cₙ(f)|)² ≤ ‖Lᵏ f‖²_{L²}`   (`tsum_weighted_hermiteCoeff_le`),

and `f ↦ Lᵏ f ↦ Lᵏ f ∈ L²` is a composition of continuous linear maps of Schwartz space and
Mathlib's `toLpCLM`. That bounds each seminorm `rapidSeminorm k` of `s` by a continuous seminorm
of `𝓢(ℝ, ℝ)`, which is exactly continuity (`hermiteSeq`).

No pointwise or Gaussian-envelope bound on `φₙ` is re-derived or invoked in this module. Here
the membership `φₙ ∈ L²` is read off from the in-tree normalization theorem
`hermiteFunction_orthonormal` (`∫ |φₙ|² = 1`): in Lean a non-integrable function integrates to
`0`, so a normalization integral equal to `1` forces integrability
(`integrable_conj_hermiteFunction_mul_self`). Every product `conj φₙ · g` with `g` Schwartz is
integrable as an `L²` inner product (`integrable_conj_hermiteFunction_mul`). This is a statement
about this module's own steps, not about the whole dependency closure:
`hermiteFunction_orthonormal` is itself proved in `HarmonicOscillator.lean` through
`creation_annihilation_L2_adjoint` and `hermiteFunction_product_integrable`, which use that
file's private `hermiteFunction_gaussian_envelope`. So the envelope remains a transitive
dependency of `memLp_hermiteFunction`, `orthonormal_hermiteL2`, the Bessel bounds and
`hermiteSeq`; what this module avoids is re-proving or restating it.

## Main definitions

* `hermiteCoeff n f = ∫ conj (φₙ x) · f x` for `f : 𝓢(ℝ, ℂ)`; `hermiteCoeffCLM n` is the same
  functional as a continuous `ℂ`-linear map (`hermiteCoeffCLM_apply`).
* `mulXCLM`, `annihilationCLM`, `creationCLM`, `numberCLM`, `numberPlusOneCLM`: continuous
  `ℂ`-linear maps `𝓢(ℝ, ℂ) → 𝓢(ℝ, ℂ)`, with pointwise formulas `*_apply`.
* `hermiteL2 n`: `φₙ` as an element of `L²(ℝ, ℂ)`; `orthonormal_hermiteL2`.
* `complexifyCLM : 𝓢(ℝ, ℝ) →L[ℝ] 𝓢(ℝ, ℂ)` and `hermiteCoeffReal n f = ∫ Re (φₙ x) · f x`.
* `hermiteSeq : 𝓢(ℝ, ℝ) →L[ℝ] RapidDecrease`, `(hermiteSeq f).seq n = ∫ Re (φₙ x) · f x`.

## Main results

* `conj_hermiteFunction`: `φₙ` is real-valued (re-proved here; the in-tree version
  `hermiteFunction_conj` in `HarmonicOscillator.lean` is private). Consequently
  `hermiteCoeff n (complexifyCLM f) = hermiteCoeffReal n f` (`hermiteCoeff_complexify`): taking
  the real part in `hermiteCoeffReal` discards nothing.
* `hermiteFunction_deriv`: `φₙ′ = √2 √n φ_{n−1} − x φₙ` for every `n` (natural subtraction;
  the `n = 0` case is `φ₀′ = −x φ₀`).
* `hermiteCoeff_succ`, `hermiteCoeff_creation`, `hermiteCoeff_number`,
  `hermiteCoeff_numberPlusOne_pow` (the ladder identities above).
* `bessel_hermiteCoeff`, `summable_hermiteCoeff_sq`, `tsum_hermiteCoeff_sq_le` (Bessel).
* `summable_weighted_hermiteCoeff k f`, `tsum_weighted_hermiteCoeff_le`, for every `k`.
* `hermiteCoeff_decay`, `norm_hermiteCoeff_le_div`, `abs_hermiteSeq_seq_le_div`: the pointwise
  form `|cₙ(f)| ≤ ‖Lᵏ f‖_{L²} / (n+1)ᵏ` for every `k` and `n`.
* `hermiteSeq` (continuous linear), `rapidSeminorm_hermiteSeq_le`, `continuous_hermiteSeq`.

## Controls

* Positive instantiation: `bumpSchwartz` is a smooth compactly supported bump (Mathlib's
  `ContDiffBump`), and `hermiteSeq_bumpSchwartz_seq_zero_pos` proves its zeroth coefficient is
  strictly positive, so `hermiteSeq_ne_zero`: the map is not the zero map.
  `hermiteCoeff_creation_pow_bumpC_ne_zero m` shows that for every `m` the test function
  `(A†)ᵐ bump` has a nonzero `m`-th coefficient, so at every index the decay bounds constrain a
  coefficient that is actually nonzero.
* Negative controls (mutants that must fail, proved false as theorems):
  `not_hermiteCoeff_succ_creation` (the ladder identity with `A†` in place of `A` is false: the
  sign in the integration by parts is load-bearing), and `not_hermiteCoeff_number_succ` (the
  off-by-one eigenvalue `cₙ(N f) = (n+1) cₙ(f)` is false).

## Scope and what is not proved

* Forward map only. Not proved: injectivity or surjectivity of `hermiteSeq`, continuity of an
  inverse, the isomorphism `𝓢(ℝ) ≅ s`, or Parseval's identity. The bound uses Bessel's
  inequality, so it is `≤`, not `=`; completeness of the Hermite basis is not used.
* The bounding seminorm is `f ↦ ‖Lᵏ (complexifyCLM f)‖_{L²}`; it is continuous on `𝓢(ℝ, ℝ)`
  (that is what continuity needs), but it is not identified with an explicit finite sum of
  Schwartz seminorms, and no explicit constant is computed.
* `𝓢′(ℝ)`, white noise on `𝓢′(ℝ)`, the free field and Yang–Mills are not touched.
  `RapidDecreaseWhiteNoise.lean` constructs discrete white noise on `s′`; transporting it to
  `𝓢′(ℝ)` would need the inverse direction or at least the dual of `hermiteSeq` with its
  measure-theoretic properties, which are not proved here.
* `hermiteFunction n` is used as defined in `HarmonicOscillator.lean` (ladder recursion); it is
  not shown here to be a Schwartz function. The Hermite coefficient is defined by an integral
  against `φₙ` as a function, and all integrability in this module comes from `L²` membership.
  That membership rests on `hermiteFunction_orthonormal`, whose in-tree proof uses the private
  Gaussian envelope of `HarmonicOscillator.lean`; the development does not stand without it.
* The `L²` facts (`memLp_hermiteFunction`, `hermiteL2`, `orthonormal_hermiteL2`) are
  re-derived locally from public lemmas of `HarmonicOscillator.lean`; equivalent statements may
  exist in other session-1062 branches that were not on `main` when this module was written.
-/

noncomputable section

open MeasureTheory SchwartzMap
open scoped ComplexConjugate InnerProductSpace

namespace PhysProof.HermiteRapidDecrease

/-! ### Hermite functions: regularity, derivative, real-valuedness -/

/-- Each Hermite function is differentiable (it is smooth, `hermiteFunction_contDiff`). -/
theorem hermiteFunction_differentiable (n : ℕ) : Differentiable ℝ (hermiteFunction n) :=
  (hermiteFunction_contDiff n (k := 1)).differentiable (by decide)

/-- Each Hermite function is continuous. -/
theorem hermiteFunction_continuous (n : ℕ) : Continuous (hermiteFunction n) :=
  (hermiteFunction_differentiable n).continuous

/-- **Derivative of `φₙ` for every `n`:** `φₙ′(x) = √2 √n φ_{n−1}(x) − x φₙ(x)`, with natural
subtraction `n − 1`. For `n = 0` the first term vanishes (`√0 = 0`) and this is `φ₀′ = −x φ₀`,
read off from `annihilationOp_vacuum`; for `n ≥ 1` it is `hermiteFunction_succ_deriv`. -/
theorem hermiteFunction_deriv (n : ℕ) (x : ℝ) :
    deriv (hermiteFunction n) x =
      ((Real.sqrt 2 * Real.sqrt n : ℝ) : ℂ) * hermiteFunction (n - 1) x -
        (x : ℂ) * hermiteFunction n x := by
  cases n with
  | zero =>
    have h := annihilationOp_vacuum x
    simp only [annihilationOp, positionOp, momentumOp, Complex.real_smul] at h
    have hI : Complex.I * (-Complex.I * deriv (hermiteFunction 0) x) =
        deriv (hermiteFunction 0) x := by
      rw [← mul_assoc, mul_neg, Complex.I_mul_I, neg_neg, one_mul]
    rw [hI] at h
    have hne : ((1 / Real.sqrt 2 : ℝ) : ℂ) ≠ 0 := by
      have : (1 / Real.sqrt 2 : ℝ) ≠ 0 := by positivity
      exact_mod_cast this
    have h2 := (mul_eq_zero.mp h).resolve_left hne
    simp only [Nat.cast_zero, Real.sqrt_zero, mul_zero, Complex.ofReal_zero, zero_mul, zero_sub]
    linear_combination h2
  | succ m =>
    rw [hermiteFunction_succ_deriv m x, Nat.add_sub_cancel]

/-- **Creation on eigenstates:** `√(n+1) φ_{n+1} = (x φₙ − φₙ′)/√2`, the defining recursion of
`hermiteFunction` with the constant moved across. -/
theorem sqrt_succ_mul_hermiteFunction_succ (n : ℕ) (x : ℝ) :
    ((Real.sqrt ((n : ℝ) + 1) : ℝ) : ℂ) * hermiteFunction (n + 1) x =
      ((1 / Real.sqrt 2 : ℝ) : ℂ) *
        ((x : ℂ) * hermiteFunction n x - deriv (hermiteFunction n) x) := by
  have hs : Real.sqrt ((n : ℝ) + 1) ≠ 0 := (Real.sqrt_pos.mpr (by positivity)).ne'
  have hI : Complex.I * (-Complex.I * deriv (hermiteFunction n) x) =
      deriv (hermiteFunction n) x := by
    rw [← mul_assoc, mul_neg, Complex.I_mul_I, neg_neg, one_mul]
  simp only [hermiteFunction, creationOp, positionOp, momentumOp, Complex.real_smul, hI]
  rw [← mul_assoc, ← Complex.ofReal_mul]
  push_cast
  rw [mul_one_div_cancel (by exact_mod_cast hs), one_mul]

/-- **Annihilation on eigenstates:** `√n φ_{n−1} = (x φₙ + φₙ′)/√2` for every `n` (both sides
vanish at `n = 0`). -/
theorem sqrt_mul_hermiteFunction_pred (n : ℕ) (x : ℝ) :
    ((Real.sqrt n : ℝ) : ℂ) * hermiteFunction (n - 1) x =
      ((1 / Real.sqrt 2 : ℝ) : ℂ) *
        ((x : ℂ) * hermiteFunction n x + deriv (hermiteFunction n) x) := by
  rw [hermiteFunction_deriv]
  have h2 : ((Real.sqrt 2 : ℝ) : ℂ) ≠ 0 := by
    have : Real.sqrt 2 ≠ 0 := by positivity
    exact_mod_cast this
  push_cast
  field_simp
  ring

/-- **The Hermite functions are real-valued:** `conj (φₙ x) = φₙ x`. Induction on `n`: `φ₀` is a
real Gaussian, and if `φₖ` is real-valued then so is `φₖ′` (the derivative of `star ∘ φₖ = φₖ`
is `star (φₖ′)`), hence so is `φ_{k+1} = (x φₖ − φₖ′)/√(2(k+1))`. Re-proved here because the
in-tree `hermiteFunction_conj` is private. -/
theorem conj_hermiteFunction (n : ℕ) (x : ℝ) :
    conj (hermiteFunction n x) = hermiteFunction n x := by
  induction n generalizing x with
  | zero =>
    simp only [hermiteFunction, map_mul, Complex.conj_ofReal, ← Complex.exp_conj, map_neg,
      map_div₀, map_pow, map_ofNat]
  | succ k ih =>
    have hfun : (fun y => star (hermiteFunction k y)) = hermiteFunction k := funext ih
    have hd : conj (deriv (hermiteFunction k) x) = deriv (hermiteFunction k) x := by
      have h1 := ((hermiteFunction_differentiable k x).hasDerivAt).star
      rw [hfun] at h1
      exact h1.deriv.symm
    simp only [hermiteFunction, creationOp, positionOp, momentumOp, Complex.real_smul, map_mul,
      map_sub, Complex.conj_ofReal, Complex.conj_I, map_neg, ih x, hd]
    ring

/-- `φₙ x` equals the real number `Re (φₙ x)`, viewed in `ℂ`. -/
theorem hermiteFunction_eq_ofReal_re (n : ℕ) (x : ℝ) :
    hermiteFunction n x = ((hermiteFunction n x).re : ℂ) :=
  (Complex.conj_eq_iff_re.mp (conj_hermiteFunction n x)).symm

/-! ### `φₙ` in `L²(ℝ)` -/

/-- `|φₙ|²` is integrable. If it were not, its integral would be `0` by Lean's convention for
non-integrable functions, contradicting the in-tree normalization `∫ conj φₙ · φₙ = 1`
(`hermiteFunction_orthonormal`). That theorem's own proof in `HarmonicOscillator.lean` goes
through the private Gaussian envelope `hermiteFunction_gaussian_envelope`, so the envelope is a
transitive dependency here; this proof only avoids invoking it directly. -/
theorem integrable_conj_hermiteFunction_mul_self (n : ℕ) :
    Integrable (fun x => conj (hermiteFunction n x) * hermiteFunction n x) := by
  by_contra h
  have h1 := hermiteFunction_orthonormal n n
  rw [integral_undef h] at h1
  simp at h1

/-- `φₙ ∈ L²(ℝ, ℂ)`. -/
theorem memLp_hermiteFunction (n : ℕ) : MemLp (hermiteFunction n) 2 := by
  have hm : AEStronglyMeasurable (hermiteFunction n) volume :=
    (hermiteFunction_continuous n).aestronglyMeasurable
  rw [memLp_two_iff_integrable_sq_norm hm]
  refine (integrable_conj_hermiteFunction_mul_self n).norm.congr ?_
  exact Filter.Eventually.of_forall fun x => by simp [sq]

/-- `φₙ` as an element of `L²(ℝ, ℂ)`. -/
def hermiteL2 (n : ℕ) : Lp ℂ 2 (volume : Measure ℝ) := (memLp_hermiteFunction n).toLp _

theorem coeFn_hermiteL2 (n : ℕ) : hermiteL2 n =ᵐ[volume] hermiteFunction n :=
  (memLp_hermiteFunction n).coeFn_toLp

/-- The `L²` inner product against `φₙ` is the integral against `conj φₙ`. -/
theorem inner_hermiteL2_eq_integral (n : ℕ) (g : Lp ℂ 2 (volume : Measure ℝ)) :
    ⟪hermiteL2 n, g⟫_ℂ = ∫ x, conj (hermiteFunction n x) * g x := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [coeFn_hermiteL2 n] with x hx
  rw [hx, RCLike.inner_apply']

/-- **The Hermite functions are orthonormal in `L²(ℝ, ℂ)`** (the in-tree integral identity
`hermiteFunction_orthonormal`, transported to `Lp`). -/
theorem orthonormal_hermiteL2 : Orthonormal ℂ hermiteL2 := by
  rw [orthonormal_iff_ite]
  intro m n
  rw [inner_hermiteL2_eq_integral, ← hermiteFunction_orthonormal m n]
  refine integral_congr_ae ?_
  filter_upwards [coeFn_hermiteL2 n] with x hx
  rw [hx]

/-! ### The Hermite coefficient of a Schwartz function -/

/-- **The `n`-th Hermite coefficient** `cₙ(f) = ∫ conj (φₙ x) · f x dx` of `f : 𝓢(ℝ, ℂ)`. -/
def hermiteCoeff (n : ℕ) (f : 𝓢(ℝ, ℂ)) : ℂ := ∫ x, conj (hermiteFunction n x) * f x

/-- `cₙ(f) = ⟪φₙ, f⟫_{L²}`. -/
theorem hermiteCoeff_eq_inner (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n f = ⟪hermiteL2 n, f.toLp 2⟫_ℂ := by
  rw [inner_hermiteL2_eq_integral, hermiteCoeff]
  refine integral_congr_ae ?_
  filter_upwards [f.coeFn_toLp 2] with x hx
  rw [hx]

/-- `cₙ` as a continuous `ℂ`-linear functional on `𝓢(ℝ, ℂ)`: `⟪φₙ, ·⟫ ∘ toLp`. -/
def hermiteCoeffCLM (n : ℕ) : 𝓢(ℝ, ℂ) →L[ℂ] ℂ :=
  (innerSL ℂ (hermiteL2 n)).comp (toLpCLM ℂ ℂ 2 (volume : Measure ℝ))

theorem hermiteCoeffCLM_apply (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeffCLM n f = hermiteCoeff n f := by
  rw [hermiteCoeff_eq_inner]
  rfl

theorem hermiteCoeff_add (n : ℕ) (f g : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n (f + g) = hermiteCoeff n f + hermiteCoeff n g := by
  simp only [← hermiteCoeffCLM_apply, map_add]

theorem hermiteCoeff_smul (n : ℕ) (c : ℂ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n (c • f) = c * hermiteCoeff n f := by
  simp only [← hermiteCoeffCLM_apply, map_smul, smul_eq_mul]

/-- `conj φₙ · g` is integrable for every Schwartz `g` (an `L²` inner product integrand). -/
theorem integrable_conj_hermiteFunction_mul (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    Integrable (fun x => conj (hermiteFunction n x) * f x) := by
  refine (L2.integrable_inner (𝕜 := ℂ) (hermiteL2 n) (f.toLp 2)).congr ?_
  filter_upwards [coeFn_hermiteL2 n, f.coeFn_toLp 2] with x h1 h2
  rw [h1, h2, RCLike.inner_apply']

/-! ### Ladder operators on Schwartz space -/

/-- Multiplication by `x` on `𝓢(ℝ, ℂ)` (Mathlib's `smulLeftCLM` with the temperate-growth
function `ofReal`). -/
def mulXCLM : 𝓢(ℝ, ℂ) →L[ℂ] 𝓢(ℝ, ℂ) := smulLeftCLM ℂ Complex.ofReal

theorem mulXCLM_apply (f : 𝓢(ℝ, ℂ)) (x : ℝ) : mulXCLM f x = (x : ℂ) * f x := by
  simp [mulXCLM, smulLeftCLM_apply_apply Complex.hasTemperateGrowth_ofReal]

/-- **The annihilation operator on Schwartz space:** `A f = (x f + f′)/√2`, a continuous
`ℂ`-linear map `𝓢(ℝ, ℂ) → 𝓢(ℝ, ℂ)`. -/
def annihilationCLM : 𝓢(ℝ, ℂ) →L[ℂ] 𝓢(ℝ, ℂ) :=
  ((1 / Real.sqrt 2 : ℝ) : ℂ) • (mulXCLM + derivCLM ℂ ℂ)

/-- **The creation operator on Schwartz space:** `A† f = (x f − f′)/√2`. -/
def creationCLM : 𝓢(ℝ, ℂ) →L[ℂ] 𝓢(ℝ, ℂ) :=
  ((1 / Real.sqrt 2 : ℝ) : ℂ) • (mulXCLM - derivCLM ℂ ℂ)

theorem annihilationCLM_apply (f : 𝓢(ℝ, ℂ)) (x : ℝ) :
    annihilationCLM f x = ((1 / Real.sqrt 2 : ℝ) : ℂ) * ((x : ℂ) * f x + deriv f x) := by
  simp [annihilationCLM, mulXCLM_apply, mul_add]

theorem creationCLM_apply (f : 𝓢(ℝ, ℂ)) (x : ℝ) :
    creationCLM f x = ((1 / Real.sqrt 2 : ℝ) : ℂ) * ((x : ℂ) * f x - deriv f x) := by
  simp [creationCLM, mulXCLM_apply]

/-- `conj φₙ′ · f` is integrable for Schwartz `f`: by `hermiteFunction_deriv` it is a
combination of `conj φ_{n−1} · f` and `conj φₙ · (x f)`. -/
theorem integrable_conj_deriv_hermiteFunction_mul (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    Integrable (fun x => conj (deriv (hermiteFunction n) x) * f x) := by
  have h1 := (integrable_conj_hermiteFunction_mul (n - 1) f).const_mul
    ((Real.sqrt 2 * Real.sqrt n : ℝ) : ℂ)
  have h2 := integrable_conj_hermiteFunction_mul n (mulXCLM f)
  refine (h1.sub h2).congr (Filter.Eventually.of_forall fun x => ?_)
  simp only [Pi.sub_apply, hermiteFunction_deriv, map_sub, map_mul, Complex.conj_ofReal,
    mulXCLM_apply]
  ring

/-- **Integration by parts against `φₙ`:** `∫ conj φₙ · f′ = −∫ conj φₙ′ · f` for Schwartz `f`
(Mathlib's `integral_mul_deriv_eq_deriv_mul_of_integrable`; all three products are
integrable, so no boundary term). -/
theorem integral_conj_hermiteFunction_mul_deriv (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    ∫ x, conj (hermiteFunction n x) * deriv f x =
      -∫ x, conj (deriv (hermiteFunction n) x) * f x := by
  have hu : ∀ x, HasDerivAt (fun y => star (hermiteFunction n y))
      (star (deriv (hermiteFunction n) x)) x :=
    fun x => (hermiteFunction_differentiable n x).hasDerivAt.star
  exact integral_mul_deriv_eq_deriv_mul_of_integrable (fun x _ => hu x)
    (fun x _ => f.hasDerivAt x) (integrable_conj_hermiteFunction_mul n (derivCLM ℂ ℂ f))
    (integrable_conj_deriv_hermiteFunction_mul n f) (integrable_conj_hermiteFunction_mul n f)

/-- **The ladder identity:** `√(n+1) · c_{n+1}(f) = cₙ(A f)` for every `f : 𝓢(ℝ, ℂ)`.
`⟪φ_{n+1}, f⟫ = ⟪A†φₙ, f⟫/√(n+1) = ⟪φₙ, A f⟫/√(n+1)`, the second step by
`integral_conj_hermiteFunction_mul_deriv`. -/
theorem hermiteCoeff_succ (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    ((Real.sqrt ((n : ℝ) + 1) : ℝ) : ℂ) * hermiteCoeff (n + 1) f =
      hermiteCoeff n (annihilationCLM f) := by
  set a : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
  have J1 := integrable_conj_hermiteFunction_mul n (mulXCLM f)
  have J2 := integrable_conj_hermiteFunction_mul n (derivCLM ℂ ℂ f)
  have J3 := integrable_conj_deriv_hermiteFunction_mul n f
  have hL : hermiteCoeff n (annihilationCLM f) =
      ∫ x, (a * (conj (hermiteFunction n x) * mulXCLM f x) +
        a * (conj (hermiteFunction n x) * derivCLM ℂ ℂ f x)) := by
    unfold hermiteCoeff
    congr 1; funext x
    rw [annihilationCLM_apply, mulXCLM_apply, derivCLM_apply]
    ring
  have hR : ((Real.sqrt ((n : ℝ) + 1) : ℝ) : ℂ) * hermiteCoeff (n + 1) f =
      ∫ x, (a * (conj (hermiteFunction n x) * mulXCLM f x) -
        a * (conj (deriv (hermiteFunction n) x) * f x)) := by
    unfold hermiteCoeff
    rw [← integral_const_mul]
    congr 1; funext x
    have hc := congrArg conj (sqrt_succ_mul_hermiteFunction_succ n x)
    simp only [map_mul, map_sub, Complex.conj_ofReal] at hc
    rw [mulXCLM_apply, ← mul_assoc, hc]
    ring
  rw [hL, hR, integral_add (J1.const_mul a) (J2.const_mul a),
    integral_sub (J1.const_mul a) (J3.const_mul a)]
  simp only [integral_const_mul]
  have hIBP := integral_conj_hermiteFunction_mul_deriv n f
  simp only [derivCLM_apply] at hIBP ⊢
  rw [hIBP]
  ring

/-- **The adjoint ladder identity:** `cₙ(A† f) = √n · c_{n−1}(f)` (natural subtraction; for
`n = 0` the right side is `0`). -/
theorem hermiteCoeff_creation (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n (creationCLM f) =
      ((Real.sqrt n : ℝ) : ℂ) * hermiteCoeff (n - 1) f := by
  set a : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
  have J1 := integrable_conj_hermiteFunction_mul n (mulXCLM f)
  have J2 := integrable_conj_hermiteFunction_mul n (derivCLM ℂ ℂ f)
  have J3 := integrable_conj_deriv_hermiteFunction_mul n f
  have hL : hermiteCoeff n (creationCLM f) =
      ∫ x, (a * (conj (hermiteFunction n x) * mulXCLM f x) -
        a * (conj (hermiteFunction n x) * derivCLM ℂ ℂ f x)) := by
    unfold hermiteCoeff
    congr 1; funext x
    rw [creationCLM_apply, mulXCLM_apply, derivCLM_apply]
    ring
  have hR : ((Real.sqrt n : ℝ) : ℂ) * hermiteCoeff (n - 1) f =
      ∫ x, (a * (conj (hermiteFunction n x) * mulXCLM f x) +
        a * (conj (deriv (hermiteFunction n) x) * f x)) := by
    unfold hermiteCoeff
    rw [← integral_const_mul]
    congr 1; funext x
    have hc := congrArg conj (sqrt_mul_hermiteFunction_pred n x)
    simp only [map_mul, map_add, Complex.conj_ofReal] at hc
    rw [mulXCLM_apply, ← mul_assoc, hc]
    ring
  rw [hL, hR, integral_sub (J1.const_mul a) (J2.const_mul a),
    integral_add (J1.const_mul a) (J3.const_mul a)]
  simp only [integral_const_mul]
  have hIBP := integral_conj_hermiteFunction_mul_deriv n f
  simp only [derivCLM_apply] at hIBP ⊢
  rw [hIBP]
  ring

/-- `c₀(A† f) = 0`: the creation operator has no component along the ground state. -/
theorem hermiteCoeff_zero_creation (f : 𝓢(ℝ, ℂ)) : hermiteCoeff 0 (creationCLM f) = 0 := by
  rw [hermiteCoeff_creation]; simp

/-- **The number operator** `N = A†A` on `𝓢(ℝ, ℂ)`. -/
def numberCLM : 𝓢(ℝ, ℂ) →L[ℂ] 𝓢(ℝ, ℂ) := creationCLM.comp annihilationCLM

/-- `N f = (x² f − f − f″)/2`. -/
theorem numberCLM_apply (f : 𝓢(ℝ, ℂ)) (x : ℝ) :
    numberCLM f x = (1 / 2 : ℂ) * ((x : ℂ) ^ 2 * f x - f x - deriv (deriv f) x) := by
  rw [numberCLM, ContinuousLinearMap.comp_apply, creationCLM_apply]
  set a : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
  have hA : ⇑(annihilationCLM f) = fun y : ℝ => a * ((y : ℂ) * f y + deriv f y) :=
    funext (annihilationCLM_apply f)
  have h1 : HasDerivAt (fun y : ℝ => (y : ℂ)) 1 x := by
    have := Complex.ofRealCLM.hasDerivAt (x := x)
    rwa [show Complex.ofRealCLM 1 = (1 : ℂ) from rfl] at this
  have h3 : HasDerivAt (deriv ⇑f) (deriv (deriv ⇑f) x) x := (derivCLM ℂ ℂ f).hasDerivAt x
  have hd : deriv (⇑(annihilationCLM f)) x =
      a * (1 * f x + (x : ℂ) * deriv f x + deriv (deriv f) x) := by
    rw [hA]
    exact (((h1.mul (f.hasDerivAt x)).add h3).const_mul a).deriv
  rw [hd, annihilationCLM_apply]
  have h2 : a * a = 1 / 2 := by
    rw [← Complex.ofReal_mul, div_mul_div_comm, one_mul, Real.mul_self_sqrt (by norm_num)]
    push_cast; ring
  linear_combination ((x : ℂ) ^ 2 * f x - f x - deriv (deriv f) x) * h2

/-- `cₙ(N f) = n · cₙ(f)`. -/
theorem hermiteCoeff_number (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n (numberCLM f) = (n : ℂ) * hermiteCoeff n f := by
  rw [numberCLM, ContinuousLinearMap.comp_apply, hermiteCoeff_creation]
  cases n with
  | zero => simp
  | succ m =>
    have hs : ((Real.sqrt ((m + 1 : ℕ) : ℝ) : ℝ) : ℂ) * ((Real.sqrt ((m : ℝ) + 1) : ℝ) : ℂ) =
        ((m + 1 : ℕ) : ℂ) := by
      rw [← Complex.ofReal_mul, Nat.cast_succ,
        Real.mul_self_sqrt (by positivity : (0 : ℝ) ≤ (m : ℝ) + 1)]
      push_cast; ring
    rw [Nat.add_sub_cancel, ← hermiteCoeff_succ, ← mul_assoc, hs]

/-- **The weight operator** `L = N + 1` on `𝓢(ℝ, ℂ)`. -/
def numberPlusOneCLM : 𝓢(ℝ, ℂ) →L[ℂ] 𝓢(ℝ, ℂ) := numberCLM + 1

/-- `L f = (x² f − f″ + f)/2`: the harmonic-oscillator Hamiltonian `(x² − d²/dx²)/2` plus `1/2`. -/
theorem numberPlusOneCLM_apply (f : 𝓢(ℝ, ℂ)) (x : ℝ) :
    numberPlusOneCLM f x = (1 / 2 : ℂ) * ((x : ℂ) ^ 2 * f x - deriv (deriv f) x + f x) := by
  simp only [numberPlusOneCLM, add_apply, one_apply_eq_self, numberCLM_apply]
  ring

/-- `cₙ(L f) = (n+1) · cₙ(f)`. -/
theorem hermiteCoeff_numberPlusOne (n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n (numberPlusOneCLM f) = ((n : ℂ) + 1) * hermiteCoeff n f := by
  rw [numberPlusOneCLM, add_apply, one_apply_eq_self, hermiteCoeff_add, hermiteCoeff_number]
  ring

/-- **`cₙ(Lᵏ f) = (n+1)ᵏ · cₙ(f)`** for every `k` and `n`. -/
theorem hermiteCoeff_numberPlusOne_pow (k n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    hermiteCoeff n ((numberPlusOneCLM ^ k) f) = ((n : ℂ) + 1) ^ k * hermiteCoeff n f := by
  induction k generalizing f with
  | zero => simp
  | succ k ih =>
    rw [pow_succ, mul_apply_eq_comp, ih, hermiteCoeff_numberPlusOne]
    ring

/-! ### Bessel's inequality and weighted summability -/

/-- Bessel's inequality for the Hermite family in `L²(ℝ, ℂ)` (finite sums). -/
theorem bessel_hermiteL2 (g : Lp ℂ 2 (volume : Measure ℝ)) (s : Finset ℕ) :
    ∑ n ∈ s, ‖⟪hermiteL2 n, g⟫_ℂ‖ ^ 2 ≤ ‖g‖ ^ 2 :=
  orthonormal_hermiteL2.sum_inner_products_le g

/-- **Bessel's inequality for Hermite coefficients:** `∑_{n ∈ s} |cₙ(f)|² ≤ ‖f‖²_{L²}` for
every finite `s`. -/
theorem bessel_hermiteCoeff (f : 𝓢(ℝ, ℂ)) (s : Finset ℕ) :
    ∑ n ∈ s, ‖hermiteCoeff n f‖ ^ 2 ≤ ‖f.toLp 2‖ ^ 2 := by
  have h := bessel_hermiteL2 (f.toLp 2) s
  simpa only [← hermiteCoeff_eq_inner] using h

theorem summable_hermiteCoeff_sq (f : 𝓢(ℝ, ℂ)) : Summable fun n => ‖hermiteCoeff n f‖ ^ 2 :=
  summable_of_sum_le (fun _ => sq_nonneg _) (bessel_hermiteCoeff f)

theorem tsum_hermiteCoeff_sq_le (f : 𝓢(ℝ, ℂ)) :
    ∑' n, ‖hermiteCoeff n f‖ ^ 2 ≤ ‖f.toLp 2‖ ^ 2 :=
  Real.tsum_le_of_sum_le (fun _ => sq_nonneg _) (bessel_hermiteCoeff f)

theorem norm_hermiteCoeff_numberPlusOne_pow (k n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    ‖hermiteCoeff n ((numberPlusOneCLM ^ k) f)‖ = ((n : ℝ) + 1) ^ k * ‖hermiteCoeff n f‖ := by
  rw [hermiteCoeff_numberPlusOne_pow, norm_mul, norm_pow]
  have h : ((n : ℂ) + 1) = (((n : ℝ) + 1 : ℝ) : ℂ) := by push_cast; ring
  rw [h, Complex.norm_real, Real.norm_of_nonneg (by positivity)]

/-- Weighted Bessel: `∑_{n ∈ s} ((n+1)ᵏ |cₙ(f)|)² ≤ ‖Lᵏ f‖²_{L²}`. -/
theorem bessel_weighted_hermiteCoeff (k : ℕ) (f : 𝓢(ℝ, ℂ)) (s : Finset ℕ) :
    ∑ n ∈ s, (((n : ℝ) + 1) ^ k * ‖hermiteCoeff n f‖) ^ 2 ≤
      ‖((numberPlusOneCLM ^ k) f).toLp 2‖ ^ 2 := by
  simpa only [norm_hermiteCoeff_numberPlusOne_pow] using
    bessel_hermiteCoeff ((numberPlusOneCLM ^ k) f) s

/-- **Rapid decrease, summable form:** for every `k`, `∑ₙ ((n+1)ᵏ |cₙ(f)|)² < ∞`. -/
theorem summable_weighted_hermiteCoeff (k : ℕ) (f : 𝓢(ℝ, ℂ)) :
    Summable fun n : ℕ => (((n : ℝ) + 1) ^ k * ‖hermiteCoeff n f‖) ^ 2 :=
  summable_of_sum_le (fun _ => sq_nonneg _) (bessel_weighted_hermiteCoeff k f)

/-- `∑ₙ ((n+1)ᵏ |cₙ(f)|)² ≤ ‖Lᵏ f‖²_{L²}`. -/
theorem tsum_weighted_hermiteCoeff_le (k : ℕ) (f : 𝓢(ℝ, ℂ)) :
    ∑' n : ℕ, (((n : ℝ) + 1) ^ k * ‖hermiteCoeff n f‖) ^ 2 ≤
      ‖((numberPlusOneCLM ^ k) f).toLp 2‖ ^ 2 :=
  Real.tsum_le_of_sum_le (fun _ => sq_nonneg _) (bessel_weighted_hermiteCoeff k f)

/-- **Rapid decrease, pointwise form:** `(n+1)ᵏ |cₙ(f)| ≤ ‖Lᵏ f‖_{L²}` for every `k` and `n`. -/
theorem hermiteCoeff_decay (k n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    ((n : ℝ) + 1) ^ k * ‖hermiteCoeff n f‖ ≤ ‖((numberPlusOneCLM ^ k) f).toLp 2‖ := by
  have h := bessel_weighted_hermiteCoeff k f {n}
  rw [Finset.sum_singleton] at h
  exact (pow_le_pow_iff_left₀ (by positivity) (norm_nonneg _) two_ne_zero).mp h

/-- `|cₙ(f)| ≤ ‖Lᵏ f‖_{L²} / (n+1)ᵏ`: the coefficients fall faster than every power of `n`,
with a constant depending on `f` and `k` only. -/
theorem norm_hermiteCoeff_le_div (k n : ℕ) (f : 𝓢(ℝ, ℂ)) :
    ‖hermiteCoeff n f‖ ≤ ‖((numberPlusOneCLM ^ k) f).toLp 2‖ / ((n : ℝ) + 1) ^ k := by
  rw [le_div_iff₀ (by positivity), mul_comm]
  exact hermiteCoeff_decay k n f

/-! ### Real test functions and the continuous linear map into `s` -/

/-- The inclusion `𝓢(ℝ, ℝ) → 𝓢(ℝ, ℂ)`, `f ↦ ofReal ∘ f`, as a continuous `ℝ`-linear map. -/
def complexifyCLM : 𝓢(ℝ, ℝ) →L[ℝ] 𝓢(ℝ, ℂ) := postcompCLM Complex.ofRealCLM

theorem complexifyCLM_apply (f : 𝓢(ℝ, ℝ)) (x : ℝ) : complexifyCLM f x = (f x : ℂ) := rfl

/-- The real Hermite coefficient `∫ Re (φₙ x) · f x` of a real Schwartz function. Since `φₙ` is
real-valued, it is the full coefficient (`hermiteCoeff_complexify`). -/
def hermiteCoeffReal (n : ℕ) (f : 𝓢(ℝ, ℝ)) : ℝ := ∫ x, (hermiteFunction n x).re * f x

/-- For real `f`, `cₙ(f)` is real and equals `hermiteCoeffReal n f`. -/
theorem hermiteCoeff_complexify (n : ℕ) (f : 𝓢(ℝ, ℝ)) :
    hermiteCoeff n (complexifyCLM f) = (hermiteCoeffReal n f : ℂ) := by
  rw [hermiteCoeff, hermiteCoeffReal, ← integral_complex_ofReal]
  congr 1; funext x
  rw [conj_hermiteFunction, complexifyCLM_apply]
  conv_lhs => rw [hermiteFunction_eq_ofReal_re n x]
  push_cast; ring

theorem norm_hermiteCoeff_complexify (n : ℕ) (f : 𝓢(ℝ, ℝ)) :
    ‖hermiteCoeff n (complexifyCLM f)‖ = |hermiteCoeffReal n f| := by
  rw [hermiteCoeff_complexify, Complex.norm_real, Real.norm_eq_abs]

theorem hermiteCoeffReal_add (n : ℕ) (f g : 𝓢(ℝ, ℝ)) :
    hermiteCoeffReal n (f + g) = hermiteCoeffReal n f + hermiteCoeffReal n g := by
  apply Complex.ofReal_injective
  push_cast
  rw [← hermiteCoeff_complexify, ← hermiteCoeff_complexify, ← hermiteCoeff_complexify, map_add,
    hermiteCoeff_add]

theorem hermiteCoeffReal_smul (n : ℕ) (c : ℝ) (f : 𝓢(ℝ, ℝ)) :
    hermiteCoeffReal n (c • f) = c * hermiteCoeffReal n f := by
  apply Complex.ofReal_injective
  push_cast
  rw [← hermiteCoeff_complexify, ← hermiteCoeff_complexify, map_smul]
  have h : c • complexifyCLM f = (c : ℂ) • complexifyCLM f := by
    ext x; simp [Complex.real_smul]
  rw [h, hermiteCoeff_smul]

/-- Every weighted sequence `n ↦ (n+1)ᵏ cₙ(f)` of a real Schwartz function lies in `ℓ²`: the
coefficient sequence is in `s`. -/
theorem memℓp_weight_hermiteCoeffReal (f : 𝓢(ℝ, ℝ)) (k : ℕ) :
    Memℓp (fun n => rapidWeight k n * hermiteCoeffReal n f) 2 := by
  rw [memℓp_gen_iff (by norm_num : 0 < (2 : ENNReal).toReal)]
  refine (summable_weighted_hermiteCoeff k (complexifyCLM f)).congr (fun n => ?_)
  rw [norm_hermiteCoeff_complexify, ENNReal.toReal_ofNat, Real.rpow_two, norm_mul,
    Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos (rapidWeight_pos k n)]
  rfl

/-- The coefficient map as a linear map `𝓢(ℝ, ℝ) →ₗ[ℝ] s` (continuity is `hermiteSeq`). -/
def hermiteSeqLinear : 𝓢(ℝ, ℝ) →ₗ[ℝ] RapidDecrease where
  toFun f := RapidDecrease.mk (fun n => hermiteCoeffReal n f) (memℓp_weight_hermiteCoeffReal f)
  map_add' f g := RapidDecrease.ext (by funext n; simp [hermiteCoeffReal_add])
  map_smul' c f := RapidDecrease.ext (by funext n; simp [hermiteCoeffReal_smul])

theorem hermiteSeqLinear_seq (f : 𝓢(ℝ, ℝ)) (n : ℕ) :
    (hermiteSeqLinear f).seq n = hermiteCoeffReal n f := rfl

/-- The bounding operator `f ↦ Lᵏ (complexifyCLM f) ∈ L²(ℝ, ℂ)`, continuous `ℝ`-linear. -/
def weightOp (k : ℕ) : 𝓢(ℝ, ℝ) →L[ℝ] Lp ℂ 2 (volume : Measure ℝ) :=
  (toLpCLM ℝ ℂ 2 (volume : Measure ℝ)).comp
    (((numberPlusOneCLM ^ k).restrictScalars ℝ).comp complexifyCLM)

theorem weightOp_apply (k : ℕ) (f : 𝓢(ℝ, ℝ)) :
    weightOp k f = ((numberPlusOneCLM ^ k) (complexifyCLM f)).toLp 2 := rfl

/-- The `k`-th seminorm of the coefficient sequence is bounded by `‖Lᵏ f‖_{L²}`. -/
theorem rapidSeminorm_hermiteSeqLinear_le (k : ℕ) (f : 𝓢(ℝ, ℝ)) :
    rapidSeminorm k (hermiteSeqLinear f) ≤ ‖weightOp k f‖ := by
  have h1 : rapidSeminorm k (hermiteSeqLinear f) ^ 2 ≤ ‖weightOp k f‖ ^ 2 := by
    rw [rapidSeminorm_sq_eq_tsum, weightOp_apply]
    refine le_trans (le_of_eq ?_) (tsum_weighted_hermiteCoeff_le k (complexifyCLM f))
    congr 1; funext n
    rw [hermiteSeqLinear_seq, norm_hermiteCoeff_complexify, mul_pow, mul_pow, sq_abs]
    rfl
  exact (pow_le_pow_iff_left₀ (apply_nonneg _ _) (norm_nonneg _) two_ne_zero).mp h1

/-- **Hermite coefficients as a continuous linear map `𝓢(ℝ, ℝ) → s`.**
`(hermiteSeq f).seq n = ∫ Re (φₙ x) · f x` (`hermiteSeq_seq`). Continuity: each seminorm
`rapidSeminorm k ∘ hermiteSeq` is dominated by the continuous seminorm `f ↦ ‖weightOp k f‖`
(`rapidSeminorm_hermiteSeqLinear_le`, Mathlib's `Seminorm.continuous_of_le`), and the topology
of `s` is the seminorm topology (`WithSeminorms.continuous_of_continuous_comp`). Forward map
only: injectivity, surjectivity and an inverse are not proved. -/
def hermiteSeq : 𝓢(ℝ, ℝ) →L[ℝ] RapidDecrease where
  toLinearMap := hermiteSeqLinear
  cont := by
    refine withSeminorms_rapidSeminorm.continuous_of_continuous_comp hermiteSeqLinear
      (fun k => ?_)
    let q : Seminorm ℝ 𝓢(ℝ, ℝ) :=
      (normSeminorm ℝ (Lp ℂ 2 (volume : Measure ℝ))).comp (weightOp k).toLinearMap
    have hq : Continuous q := continuous_norm.comp (weightOp k).continuous
    exact Seminorm.continuous_of_le hq
      (Seminorm.le_def.mpr fun f => rapidSeminorm_hermiteSeqLinear_le k f)

theorem hermiteSeq_seq (f : 𝓢(ℝ, ℝ)) (n : ℕ) :
    (hermiteSeq f).seq n = ∫ x, (hermiteFunction n x).re * f x := rfl

/-- The entries of `hermiteSeq f` are the complex Hermite coefficients of `f`. -/
theorem ofReal_hermiteSeq_seq (f : 𝓢(ℝ, ℝ)) (n : ℕ) :
    ((hermiteSeq f).seq n : ℂ) = hermiteCoeff n (complexifyCLM f) :=
  (hermiteCoeff_complexify n f).symm

/-- The explicit seminorm bound behind the continuity of `hermiteSeq`. -/
theorem rapidSeminorm_hermiteSeq_le (k : ℕ) (f : 𝓢(ℝ, ℝ)) :
    rapidSeminorm k (hermiteSeq f) ≤ ‖((numberPlusOneCLM ^ k) (complexifyCLM f)).toLp 2‖ :=
  rapidSeminorm_hermiteSeqLinear_le k f

/-- Pointwise decay of the real coefficients: `|cₙ(f)| ≤ ‖Lᵏ f‖_{L²} / (n+1)ᵏ`. -/
theorem abs_hermiteSeq_seq_le_div (k n : ℕ) (f : 𝓢(ℝ, ℝ)) :
    |(hermiteSeq f).seq n| ≤
      ‖((numberPlusOneCLM ^ k) (complexifyCLM f)).toLp 2‖ / ((n : ℝ) + 1) ^ k := by
  rw [hermiteSeq_seq, ← hermiteCoeffReal, ← norm_hermiteCoeff_complexify]
  exact norm_hermiteCoeff_le_div k n (complexifyCLM f)

theorem continuous_hermiteSeq : Continuous (hermiteSeq : 𝓢(ℝ, ℝ) → RapidDecrease) :=
  hermiteSeq.continuous

/-! ### Controls -/

/-- The ground state is the real Gaussian `π^{-1/4} e^{-x²/2}`. -/
theorem hermiteFunction_zero_eq (x : ℝ) :
    hermiteFunction 0 x = ((Real.pi ^ (-(1 : ℝ) / 4) * Real.exp (-(x ^ 2 / 2)) : ℝ) : ℂ) := by
  simp only [hermiteFunction]
  push_cast
  ring_nf

theorem hermiteFunction_zero_re_pos (x : ℝ) : 0 < (hermiteFunction 0 x).re := by
  rw [hermiteFunction_zero_eq, Complex.ofReal_re]
  exact mul_pos (Real.rpow_pos_of_pos Real.pi_pos _) (Real.exp_pos _)

/-- A smooth bump on `ℝ`, equal to `1` on `[-1, 1]` and supported in `[-2, 2]`. -/
def unitBump : ContDiffBump (0 : ℝ) := ⟨1, 2, one_pos, one_lt_two⟩

/-- The bump as a real Schwartz function (Mathlib's `HasCompactSupport.toSchwartzMap`). -/
def bumpSchwartz : 𝓢(ℝ, ℝ) := unitBump.hasCompactSupport.toSchwartzMap unitBump.contDiff

theorem bumpSchwartz_apply (x : ℝ) : bumpSchwartz x = unitBump x := rfl

/-- The zeroth Hermite coefficient of the bump is strictly positive: the integrand
`Re φ₀ · bump` is continuous, compactly supported, nonnegative, and equals `π^{-1/4} > 0` at
`0`. -/
theorem hermiteCoeffReal_zero_bumpSchwartz_pos : 0 < hermiteCoeffReal 0 bumpSchwartz := by
  unfold hermiteCoeffReal
  have hcont : Continuous fun x => (hermiteFunction 0 x).re * bumpSchwartz x :=
    (Complex.continuous_re.comp (hermiteFunction_continuous 0)).mul bumpSchwartz.continuous
  have hsupp : HasCompactSupport fun x => (hermiteFunction 0 x).re * bumpSchwartz x :=
    HasCompactSupport.mul_left (f := fun x => (hermiteFunction 0 x).re)
      (f' := fun x => bumpSchwartz x) unitBump.hasCompactSupport
  refine Continuous.integral_pos_of_hasCompactSupport_nonneg_ne_zero (x := 0) hcont hsupp
    (fun x => mul_nonneg (hermiteFunction_zero_re_pos x).le unitBump.nonneg) ?_
  show (hermiteFunction 0 0).re * bumpSchwartz 0 ≠ 0
  rw [bumpSchwartz_apply,
    unitBump.one_of_mem_closedBall (Metric.mem_closedBall_self unitBump.rIn_pos.le), mul_one]
  exact (hermiteFunction_zero_re_pos 0).ne'

/-- **Positive instantiation:** `(hermiteSeq bump)₀ > 0`. -/
theorem hermiteSeq_bumpSchwartz_seq_zero_pos : 0 < (hermiteSeq bumpSchwartz).seq 0 :=
  hermiteCoeffReal_zero_bumpSchwartz_pos

/-- **Non-vacuity:** `hermiteSeq` is not the zero map. -/
theorem hermiteSeq_ne_zero : hermiteSeq bumpSchwartz ≠ 0 := by
  intro h
  have h0 := hermiteSeq_bumpSchwartz_seq_zero_pos
  rw [h] at h0
  simp at h0

/-- The bump as a complex Schwartz function. -/
def bumpC : 𝓢(ℝ, ℂ) := complexifyCLM bumpSchwartz

theorem hermiteCoeff_zero_bumpC_ne_zero : hermiteCoeff 0 bumpC ≠ 0 := by
  rw [bumpC, hermiteCoeff_complexify]
  exact_mod_cast hermiteCoeffReal_zero_bumpSchwartz_pos.ne'

/-- For every `m`, the `m`-th Hermite coefficient of `(A†)ᵐ bump` is nonzero. Induction with
`hermiteCoeff_creation`: `c_{m+1}((A†)^{m+1} bump) = √(m+1) · c_m((A†)ᵐ bump)`, and
`c₀(bump) ≠ 0`. So at every index `m` the decay bounds above constrain a coefficient that is
actually nonzero. -/
theorem hermiteCoeff_creation_pow_bumpC_ne_zero (m : ℕ) :
    hermiteCoeff m ((creationCLM ^ m) bumpC) ≠ 0 := by
  induction m with
  | zero => simpa using hermiteCoeff_zero_bumpC_ne_zero
  | succ m ih =>
    rw [pow_succ', mul_apply_eq_comp, hermiteCoeff_creation, Nat.add_sub_cancel]
    refine mul_ne_zero ?_ ih
    have : Real.sqrt ((m + 1 : ℕ) : ℝ) ≠ 0 := (Real.sqrt_pos.mpr (by positivity)).ne'
    exact_mod_cast this

/-- **Negative control (ladder direction):** the ladder identity with the creation operator in
place of the annihilation operator is false. At `n = 0` and `f = A† bump` the left side is
`√1 · c₁(A† bump) = c₀(bump) ≠ 0` and the right side is `c₀(A† A† bump) = 0`. -/
theorem not_hermiteCoeff_succ_creation :
    ¬ ∀ (n : ℕ) (f : 𝓢(ℝ, ℂ)),
      ((Real.sqrt ((n : ℝ) + 1) : ℝ) : ℂ) * hermiteCoeff (n + 1) f =
        hermiteCoeff n (creationCLM f) := by
  intro h
  have h0 := h 0 (creationCLM bumpC)
  rw [hermiteCoeff_zero_creation, hermiteCoeff_creation] at h0
  simp only [Nat.cast_zero, zero_add, Real.sqrt_one, Complex.ofReal_one, one_mul, Nat.cast_one,
    Nat.sub_self] at h0
  exact hermiteCoeff_zero_bumpC_ne_zero h0

/-- **Negative control (off-by-one eigenvalue):** `cₙ(N f) = (n+1) cₙ(f)` is false; at `n = 0`
the left side is `0 · c₀(bump) = 0` while `c₀(bump) ≠ 0`. -/
theorem not_hermiteCoeff_number_succ :
    ¬ ∀ (n : ℕ) (f : 𝓢(ℝ, ℂ)),
      hermiteCoeff n (numberCLM f) = ((n : ℂ) + 1) * hermiteCoeff n f := by
  intro h
  have h0 := h 0 bumpC
  rw [hermiteCoeff_number] at h0
  simp only [Nat.cast_zero, zero_mul, zero_add, one_mul] at h0
  exact hermiteCoeff_zero_bumpC_ne_zero h0.symm

/-! ### Inline checks -/

example (f : 𝓢(ℝ, ℂ)) : hermiteCoeff 0 (creationCLM f) = 0 := hermiteCoeff_zero_creation f

example (f : 𝓢(ℝ, ℂ)) :
    ((Real.sqrt ((2 : ℕ) + 1 : ℝ)) : ℂ) * hermiteCoeff 3 f = hermiteCoeff 2 (annihilationCLM f) :=
  hermiteCoeff_succ 2 f

example (f : 𝓢(ℝ, ℝ)) (n : ℕ) :
    |(hermiteSeq f).seq n| ≤
      ‖((numberPlusOneCLM ^ 3) (complexifyCLM f)).toLp 2‖ / ((n : ℝ) + 1) ^ 3 :=
  abs_hermiteSeq_seq_le_div 3 n f

example : Summable fun n : ℕ => (((n : ℝ) + 1) ^ 5 * ‖hermiteCoeff n bumpC‖) ^ 2 :=
  summable_weighted_hermiteCoeff 5 bumpC

#check @hermiteCoeff_succ
#check @hermiteCoeff_creation
#check @hermiteCoeff_numberPlusOne_pow
#check @numberPlusOneCLM_apply
#check @bessel_hermiteCoeff
#check @summable_weighted_hermiteCoeff
#check @hermiteCoeff_decay
#check @hermiteSeq
#check @rapidSeminorm_hermiteSeq_le
#check @hermiteSeq_ne_zero
#check @not_hermiteCoeff_succ_creation
#check @not_hermiteCoeff_number_succ

end PhysProof.HermiteRapidDecrease

namespace PhysProof.HermiteRapidDecrease
assert_pure_kernel hermiteFunction_differentiable
assert_pure_kernel hermiteFunction_continuous
assert_pure_kernel hermiteFunction_deriv
assert_pure_kernel sqrt_succ_mul_hermiteFunction_succ
assert_pure_kernel sqrt_mul_hermiteFunction_pred
assert_pure_kernel conj_hermiteFunction
assert_pure_kernel hermiteFunction_eq_ofReal_re
assert_pure_kernel integrable_conj_hermiteFunction_mul_self
assert_pure_kernel memLp_hermiteFunction
assert_pure_kernel hermiteL2
assert_pure_kernel coeFn_hermiteL2
assert_pure_kernel inner_hermiteL2_eq_integral
assert_pure_kernel orthonormal_hermiteL2
assert_pure_kernel hermiteCoeff
assert_pure_kernel hermiteCoeff_eq_inner
assert_pure_kernel hermiteCoeffCLM
assert_pure_kernel hermiteCoeffCLM_apply
assert_pure_kernel hermiteCoeff_add
assert_pure_kernel hermiteCoeff_smul
assert_pure_kernel integrable_conj_hermiteFunction_mul
assert_pure_kernel mulXCLM
assert_pure_kernel mulXCLM_apply
assert_pure_kernel annihilationCLM
assert_pure_kernel creationCLM
assert_pure_kernel annihilationCLM_apply
assert_pure_kernel creationCLM_apply
assert_pure_kernel integrable_conj_deriv_hermiteFunction_mul
assert_pure_kernel integral_conj_hermiteFunction_mul_deriv
assert_pure_kernel hermiteCoeff_succ
assert_pure_kernel hermiteCoeff_creation
assert_pure_kernel hermiteCoeff_zero_creation
assert_pure_kernel numberCLM
assert_pure_kernel numberCLM_apply
assert_pure_kernel hermiteCoeff_number
assert_pure_kernel numberPlusOneCLM
assert_pure_kernel numberPlusOneCLM_apply
assert_pure_kernel hermiteCoeff_numberPlusOne
assert_pure_kernel hermiteCoeff_numberPlusOne_pow
assert_pure_kernel bessel_hermiteL2
assert_pure_kernel bessel_hermiteCoeff
assert_pure_kernel summable_hermiteCoeff_sq
assert_pure_kernel tsum_hermiteCoeff_sq_le
assert_pure_kernel norm_hermiteCoeff_numberPlusOne_pow
assert_pure_kernel bessel_weighted_hermiteCoeff
assert_pure_kernel summable_weighted_hermiteCoeff
assert_pure_kernel tsum_weighted_hermiteCoeff_le
assert_pure_kernel hermiteCoeff_decay
assert_pure_kernel norm_hermiteCoeff_le_div
assert_pure_kernel complexifyCLM
assert_pure_kernel complexifyCLM_apply
assert_pure_kernel hermiteCoeffReal
assert_pure_kernel hermiteCoeff_complexify
assert_pure_kernel norm_hermiteCoeff_complexify
assert_pure_kernel hermiteCoeffReal_add
assert_pure_kernel hermiteCoeffReal_smul
assert_pure_kernel memℓp_weight_hermiteCoeffReal
assert_pure_kernel hermiteSeqLinear
assert_pure_kernel hermiteSeqLinear_seq
assert_pure_kernel weightOp
assert_pure_kernel weightOp_apply
assert_pure_kernel rapidSeminorm_hermiteSeqLinear_le
assert_pure_kernel hermiteSeq
assert_pure_kernel hermiteSeq_seq
assert_pure_kernel ofReal_hermiteSeq_seq
assert_pure_kernel rapidSeminorm_hermiteSeq_le
assert_pure_kernel abs_hermiteSeq_seq_le_div
assert_pure_kernel continuous_hermiteSeq
assert_pure_kernel hermiteFunction_zero_eq
assert_pure_kernel hermiteFunction_zero_re_pos
assert_pure_kernel unitBump
assert_pure_kernel bumpSchwartz
assert_pure_kernel bumpSchwartz_apply
assert_pure_kernel hermiteCoeffReal_zero_bumpSchwartz_pos
assert_pure_kernel hermiteSeq_bumpSchwartz_seq_zero_pos
assert_pure_kernel hermiteSeq_ne_zero
assert_pure_kernel bumpC
assert_pure_kernel hermiteCoeff_zero_bumpC_ne_zero
assert_pure_kernel hermiteCoeff_creation_pow_bumpC_ne_zero
assert_pure_kernel not_hermiteCoeff_succ_creation
assert_pure_kernel not_hermiteCoeff_number_succ
end PhysProof.HermiteRapidDecrease
