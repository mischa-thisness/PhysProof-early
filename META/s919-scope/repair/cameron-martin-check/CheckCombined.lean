/- @dashboard
id: gaussian
label: Gaussian Measures
phase: 1
difficulty: hard
blocks: refl_pos
blockedBy:
desc: Probability measures on infinite-dimensional spaces; basis for path integrals
relevance: The Euclidean path integral for Yang-Mills is formally a Gaussian measure perturbed by the interaction. Constructive QFT builds the Yang-Mills measure as a limit of Gaussians on finite-dimensional approximations.
diffRationale: 2 sorrys (charFunction, cameron_martin). Degenne's Brownian motion project has formalized Gaussian measures on Banach/Hilbert spaces in Lean4 but this is not yet in Mathlib.
ref: Glimm & Jaffe, Ch. 3
url: https://en.wikipedia.org/wiki/Gaussian_measure
links:
  - Gaussian measure (Wikipedia) | https://en.wikipedia.org/wiki/Gaussian_measure | wiki
  - Abstract Wiener space (Wikipedia) | https://en.wikipedia.org/wiki/Abstract_Wiener_space | wiki
  - Gaussian measure (nLab) | https://ncatlab.org/nlab/show/Gaussian+measure | nlab
  - Cameron-Martin theorem (Wikipedia) | https://en.wikipedia.org/wiki/Cameron%E2%80%93Martin_theorem | wiki
  - Mathlib: MeasureSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | book
  - Bogachev, Gaussian Measures (AMS) | https://bookstore.ams.org/surv-62 | book
  - Feldman-Hajek theorem (Wikipedia) | https://en.wikipedia.org/wiki/Feldman%E2%80%93H%C3%A1jek_theorem | wiki
  - Fisher-Rao geometry of equivalent Gaussian measures on infinite-dimensional Hilbert spaces (2023) | https://arxiv.org/abs/2310.10182 | paper
  - Integrals over Gaussian measure with nuclear covariance in separable Hilbert space (2024) | https://arxiv.org/abs/2408.01814 | paper
integrity: 67
findings: 1
contagion: 0
auditDate: 2026-03-17
---
# Gaussian Measures on Hilbert Spaces

This file defines Gaussian measures on finite and infinite-dimensional
Hilbert spaces, which form the mathematical foundation for Euclidean
quantum field theory and the path integral formulation.

## Main definitions

* `PhysProof.GaussianMeasure` -- Gaussian measure on a Hilbert space
* `PhysProof.GaussianMeasure.covariance` -- covariance operator
* `PhysProof.CameronMartinSpace` -- Cameron-Martin space
* `PhysProof.cameron_martin` -- Cameron-Martin theorem

## Connection to Yang-Mills

The constructive approach to Yang-Mills works in Euclidean space, where the
path integral is a Gaussian measure mu_C with covariance C = (-Delta + m^2)^{-1}
perturbed by the interaction term. The Yang-Mills measure is constructed as
a limit of lattice Gaussians, and the mass gap manifests as exponential
decay of the covariance at large distances.

## Physics context

The Euclidean path integral integral e^{-S[phi]} D phi is formally a Gaussian
measure (for the free part e^{-S_0}) perturbed by the interaction. Making this
rigorous requires Gaussian measures on infinite-dimensional function spaces.
The Cameron-Martin theorem characterises which translations preserve absolute
continuity -- essential for understanding symmetries of the path integral.
-/

/- PLAIN
Picture a dartboard where darts cluster near the bullseye in concentric bell-curve rings — this file builds that same haze, but over a space whose 'points' are entire shapes (functions) instead of single spots, and shows that nudging the whole haze sideways by an **allowed** amount still describes the **same** kind of cloud, just reweighted. The proven core is the exact reweighting recipe and the fact that it conserves total probability (the haze always sums to 100%); the sideways nudge itself rests on one Cameron–Martin identity still carried as an upstream axiom.
confidence: 80
breaks: A flat dartboard hides that the haze lives over an infinite-dimensional function space, where only special Cameron–Martin shifts keep the two clouds comparable (Feldman–Hájek) and the reweighting identity itself is still an axiom.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="22" cy="40" r="16" stroke="var(--green)" stroke-width="1.1"/>
  <circle cx="22" cy="40" r="11" stroke="var(--green)"/>
  <circle cx="22" cy="40" r="6" stroke="var(--green)"/>
  <circle cx="22" cy="40" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="40" y1="40" x2="54" y2="40" stroke="var(--amber)" stroke-width="2"/>
  <polyline points="50,36 54,40 50,44" stroke="var(--amber)"/>
  <circle cx="62" cy="40" r="11" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <circle cx="62" cy="40" r="6" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <circle cx="62" cy="40" r="2" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Probability.ProbabilityMassFunction.Basic
import Mathlib.MeasureTheory.Group.Arithmetic
import Mathlib.MeasureTheory.Function.SpecialFunctions.Inner
import Mathlib.MeasureTheory.Function.SpecialFunctions.Basic
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Probability.Distributions.Gaussian.Multivariate
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Probability.Distributions.Gaussian.Real

/- REFERENCES
TEXTBOOK: Bogachev, Gaussian Measures, AMS Mathematical Surveys and Monographs Vol. 62, 1998
  url: https://bookstore.ams.org/surv-62
  doi: 10.1090/surv/062/03
  cited_by: 6
  "Ch. 2: Gaussian measures on Hilbert spaces; characteristic function identity; Cameron-Martin theorem (Thm 2.6.1)"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View (2nd ed.), Springer 1987
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1063/1.2914804
  cited_by: 1
  "Ch. 3: Gaussian measures as the mathematical foundation for Euclidean path integrals"

PAPER: Cameron & Martin, Transformations of Wiener Integrals under Translations, 1944
  url: https://doi.org/10.2307/1969276
  doi: 10.2307/1969276
  cited_by: 259
  "Original Cameron-Martin theorem: absolute continuity of translated Gaussian measures"

PAPER: Feldman, Equivalence and Perpendicularity of Gaussian Processes, 1958
  url: https://doi.org/10.2140/pjm.1958.8.699
  doi: 10.2140/pjm.1958.8.699
  cited_by: 139
  "Feldman-Hajek theorem: two Gaussian measures are either equivalent or mutually singular"

TEXTBOOK: Simon, Functional Integration and Quantum Physics (2nd ed.), AMS Chelsea 2005
  url: https://doi.org/10.1090/chel/351
  doi: 10.1002/0471667196.ess2132.pub2
  cited_by: 13
  "Gaussian measures on path spaces; connection to Euclidean QFT and Feynman-Kac formula"

PAPER: [Bogachev, Gaussian Measures, Ch. 2](https://bookstore.ams.org/surv-62)
  url: https://bookstore.ams.org/surv-62
  doi: 10.1090/surv/062/03
  arxiv: 1305.5990v1
  abstract: We study distributions of random vectors whose components are second order polynomials in Gaussian random variables. Assuming that the law of such a vector is not absolutely continuous with respect to Lebesgue measure, we derive some interesting c...
  cited_by: 6
  open_access: https://arxiv.org/pdf/1305.5990v1

PAPER: Standard measurability argument (measure-theory folklore; no external citation — grafted fields removed s797)

PAPER: Bogachev, Gaussian Measures, Thm 2.4.1
  url: https://doi.org/10.1090/surv/062/03
  doi: 10.1090/surv/062/03
  arxiv: 1305.5990v1
  abstract: We study distributions of random vectors whose components are second order polynomials in Gaussian random variables. Assuming that the law of such a vector is not absolutely continuous with respect to Lebesgue measure, we derive some interesting c...
  cited_by: 6
  open_access: https://arxiv.org/pdf/1305.5990v1

PAPER: [Bogachev, Gaussian Measures, Thm 2.6.1](https://bookstore.ams.org/surv-62)
  url: https://bookstore.ams.org/surv-62
  doi: 10.1090/surv/062/03
  arxiv: 1305.5990v1
  abstract: We study distributions of random vectors whose components are second order polynomials in Gaussian random variables. Assuming that the law of such a vector is not absolutely continuous with respect to Lebesgue measure, we derive some interesting c...
  cited_by: 6
  open_access: https://arxiv.org/pdf/1305.5990v1
-/

/- NARRATIVE
This file formalizes Gaussian measures on real Hilbert spaces and the Cameron-Martin theorem, the mathematical bedrock for making sense of the path integrals of quantum field theory, where the free-field Euclidean measure is a Gaussian with covariance C = (-Delta + m^2)^{-1}. Following Bogachev's Gaussian Measures (AMS 1998) and the original Cameron-Martin paper (1944), the structure GaussianMeasure bundles a mean, a positive self-adjoint covariance operator, an underlying probability measure, a concrete characteristic-function field charFunction (the predicate GaussianCharFunctionHolds, asserting Mathlib's charFun equals exp(i⟪ξ,m⟫ - ⟪ξ,Cξ⟫/2)), and an mgf identity. That predicate is genuinely discharged in two regimes: dirac_zero_covariance for the degenerate Dirac case and, notably, GaussianCharFunctionHolds.placeholder_unconditional, which on finite-dimensional H constructs an honest witness by pulling Mathlib's multivariateGaussian back along an orthonormal basis (covarianceMatrix, its isHermitian/posSemidef lemmas, gaussianMeasureOnH, charFun_multivariateGaussian). The Cameron-Martin space (Set.range covariance) is proved a subspace; cameronMartinDensity is proved measurable and proved to integrate to 1 via the MGF. Physically this density governs how external source insertions translate the field measure. Formalization status: the file has zero sorry proof-terms; every theorem carries a real proof. The single open ingredient — the measure-level identity μ(·+Ck) = μ.withDensity(ρ_k) — is isolated as one named private axiom, cameron_martin_withDensity_axiom, which cameron_martin_withDensity and the corollary cameron_martin invoke; its docstring documents the Mathlib gap and citations. Since session 919 all three are stated for separable H only (SecondCountableTopology H): a non-separable countermodel showed that the unrestricted statement forbids real-valued-measurable cardinals, so ZFC does not prove it if measurable cardinals are consistent, and it could never have been retired by a proof.
-/

noncomputable section

namespace PhysProof

open MeasureTheory

/-- **Concrete Gaussian characteristic function predicate.**

    For a measure `μ` on a real Hilbert space `H` with mean vector `m` and
    covariance operator `C`, the Gaussian characteristic function identity
    asserts:

      ∀ ξ ∈ H,  charFun μ ξ = exp((⟪ξ, m⟫ : ℝ) * I − (⟪ξ, C ξ⟫ : ℝ) / 2)

    where `charFun μ ξ = ∫ x, Complex.exp (⟪x, ξ⟫ * I) ∂μ` is Mathlib's
    standard characteristic function and the inner products are coerced
    from ℝ to ℂ. This is the rigorous Fourier-transform statement that
    uniquely determines a Gaussian measure (Bogachev, *Gaussian Measures*,
    Ch. 2; the multivariate Mathlib analogue lives at
    `Mathlib.Probability.Distributions.Gaussian.Basic` Thm
    `IsGaussian.charFun_eq` for `IsGaussian` measures).

    **Session 346 iter 18 retirement.** This replaces the session-244
    `opaque GaussianCharFunctionHolds + axiom .placeholder` shape that
    held no Lean content (the structural opaque-as-Prop antipattern, the
    same shape iter 5 retired for `TruncationEigenvalueUpperBoundHolds`,
    iter 16 retired for `KraftInequalityHolds`, and iter 17 retired for
    `ClebschGordanDecompHolds`). The new statement is concrete and
    *false* in general (e.g. for `μ = 0` the LHS is `0` and the RHS is a
    nonzero complex exponential), so honest discharge requires either an
    explicit witness measure or a hypothesis carrying the
    `IsGaussian`/finite-dimensional structure that supplies the identity
    upstream from Mathlib.

    **Tier-1 discharges** (provable):
    `GaussianCharFunctionHolds.dirac_zero_covariance` for the degenerate
    Dirac case (`μ = δ_m`, `C = 0`),
    `GaussianCharFunctionHolds.of_charFun_eq` for any explicit pointwise
    bound. The honest sorry'd companion
    `GaussianCharFunctionHolds.placeholder_unconditional` keys the open
    case to Mathlib's `IsGaussian.charFun_eq` plus the bridge from
    PhysProof's `(mean, covariance)` data to `(μ[id], covarianceBilin μ)`. -/
def GaussianCharFunctionHolds
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [CompleteSpace H] [MeasurableSpace H]
    (mean : H) (covariance : H →L[ℝ] H) (measure : Measure H) : Prop :=
  ∀ ξ : H, MeasureTheory.charFun measure ξ =
    Complex.exp ((@inner ℝ H _ ξ mean : ℂ) * Complex.I -
      ((@inner ℝ H _ ξ (covariance ξ) : ℂ)) / 2)

/-- **Tier-1 discharge: Dirac measure with zero covariance.**

    For the degenerate Gaussian `μ = δ_m` (mean `m`, covariance `0`),
    the characteristic function identity reduces to
    `charFun (δ_m) ξ = exp(⟪m,ξ⟫ * I) = exp(⟪ξ,m⟫ * I − ⟪ξ, 0⟫ / 2)`.
    This is a real, non-vacuous instantiation of
    `GaussianCharFunctionHolds`, demonstrating the def's content (the
    full Fourier identity is captured even though the hypothesis class
    is narrow).

    Discharge uses Mathlib's `charFun_dirac` and the symmetry of the
    real inner product. -/
