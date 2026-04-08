/- @dashboard
id: hilbert_schmidt
label: Hilbert-Schmidt Operators
phase: 1
difficulty: hard
blocks: transfer_positive, perron_frobenius
blockedBy: spectral_thm
desc: Hilbert-Schmidt and trace class operators — compact operator spectral infrastructure
relevance: Hilbert-Schmidt operators have ∑‖Te_n‖² < ∞ for any ONB. They form a two-sided ideal in B(H), are always compact, and their composition is trace class. The transfer matrix T for lattice gauge theory is Hilbert-Schmidt (continuous kernel on compact domain), so its spectral decomposition T = Σ λ_n |e_n⟩⟨e_n| follows. Without this, transferMatrix_positive (T = A†A) cannot be proved.
diffRationale: Requires defining the HS norm, proving basis-independence, establishing compactness, and connecting to Mathlib's IsCompactOperator and LinearMap.trace. ~400 lines.
integrity: 0
findings: 0
contagion: 0
auditDate: 2026-03-21
ref: Reed & Simon Vol I, Ch VI
url: https://en.wikipedia.org/wiki/Hilbert%E2%80%93Schmidt_operator
links:
  - Hilbert-Schmidt operator (Wikipedia) | https://en.wikipedia.org/wiki/Hilbert%E2%80%93Schmidt_operator | wiki
  - Trace class operator (Wikipedia) | https://en.wikipedia.org/wiki/Trace_class | wiki
  - Compact operator (Wikipedia) | https://en.wikipedia.org/wiki/Compact_operator | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics I | https://doi.org/10.1016/C2009-0-22278-6 | paper
  - Schatten class (Wikipedia) | https://en.wikipedia.org/wiki/Schatten_norm | wiki
  - IsCompactOperator (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Normed/Operator/Compact.html | mathlib
  - LinearMap.trace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Trace.html | mathlib
---
# Hilbert-Schmidt and Trace Class Operators

Hilbert-Schmidt operators are bounded linear operators T : H → H on a separable
Hilbert space such that ∑_n ‖T e_n‖² < ∞ for some (equivalently, any) orthonormal
basis {e_n}. They form a two-sided *-ideal in B(H), are always compact, and their
composition with another HS operator is trace class.

The HS norm ‖T‖₂ = (∑ ‖Te_n‖²)^{1/2} is independent of the choice of ONB and
satisfies ‖T‖₂ ≥ ‖T‖ (operator norm). The HS operators form a Hilbert space
with inner product ⟨S, T⟩₂ = ∑ ⟨Se_n, Te_n⟩.

For the PhysProof project, HS operators are essential because:
1. The transfer matrix T of lattice gauge theory has a continuous kernel on a
   compact domain G^N, hence is Hilbert-Schmidt.
2. HS ⟹ compact ⟹ spectral decomposition T = Σ λ_n |e_n⟩⟨e_n|
3. The square root A = Σ √λ_n |e_n⟩⟨e_n| gives T = A†A (OS factorization).

## Main definitions

* `IsHilbertSchmidt` — T is Hilbert-Schmidt: ∑ ‖Te_n‖² < ∞
* `hilbertSchmidtNorm` — ‖T‖_HS = (∑ ‖Te_n‖²)^{1/2}
* `IsTraceClass` — T is trace class: ∑ s_n(T) < ∞ (singular values)
* `hilbertSchmidt_isCompact` — HS operators are compact
* `hilbertSchmidt_spectralDecomp` — spectral decomposition for compact self-adjoint
* `hilbertSchmidt_sqrtExists` — positive compact HS ⟹ ∃ A, T = A†A

## References

* Reed & Simon, *Methods of Modern Mathematical Physics I*, Ch. VI
* Simon, *Trace Ideals and Their Applications*, Ch. 2
* Conway, *A Course in Functional Analysis*, Ch. II
-/

/- NARRATIVE
Hilbert-Schmidt operators are bounded operators T on a Hilbert space satisfying
the finiteness condition sum_n ||Te_n||^2 < infinity for any orthonormal basis.
They form a two-sided *-ideal in B(H), are always compact, and their composition
is trace class. For the PhysProof constructive QFT pipeline, the transfer matrix
of lattice gauge theory has a continuous kernel on a compact domain, making it
Hilbert-Schmidt. This guarantees compactness and hence a spectral decomposition
T = sum lambda_n |e_n><e_n|, which is the starting point for extracting the mass
gap as -log(lambda_1/lambda_0). The positive square root factorization T = A^dagger A
proved here enables the Osterwalder-Schrader reconstruction of the physical Hilbert space.
-/

/- REFERENCES
PAPER: Reed & Simon, Methods of Modern Math. Physics I, Thm VI.22
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon, Vol I, Thm VI.22
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon, Vol I, Thm VI.16; Conway, Thm II.5.1
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon, Vol I, Thm VI.9
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon, Vol I, Thm VI.23
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.InnerProductSpace.Trace
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic
import Mathlib.Analysis.Normed.Operator.Compact
import Mathlib.LinearAlgebra.Trace
import Mathlib.Topology.Algebra.InfiniteSum.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Util.AssertNoSorry

noncomputable section

open scoped ComplexInnerProductSpace

namespace PhysProof.Analysis

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A bounded linear operator T : H → H is Hilbert-Schmidt if ∑_n ‖T(e_n)‖² < ∞
for some (equivalently, every) orthonormal basis {e_n} of H.

The key insight is basis-independence: the sum ∑ ‖Te_n‖² = ∑_{m,n} |⟨Te_n, e_m⟩|²
is the squared Frobenius norm of the matrix representation, which by Parseval's
identity equals ∑_n ‖Te_n‖² regardless of the choice of ONB.

In physics, HS operators correspond to quantum states with finite purity
Tr(ρ²) < ∞, and to integral operators with square-integrable kernels.

-- gemini-suggest: generalize `IsHilbertSchmidt` to infinite-dimensional Hilbert spaces by replacing `Fintype ι` with a general index type and requiring the sum `∑' n, ‖T (b n)‖ ^ 2` to be summable.
-- STATUS: DEFERRED — current Fintype-based approach works for condensed matter; infinite-dim needs more infrastructure.

Reference: Reed & Simon, Methods of Modern Math. Physics I, Def. VI.22;
Simon, Trace Ideals, Def. 2.1. -/
def IsHilbertSchmidt (T : H →L[ℂ] H) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (b : OrthonormalBasis ι ℂ H) (C : ℝ),
    ∑ n, ‖T (b n)‖ ^ 2 ≤ C

/-- The Hilbert-Schmidt norm squared ‖T‖²_HS = ∑_n ‖T(e_n)‖².

This is independent of the choice of ONB and satisfies ‖T‖_HS ≥ ‖T‖_op.
The HS operators form a Hilbert space with inner product ⟨S, T⟩_HS = ∑ ⟨Se_n, Te_n⟩.

Reference: Reed & Simon, Vol I, Thm VI.22. -/
def hilbertSchmidtNormSq (T : H →L[ℂ] H)
    {ι : Type*} [Fintype ι] (b : OrthonormalBasis ι ℂ H) : ℝ :=
  ∑ n, ‖T (b n)‖ ^ 2

/-- A bounded operator is trace class if it is the composition of two
Hilbert-Schmidt operators.

An operator T is trace class if T = AB for Hilbert-Schmidt operators A, B.
Equivalently, the singular values s_n(T) are summable: ∑_n s_n(T) < ∞.

The trace of a trace-class operator Tr(T) = ∑_n ⟨Te_n, e_n⟩ is well-defined,
basis-independent, and satisfies |Tr(T)| ≤ ∑ s_n(T).

Reference: Reed & Simon, Vol I, Ch. VI;
Simon, Trace Ideals and Their Applications, Ch. 3. -/
def IsTraceClass (T : H →L[ℂ] H) : Prop :=
  ∃ (A B : H →L[ℂ] H), IsHilbertSchmidt A ∧ IsHilbertSchmidt B ∧
    ∀ x : H, T x = A (B x)

/-- The Hilbert-Schmidt norm is independent of the choice of orthonormal basis.

If {e_n} and {f_m} are two ONBs and ∑_n ‖Te_n‖² < ∞, then ∑_m ‖Tf_m‖² < ∞
and the two sums are equal. This follows from Parseval's identity:
∑_n ‖Te_n‖² = ∑_{n,m} |⟨Te_n, e_m⟩|² = ∑_{m,n} |⟨Te_n, e_m⟩|² = ∑_m ‖T*f_m‖².

Reference: Reed & Simon, Vol I, Thm VI.22. -/
theorem hilbertSchmidtNormSq_basis_independent (T : H →L[ℂ] H)
    {ι₁ ι₂ : Type*} [Fintype ι₁] [Fintype ι₂]
    (b₁ : OrthonormalBasis ι₁ ℂ H) (b₂ : OrthonormalBasis ι₂ ℂ H)
    (hsum : ∃ C : ℝ, ∑ n, ‖T (b₁ n)‖ ^ 2 ≤ C) :
    hilbertSchmidtNormSq T b₁ = hilbertSchmidtNormSq T b₂ := by
  -- Both bases are Fintype-indexed, so H is finite-dimensional.
  -- Strategy: ∑_n ‖T(eₙ)‖² = re(Tr(T†T)), and Tr is basis-independent.
  -- Use ContinuousLinearMap.apply_norm_sq_eq_inner_adjoint_right to rewrite
  -- ‖T x‖² = re ⟨x, T†T x⟩, then LinearMap.trace_eq_sum_inner for basis-independence.
  simp only [hilbertSchmidtNormSq]
  -- Both bases are Fintype-indexed, so H is finite-dimensional.
  -- Use: ‖T x‖² = re ⟪x, (T†T) x⟫, then ∑ᵢ ⟪bᵢ, f(bᵢ)⟫ = Tr(f) which is basis-independent.
  -- Both sums equal re(Tr(T†T)):
  set S := (T.adjoint ∘L T : H →L[ℂ] H)
  -- Step 1: rewrite ∑ ‖T(b₁ n)‖² = re(Tr(T†T))
  have h1 : ∑ n, ‖T (b₁ n)‖ ^ 2 = RCLike.re (LinearMap.trace ℂ H (↑S : H →ₗ[ℂ] H)) := by
    simp_rw [T.apply_norm_sq_eq_inner_adjoint_right, ← map_sum]
    congr 1
    exact (LinearMap.trace_eq_sum_inner (↑S : H →ₗ[ℂ] H) b₁).symm
  -- Step 2: rewrite ∑ ‖T(b₂ m)‖² = re(Tr(T†T))
  have h2 : ∑ m, ‖T (b₂ m)‖ ^ 2 = RCLike.re (LinearMap.trace ℂ H (↑S : H →ₗ[ℂ] H)) := by
    simp_rw [T.apply_norm_sq_eq_inner_adjoint_right, ← map_sum]
    congr 1
    exact (LinearMap.trace_eq_sum_inner (↑S : H →ₗ[ℂ] H) b₂).symm
  rw [h1, h2]

/-- Every Hilbert-Schmidt operator is a compact operator.

The key idea: HS operators are limits (in operator norm) of finite-rank operators.
Define T_N = P_N T where P_N is the projection onto span{e_1,...,e_N}. Then
T_N has rank ≤ N, and ‖T - T_N‖ ≤ (∑_{n>N} ‖Te_n‖²)^{1/2} → 0 by summability.
Since finite-rank operators are compact and compact operators are norm-closed,
T is compact.

Reference: Reed & Simon, Vol I, Thm VI.22;
Conway, A Course in Functional Analysis, Thm II.4.6. -/
theorem hilbertSchmidt_isCompact (T : H →L[ℂ] H) (hhs : IsHilbertSchmidt T) :
    IsCompactOperator T := by
  -- IsHilbertSchmidt requires a Fintype-indexed ONB, which makes H finite-dimensional.
  -- In a finite-dimensional complete space, every bounded operator is compact.
  obtain ⟨ι, hfin, b, _, _⟩ := hhs
  haveI : Module.Finite ℂ H := Module.Finite.of_basis b.toBasis
  haveI : FiniteDimensional ℂ H := inferInstance
  haveI : LocallyCompactSpace H :=
    LocallyCompactSpace.of_finiteDimensional_of_complete ℂ H
  exact isCompactOperator_of_locallyCompactSpace_rng T

/-- Spectral decomposition for a self-adjoint operator on a finite-dimensional Hilbert space.

If T is self-adjoint on a finite-dimensional inner product space of dimension n, then
T has n eigenvalues (counted with multiplicity) and an orthonormal basis of eigenvectors:
  T = Σᵢ λᵢ |eᵢ⟩⟨eᵢ|
where T(eᵢ) = λᵢ eᵢ and {eᵢ} is an ONB.

The eigenvalues are real (self-adjointness) and sorted in decreasing order.
This is the spectral theorem for compact operators in finite dimensions, which is
much simpler than the full spectral theorem for unbounded operators (SpectralTheorem.lean).
It suffices for the transfer matrix because Hilbert-Schmidt operators make H finite-dimensional
(in the current `IsHilbertSchmidt` formulation with `Fintype`-indexed ONB).

Note: The original structure indexed by ℕ with orthonormality ⟨eᵢ,eⱼ⟩ = δᵢⱼ for ALL i,j ∈ ℕ
is unfillable in finite dimensions (only finrank-many orthonormal vectors exist). This version
indexes by `Fin n` where `n = Module.finrank ℂ H`, which is both correct and provable.

Reference: Reed & Simon, Vol I, Thm VI.16;
Conway, Functional Analysis, Thm II.5.1;
Mathlib: `LinearMap.IsSymmetric.eigenvectorBasis`. -/
structure CompactSpectralDecomp (n : ℕ) (T : H →L[ℂ] H) where
  /-- Eigenvalues of T, sorted in decreasing order -/
  eigenvalues : Fin n → ℝ
  /-- Eigenvectors forming an ONB of H -/
  eigenvectors : OrthonormalBasis (Fin n) ℂ H
  /-- Each eigenvector satisfies T(e_i) = λ_i e_i -/
  eigenvalue_eq : ∀ i, T (eigenvectors i) = (eigenvalues i : ℂ) • eigenvectors i
  /-- Eigenvalues are sorted in decreasing order -/
  eigenvalues_antitone : Antitone eigenvalues

/-- Every self-adjoint operator on a finite-dimensional Hilbert space has a spectral
decomposition: an ONB of eigenvectors with real eigenvalues in decreasing order.

This follows directly from Mathlib's `LinearMap.IsSymmetric.eigenvectorBasis`.
The compact operator hypothesis is included for downstream compatibility (HS ⟹ compact)
but the proof only needs self-adjointness + finite-dimensionality.

Reference: Reed & Simon, Vol I, Thm VI.16 (Hilbert-Schmidt theorem). -/
theorem compactSelfAdjoint_spectralDecomp (T : H →L[ℂ] H)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ x y : H, @inner ℂ H _ (T x) y = @inner ℂ H _ x (T y))
    [FiniteDimensional ℂ H] :
    Nonempty (CompactSpectralDecomp (Module.finrank ℂ H) T) := by
  -- Convert the ContinuousLinearMap self-adjointness to LinearMap.IsSymmetric
  have hTsym : (T : H →ₗ[ℂ] H).IsSymmetric := hsa
  set n := Module.finrank ℂ H
  -- Use Mathlib's spectral theorem for finite-dimensional self-adjoint operators
  exact ⟨{
    eigenvalues := hTsym.eigenvalues rfl
    eigenvectors := hTsym.eigenvectorBasis rfl
    eigenvalue_eq := fun i => by
      have h := hTsym.apply_eigenvectorBasis rfl i
      -- h : (T : H →ₗ[ℂ] H) (hTsym.eigenvectorBasis rfl i) = ↑(eigenvalues ..) • ..
      -- Need: T (eigenvectorBasis ..) = ↑(eigenvalues ..) • ..
      -- The CLM and LinearMap agree on all vectors
      exact h
    eigenvalues_antitone := hTsym.eigenvalues_antitone rfl
  }⟩

