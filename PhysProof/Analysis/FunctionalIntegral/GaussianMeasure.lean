/- @dashboard
id: gaussian
label: Gaussian Measures
phase: 1
difficulty: hard
blocks: refl_pos
blockedBy:
desc: Probability measures on infinite-dimensional spaces; basis for path integrals
relevance: The Euclidean path integral for Yang-Mills is formally a Gaussian measure perturbed by the interaction. Constructive QFT builds the Yang-Mills measure as a limit of Gaussians on finite-dimensional approximations.
diffRationale: Gaussian measures on infinite-dimensional Hilbert spaces are not in Mathlib (Degenne's Brownian motion project has formalized pieces upstream). The Cameron-Martin density identity is proved in-house from the structure's mgf and charFunction fields by complex-MGF continuation and Measure.ext_of_charFun.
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
* `PhysProof.cameronMartinDensity` -- the Cameron-Martin density `ρ_k`
* `PhysProof.GaussianMeasure.mgf_inner_withDensity`,
  `PhysProof.GaussianMeasure.integrableExpSet_inner_withDensity` -- real
  moment generating function of `⟨ξ, ·⟩` under `μ.withDensity ρ_k`
* `PhysProof.GaussianMeasure.charFun_withDensity`,
  `PhysProof.GaussianMeasure.charFun_map_translate` -- characteristic
  functions of the reweighted and of the translated measure (both Gaussian
  with mean `m + Ck` and covariance `C`)
* `PhysProof.cameron_martin_withDensity` -- `μ(· + Ck) = μ.withDensity ρ_k`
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

## What is and is not claimed

Every Cameron-Martin statement in this file is for a **separable** real
Hilbert space (`[SecondCountableTopology H]`, session 919): on some
non-separable `H` the identity fails in any model of ZFC with a
real-valued-measurable cardinal, and separability is genuinely consumed by
`Measure.ext_of_charFun`. Not claimed: the singularity converse (translations
outside `Set.range C` are singular), the Feldman-Hajek dichotomy, or the
existence of a Gaussian measure with a prescribed trace-class covariance; a
`GaussianMeasure` is consumed as given, and only its `mgf` and `charFunction`
fields enter the Cameron-Martin proof. The `[MeasurableAdd H]` binder on the
Cameron-Martin theorems is kept for statement stability and is not used by
the proof.
-/

/- PLAIN
Picture a dartboard where darts cluster near the bullseye in concentric bell-curve rings — this file builds that same haze, but over a space whose 'points' are entire shapes (functions) instead of single spots, and shows that nudging the whole haze sideways by an **allowed** amount still describes the **same** kind of cloud, just reweighted. The proven core is the exact reweighting recipe, the fact that it conserves total probability (the haze always sums to 100%), and the sideways nudge itself: the nudged cloud and the reweighted cloud have the same Fourier fingerprint, and on a separable space a fingerprint pins the cloud down.
confidence: 80
breaks: A flat dartboard hides that the haze lives over an infinite-dimensional function space, where only special Cameron–Martin shifts keep the two clouds comparable (Feldman–Hájek) and the fingerprint argument needs the space to be separable.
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
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Moments.ComplexMGF
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/- REFERENCES
TEXTBOOK: Bogachev, Gaussian Measures, AMS Mathematical Surveys and Monographs Vol. 62, 1998
  url: https://bookstore.ams.org/surv-62
  doi: 10.1090/surv/062/03
  cited_by: 6
  "Ch. 2: Gaussian measures on Hilbert spaces; characteristic function identity; Cameron-Martin theorem (Thm 2.6.1)"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View (2nd ed.), Springer 1987
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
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
  doi: 10.1090/chel/351
  "Gaussian measures on path spaces; connection to Euclidean QFT and Feynman-Kac formula"

PAPER: [Bogachev, Gaussian Measures, Ch. 2](https://bookstore.ams.org/surv-62)
  url: https://bookstore.ams.org/surv-62
  doi: 10.1090/surv/062/03
  cited_by: 6

PAPER: Standard measurability argument (measure-theory folklore; no external citation — grafted fields removed s797)

PAPER: Bogachev, Gaussian Measures, Thm 2.4.1
  url: https://doi.org/10.1090/surv/062/03
  doi: 10.1090/surv/062/03
  cited_by: 6

PAPER: [Bogachev, Gaussian Measures, Thm 2.6.1](https://bookstore.ams.org/surv-62)
  url: https://bookstore.ams.org/surv-62
  doi: 10.1090/surv/062/03
  cited_by: 6
-/

/- NARRATIVE
This file formalizes Gaussian measures on real Hilbert spaces and the Cameron-Martin theorem, the mathematical bedrock for making sense of the path integrals of quantum field theory, where the free-field Euclidean measure is a Gaussian with covariance C = (-Delta + m^2)^{-1}. Following Bogachev's Gaussian Measures (AMS 1998) and the original Cameron-Martin paper (1944), the structure GaussianMeasure bundles a mean, a positive self-adjoint covariance operator, an underlying probability measure, a concrete characteristic-function field charFunction (the predicate GaussianCharFunctionHolds, asserting Mathlib's charFun equals exp(i⟪ξ,m⟫ - ⟪ξ,Cξ⟫/2)), and an mgf identity. That predicate is genuinely discharged in two regimes: dirac_zero_covariance for the degenerate Dirac case and, notably, GaussianCharFunctionHolds.placeholder_unconditional, which on finite-dimensional H (with BorelSpace H and a positive, self-adjoint covariance) constructs an honest witness by pulling Mathlib's multivariateGaussian back along an orthonormal basis (covarianceMatrix, its isHermitian/posSemidef lemmas, gaussianMeasureOnH, charFun_multivariateGaussian). The Cameron-Martin space (Set.range covariance) is proved a subspace; cameronMartinDensity is proved measurable and proved to integrate to 1 via the MGF. Physically this density governs how external source insertions translate the field measure. Formalization status: the file has zero sorry proof-terms and no local axiom; every theorem carries a real proof. The measure-level identity μ(·+Ck) = μ.withDensity(ρ_k), carried from session 239 to 2026-10-16 as the private axiom cameron_martin_withDensity_axiom, is now a private theorem of the same name and statement: the mgf field gives the real moment generating function of the linear functional ⟪ξ,·⟫ under the reweighted measure (mgf_inner_withDensity, integrableExpSet_inner_withDensity), Mathlib's eqOn_complexMGF_of_mgf' continues it to the complex plane where it is the Gaussian complexMGF_id_gaussianReal, evaluation at i gives the characteristic function of the reweighted measure (charFun_withDensity), the charFunction field plus charFun_map_add_const give the same characteristic function for the translate (charFun_map_translate), and Measure.ext_of_charFun identifies the two measures; cameron_martin_withDensity and the corollary cameron_martin are pure-kernel. Since session 919 all three are stated for separable H only (SecondCountableTopology H): a non-separable countermodel showed that the unrestricted statement forbids real-valued-measurable cardinals, so ZFC does not prove it if measurable cardinals are consistent; separability is genuinely consumed by Measure.ext_of_charFun in the proof.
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
    `charFun` identity. The proved existence theorem
    `GaussianCharFunctionHolds.placeholder_unconditional` assumes
    `[FiniteDimensional ℝ H]`, `[BorelSpace H]` and a positive,
    self-adjoint covariance. It returns a probability measure satisfying
    this predicate, namely Mathlib's `multivariateGaussian` mapped to `H`
    along `(stdOrthonormalBasis ℝ H).repr.symm`. It does not cover
    infinite-dimensional `H`. -/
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
`v := ∑ i, x i • b i ∈ H`. Both helpers below are sorry-free; the
proof of `GaussianCharFunctionHolds.placeholder_unconditional` uses
them.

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
  infer_instance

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
/-- **Gaussian characteristic function: finite-dimensional existence (closed session 347 iter 4).**

    Existence of a Gaussian probability measure with prescribed mean
    and PSD-self-adjoint covariance, on a finite-dimensional real
    Hilbert space `H` with `[BorelSpace H]`. Realised by pushing
    Mathlib's `multivariateGaussian` forward from coordinate space along
    the orthonormal basis isometry `b.repr.symm`. Infinite-dimensional
    `H` is not covered.

    Decomposition (session 347):
    * `covarianceMatrix b covariance` reads off the matrix entries
      `M i j = ⟪b i, covariance (b j)⟫` from the operator data.
    * `covarianceMatrix_isHermitian` and `covarianceMatrix_posSemidef`
      translate the operator-level positivity / self-adjointness to
      `Matrix.PosSemidef`, using a lifted-vector argument.
    * `gaussianMeasureOnH b m S := (multivariateGaussian m S).map b.repr.symm`
      produces the measure on `H` itself; its `IsProbabilityMeasure`
      instance `gaussianMeasureOnH_isProbabilityMeasure` is proved by
      unfolding and `infer_instance`, which finds Mathlib's
      `MeasureTheory.instIsProbabilityMeasureMap`.
    * The `charFun` identity follows from `integral_map` plus the
      isometry inner-product flip (`LinearIsometryEquiv.inner_map_eq_flip`,
      `…inner_map_map`) plus
      `ProbabilityTheory.charFun_multivariateGaussian` plus
      `covarianceMatrix_quadratic_eq` (matrix quadratic = operator
      quadratic at the lifted vector, applied at `b.repr ξ` so that
      `b.sum_repr ξ` gives back `ξ`).

    Companion to the Tier-1 discharges above (session 346 iter 18):
    `dirac_zero_covariance` (the Dirac case, proved outright) and the
    conditional adapter `of_charFun_eq`. -/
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
  -- History: added session 346 iter 18 (Stream C) as a sorry'd companion.
  -- The hypotheses are the structural data (positive self-adjoint
  -- covariance), not a closed-form charFun witness, so the body has to
  -- construct the measure. The proof above (closed session 347 iter 4)
  -- is the finite-orthonormal-basis bridge from PhysProof's
  -- `(mean : H, covariance : H →L[ℝ] H)` data to Mathlib's
  -- `multivariateGaussian` and `charFun_multivariateGaussian`.
  -- Infinite-dimensional `H` is not covered; the earlier note pointed to
  -- Bogachev's Kolmogorov-extension Thm 2.2.4 for that case.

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
  for any explicit pointwise `charFun` identity. For finite-dimensional `H`
  with `[BorelSpace H]`, the proved existence theorem
  `GaussianCharFunctionHolds.placeholder_unconditional` takes hypotheses of
  the same form as `covariance_pos` and `covariance_symm`. It returns some
  probability measure together with this witness, but it does not supply
  the `mgf` field.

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

/-- `GaussianMeasure H` is inhabited for every real Hilbert space `H` whose measurable
    structure contains the Borel sets (`[OpensMeasurableSpace H]`): the degenerate
    zero-covariance Gaussian `trivialGaussianMeasure m` (the Dirac mass at `m`) is a
    witness. This is the non-vacuity control for every theorem in this file that
    quantifies over a `GaussianMeasure H`. -/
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

section CameronMartinCharFun

open ProbabilityTheory Complex
open scoped InnerProductSpace ENNReal NNReal

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
  [MeasurableSpace H]

/-- The real value of the Cameron-Martin density: `ENNReal.toReal ∘ ENNReal.ofReal`
    is the identity on the (positive) exponential, so the density read back as a
    real number is exactly `exp(⟨k, x⟩ − ⟨k, m⟩ − ½⟨k, Ck⟩)`. -/
theorem cameronMartinDensity_toReal (μ : GaussianMeasure H) (k x : H) :
    (cameronMartinDensity μ k x).toReal =
      Real.exp (⟪k, x⟫_ℝ - ⟪k, μ.mean⟫_ℝ - (1 / 2) * ⟪k, μ.covariance k⟫_ℝ) := by
  simp [cameronMartinDensity, ENNReal.toReal_ofReal (Real.exp_nonneg _)]

/-- The Cameron-Martin density is finite at every point (it is `ENNReal.ofReal` of a
    real number), which is what the `withDensity` integral and integrability lemmas
    need as an almost-everywhere hypothesis. -/
theorem cameronMartinDensity_lt_top (μ : GaussianMeasure H) (k x : H) :
    cameronMartinDensity μ k x < ∞ :=
  ENNReal.ofReal_lt_top

/-- **Exponential tilting.** Multiplying the Cameron-Martin density by the moment
    generating integrand `exp(t⟨ξ, x⟩)` gives a constant times the moment generating
    integrand of `μ` at the shifted direction `k + tξ`:
    `ρ_k(x) · exp(t⟨ξ, x⟩) = exp(−⟨k, m⟩ − ½⟨k, Ck⟩) · exp(⟨k + tξ, x⟩)`.
    This is the pointwise identity that lets the `mgf` field of the structure
    compute every real moment of `⟨ξ, ·⟩` under the reweighted measure. -/
theorem cameronMartinDensity_toReal_mul_exp (μ : GaussianMeasure H) (k ξ : H) (t : ℝ)
    (x : H) :
    (cameronMartinDensity μ k x).toReal • Real.exp (t * ⟪ξ, x⟫_ℝ) =
      Real.exp (-⟪k, μ.mean⟫_ℝ - (1 / 2) * ⟪k, μ.covariance k⟫_ℝ) *
        Real.exp (⟪k + t • ξ, x⟫_ℝ) := by
  rw [cameronMartinDensity_toReal, smul_eq_mul, ← Real.exp_add, ← Real.exp_add,
    inner_add_left, real_inner_smul_left]
  congr 1
  ring

/-- The reweighted measure `μ.withDensity ρ_k` is a probability measure: its total
    mass is `∫⁻ ρ_k dμ = 1` by `cameronMartinDensity_integral_one`. -/
theorem isProbabilityMeasure_withDensity_cameronMartinDensity [BorelSpace H]
    (μ : GaussianMeasure H) (k : H) :
    IsProbabilityMeasure (μ.measure.withDensity (cameronMartinDensity μ k)) :=
  ⟨by rw [withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ,
    cameronMartinDensity_integral_one]⟩

/-- **Moment generating function of a linear functional under the reweighted
    measure.** For the Gaussian `μ` with mean `m` and covariance `C`, the real random
    variable `x ↦ ⟨ξ, x⟩` on `μ.withDensity ρ_k` has moment generating function
    `t ↦ exp(t⟨ξ, m + Ck⟩ + ½ t²⟨ξ, Cξ⟩)` — the moment generating function of a real
    Gaussian with mean `⟨ξ, m + Ck⟩` and variance `⟨ξ, Cξ⟫`. It is computed from the
    structure's `mgf` field at the tilted direction `k + tξ` via
    `cameronMartinDensity_toReal_mul_exp`, using the symmetry of `C` to identify
    `⟨k, Cξ⟩` with `⟨ξ, Ck⟩`. Physically: an external source `k` shifts the mean of
    every one-point function by `Ck` and leaves the fluctuations unchanged. -/
theorem GaussianMeasure.mgf_inner_withDensity [BorelSpace H] [SecondCountableTopology H]
    (μ : GaussianMeasure H) (k ξ : H) (t : ℝ) :
    ProbabilityTheory.mgf (fun x => ⟪ξ, x⟫_ℝ)
        (μ.measure.withDensity (cameronMartinDensity μ k)) t =
      Real.exp (⟪ξ, μ.mean + μ.covariance k⟫_ℝ * t + ⟪ξ, μ.covariance ξ⟫_ℝ * t ^ 2 / 2) := by
  rw [ProbabilityTheory.mgf,
    integral_withDensity_eq_integral_toReal_smul (cameronMartinDensity_measurable μ k)
      (ae_of_all _ fun x => cameronMartinDensity_lt_top μ k x)]
  simp_rw [cameronMartinDensity_toReal_mul_exp]
  rw [integral_const_mul, (μ.mgf (k + t • ξ)).2, ← Real.exp_add]
  congr 1
  simp only [inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
    map_add, map_smul]
  rw [μ.covariance_symm k ξ, real_inner_comm (μ.covariance k) ξ]
  ring

/-- Every real exponential moment of `⟨ξ, ·⟩` under the reweighted measure is finite:
    the `integrableExpSet` is all of `ℝ`. This is the hypothesis under which Mathlib's
    `eqOn_complexMGF_of_mgf'` continues an equality of real moment generating functions
    to the whole complex plane. Proved from the integrability half of the `mgf` field at
    the tilted direction `k + tξ`. -/
theorem GaussianMeasure.integrableExpSet_inner_withDensity [BorelSpace H]
    [SecondCountableTopology H] (μ : GaussianMeasure H) (k ξ : H) :
    integrableExpSet (fun x => ⟪ξ, x⟫_ℝ) (μ.measure.withDensity (cameronMartinDensity μ k)) =
      Set.univ := by
  ext t
  simp only [integrableExpSet, Set.mem_setOf_eq, Set.mem_univ, iff_true]
  rw [integrable_withDensity_iff_integrable_smul' (cameronMartinDensity_measurable μ k)
    (ae_of_all _ fun x => cameronMartinDensity_lt_top μ k x)]
  simp_rw [cameronMartinDensity_toReal_mul_exp]
  exact (μ.mgf (k + t • ξ)).1.const_mul _

/-- **Characteristic function of the reweighted measure.** The Fourier transform of
    `μ.withDensity ρ_k` at `ξ` is `exp(i⟨ξ, m + Ck⟩ − ½⟨ξ, Cξ⟩)`: the characteristic
    function of a Gaussian with the same covariance and mean shifted by `Ck`.

    Proof: `mgf_inner_withDensity` says the real moment generating function of
    `⟨ξ, ·⟩` under the reweighted measure equals that of Mathlib's
    `gaussianReal ⟨ξ, m + Ck⟩ ⟨ξ, Cξ⟩` (`mgf_id_gaussianReal`); both measures are
    probability measures, and `integrableExpSet_inner_withDensity` makes the strip of
    analyticity the whole plane, so `eqOn_complexMGF_of_mgf'` gives equality of the
    complex moment generating functions everywhere; evaluating at `z = i` turns the left
    side into Mathlib's `charFun` and the right side into `complexMGF_id_gaussianReal`. -/
theorem GaussianMeasure.charFun_withDensity [BorelSpace H] [SecondCountableTopology H]
    (μ : GaussianMeasure H) (k ξ : H) :
    charFun (μ.measure.withDensity (cameronMartinDensity μ k)) ξ =
      Complex.exp ((⟪ξ, μ.mean + μ.covariance k⟫_ℝ : ℂ) * I -
        (⟪ξ, μ.covariance ξ⟫_ℝ : ℂ) / 2) := by
  set ν := μ.measure.withDensity (cameronMartinDensity μ k) with hν
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_withDensity_cameronMartinDensity μ k
  set m' : ℝ := ⟪ξ, μ.mean + μ.covariance k⟫_ℝ with hm'
  set v : ℝ≥0 := ⟨⟪ξ, μ.covariance ξ⟫_ℝ, μ.covariance_pos ξ⟩ with hv
  have hvcoe : (v : ℝ) = ⟪ξ, μ.covariance ξ⟫_ℝ := rfl
  have hmgf : ProbabilityTheory.mgf (fun x => ⟪ξ, x⟫_ℝ) ν =
      ProbabilityTheory.mgf id (gaussianReal m' v) := by
    ext t
    rw [GaussianMeasure.mgf_inner_withDensity, mgf_id_gaussianReal, hvcoe]
  have hne : ν = 0 ↔ gaussianReal m' v = 0 := by
    simp [IsProbabilityMeasure.ne_zero]
  have heq := eqOn_complexMGF_of_mgf' hmgf hne
  rw [GaussianMeasure.integrableExpSet_inner_withDensity, interior_univ] at heq
  have hI := heq (show I ∈ {z : ℂ | z.re ∈ Set.univ} by simp)
  rw [complexMGF_id_gaussianReal] at hI
  rw [charFun_apply]
  have hcf : (∫ x, Complex.exp ((⟪x, ξ⟫_ℝ : ℂ) * I) ∂ν) =
      complexMGF (fun x => ⟪ξ, x⟫_ℝ) ν I := by
    simp only [complexMGF]
    congr with x
    rw [real_inner_comm, mul_comm]
  rw [hcf, hI, hvcoe]
  congr 1
  rw [I_sq]
  ring

/-- **Characteristic function of the translated measure.** The Fourier transform of
    `μ(· + Ck)` at `ξ` is `exp(i⟨ξ, m + Ck⟩ − ½⟨ξ, Cξ⟩)`, the same closed form as
    `charFun_withDensity`. Proof: Mathlib's `charFun_map_add_const` factors the
    translation as the phase `exp(i⟨Ck, ξ⟩)`, and the structure's `charFunction` field
    supplies `charFun μ ξ`. -/
theorem GaussianMeasure.charFun_map_translate [BorelSpace H]
    (μ : GaussianMeasure H) (k ξ : H) :
    charFun (μ.measure.map (· + μ.covariance k)) ξ =
      Complex.exp ((⟪ξ, μ.mean + μ.covariance k⟫_ℝ : ℂ) * I -
        (⟪ξ, μ.covariance ξ⟫_ℝ : ℂ) / 2) := by
  rw [charFun_map_add_const, μ.charFunction ξ, ← Complex.exp_add]
  congr 1
  rw [inner_add_right, real_inner_comm (μ.covariance k) ξ]
  push_cast
  ring

end CameronMartinCharFun

/-- **Cameron-Martin density identity (private theorem; formerly a Mathlib-debt
    axiom, session 239 to 2026-10-16).** For a Gaussian measure `μ` on `H` with
    covariance operator `C` and any `k ∈ H`, the measure translated by `C k`
    coincides with `μ` reweighted by the Cameron-Martin density:
    `μ(· + C k) = μ.withDensity(ρ_k)` where
    `ρ_k(x) = exp(⟨k, x⟩ − ⟨k, m⟩ − ½⟨k, C k⟩)`. This is Cameron-Martin (1944),
    the Hilbert-space analogue of the finite-dimensional Gaussian
    change-of-variables formula, and the key input to almost everything about
    Euclidean QFT path integrals.

    **Proof.** Both sides are finite measures on the separable Hilbert space
    `H` with the same characteristic function
    `ξ ↦ exp(i⟨ξ, m + Ck⟩ − ½⟨ξ, Cξ⟩)` — `GaussianMeasure.charFun_map_translate`
    for the translate (from the `charFunction` field) and
    `GaussianMeasure.charFun_withDensity` for the reweighted measure (from the
    `mgf` field, continued to the complex plane by Mathlib's
    `eqOn_complexMGF_of_mgf'`) — so Mathlib's `Measure.ext_of_charFun`
    identifies them. The name and statement are byte-identical to the retired
    axiom so that every ledger string and consumer keeps resolving (the s797
    and s904 retirement convention); only the keyword and body changed.

    **Separability hypothesis (session 919).** `[SecondCountableTopology H]`
    was added in s919 and is genuinely consumed here by `Measure.ext_of_charFun`
    (uniqueness of a Borel measure from its characteristic functional is a
    separable theorem). Before s919 the axiom quantified over every complete
    real inner product space, separable or not, and in that generality ZFC
    does not prove it (if measurable cardinals are consistent). The s919
    countermodel takes `H = ℓ²(Option κ)` and any diffuse probability `ν`
    on the full power set of `κ`, and mixes over `a ∼ ν` the law of
    `g • (e_none + e_some a)` with `g` standard normal. The result is a
    genuine `GaussianMeasure` (mean `0`, rank-one covariance onto
    `e_none`, every field proved), yet its translate by `C e_none` gives
    mass `1` to a set the Cameron-Martin reweighting gives mass `0` (the
    kernel-checked witness is the open complement of a closed set).
    Kernel-checked in hypothesis form, with closure = the three kernel
    axioms: `cm_statement_forbids_rvm` (the pre-s919 statement implies
    that no type carries a diffuse probability measure on all of its
    subsets, i.e. that no real-valued-measurable cardinal exists) and
    `cm_ac_statement_forbids_rvm` (the same for the pre-s919
    `cameron_martin`). ZFC does not prove that conclusion if measurable
    cardinals are consistent (Solovay 1971), so the unrestricted axiom
    could never have been retired by a proof. On a separable `H` every Borel
    probability measure is Radon, which is the textbook setting (Da Prato
    and Zabczyk work on separable Hilbert spaces throughout). Record:
    `META/s919-scope/repair/cameron-martin/CameronMartinNonseparable.lean`.
    The `[MeasurableAdd H]` binder is retained from the axiom's statement
    and is not used by the proof (`charFun_map_add_const` needs only
    `[BorelSpace H]`).

    **References.**
    * Cameron & Martin (1944), *Ann. of Math.*, Vol 45 no 2, pp. 386-396.
    * Bogachev, *Gaussian Measures* (AMS Monographs 62, 1998), Thm 2.6.1.
    * Da Prato & Zabczyk, *Stochastic Equations in Infinite Dimensions*,
      (2nd ed., Cambridge 2014), §1.2. -/
private theorem cameron_martin_withDensity_axiom {H : Type*}
    [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : GaussianMeasure H) (k : H) :
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (cameronMartinDensity μ k) := by
  haveI := μ.isProbability
  haveI : IsProbabilityMeasure (μ.measure.withDensity (cameronMartinDensity μ k)) :=
    isProbabilityMeasure_withDensity_cameronMartinDensity μ k
  exact Measure.ext_of_charFun (funext fun ξ => by
    rw [GaussianMeasure.charFun_map_translate, GaussianMeasure.charFun_withDensity])

/-- The translated Gaussian measure equals the original with Cameron-Martin density.

    For h = Ck in the Cameron-Martin space, the translated measure satisfies:
      μ(· + h) = μ.withDensity(ρ_k)
    where ρ_k(x) = exp(⟨k,x⟩ - ⟨k,m⟩ - ½⟨k,Ck⟩).

    This is the precise form of the Cameron-Martin theorem. The absolute
    continuity result (cameron_martin below) is an immediate corollary.

    From session 239 to 2026-10-16 this invoked the private Mathlib-debt
    axiom `cameron_martin_withDensity_axiom`; that name is now a private
    theorem of the same statement (characteristic functions of both sides
    agree, `Measure.ext_of_charFun`), so this theorem and the corollary
    `cameron_martin` are pure-kernel (pinned below).

    `H` is separable (`[SecondCountableTopology H]`, session 919). On some
    non-separable `H` (e.g. `ℓ²(Option κ)` with `κ` carrying a diffuse
    probability on all its subsets) the identity can fail: in any model of
    ZFC with a real-valued-measurable cardinal it does. The s919
    countermodel shows the unrestricted statement rules such cardinals
    out, which ZFC does not prove if measurable cardinals are consistent
    (see the private theorem's docstring). -/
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
    countermodel: there the original measure gives a set mass `0` and its
    translate gives it mass `1` (the kernel-checked witness is the open
    complement of a closed set), so the unrestricted statement
    also implies that no real-valued-measurable cardinal exists
    (`cm_ac_statement_forbids_rvm`, see the docstring of the private
    theorem `cameron_martin_withDensity_axiom`). -/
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
  -- STATUS: pure kernel (2026-10-16). cameron_martin_withDensity is proved
  -- from the structure's mgf and charFunction fields via complex-MGF
  -- continuation and Measure.ext_of_charFun; the density identity
  -- μ.map(·+Ck) = μ.withDensity(exp(⟨k,·⟩ - ⟨k,m⟩ - ½⟨k,Ck⟩)) is a theorem,
  -- and absolute continuity follows from Mathlib's
  -- withDensity_absolutelyContinuous.
  -- REFERENCE: Bogachev, Gaussian Measures, Thm 2.6.1

-- Pins for the 2026-10-16 retirement of `cameron_martin_withDensity_axiom`
-- (now a private theorem of the same name and statement). `assert_pure_kernel`
-- fails compilation if anything but propext, Classical.choice and Quot.sound
-- is ever reintroduced beneath these declarations.
assert_no_sorry cameron_martin_withDensity_axiom
assert_pure_kernel cameron_martin_withDensity_axiom
assert_pure_kernel cameronMartinDensity_toReal
assert_pure_kernel cameronMartinDensity_lt_top
assert_pure_kernel cameronMartinDensity_toReal_mul_exp
assert_pure_kernel isProbabilityMeasure_withDensity_cameronMartinDensity
assert_pure_kernel GaussianMeasure.mgf_inner_withDensity
assert_pure_kernel GaussianMeasure.integrableExpSet_inner_withDensity
assert_pure_kernel GaussianMeasure.charFun_withDensity
assert_pure_kernel GaussianMeasure.charFun_map_translate
assert_pure_kernel cameron_martin_withDensity
assert_pure_kernel cameron_martin

#print axioms cameron_martin_withDensity_axiom
#print axioms GaussianMeasure.mgf_inner_withDensity
#print axioms GaussianMeasure.integrableExpSet_inner_withDensity
#print axioms GaussianMeasure.charFun_withDensity
#print axioms GaussianMeasure.charFun_map_translate
#print axioms cameron_martin_withDensity
#print axioms cameron_martin

/-- Control: the translated and reweighted measures are literally the same
    measure, so any measurable set has the same mass under both. -/
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : GaussianMeasure H) (k : H) (s : Set H) :
    μ.measure.map (· + μ.covariance k) s =
      μ.measure.withDensity (cameronMartinDensity μ k) s := by
  rw [cameron_martin_withDensity]

/-- Control: at `k = 0` the reweighted measure is `μ` itself, so the characteristic
    function formula collapses to the `charFunction` field. -/
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H]
    (μ : GaussianMeasure H) (ξ : H) :
    charFun (μ.measure.withDensity (cameronMartinDensity μ 0)) ξ =
      Complex.exp (((@inner ℝ H _ ξ μ.mean : ℝ) : ℂ) * Complex.I -
        ((@inner ℝ H _ ξ (μ.covariance ξ) : ℝ) : ℂ) / 2) := by
  rw [GaussianMeasure.charFun_withDensity]
  simp

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry GaussianMeasure
-- s940 (2026-10-12): the historical skip reasons below are superseded by
-- current dependency analysis. Restore only the no-sorry regression checks;
-- axioms and conditional hypotheses in these declarations remain unchanged.
assert_no_sorry cameron_martin
assert_no_sorry cameronMartinDensity_measurable
assert_no_sorry cameronMartinDensity_integral_one
assert_no_sorry cameron_martin_withDensity
assert_no_sorry GaussianCharFunctionHolds
assert_no_sorry GaussianCharFunctionHolds.dirac_zero_covariance
assert_no_sorry GaussianCharFunctionHolds.of_charFun_eq
assert_no_sorry GaussianCharFunctionHolds.placeholder
assert_no_sorry GaussianCharFunctionHolds.placeholder_unconditional
end PhysProof
-- ============================================================