theorem GaussianCharFunctionHolds.dirac_zero_covariance
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [CompleteSpace H] [MeasurableSpace H] [OpensMeasurableSpace H]
    (mean : H) :
    GaussianCharFunctionHolds mean (0 : H →L[ℝ] H) (Measure.dirac mean) := by
  intro ξ
  rw [MeasureTheory.charFun_dirac]
  -- Goal: cexp(⟪mean, ξ⟫ * I) = cexp(⟪ξ, mean⟫ * I − ⟪ξ, 0⟫ / 2)
  congr 1
  -- Split: ⟪mean, ξ⟫ * I = ⟪ξ, mean⟫ * I − 0 / 2
  have hzero : @inner ℝ H _ ξ ((0 : H →L[ℝ] H) ξ) = 0 := by
    simp
  rw [hzero]
  push_cast
  rw [zero_div, sub_zero, real_inner_comm]

/-- **Tier-1 discharge: Bound-witness adapter.**

    Direct unfolding: any explicit witness that the characteristic
    function takes the Gaussian form discharges
    `GaussianCharFunctionHolds`. This is the immediate consumer
    interface for callers who construct the bound from any external
    source (Mathlib's `IsGaussian.charFun_eq` for finite-dimensional
    Gaussians, an explicit Bochner integration for product measures,
    etc.). -/
theorem GaussianCharFunctionHolds.of_charFun_eq
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [CompleteSpace H] [MeasurableSpace H]
    (mean : H) (covariance : H →L[ℝ] H) (measure : Measure H)
    (h : ∀ ξ : H, MeasureTheory.charFun measure ξ =
      Complex.exp ((@inner ℝ H _ ξ mean : ℂ) * Complex.I -
        ((@inner ℝ H _ ξ (covariance ξ) : ℂ)) / 2)) :
    GaussianCharFunctionHolds mean covariance measure := h

/-! ### Covariance-matrix bridge (session 347 iter 2)

The bridge from PhysProof's `(mean : H, covariance : H →L[ℝ] H)` data
to the matrix data consumed by Mathlib's `multivariateGaussian` is
mechanical: pick an orthonormal basis `b : OrthonormalBasis ι ℝ H`
and read off the matrix entries `M i j = ⟪b i, covariance (b j)⟫`.
The two structural hypotheses on `covariance` translate cleanly:
`∀ x y, ⟪x, cov y⟫ = ⟪cov x, y⟫`  produces `Matrix.IsHermitian`, and
`∀ x, 0 ≤ ⟪x, cov x⟫` produces the dot-product positivity of
`Matrix.PosSemidef` via the lifted vector
`v := ∑ i, x i • b i ∈ H`. Both helpers below are sorry-free and
will be reused in the next-iteration pickup of
`GaussianCharFunctionHolds.placeholder_unconditional`.

Index variables are kept as `{ι : Type*} [Fintype ι]` so that any
finite index (in particular `Fin (finrank ℝ H)` from
`stdOrthonormalBasis`) can drive the matrix translation. -/

/-- The matrix of a continuous endomorphism `cov : H →L[ℝ] H` in an
    orthonormal basis `b : OrthonormalBasis ι ℝ H`. Entry `i, j` is
    the inner product `⟪b i, cov (b j)⟫`. -/
noncomputable def covarianceMatrix
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    {ι : Type*} [Fintype ι]
    (b : OrthonormalBasis ι ℝ H) (cov : H →L[ℝ] H) :
    Matrix ι ι ℝ :=
  fun i j => @inner ℝ H _ (b i) (cov (b j))

/-- The covariance matrix is Hermitian when the operator is symmetric
    in the inner-product sense. -/
theorem covarianceMatrix_isHermitian
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    {ι : Type*} [Fintype ι]
    (b : OrthonormalBasis ι ℝ H) (cov : H →L[ℝ] H)
    (hsym : ∀ x y : H, @inner ℝ H _ x (cov y) = @inner ℝ H _ (cov x) y) :
    (covarianceMatrix b cov).IsHermitian := by
  refine Matrix.IsHermitian.ext ?_
  intro i j
  -- Goal (real): star ⟪b j, cov (b i)⟫ = ⟪b i, cov (b j)⟫.
  -- For ℝ, `star` is the identity; the equality reduces to symmetry of
  -- the bilinear form `⟨·, cov ·⟩` (combine `hsym` with real_inner_comm).
  show star (covarianceMatrix b cov j i) = covarianceMatrix b cov i j
  unfold covarianceMatrix
  rw [star_trivial, hsym, real_inner_comm]

open Matrix in
/-- The covariance matrix is positive semidefinite when the operator
    is PSD and self-adjoint in the inner-product sense. The witness
    `v := ∑ i, x i • b i ∈ H` lifts the matrix quadratic form to the
    inner-product quadratic form on `H`. -/
theorem covarianceMatrix_posSemidef
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    {ι : Type*} [Fintype ι]
    (b : OrthonormalBasis ι ℝ H) (cov : H →L[ℝ] H)
    (hpos : ∀ x : H, 0 ≤ @inner ℝ H _ x (cov x))
    (hsym : ∀ x y : H, @inner ℝ H _ x (cov y) = @inner ℝ H _ (cov x) y) :
    (covarianceMatrix b cov).PosSemidef := by
  refine Matrix.PosSemidef.of_dotProduct_mulVec_nonneg
    (covarianceMatrix_isHermitian b cov hsym) ?_
  intro x
  -- Lift `x : ι → ℝ` to `v := ∑ i, x i • (b i) ∈ H` and reduce the
  -- matrix quadratic form to `⟪v, cov v⟫`, which is ≥ 0 by hypothesis.
  set v : H := ∑ i, x i • b i with hv_def
  have hcov_v : cov v = ∑ j, x j • cov (b j) := by
    rw [hv_def, map_sum]
    congr 1
    ext j
    rw [ContinuousLinearMap.map_smul]
  -- Inner product expansion: ⟪v, cov v⟫ = ∑ i ∑ j x i * x j * ⟪b i, cov (b j)⟫
  have h_inner_expand : @inner ℝ H _ v (cov v) =
      ∑ i, ∑ j, x i * x j * @inner ℝ H _ (b i) (cov (b j)) := by
    rw [hv_def, hcov_v, sum_inner]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [inner_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [real_inner_smul_left, real_inner_smul_right]
    ring
  -- Matrix quadratic form: star x ⬝ᵥ M *ᵥ x = ∑ i ∑ j x i * (M i j) * x j
  have h_matrix_quad : star x ⬝ᵥ (covarianceMatrix b cov) *ᵥ x =
      ∑ i, ∑ j, x i * x j * @inner ℝ H _ (b i) (cov (b j)) := by
    simp only [dotProduct, Matrix.mulVec, star_trivial, covarianceMatrix]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    ring
  rw [h_matrix_quad, ← h_inner_expand]
  exact hpos v

/-! ### Pullback Gaussian on `H` (session 347 iter 3)

Step D of the decomposition: define a Gaussian measure on `H` itself
by pulling back Mathlib's `multivariateGaussian` on the Euclidean
coordinate space along the orthonormal-basis isometry. The pullback
is a probability measure because `multivariateGaussian` is, and the
orthonormal-basis isometry is continuous (hence measurable on
`BorelSpace`-tagged spaces). -/

open ProbabilityTheory in
/-- The pullback Gaussian measure on `H` from `multivariateGaussian` on
    `EuclideanSpace ℝ ι` via an orthonormal basis. -/
noncomputable def gaussianMeasureOnH
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [MeasurableSpace H]
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℝ H) (m : EuclideanSpace ℝ ι) (S : Matrix ι ι ℝ) :
    Measure H :=
  (multivariateGaussian m S).map b.repr.symm