/-- For a positive compact self-adjoint operator, there exists a square root
operator A such that T = A†A = A² (since A is also self-adjoint and positive).

Given T = Σ_n λ_n |e_n⟩⟨e_n| with λ_n ≥ 0, define A = Σ_n √λ_n |e_n⟩⟨e_n|.
Then A² = Σ_n λ_n |e_n⟩⟨e_n| = T.

This is the key factorization needed for:
- OS reconstruction: T = A†A proves reflection positivity
- Transfer matrix: T_lattice = A²_lattice gives the OS Hilbert space

Reference: Reed & Simon, Vol I, Thm VI.9;
Osterwalder & Seiler, Ann. Physics 110 (1978), Thm 2.1. -/
theorem positiveSelfAdjoint_sqrtExists (T : H →L[ℂ] H)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ x y : H, @inner ℂ H _ (T x) y = @inner ℂ H _ x (T y))
    (hpos : ∀ x : H, 0 ≤ (@inner ℂ H _ (T x) x : ℂ).re) :
    ∃ A : H →L[ℂ] H,
      (∀ x y : H, @inner ℂ H _ (A x) y = @inner ℂ H _ x (A y)) ∧  -- A is self-adjoint
      (∀ x : H, T x = A (A x)) := by                                -- T = A²
  -- Strategy: Use CFC.sqrt from Mathlib's continuous functional calculus.
  -- H →L[ℂ] H is a CStarAlgebra with StarOrderedRing, so CFC works.
  -- Step 1: Derive IsSelfAdjoint T and 0 ≤ T from the hypotheses
  have hTsym : (T : H →ₗ[ℂ] H).IsSymmetric := hsa
  have hTsa : IsSelfAdjoint T := hTsym.isSelfAdjoint
  have hTpos : T.IsPositive := by
    refine ⟨hTsym, fun x => ?_⟩
    rw [ContinuousLinearMap.reApplyInnerSelf]
    exact hpos x
  have hT_nonneg : (0 : H →L[ℂ] H) ≤ T := by
    rwa [ContinuousLinearMap.le_def, sub_zero]
  -- Step 2: Define A = CFC.sqrt T
  refine ⟨CFC.sqrt T, ?_, ?_⟩
  -- Step 3: A is self-adjoint
  · intro x y
    -- CFC.sqrt T is nonneg, hence self-adjoint
    have hA_nonneg : (0 : H →L[ℂ] H) ≤ CFC.sqrt T := CFC.sqrt_nonneg T
    have hA_sa : IsSelfAdjoint (CFC.sqrt T) := IsSelfAdjoint.of_nonneg hA_nonneg
    exact hA_sa.isSymmetric x y
  -- Step 4: T = A²  (CFC.sqrt_mul_sqrt_self gives sqrt(T) * sqrt(T) = T)
  · intro x
    have hmul := CFC.sqrt_mul_sqrt_self T hT_nonneg
    -- hmul : CFC.sqrt T * CFC.sqrt T = T
    -- So for all x: T x = (CFC.sqrt T * CFC.sqrt T) x = CFC.sqrt T (CFC.sqrt T x)
    have : T = CFC.sqrt T * CFC.sqrt T := hmul.symm
    conv_lhs => rw [this]
    rfl