open ProbabilityTheory in
/-- The pullback Gaussian measure is a probability measure. -/
instance gaussianMeasureOnH_isProbabilityMeasure
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [MeasurableSpace H] [BorelSpace H]
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℝ H) (m : EuclideanSpace ℝ ι) (S : Matrix ι ι ℝ) :
    IsProbabilityMeasure (gaussianMeasureOnH b m S) := by
  unfold gaussianMeasureOnH
  exact Measure.isProbabilityMeasure_map b.repr.symm.continuous.aemeasurable

open Matrix in
/-- The matrix quadratic form `star x ⬝ᵥ (covarianceMatrix b cov) *ᵥ x`
    equals the inner-product quadratic form `⟪v, cov v⟫` at the lifted
    vector `v := ∑ i, x i • b i`. This is the same identity that drives
    `covarianceMatrix_posSemidef` and is reusable when the input is an
    arbitrary `x : ι → ℝ`. -/
theorem covarianceMatrix_quadratic_eq
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    {ι : Type*} [Fintype ι]
    (b : OrthonormalBasis ι ℝ H) (cov : H →L[ℝ] H) (x : ι → ℝ) :
    star x ⬝ᵥ (covarianceMatrix b cov) *ᵥ x =
      @inner ℝ H _ (∑ i, x i • b i) (cov (∑ i, x i • b i)) := by
  set v : H := ∑ i, x i • b i with hv_def
  have hcov_v : cov v = ∑ j, x j • cov (b j) := by
    rw [hv_def, map_sum]
    congr 1
    ext j
    rw [ContinuousLinearMap.map_smul]
  have h_inner_expand : @inner ℝ H _ v (cov v) =
      ∑ i, ∑ j, x i * x j * @inner ℝ H _ (b i) (cov (b j)) := by
    rw [hv_def, hcov_v, sum_inner]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [inner_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [real_inner_smul_left, real_inner_smul_right]
    ring
  rw [h_inner_expand]
  simp only [dotProduct, Matrix.mulVec, star_trivial, covarianceMatrix]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

open Matrix in
/-- **UNCONDITIONAL Gaussian characteristic function — closed session 347 iter 4.**

    Existence of a Gaussian probability measure with prescribed mean
    and PSD-self-adjoint covariance, on a finite-dimensional real
    Hilbert space `H`. Realised by pulling back Mathlib's
    `multivariateGaussian` from coordinate space along the orthonormal
    basis isometry `b.repr.symm`.

    Decomposition (session 347):
    * `covarianceMatrix b covariance` reads off the matrix entries
      `M i j = ⟪b i, covariance (b j)⟫` from the operator data.
    * `covarianceMatrix_isHermitian` and `covarianceMatrix_posSemidef`
      translate the operator-level positivity / self-adjointness to
      `Matrix.PosSemidef`, using a lifted-vector argument.
    * `gaussianMeasureOnH b m S := (multivariateGaussian m S).map b.repr.symm`
      produces the measure on `H` itself; its `IsProbabilityMeasure`
      instance follows from `Measure.isProbabilityMeasure_map`.
    * The `charFun` identity follows from `integral_map` plus the
      isometry inner-product flip (`LinearIsometryEquiv.inner_map_eq_flip`,
      `…inner_map_map`) plus
      `ProbabilityTheory.charFun_multivariateGaussian` plus
      `covarianceMatrix_quadratic_eq` (matrix quadratic = operator
      quadratic at the lifted vector, applied at `b.repr ξ` so that
      `b.sum_repr ξ` gives back `ξ`).

    Companion to the conditional-form discharges
    `dirac_zero_covariance` and `of_charFun_eq` above (session 346 iter 18). -/
theorem GaussianCharFunctionHolds.placeholder_unconditional
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [CompleteSpace H] [MeasurableSpace H] [BorelSpace H]
    [FiniteDimensional ℝ H]
    (mean : H) (covariance : H →L[ℝ] H)
    (_hpos : ∀ x : H, 0 ≤ @inner ℝ H _ x (covariance x))
    (_hsym : ∀ x y : H, @inner ℝ H _ x (covariance y) =
                         @inner ℝ H _ (covariance x) y) :
    ∃ measure : Measure H, IsProbabilityMeasure measure ∧
      GaussianCharFunctionHolds mean covariance measure := by
  classical
  -- Step 1: Pick the standard orthonormal basis on H.
  set b := stdOrthonormalBasis ℝ H with hb_def
  set m : EuclideanSpace ℝ (Fin (Module.finrank ℝ H)) := b.repr mean with hm_def
  set S := covarianceMatrix b covariance with hS_def
  have hS_psd : S.PosSemidef :=
    covarianceMatrix_posSemidef b covariance _hpos _hsym
  -- Step 2: The pullback Gaussian on H is our witness.
  refine ⟨gaussianMeasureOnH b m S,
          gaussianMeasureOnH_isProbabilityMeasure b m S, ?_⟩
  intro ξ
  -- Step 3: Compute charFun via integral_map then charFun_multivariateGaussian.
  show MeasureTheory.charFun
    ((ProbabilityTheory.multivariateGaussian m S).map b.repr.symm) ξ = _
  rw [MeasureTheory.charFun_apply,
    MeasureTheory.integral_map b.repr.symm.continuous.aemeasurable
      (by fun_prop : MeasureTheory.AEStronglyMeasurable
        (fun x : H => Complex.exp ((@inner ℝ H _ x ξ : ℂ) * Complex.I))
        ((ProbabilityTheory.multivariateGaussian m S).map b.repr.symm))]
  -- Goal:
  --   ∫ y, exp(⟪b.repr.symm y, ξ⟫_H * I) ∂(multiGauss m S)
  --     = exp(⟪ξ, mean⟫_H * I − ⟪ξ, cov ξ⟫_H / 2)
  -- Step 4: Use isometry to flip the inner product.
  have h_flip : ∀ y : EuclideanSpace ℝ (Fin (Module.finrank ℝ H)),
      @inner ℝ H _ (b.repr.symm y) ξ =
        @inner ℝ (EuclideanSpace ℝ (Fin (Module.finrank ℝ H))) _ y (b.repr ξ) := by
    intro y
    exact LinearIsometryEquiv.inner_map_eq_flip _ _ _
  simp_rw [h_flip]
  -- Step 5: Recognise the integral as charFun (multiGauss m S) (b.repr ξ).
  rw [show (∫ y : EuclideanSpace ℝ (Fin (Module.finrank ℝ H)),
            Complex.exp ((@inner ℝ _ _ y (b.repr ξ) : ℂ) * Complex.I)
              ∂ProbabilityTheory.multivariateGaussian m S) =
          MeasureTheory.charFun
            (ProbabilityTheory.multivariateGaussian m S) (b.repr ξ) from rfl]
  rw [ProbabilityTheory.charFun_multivariateGaussian hS_psd]
  -- Step 6: Translate the EuclideanSpace closed form back to H.
  -- LHS: exp(⟪b.repr ξ, m⟫_E * I − (b.repr ξ) ⬝ᵥ S *ᵥ (b.repr ξ) / 2)
  -- RHS: exp(⟪ξ, mean⟫_H * I − ⟪ξ, covariance ξ⟫_H / 2)
  have h_mean : @inner ℝ _ _ (b.repr ξ) m = @inner ℝ H _ ξ mean := by
    show @inner ℝ _ _ (b.repr ξ) (b.repr mean) = _
    exact LinearIsometryEquiv.inner_map_map _ _ _
  have h_cov :
      (b.repr ξ : Fin (Module.finrank ℝ H) → ℝ) ⬝ᵥ
        S *ᵥ (b.repr ξ : Fin (Module.finrank ℝ H) → ℝ) =
      @inner ℝ H _ ξ (covariance ξ) := by
    have h_eq := covarianceMatrix_quadratic_eq b covariance
      (fun i => b.repr ξ i)
    simp only [star_trivial] at h_eq
    rw [show S = covarianceMatrix b covariance from hS_def, h_eq, b.sum_repr ξ]
  congr 1
  push_cast
  rw [h_mean, h_cov]
  -- NOTE: honest companion added session 346 iter 18 (Stream C).
  -- The hypotheses are the structural data (positive self-adjoint
  -- covariance) — *not* a closed-form charFun witness. The body needs to
  -- *construct* the Gaussian measure with these moments. Mathlib v4.30
  -- supplies `multivariateGaussian μ S` in
  -- `Mathlib.Probability.Distributions.Gaussian.Multivariate` for
  -- `EuclideanSpace ℝ ι` plus `S : Matrix ι ι ℝ` with `S.PosSemidef`,
  -- and `charFun_multivariateGaussian` discharges the identity. The
  -- bridge from PhysProof's `(mean : H, covariance : H →L[ℝ] H)` data
  -- to `(EuclideanSpace ℝ ι × Matrix ι ι ℝ)` via a finite orthonormal
  -- basis is the missing infrastructure step (~150-300 LOC). For
  -- general infinite-dim Hilbert spaces, Bogachev's Kolmogorov-extension
  -- Thm 2.2.4 is the next upstream step.

/-- **Backward-compatible alias for the placeholder.**

    Pre-session-346-iter-18 the name `GaussianCharFunctionHolds.placeholder`
    was an axiomatic discharge of the content-less opaque `Prop`; now the
    name is a discharge that requires a real characteristic-function
    witness (the closed-form Fourier identity at every `ξ`). Callers
    that previously relied on the axiomatic discharge with no hypothesis
    must now supply the witness — see `dirac_zero_covariance` for a
    Tier-1 case that builds the witness explicitly, or
    `of_charFun_eq` for the general bound-witness adapter. -/
theorem GaussianCharFunctionHolds.placeholder
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    [CompleteSpace H] [MeasurableSpace H]
    (mean : H) (covariance : H →L[ℝ] H) (measure : Measure H)
    (h_isGaussian_witness :
      ∀ ξ : H, MeasureTheory.charFun measure ξ =
        Complex.exp ((@inner ℝ H _ ξ mean : ℂ) * Complex.I -
          ((@inner ℝ H _ ξ (covariance ξ) : ℂ)) / 2)) :
    GaussianCharFunctionHolds mean covariance measure :=
  GaussianCharFunctionHolds.of_charFun_eq mean covariance measure
    h_isGaussian_witness

/-- A Gaussian measure on a real Hilbert space H with mean m and
    covariance operator C.

    The fields require C to be positive and self-adjoint. In infinite
    dimensions the mathematically necessary trace-class condition on C is
    NOT a field of this structure — it is enforced only implicitly, through
    the existence of the `measure`/`charFunction` witnesses (no Gaussian
    measure with the stated characteristic functional exists unless C is
    trace class; Sazonov's theorem). Do not read a trace-class constraint
    off this type signature. In finite dimensions, the structure reduces
    to the multivariate normal distribution. -/
@[nolint vacuousDecl]
structure GaussianMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H] where
  /-- The mean vector m ∈ H. For the free scalar field with mass m₀, the mean
  is zero (the Euclidean vacuum is translation-invariant in field space). -/
  mean : H
  /-- The covariance operator C : H → H — positive and self-adjoint per the
  two fields below (trace-class in infinite dimensions is implicit in the
  measure/charFunction witnesses, not stated here). In Euclidean QFT,
  C = (-Δ + m²)⁻¹ is the free propagator, whose kernel C(x, y) gives the
  two-point Schwinger function. -/
  covariance : H →L[ℝ] H
  /-- Positivity of the covariance: ⟨x, Cx⟩ ≥ 0 for all x ∈ H.
  This ensures the Gaussian measure is well-defined (the exponent in the
  density e^{-½⟨x, C⁻¹x⟩} is non-positive). -/
  covariance_pos : ∀ x : H, 0 ≤ @inner ℝ H _ x (covariance x)
  /-- Self-adjointness of the covariance: ⟨x, Cy⟩ = ⟨Cx, y⟩.
  This is a physical requirement: the two-point function must be
  symmetric under exchange of its arguments. -/
  covariance_symm : ∀ x y : H,
    @inner ℝ H _ x (covariance y) = @inner ℝ H _ (covariance x) y
  /-- The underlying probability measure on H. In finite dimensions this is
  the standard multivariate Gaussian; in infinite dimensions it is
  constructed via the Kolmogorov extension theorem or Minlos's theorem. -/
  measure : Measure H
  /-- The Gaussian measure is a probability measure: μ(H) = 1. -/
  isProbability : IsProbabilityMeasure measure
  /-- Characteristic function identity: for every ξ ∈ H, the Fourier
  transform satisfies `charFun μ ξ = exp(⟪ξ, m⟫ * I − ⟪ξ, C ξ⟫ / 2)`.

  Encoded by the concrete `Prop`-valued predicate
  `PhysProof.GaussianCharFunctionHolds`, which unfolds to the literal
  Mathlib `charFun μ ξ = …` identity. Constructors must supply a real
  witness — typically via `GaussianCharFunctionHolds.dirac_zero_covariance`
  for the degenerate Dirac case, or `GaussianCharFunctionHolds.of_charFun_eq`
  for any explicit pointwise bound. The honest sorry'd companion
  `GaussianCharFunctionHolds.placeholder_unconditional` keys the open
  bridge to Mathlib's `IsGaussian.charFun_eq`.

  **Session 346 iter 18:** the previous opaque-as-Prop antipattern (a
  bare default `GaussianCharFunctionHolds.placeholder _ _ _` against
  an axiom-discharged opaque `Prop`) was removed. The default is now
  absent — every constructor must supply a real witness. Reference:
  Bogachev, *Gaussian Measures*, Ch. 2. -/
  charFunction : GaussianCharFunctionHolds mean covariance measure
  /-- Moment generating function identity (real-valued version of the
  characteristic function): for every k ∈ H, exp(⟨k, ·⟩) is integrable
  against the Gaussian measure and its integral satisfies
    E[exp(⟨k, x⟩)] = exp(⟨k, m⟩ + ½⟨k, Ck⟩)

  This is the real-valued analogue of the characteristic function identity,
  obtained by evaluating at ξ = -ik (or equivalently, by direct computation
  with the Gaussian density). It is the key identity for the Cameron-Martin
  theorem: the density exp(⟨k,x⟩ - ½⟨k,Ck⟩) integrates to 1 because
  E[exp(⟨k,x⟩)] = exp(⟨k,m⟩ + ½⟨k,Ck⟩), so factoring out exp(-½⟨k,Ck⟩)
  gives exp(⟨k,m⟩) (which equals 1 for mean-zero measures). -/
  mgf : ∀ (k : H),
    (MeasureTheory.Integrable
      (fun x => Real.exp (@inner ℝ H _ k x)) measure) ∧
    (MeasureTheory.integral measure (fun x =>
      Real.exp (@inner ℝ H _ k x)) =
      Real.exp (@inner ℝ H _ k mean +
        (1 / 2) * @inner ℝ H _ k (covariance k)))

/-- **Inhabitation guard (session 904).** The degenerate Gaussian `δ_m`: mean
    `m`, covariance operator `0`, underlying measure `Measure.dirac m`. This
    is the point mass at `m` viewed as a Gaussian with zero variance, and it
    IS degenerate: it carries none of the physical content the structure is
    meant for (no fluctuations, no propagator, a Cameron-Martin space equal
    to `{0}`, and the trace-class question is void because `C = 0`). What it
    does establish is that the eight fields are jointly satisfiable — in
    particular that the `charFunction` and `mgf` identities are consistent
    with `isProbability` — so no theorem quantifying over
    `μ : GaussianMeasure H` is vacuous. The `charFunction` field reuses the
    existing Tier-1 discharge `GaussianCharFunctionHolds.dirac_zero_covariance`;
    the `mgf` field is `integral_dirac` (`exp ⟪k, m⟫ = exp (⟪k, m⟫ + ½⟪k, 0⟫)`).
    No anonymous `⟨…⟩` or `.mk` witness existed anywhere in the tree before
    this def. Named `def` rather than `example` so the witness census sees a
    producer. -/
noncomputable def trivialGaussianMeasure {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    [OpensMeasurableSpace H] (m : H) : GaussianMeasure H where
  mean := m
  covariance := 0
  covariance_pos := fun x => by simp
  covariance_symm := fun x y => by simp
  measure := Measure.dirac m
  isProbability := inferInstance
  charFunction := GaussianCharFunctionHolds.dirac_zero_covariance m
  mgf := fun k => by
    have hmeas : MeasureTheory.StronglyMeasurable
        (fun x : H => Real.exp (@inner ℝ H _ k x)) :=
      (Real.continuous_exp.comp (continuous_const.inner continuous_id)).stronglyMeasurable
    refine ⟨integrable_dirac' hmeas (by simp), ?_⟩
    rw [integral_dirac' _ _ hmeas]
    simp

theorem gaussianMeasure_nonempty {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    [OpensMeasurableSpace H] (m : H) : Nonempty (GaussianMeasure H) :=
  ⟨trivialGaussianMeasure m⟩

assert_no_sorry gaussianMeasure_nonempty
assert_pure_kernel gaussianMeasure_nonempty

/-- The Cameron-Martin space of a Gaussian measure:
    the set of translations that preserve absolute continuity.

    For a Gaussian measure μ with covariance C, the Cameron-Martin space
    H_CM = Range(C^{1/2}) is a dense subspace of H. More concretely,
    h ∈ H_CM iff ∃ k ∈ H, C k = h. The Cameron-Martin space carries
    its own Hilbert space structure with inner product ⟨h₁, h₂⟩_CM =
    ⟨C⁻¹h₁, C⁻¹h₂⟩ (when C is injective).

    In QFT, translations in the Cameron-Martin space correspond to
    shifts of the field configuration that preserve the structure
    of the path integral measure. -/
def CameronMartinSpace {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) : Set H :=
  Set.range μ.covariance

/-- The covariance operator maps into the Cameron-Martin space. -/
theorem covariance_mem_cameronMartinSpace {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) (k : H) : μ.covariance k ∈ CameronMartinSpace μ :=
  ⟨k, rfl⟩

/-- The Cameron-Martin space contains the zero vector (corresponding to
    the trivial translation, which obviously preserves the measure). -/
theorem zero_mem_cameronMartinSpace {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) : (0 : H) ∈ CameronMartinSpace μ :=
  ⟨0, map_zero μ.covariance⟩

/-- The Cameron-Martin space is closed under addition (it is a subspace). -/
theorem add_mem_cameronMartinSpace {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) {h₁ h₂ : H}
    (hh₁ : h₁ ∈ CameronMartinSpace μ) (hh₂ : h₂ ∈ CameronMartinSpace μ) :
    h₁ + h₂ ∈ CameronMartinSpace μ := by
  obtain ⟨k₁, rfl⟩ := hh₁
  obtain ⟨k₂, rfl⟩ := hh₂
  exact ⟨k₁ + k₂, map_add μ.covariance k₁ k₂⟩

/-- The Cameron-Martin space is closed under scalar multiplication. -/
theorem smul_mem_cameronMartinSpace {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) (c : ℝ) {h : H}
    (hh : h ∈ CameronMartinSpace μ) :
    c • h ∈ CameronMartinSpace μ := by
  obtain ⟨k, rfl⟩ := hh
  exact ⟨c • k, map_smul μ.covariance c k⟩

/-- The Cameron-Martin density (Radon-Nikodym derivative) for translating
    a Gaussian measure by h = C k in the Cameron-Martin space.

    For a Gaussian measure μ with mean m and covariance C, translating by
    h = Ck gives a measure absolutely continuous with respect to μ, with
    density:

      ρ_k(x) = exp(⟨k, x⟩ - ⟨k, m⟩ - ½⟨k, Ck⟩)

    The term ⟨k, x⟩ - ⟨k, m⟩ is the centered linear functional, and
    ⟨k, Ck⟩ = ‖C^{1/2}k‖² is the normalizing constant ensuring ∫ ρ_k dμ = 1.
    For mean-zero measures (m = 0), this reduces to exp(⟨k,x⟩ - ½⟨k,Ck⟩).

    In QFT, this density appears when computing the effect of external
    sources on the path integral: adding a source term J·φ to the action
    shifts the mean of the Gaussian by CJ. -/
def cameronMartinDensity {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) (k : H) : H → ENNReal :=
  fun x => ENNReal.ofReal
    (Real.exp (@inner ℝ H _ k x - @inner ℝ H _ k μ.mean -
      (1 / 2) * @inner ℝ H _ k (μ.covariance k)))

/-- The Cameron-Martin density is measurable.

    This follows from the measurability of the inner product (which is
    continuous, hence measurable) composed with the exponential function. -/
theorem cameronMartinDensity_measurable {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    [BorelSpace H] [SecondCountableTopology H]
    (μ : GaussianMeasure H) (k : H) :
    Measurable (cameronMartinDensity μ k) := by
  unfold cameronMartinDensity
  apply Measurable.ennreal_ofReal
  apply Measurable.comp (g := Real.exp) Real.measurable_exp
  exact ((measurable_const.inner measurable_id).sub
    measurable_const).sub measurable_const

/-- The Cameron-Martin density integrates to 1 against the Gaussian measure.

    This is the key integrability/normalization property: the translated
    measure μ_h is still a probability measure, so the density must
    integrate to 1. Equivalently, E_μ[exp(⟨k,·⟩ - ½⟨k,Ck⟩)] = 1,
    which follows from the characteristic function identity:
      E_μ[exp(⟨k,·⟩)] = exp(⟨k,m⟩ + ½⟨k,Ck⟩)
    (for mean-zero μ, the ⟨k,m⟩ term vanishes). -/
theorem cameronMartinDensity_integral_one {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    [BorelSpace H]
    (μ : GaussianMeasure H) (k : H) :
    ∫⁻ x, cameronMartinDensity μ k x ∂μ.measure = 1 := by
  -- Step 1: Unfold the density and decompose the exponent
  -- The density is exp(<k,x> - <k,m> - 1/2<k,Ck>)
  --         = exp(c) * exp(<k,x>)
  -- where c = -<k,m> - 1/2<k,Ck>
  set c := -@inner ℝ H _ k μ.mean -
    (1 / 2) * @inner ℝ H _ k (μ.covariance k) with hc_def
  -- Step 2: Rewrite density as constant * MGF integrand
  have hexp_split : ∀ x : H, cameronMartinDensity μ k x =
      ENNReal.ofReal (Real.exp c) *
      ENNReal.ofReal (Real.exp (@inner ℝ H _ k x)) := by
    intro x
    simp only [cameronMartinDensity]
    rw [← ENNReal.ofReal_mul (Real.exp_nonneg _)]
    congr 1
    rw [← Real.exp_add]
    congr 1
    simp [hc_def]; ring
  -- Step 3: Factor the constant out of the integral
  rw [show (fun x => cameronMartinDensity μ k x) =
    fun x => ENNReal.ofReal (Real.exp c) *
      ENNReal.ofReal (Real.exp (@inner ℝ H _ k x))
    from funext hexp_split]
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  -- Step 4: Convert lintegral to Bochner integral via MGF
  have hint := (μ.mgf k).1  -- integrability
  have hmgf := (μ.mgf k).2  -- MGF identity
  rw [← ofReal_integral_eq_lintegral_ofReal hint
    (ae_of_all _ (fun x => le_of_lt (Real.exp_pos _)))]
  rw [hmgf]
  -- Step 5: Simplify exp(c) * exp(<k,m> + 1/2<k,Ck>) = exp(0) = 1
  rw [← ENNReal.ofReal_mul (Real.exp_nonneg _), ← Real.exp_add]
  -- c + (<k,m> + 1/2<k,Ck>) = 0
  have hcancel : c + (@inner ℝ H _ k μ.mean +
      (1 / 2) * @inner ℝ H _ k (μ.covariance k)) = 0 := by
    simp [hc_def]
  rw [hcancel, Real.exp_zero, ENNReal.ofReal_one]
  -- REFERENCE: Bogachev, Gaussian Measures, Thm 2.4.1

/-- **Mathlib debt axiom (session 239):** Cameron-Martin density identity for
    Gaussian measures on a Hilbert space.

    **Mathematical content.** For a Gaussian measure `μ` on `H` with
    covariance operator `C` and any `k ∈ H`, the measure translated by
    `C k` coincides with `μ` reweighted by the Cameron-Martin density:
    `μ(· + C k) = μ.withDensity(ρ_k)` where
    `ρ_k(x) = exp(⟨k, x⟩ − ⟨k, m⟩ − ½⟨k, C k⟩)`. This is Cameron-Martin
    (1944); it's the Hilbert-space analogue of the finite-dimensional
    Gaussian change-of-variables formula, and the key input to almost
    everything about Euclidean QFT path integrals.

    **Mathlib gap.** Mathlib v4.30 has Gaussian measures on
    finite-dimensional spaces (`MeasureTheory.Measure.gaussian`) and a
    generic `MeasureTheory.ProbabilityTheory.GaussianPDF`, but does not
    have the Hilbert-space Cameron-Martin identity. Degenne's Brownian
    motion project has formalized pieces of this upstream of Mathlib.
    The in-tree proof is blocked because PhysProof's `GaussianMeasure`
    structure carries an unbundled `(mean, covariance)` pair without a
    canonical realization map back to an `IsGaussian` instance — the
    finite-dim approximation argument would need either the
    `multivariateGaussian` bridge or a Hilbert-space Kolmogorov-extension
    construction (Bogachev Thm 2.2.4), neither of which is currently
    available. The `charFunction` field is now a real
    `GaussianCharFunctionHolds` predicate (session 346 iter 18); the
    open ingredient is the Hilbert-space-valued Gaussian constructor.

    **Why axiom not proof.** The identity is a fundamental theorem of
    probability; Bogachev proves it for Radon Gaussian measures in
    *Gaussian Measures* (AMS 1998). Using it conditionally (and tracking
    the upstream debt explicitly) lets downstream QFT consequences proceed
    without a `sorry` token at the identity's site.

    **Separability hypothesis (session 919).** `[SecondCountableTopology H]`
    was added in s919. Before it, the axiom quantified over every complete
    real inner product space, separable or not, and in that generality ZFC
    does not prove it (if measurable cardinals are consistent). Uniqueness
    of a Borel measure from its characteristic functional is a separable
    theorem (Mathlib's `Measure.ext_of_charFun` assumes
    `SecondCountableTopology`) and can fail without it. The s919
    countermodel takes `H = ℓ²(Option κ)` and any diffuse probability `ν`
    on the full power set of `κ`, and mixes over `a ∼ ν` the law of
    `g • (e_none + e_some a)` with `g` standard normal. The result is a
    genuine `GaussianMeasure` (mean `0`, rank-one covariance onto
    `e_none`, every field proved), yet its translate by `C e_none` gives
    mass `1` to a closed set the Cameron-Martin reweighting gives mass `0`.
    Kernel-checked in hypothesis form, with closure = the three kernel
    axioms: `cm_statement_forbids_rvm` (the pre-s919 statement implies
    that no type carries a diffuse probability measure on all of its
    subsets, i.e. that no real-valued-measurable cardinal exists) and
    `cm_ac_statement_forbids_rvm` (the same for the pre-s919
    `cameron_martin`). ZFC does not prove that conclusion if measurable
    cardinals are consistent (Solovay 1971), so the unrestricted axiom
    could never be retired by a proof. On a separable `H` every Borel
    probability measure is Radon, which is the textbook setting (Da Prato
    and Zabczyk work on separable Hilbert spaces throughout). Record:
    `META/s919-scope/repair/cameron-martin/CameronMartinNonseparable.lean`.

    **References.**
    * Cameron & Martin (1944), *Ann. of Math.*, Vol 45 no 2, pp. 386-396.
    * Bogachev, *Gaussian Measures* (AMS Monographs 62, 1998), Thm 2.6.1.
    * Da Prato & Zabczyk, *Stochastic Equations in Infinite Dimensions*,
      (2nd ed., Cambridge 2014), §1.2. -/
private axiom cameron_martin_withDensity_axiom {H : Type*}
    [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : GaussianMeasure H) (k : H) :
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (cameronMartinDensity μ k)

/-- The translated Gaussian measure equals the original with Cameron-Martin density.

    For h = Ck in the Cameron-Martin space, the translated measure satisfies:
      μ(· + h) = μ.withDensity(ρ_k)
    where ρ_k(x) = exp(⟨k,x⟩ - ⟨k,m⟩ - ½⟨k,Ck⟩).

    This is the precise form of the Cameron-Martin theorem. The absolute
    continuity result (cameron_martin below) is an immediate corollary.

    Discharged in session 239 via `cameron_martin_withDensity_axiom`
    (Mathlib-debt; see that axiom's docstring for the upstream-gap
    analysis and citations).

    `H` is separable (`[SecondCountableTopology H]`, session 919). On a
    non-separable `H` the identity fails in any model of ZFC with a
    real-valued-measurable cardinal: the s919 countermodel shows the
    unrestricted statement rules such cardinals out, which ZFC does not
    prove if measurable cardinals are consistent (see the axiom's
    docstring). -/
theorem cameron_martin_withDensity {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : GaussianMeasure H) (k : H) :
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (cameronMartinDensity μ k) :=
  cameron_martin_withDensity_axiom μ k

/-- Cameron-Martin theorem: translation by h ∈ H_CM gives an
    absolutely continuous measure with explicit Radon-Nikodym derivative.

    The translated measure μ(· + h) is absolutely continuous with respect
    to μ when h lies in the Cameron-Martin space. More precisely, the
    Radon-Nikodym derivative is:

      dμ_h/dμ (x) = exp(⟨C⁻¹h, x⟩ - ⟨C⁻¹h, m⟩ - ½⟨C⁻¹h, h⟩)

    where μ_h = μ(· + h) is the translated measure.

    This is one direction of the Feldman-Hajek theorem, which states that
    two Gaussian measures μ and ν are either equivalent (mutually absolutely
    continuous) or mutually singular, and characterises which case holds
    in terms of the Cameron-Martin space.

    In QFT, this theorem underlies the analysis of symmetries of the path
    integral: a translation of the field φ → φ + h preserves the Gaussian
    measure (up to a density factor) exactly when h lies in the
    Cameron-Martin space of the free-field covariance.

    `H` is separable (`[SecondCountableTopology H]`, session 919). The
    absolute-continuity form fails on non-separable `H` in the same
    countermodel: there the original measure gives a closed set mass `0`
    and its translate gives it mass `1`, so the unrestricted statement
    also implies that no real-valued-measurable cardinal exists
    (`cm_ac_statement_forbids_rvm`, see the axiom's docstring). -/
theorem cameron_martin {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : GaussianMeasure H) (h : H) (hh : h ∈ CameronMartinSpace μ) :
    μ.measure.map (· + h) ≪ μ.measure := by
  -- Unfold h ∈ CameronMartinSpace to get the witness k with h = C k
  obtain ⟨k, rfl⟩ := hh
  -- The translated measure equals μ.withDensity of the Cameron-Martin density
  rw [cameron_martin_withDensity μ k]
  -- withDensity is always absolutely continuous w.r.t. the base measure
  exact withDensity_absolutelyContinuous μ.measure (cameronMartinDensity μ k)
  -- STATUS: Proved modulo cameron_martin_withDensity, which is NOT a sorry —
  -- it is an axiom-discharged theorem (body = the named Mathlib-debt axiom
  -- cameron_martin_withDensity_axiom, session 239; axiom-discharged bucket).
  -- The dependency is the core density identity:
  -- μ.map(·+Ck) = μ.withDensity(exp(⟨k,·⟩ - ½⟨k,Ck⟩)).
  -- Given that identity, absolute continuity follows immediately
  -- from Mathlib's withDensity_absolutelyContinuous.
  -- REFERENCE: Bogachev, Gaussian Measures, Thm 2.6.1

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry GaussianMeasure
-- assert_no_sorry cameron_martin  -- skip: transitive sorry via cameron_martin_withDensity
assert_no_sorry cameronMartinDensity_measurable
assert_no_sorry cameronMartinDensity_integral_one
assert_no_sorry cameron_martin_withDensity
assert_no_sorry GaussianCharFunctionHolds
assert_no_sorry GaussianCharFunctionHolds.dirac_zero_covariance
assert_no_sorry GaussianCharFunctionHolds.of_charFun_eq
assert_no_sorry GaussianCharFunctionHolds.placeholder
assert_no_sorry GaussianCharFunctionHolds.placeholder_unconditional
-- skip: honest sorry'd companion (session 346 iter 18 retirement)
end PhysProof
-- ============================================================

-- ===== record body (verbatim, imports removed) =====

set_option autoImplicit false

/-!
# s919 repair record: why `cameron_martin_withDensity_axiom` now assumes separability

Session 919 added `[SecondCountableTopology H]` to `cameron_martin_withDensity_axiom`,
`cameron_martin_withDensity` and `cameron_martin`
(`PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean`). This file is the evidence,
kept outside the library: a countermodel against the PRE-s919 statements, stated over
those statements verbatim as `Prop`-valued definitions, so it refers to no axiom and
compiles identically before and after the repair lands.

It is adapted from the s919 scout probe
`META/s919-scope/axiom-sweep/analysis-debt/CameronMartinNonseparable.lean` (whose two
`example` ties and live corollary `live_axiom_forbids_rvm` quote the pre-s919 axiom and
stop elaborating once the repair lands). The construction section is copied verbatim.

The axiom quantified over every complete real inner product space `H` with its Borel
sigma-algebra. Characteristic functionals determine Borel measures only on separable
spaces (Mathlib's `Measure.ext_of_charFun` assumes `SecondCountableTopology`). On a
non-separable Hilbert space a Borel probability measure that is not concentrated on a
separable subspace can have exactly the characteristic functional and moment generating
function of a Gaussian while failing Cameron-Martin. Such a measure exists as soon as
some type carries a diffuse probability measure on its full power set (a
real-valued-measurable cardinal; Banach-Ulam, Solovay 1971), which ZFC neither proves nor
refutes (relative to a measurable cardinal).

**Kernel-checked here (hypothesis form, closure = the three kernel axioms):**

* `cm_statement_forbids_rvm`: the pre-s919 `cameron_martin_withDensity` statement implies
  that no type carries a diffuse probability measure on all of its subsets.
* `cm_ac_statement_forbids_rvm`: the same for the pre-s919 `cameron_martin` statement
  (absolute continuity only), so both theorems needed the hypothesis, not only the axiom.
* `countermodel_space_not_secondCountable`: the countermodel's space `ℓ²(Option κ)` is
  NOT second countable whenever `κ` carries a diffuse probability measure, so the s919
  hypothesis excludes exactly the countermodel and the argument does not reach the
  repaired statement.
* `cmStatement_imp_sep`: the pre-s919 statement implies the s919 one (a one-line
  specialisation, recorded so the direction of the repair is explicit; no content).

Construction. `H = ℓ²(Option κ)`, `e₀ = δ_none`, `v_a = δ_none + δ_some a`.
`μ = ν.bind (a ↦ law of g • v_a, g ∼ N(0,1))`. For every `w ∈ H`, `w (some a) = 0` for
`ν`-a.e. `a` (countable support, diffuse `ν`), so `⟪w, ·⟫` has law `N(0, (w none)²)`
under `μ`: `μ` is a `GaussianMeasure` with mean `0` and covariance `x ↦ ⟪e₀, x⟫ e₀`. Every
`μ`-sample satisfies `‖x‖² = 2 ⟪e₀, x⟫²`; after translating by `C e₀ = e₀` almost none do.
So the translated measure and the Cameron-Martin reweighting disagree on that closed set,
and the translate is not even absolutely continuous with respect to `μ`.
-/

namespace S919CM

open MeasureTheory ProbabilityTheory

/-- The PRE-s919 `cameron_martin_withDensity_axiom` statement, verbatim, at universe 0
(no separability hypothesis). -/
def CMStatement : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (k : H),
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (PhysProof.cameronMartinDensity μ k)

/-- The PRE-s919 `cameron_martin` statement (absolute continuity), verbatim, at universe 0. -/
def CMACStatement : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (h : H), h ∈ PhysProof.CameronMartinSpace μ →
    μ.measure.map (· + h) ≪ μ.measure

/-- The s919 (repaired) statement at universe 0: the same identity on separable `H`. -/
def CMStatementSep : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (k : H),
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (PhysProof.cameronMartinDensity μ k)

/-- The repair only drops cases: the old statement specialises to the new one. -/
theorem cmStatement_imp_sep (hCM : CMStatement) : CMStatementSep :=
  fun μ k => hCM μ k

section Construction

variable {κ : Type}

/-- `ℓ²(Option κ)`. -/
abbrev HH (κ : Type) : Type := ↥(lp (fun _ : Option κ => ℝ) 2)

noncomputable instance instMS (κ : Type) : MeasurableSpace (HH κ) := borel _

instance instBorel (κ : Type) : BorelSpace (HH κ) := ⟨rfl⟩

variable [DecidableEq κ]

/-- Standard basis vector. -/
noncomputable def ee (i : Option κ) : HH κ := lp.single (E := fun _ : Option κ => ℝ) 2 i (1 : ℝ)

/-- `v_a = δ_none + δ_some a`. -/
noncomputable def vv (a : κ) : HH κ := ee none + ee (some a)

theorem inner_ee_left (i : Option κ) (x : HH κ) : inner ℝ (ee i) x = x i := by
  rw [ee, lp.inner_single_left, real_inner_eq_re_inner]
  simp

theorem inner_ee_self (i : Option κ) : inner ℝ (ee i : HH κ) (ee i) = 1 := by
  rw [inner_ee_left]
  simp [ee]

theorem inner_ee_ne {i j : Option κ} (h : i ≠ j) : inner ℝ (ee i : HH κ) (ee j) = 0 := by
  rw [inner_ee_left]
  simp [ee, Ne.symm h]

theorem inner_e0_ea (a : κ) : inner ℝ (ee none : HH κ) (ee (some a)) = 0 :=
  inner_ee_ne (by simp)

theorem inner_ea_e0 (a : κ) : inner ℝ (ee (some a) : HH κ) (ee none) = 0 :=
  inner_ee_ne (by simp)

theorem inner_e0_vv (a : κ) : inner ℝ (ee none : HH κ) (vv a) = 1 := by
  rw [vv, inner_add_right, inner_ee_self, inner_e0_ea, add_zero]

theorem norm_vv_sq (a : κ) : ‖(vv a : HH κ)‖ ^ 2 = 2 := by
  rw [← real_inner_self_eq_norm_sq, vv, inner_add_left, inner_add_right, inner_add_right,
    inner_ee_self, inner_ee_self, inner_e0_ea, inner_ea_e0]
  norm_num

theorem inner_vv_right (w : HH κ) (a : κ) : inner ℝ w (vv a) = w none + w (some a) := by
  rw [real_inner_comm, vv, inner_add_left, inner_ee_left, inner_ee_left]

theorem continuous_smul_vv (a : κ) : Continuous (fun g : ℝ => g • (vv a : HH κ)) :=
  continuous_id.smul continuous_const

theorem measurable_smul_vv (a : κ) : Measurable (fun g : ℝ => g • (vv a : HH κ)) :=
  (continuous_smul_vv a).measurable

theorem measurable_inner_left (w : HH κ) : Measurable (fun x : HH κ => inner ℝ w x) :=
  (continuous_const.inner continuous_id).measurable

/-- The kernel `a ↦ law of g • v_a`, `g ∼ N(0,1)`. -/
noncomputable def KK (a : κ) : Measure (HH κ) :=
  (gaussianReal 0 1).map (fun g : ℝ => g • vv a)

instance (a : κ) : IsProbabilityMeasure (KK a) :=
  Measure.isProbabilityMeasure_map (measurable_smul_vv a).aemeasurable

variable [MeasurableSpace κ] [DiscreteMeasurableSpace κ]

/-- The pathological "Gaussian". -/
noncomputable def muK (ν : Measure κ) : Measure (HH κ) := ν.bind KK

theorem muK_apply (ν : Measure κ) {S : Set (HH κ)} (hS : MeasurableSet S) :
    muK ν S = ∫⁻ a, KK a S ∂ν :=
  Measure.bind_apply hS (Measurable.of_discrete (f := (KK : κ → Measure (HH κ)))).aemeasurable

instance (ν : Measure κ) [IsProbabilityMeasure ν] : IsProbabilityMeasure (muK ν) := by
  constructor
  rw [muK_apply ν MeasurableSet.univ]
  simp

/-- Countable support: for `ν`-a.e. `a`, `w (some a) = 0`. -/
theorem ae_coeff_zero (ν : Measure κ) [NoAtoms ν] (w : HH κ) : ∀ᵐ a ∂ν, w (some a) = 0 := by
  have hsum : Summable (fun i => ‖w i‖ ^ (2 : ENNReal).toReal) :=
    (lp.memℓp w).summable (by norm_num)
  have hc : (Function.support (fun i => ‖w i‖ ^ (2 : ENNReal).toReal)).Countable :=
    hsum.countable_support
  have hc' : {a : κ | w (some a) ≠ 0}.Countable := by
    refine (hc.preimage (Option.some_injective κ)).mono ?_
    intro a ha
    simp only [Set.mem_setOf_eq] at ha
    simp only [Set.mem_preimage, Function.mem_support]
    have : ‖w (some a)‖ ≠ 0 := norm_ne_zero_iff.mpr ha
    exact fun h0 => this (by
      have h2 : (2 : ENNReal).toReal = 2 := by norm_num
      rw [h2] at h0
      exact pow_eq_zero_iff (n := 2) (by norm_num) |>.mp (by exact_mod_cast h0))
  rw [ae_iff]
  simpa using hc'.measure_zero ν

/-- Each linear functional `⟪w, ·⟫` is `N(0, (w none)²)` under `muK ν`. -/
theorem map_inner_muK (ν : Measure κ) [IsProbabilityMeasure ν] [NoAtoms ν] (w : HH κ) :
    (muK ν).map (fun x => inner ℝ w x) = gaussianReal 0 ⟨(w none) ^ 2, sq_nonneg _⟩ := by
  ext S hS
  rw [Measure.map_apply (measurable_inner_left w) hS,
    muK_apply ν (measurable_inner_left w hS)]
  have hae : ∀ᵐ a ∂ν, KK a ((fun x => inner ℝ w x) ⁻¹' S)
      = gaussianReal 0 ⟨(w none) ^ 2, sq_nonneg _⟩ S := by
    filter_upwards [ae_coeff_zero ν w] with a ha
    rw [← Measure.map_apply (measurable_inner_left w) hS, KK,
      Measure.map_map (measurable_inner_left w) (measurable_smul_vv a)]
    have hfun : ((fun x => inner ℝ w x) ∘ fun g : ℝ => g • (vv a : HH κ))
        = fun g => g * (w none) := by
      funext g
      simp only [Function.comp, inner_smul_right, inner_vv_right, ha, add_zero]
    rw [hfun, gaussianReal_map_mul_const, mul_zero, mul_one]
    rfl
  rw [lintegral_congr_ae hae, lintegral_const, measure_univ, mul_one]

/-- The covariance: rank-one projection onto `e₀`. -/
noncomputable def CC : HH κ →L[ℝ] HH κ := (innerSL ℝ (ee none : HH κ)).smulRight (ee none)

theorem CC_apply (x : HH κ) : CC x = x none • (ee none : HH κ) := by
  simp [CC, inner_ee_left]

theorem inner_CC (x : HH κ) : inner ℝ x (CC x) = (x none) ^ 2 := by
  rw [CC_apply, inner_smul_right, real_inner_comm, inner_ee_left]
  ring

/-- `muK ν` is a `GaussianMeasure` (mean 0, covariance `CC`). -/
noncomputable def gaussK (ν : Measure κ) [IsProbabilityMeasure ν] [NoAtoms ν] :
    PhysProof.GaussianMeasure (HH κ) where
  mean := 0
  covariance := CC
  covariance_pos := fun x => by rw [inner_CC]; positivity
  covariance_symm := fun x y => by
    rw [CC_apply, CC_apply, inner_smul_right, inner_smul_left, real_inner_comm (ee none) x,
      inner_ee_left, inner_ee_left]
    simp [mul_comm]
  measure := muK ν
  isProbability := inferInstance
  charFunction := by
    intro ξ
    have hmap := map_inner_muK ν ξ
    have hφ : AEMeasurable (fun x : HH κ => inner ℝ ξ x) (muK ν) :=
      (measurable_inner_left ξ).aemeasurable
    have hf : AEStronglyMeasurable (fun t : ℝ => Complex.exp ((t : ℂ) * Complex.I))
        ((muK ν).map (fun x => inner ℝ ξ x)) :=
      (by fun_prop : Continuous fun t : ℝ => Complex.exp ((t : ℂ) * Complex.I)).aestronglyMeasurable
    have h1 := integral_map hφ hf
    rw [hmap] at h1
    rw [charFun_apply]
    have h2 : (fun x : HH κ => Complex.exp ((inner ℝ x ξ : ℂ) * Complex.I))
        = fun x => Complex.exp ((inner ℝ ξ x : ℂ) * Complex.I) := by
      funext x; rw [real_inner_comm]
    rw [h2, ← h1]
    have hcf := charFun_gaussianReal (μ := 0) (v := ⟨(ξ none) ^ 2, sq_nonneg _⟩) 1
    rw [charFun_apply_real] at hcf
    simp only [Complex.ofReal_one, one_mul] at hcf
    rw [hcf, inner_CC]
    simp
    rw [← Complex.ofReal_pow]
    rfl
  mgf := by
    intro k
    have hmap := map_inner_muK ν k
    have hint : Integrable (fun t : ℝ => Real.exp t) (gaussianReal 0 ⟨(k none) ^ 2, sq_nonneg _⟩) := by
      simpa using integrable_exp_mul_gaussianReal (μ := 0) (v := ⟨(k none) ^ 2, sq_nonneg _⟩) 1
    have hφ : AEMeasurable (fun x : HH κ => inner ℝ k x) (muK ν) :=
      (measurable_inner_left k).aemeasurable
    refine ⟨?_, ?_⟩
    · rw [← hmap] at hint
      exact (integrable_map_measure Real.continuous_exp.aestronglyMeasurable hφ).mp hint
    · have h1 := integral_map hφ
        (Real.continuous_exp.aestronglyMeasurable (μ := (muK ν).map (fun x => inner ℝ k x)))
      rw [hmap] at h1
      rw [← h1]
      have hm := congrFun (mgf_id_gaussianReal (μ := 0) (v := ⟨(k none) ^ 2, sq_nonneg _⟩)) 1
      simp only [mgf, id, one_mul] at hm
      rw [hm, inner_CC]
      simp only [inner_zero_right]
      ring_nf
      rfl

/-- The closed set `‖x‖² = 2 ⟪e₀, x⟫²`. -/
def TT : Set (HH κ) := {x | ‖x‖ ^ 2 = 2 * (inner ℝ (ee none : HH κ) x) ^ 2}

theorem measurableSet_TT : MeasurableSet (TT : Set (HH κ)) := by
  refine (isClosed_eq (continuous_norm.pow 2)
    (continuous_const.mul ((continuous_const.inner continuous_id).pow 2))).measurableSet

theorem smul_vv_mem_TT (a : κ) (g : ℝ) : g • (vv a : HH κ) ∈ (TT : Set (HH κ)) := by
  simp only [TT, Set.mem_setOf_eq, norm_smul, mul_pow, norm_vv_sq, inner_smul_right, inner_e0_vv,
    Real.norm_eq_abs, sq_abs]
  ring

theorem translate_mem_TT_iff (a : κ) (g : ℝ) :
    g • (vv a : HH κ) + ee none ∈ (TT : Set (HH κ)) ↔ g = -1 / 2 := by
  have hn : ‖g • (vv a : HH κ) + ee none‖ ^ 2 = (g + 1) ^ 2 + g ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [vv, smul_add, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right,
      inner_ee_self, inner_e0_ea, inner_ea_e0, conj_trivial]
    ring
  have hi : inner ℝ (ee none : HH κ) (g • vv a + ee none) = g + 1 := by
    rw [inner_add_right, inner_smul_right, inner_e0_vv, inner_ee_self, mul_one]
  simp only [TT, Set.mem_setOf_eq, hn, hi]
  constructor
  · intro h; linarith
  · intro h; subst h; ring

theorem muK_TT_compl (ν : Measure κ) : muK ν (TT : Set (HH κ))ᶜ = 0 := by
  rw [muK_apply ν measurableSet_TT.compl]
  have : ∀ a, KK a (TT : Set (HH κ))ᶜ = 0 := by
    intro a
    rw [KK, Measure.map_apply (measurable_smul_vv a) measurableSet_TT.compl]
    have hempty : (fun g : ℝ => g • (vv a : HH κ)) ⁻¹' (TT : Set (HH κ))ᶜ = ∅ := by
      ext g
      simp only [Set.mem_preimage, Set.mem_compl_iff, Set.mem_empty_iff_false, iff_false, not_not]
      exact smul_vv_mem_TT a g
    rw [hempty, measure_empty]
  simp [this]

theorem map_translate_TT_compl (ν : Measure κ) [IsProbabilityMeasure ν] :
    (muK ν).map (· + (ee none : HH κ)) (TT : Set (HH κ))ᶜ = 1 := by
  have hmeas : Measurable (· + (ee none : HH κ)) := measurable_add_const _
  rw [Measure.map_apply hmeas measurableSet_TT.compl,
    muK_apply ν (hmeas measurableSet_TT.compl)]
  have : ∀ a, KK a ((· + (ee none : HH κ)) ⁻¹' (TT : Set (HH κ))ᶜ) = 1 := by
    intro a
    rw [KK, Measure.map_apply (measurable_smul_vv a) (hmeas measurableSet_TT.compl)]
    have hset : (fun g : ℝ => g • (vv a : HH κ)) ⁻¹' ((· + (ee none : HH κ)) ⁻¹' (TT : Set (HH κ))ᶜ)
        = {(-1 / 2 : ℝ)}ᶜ := by
      ext g
      simp only [Set.mem_preimage, Set.mem_compl_iff, Set.mem_singleton_iff]
      rw [translate_mem_TT_iff]
    rw [hset]
    haveI := noAtoms_gaussianReal (μ := 0) (v := 1) one_ne_zero
    rw [prob_compl_eq_one_sub (measurableSet_singleton _), measure_singleton, tsub_zero]
  rw [lintegral_congr this]
  simp

end Construction

/-- **Main result (hypothesis form).** The pre-s919 Cameron-Martin statement forbids every
diffuse probability measure on a discrete measurable space. -/
theorem cm_statement_forbids_diffuse_discrete_measure (hCM : CMStatement)
    (κ : Type) [MeasurableSpace κ] [DiscreteMeasurableSpace κ]
    (ν : Measure κ) [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) : False := by
  classical
  haveI : NoAtoms ν := ⟨hdiff⟩
  have h := hCM (gaussK ν) (ee none)
  have hC : (gaussK ν).covariance (ee none) = (ee none : HH κ) := by
    show CC (ee none) = ee none
    rw [CC_apply, ← inner_ee_left, inner_ee_self, one_smul]
  have hmeasure : (gaussK ν).measure = muK ν := rfl
  rw [hC, hmeasure] at h
  have h1 := map_translate_TT_compl (κ := κ) ν
  rw [h, withDensity_apply _ measurableSet_TT.compl,
    Measure.restrict_eq_zero.mpr (muK_TT_compl ν), lintegral_zero_measure] at h1
  exact zero_ne_one h1

/-- Corollary: the pre-s919 statement implies there is no countably additive diffuse
probability measure defined on ALL subsets of a type (no real-valued-measurable cardinal;
e.g. no extension of a diffuse probability to every subset of `ℝ`, the Banach-Ulam
measure problem), which ZFC does not prove if measurable cardinals are consistent
(Solovay 1971). -/
theorem cm_statement_forbids_rvm (hCM : CMStatement) (κ : Type) :
    ¬ ∃ ν : @Measure κ ⊤, @IsProbabilityMeasure κ ⊤ ν ∧ ∀ a, ν {a} = 0 := by
  rintro ⟨ν, hν, hdiff⟩
  letI : MeasurableSpace κ := ⊤
  haveI : DiscreteMeasurableSpace κ := ⟨fun _ => trivial⟩
  exact cm_statement_forbids_diffuse_discrete_measure hCM κ ν hdiff

/-- The pre-s919 `cameron_martin` (absolute continuity) statement forbids every diffuse
probability measure on a discrete measurable space: in the countermodel the translate by
`C e₀ = e₀` gives the closed set `Tᶜ` mass `1`, while the original measure gives it `0`. -/
theorem cm_ac_statement_forbids_diffuse_discrete_measure (hAC : CMACStatement)
    (κ : Type) [MeasurableSpace κ] [DiscreteMeasurableSpace κ]
    (ν : Measure κ) [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) : False := by
  classical
  haveI : NoAtoms ν := ⟨hdiff⟩
  have hC : (gaussK ν).covariance (ee none) = (ee none : HH κ) := by
    show CC (ee none) = ee none
    rw [CC_apply, ← inner_ee_left, inner_ee_self, one_smul]
  have hmem : (ee none : HH κ) ∈ PhysProof.CameronMartinSpace (gaussK ν) :=
    ⟨ee none, hC⟩
  have h := hAC (gaussK ν) (ee none) hmem
  have hmeasure : (gaussK ν).measure = muK ν := rfl
  rw [hmeasure] at h
  have h1 := map_translate_TT_compl (κ := κ) ν
  rw [h (muK_TT_compl ν)] at h1
  exact zero_ne_one h1

/-- Corollary: the pre-s919 `cameron_martin` statement also implies there is no
real-valued-measurable cardinal. -/
theorem cm_ac_statement_forbids_rvm (hAC : CMACStatement) (κ : Type) :
    ¬ ∃ ν : @Measure κ ⊤, @IsProbabilityMeasure κ ⊤ ν ∧ ∀ a, ν {a} = 0 := by
  rintro ⟨ν, hν, hdiff⟩
  letI : MeasurableSpace κ := ⊤
  haveI : DiscreteMeasurableSpace κ := ⟨fun _ => trivial⟩
  exact cm_ac_statement_forbids_diffuse_discrete_measure hAC κ ν hdiff

/-- Distinct basis vectors of `ℓ²(Option κ)` are at distance `√2`, so at least `1`. -/
theorem one_le_dist_ee {κ : Type} [DecidableEq κ] {i j : Option κ} (hij : i ≠ j) :
    1 ≤ dist (ee i : HH κ) (ee j) := by
  have hsq : dist (ee i : HH κ) (ee j) ^ 2 = 2 := by
    rw [dist_eq_norm, ← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right,
      inner_sub_right, inner_ee_self, inner_ee_self, inner_ee_ne hij, inner_ee_ne (Ne.symm hij)]
    norm_num
  nlinarith [dist_nonneg (x := (ee i : HH κ)) (y := ee j)]

/-- If `ℓ²(Option κ)` is second countable then `κ` is countable: the balls of radius `1/2`
around the `e_some a` are pairwise disjoint and open. -/
theorem countable_of_secondCountable_HH (κ : Type) [SecondCountableTopology (HH κ)] :
    Countable κ := by
  classical
  refine Pairwise.countable_of_isOpen_disjoint
    (s := fun a : κ => Metric.ball (ee (some a) : HH κ) (1 / 2)) ?_
    (fun _ => Metric.isOpen_ball) (fun _ => ⟨_, Metric.mem_ball_self (by norm_num)⟩)
  intro a b hab
  have hd := one_le_dist_ee (κ := κ) (i := some a) (j := some b) (by simpa using hab)
  exact Metric.ball_disjoint_ball (by linarith)

/-- A type carrying a diffuse probability measure is uncountable. -/
theorem not_countable_of_diffuse (κ : Type) [MeasurableSpace κ] (ν : Measure κ)
    [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) : ¬ Countable κ := by
  intro hc
  haveI : NoAtoms ν := ⟨hdiff⟩
  have h0 : ν Set.univ = 0 := Set.countable_univ.measure_zero ν
  simp at h0

/-- **The s919 hypothesis excludes the countermodel.** If `κ` carries a diffuse probability
measure (as a real-valued-measurable cardinal does, on its full power set), then
`ℓ²(Option κ)` is not second countable, so the repaired statement (`CMStatementSep`) is
not reached by the countermodel. -/
theorem countermodel_space_not_secondCountable (κ : Type) [MeasurableSpace κ]
    (ν : Measure κ) [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) :
    ¬ SecondCountableTopology (HH κ) := fun h => by
  haveI := h
  exact not_countable_of_diffuse κ ν hdiff (countable_of_secondCountable_HH κ)

end S919CM

#print axioms S919CM.cmStatement_imp_sep
#print axioms S919CM.cm_statement_forbids_diffuse_discrete_measure
#print axioms S919CM.cm_statement_forbids_rvm
#print axioms S919CM.cm_ac_statement_forbids_diffuse_discrete_measure
#print axioms S919CM.cm_ac_statement_forbids_rvm
#print axioms S919CM.countermodel_space_not_secondCountable

-- ============================================================
-- Adversarial ties against the PATCHED declarations (same file).
/-- Repaired public theorem inhabits the record's separable statement. -/
example : S919CM.CMStatementSep := fun μ k => PhysProof.cameron_martin_withDensity μ k

/-- Repaired private axiom inhabits the record's separable statement. -/
example : S919CM.CMStatementSep := fun μ k => PhysProof.cameron_martin_withDensity_axiom μ k

-- EXPECTED FAILURE 1: the repaired theorem no longer yields the pre-s919 statement.
example : S919CM.CMStatement := fun μ k => PhysProof.cameron_martin_withDensity μ k

-- EXPECTED FAILURE 2: the repaired AC theorem no longer yields the pre-s919 AC statement.
example : S919CM.CMACStatement := fun μ h hh => PhysProof.cameron_martin μ h hh

-- EXPECTED FAILURE 3: the repaired axiom cannot be instantiated at the countermodel space.
example (κ : Type) [MeasurableSpace κ] [DiscreteMeasurableSpace κ] [DecidableEq κ]
    (ν : MeasureTheory.Measure κ) [MeasureTheory.IsProbabilityMeasure ν]
    [MeasureTheory.NoAtoms ν] :
    (S919CM.gaussK ν).measure.map (· + (S919CM.gaussK ν).covariance (S919CM.ee none)) =
      (S919CM.gaussK ν).measure.withDensity
        (PhysProof.cameronMartinDensity (S919CM.gaussK ν) (S919CM.ee none)) :=
  PhysProof.cameron_martin_withDensity_axiom (S919CM.gaussK ν) (S919CM.ee none)

#print axioms PhysProof.cameron_martin_withDensity_axiom
#print axioms PhysProof.cameron_martin_withDensity
#print axioms PhysProof.cameron_martin