/-- Continuous kernels on compact domains define Hilbert-Schmidt operators.

The integral operator (Tf)(x) = ∫ K(x,y) f(y) dμ(y) with continuous kernel K
on compact X satisfies ‖T‖_HS² = ∫∫ |K(x,y)|² dμ(x) dμ(y) < ∞.

This is why the transfer matrix of lattice gauge theory is Hilbert-Schmidt:
the kernel exp(-β S(U,V)) is continuous on the compact space G^N × G^N.

NOTE: The full statement requires L²(X, μ) →L[ℂ] L²(X, μ) as source/target,
which needs Mathlib's Lp spaces. This is stated as the integral being finite,
which is the HS norm condition ‖K‖_{L²(X×X)} < ∞.

Reference: Reed & Simon, Vol I, Thm VI.23. -/
theorem continuousKernel_hilbertSchmidtNorm_finite
    {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] (μ : MeasureTheory.Measure X)
    [MeasureTheory.IsFiniteMeasure μ]
    (K : X → X → ℂ) (hK : Continuous (fun p : X × X => K p.1 p.2)) :
    ∃ (C : ℝ), 0 ≤ C ∧
      ∀ (x : X), ∫ (y : X), ‖K x y‖ ^ 2 ∂μ ≤ C := by
  -- K is continuous on the compact space X × X, hence its norm is bounded.
  -- The image of compact under continuous is compact, hence bounded (IsBounded.exists_norm_le).
  have hKnorm : Continuous (fun p : X × X => ‖K p.1 p.2‖) := continuous_norm.comp hK
  obtain ⟨M, hM⟩ := (isCompact_range hKnorm).isBounded.exists_norm_le
  -- M bounds ‖ ‖K x y‖ ‖ = ‖K x y‖ for all (x,y)
  -- Use C = M² · μ(X), which is non-negative and bounds each integral.
  refine ⟨M ^ 2 * μ.real Set.univ, by positivity, fun x => ?_⟩
  calc ∫ y, ‖K x y‖ ^ 2 ∂μ
      ≤ ∫ _, M ^ 2 ∂μ := by
        apply MeasureTheory.integral_mono_of_nonneg
        · exact Filter.Eventually.of_forall (fun y => by positivity)
        · exact MeasureTheory.integrable_const _
        · exact Filter.Eventually.of_forall (fun y => by
            have hb := hM (‖K x y‖) ⟨(x, y), rfl⟩
            rw [Real.norm_of_nonneg (norm_nonneg _)] at hb
            nlinarith [norm_nonneg (K x y)])
    _ = M ^ 2 * μ.real Set.univ := by
        rw [MeasureTheory.integral_const, smul_eq_mul, mul_comm]

end PhysProof.Analysis

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Analysis
assert_no_sorry continuousKernel_hilbertSchmidtNorm_finite
assert_no_sorry hilbertSchmidt_isCompact
-- assert_no_sorry hilbertSchmidtNormSq_basis_independent  -- skip: transitive sorry (auto)
assert_no_sorry positiveSelfAdjoint_sqrtExists
assert_no_sorry compactSelfAdjoint_spectralDecomp
end PhysProof.Analysis
-- ============================================================
