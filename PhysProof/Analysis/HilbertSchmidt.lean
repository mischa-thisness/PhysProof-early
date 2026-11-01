/- @dashboard
id: hilbert_schmidt
label: Hilbert-Schmidt Operators
phase: 1
difficulty: hard
blocks: transfer_positive, perron_frobenius
blockedBy: spectral_thm
desc: Hilbert-Schmidt and trace class operators — compact operator spectral infrastructure
relevance: Hilbert-Schmidt operators have ∑‖Te_n‖² < ∞ for any ONB. They form a two-sided ideal in B(H), are always compact, and their composition is trace class. The transfer matrix T for lattice gauge theory is Hilbert-Schmidt (continuous kernel on compact domain), so its spectral decomposition T = Σ λ_n |e_n⟩⟨e_n| follows. Without this, transferMatrix_positive (T = A†A) cannot be proved.
diffRationale: 0 open sorrys since 2026-06-12 (s649). hilbertSchmidt_isCompact was reopened 2026-06-11 when IsHilbertSchmidt was strengthened from the vacuous Fintype form to the genuine Summable form, then proved s649 via genuine finite-rank approximation (rank-one operators through locally compact ℂ, tail Cauchy-Schwarz + Bessel bound, isCompactOperator_of_tendsto). Mathlib carries no Hilbert-Schmidt theory; this is in-house charter Layer 1 mathematics.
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

* `IsHilbertSchmidt` — T is Hilbert-Schmidt: `Summable (fun n => ‖T (b n)‖²)`
  for some ONB b (genuine infinite-dimensional form since 2026-06-11; the
  former Fintype form was equivalent to finite-dimensionality of H)
* `hilbertSchmidtNormSq` — ‖T‖²_HS = ∑ ‖Te_n‖² (Fintype-indexed ONB)
* `IsTraceClass` — T is trace class: T = AB with A, B Hilbert-Schmidt
* `hilbertSchmidt_isCompact` — HS operators are compact (proved s649 via
  finite-rank approximation, closing the sorry opened by the 2026-06-11
  strengthening)
* `compactSelfAdjoint_spectralDecomp` — spectral decomposition for self-adjoint
  operators on a finite-dimensional space
* `positiveSelfAdjoint_sqrtExists` — positive self-adjoint ⟹ ∃ A, T = A²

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
Hilbert-Schmidt, and compactness then yields a spectral decomposition
T = sum lambda_n |e_n><e_n|, the starting point for extracting the mass gap as
-log(lambda_1/lambda_0). Status: the 2026-06-11 audit strengthened the
IsHilbertSchmidt predicate from a vacuous Fintype form (which was equivalent to
finite-dimensionality of H and discriminated nothing about T) to the genuine
Summable condition, reopening hilbertSchmidt_isCompact as an honest sorry;
session 649 (2026-06-12) closed it with the genuine finite-rank approximation
argument (rank-one operators factoring through the locally compact scalar field,
a tail Cauchy-Schwarz/Bessel estimate, and norm-closedness of compact operators),
axiom-clean over the three standard logical axioms. Mathlib itself carries no
Hilbert-Schmidt theory, so the file is in-house charter Layer 1 mathematics. The
spectral decomposition (finite-dimensional setting) and the positive square root
factorization T = A^2 via continuous functional calculus remain genuinely proved;
the square root enables the Osterwalder-Schrader reconstruction of the physical
Hilbert space.
-/

/- PLAIN
Imagine measuring how much a machine shakes by adding up the wobble it produces along one set of perpendicular axes (the upright cross, with a dot marking each axis's contribution) — and then proving you'd get the exact same grand total along any other set of perpendicular axes you rotated to instead (the tilted cross). This file proves that this **total wobble** number for an infinite-dimensional **operator** is genuinely a property of the machine itself (the green ring that holds the same size for both crosses), not of the measuring axes you happened to choose.
confidence: 76
breaks: The basis-independence theorem actually proved is for finite-dimensional (Fintype) frames; the metaphor omits the file's other genuine results (compactness, square-root factorization, trace class).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="27" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="26" y1="26" x2="54" y2="54" stroke="var(--amber)"/>
  <line x1="26" y1="54" x2="54" y2="26" stroke="var(--amber)"/>
  <line x1="20" y1="40" x2="60" y2="40" stroke="var(--text2)"/>
  <line x1="40" y1="20" x2="40" y2="60" stroke="var(--text2)"/>
  <circle cx="20" cy="40" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="60" cy="40" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="20" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="60" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="3" fill="var(--text2)" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon, Methods of Modern Math. Physics I, Thm VI.22
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: Reed & Simon, Vol I, Thm VI.22
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: Reed & Simon, Vol I, Thm VI.16; Conway, Thm II.5.1
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: Reed & Simon, Vol I, Thm VI.9
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: Reed & Simon, Vol I, Thm VI.23
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6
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

open scoped ComplexInnerProductSpace Topology
open Filter

namespace PhysProof.Analysis

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A bounded linear operator T : H → H is Hilbert-Schmidt if ∑_n ‖T(e_n)‖² < ∞
for some (equivalently, every) orthonormal basis {e_n} of H, expressed here as
summability of the family `fun n => ‖T (b n)‖ ^ 2`.

The key insight is basis-independence: the sum ∑ ‖Te_n‖² = ∑_{m,n} |⟨Te_n, e_m⟩|²
is the squared Frobenius norm of the matrix representation, which by Parseval's
identity equals ∑_n ‖Te_n‖² regardless of the choice of ONB.

In physics, HS operators correspond to quantum states with finite purity
Tr(ρ²) < ∞, and to integral operators with square-integrable kernels.

-- gemini-suggest: generalize `IsHilbertSchmidt` to infinite-dimensional Hilbert spaces by replacing `Fintype ι` with a general index type and requiring the sum `∑' n, ‖T (b n)‖ ^ 2` to be summable.
-- STATUS: ACCEPTED — implemented 2026-06-11 (audit). The previous Fintype form
-- was VACUOUS as a predicate on T: with a `Fintype` ONB the sum is finite and
-- `C` could be taken to be the sum itself, so every operator on a
-- finite-dimensional H (and no operator on an infinite-dimensional H,
-- including genuine HS operators) satisfied it — the predicate encoded only
-- finite-dimensionality of H. The Summable form below is the genuine
-- Hilbert-Schmidt condition. Cost of the fix: `hilbertSchmidt_isCompact` no
-- longer followed from the finite-dimensionality shortcut and was reopened as
-- a sorry; it was proved 2026-06-12 (session 649) by finite-rank approximation
-- (see its docstring).

Reference: Reed & Simon, Methods of Modern Math. Physics I, Def. VI.22;
Simon, Trace Ideals, Def. 2.1. -/
def IsHilbertSchmidt (T : H →L[ℂ] H) : Prop :=
  ∃ (ι : Type) (b : HilbertBasis ι ℂ H),
    Summable (fun n => ‖T (b n)‖ ^ 2)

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

For Fintype-indexed ONBs (the setting of `hilbertSchmidtNormSq`) the two
finite sums are equal. This follows from Parseval's identity:
∑_n ‖Te_n‖² = ∑_{n,m} |⟨Te_n, e_m⟩|² = ∑_{m,n} |⟨Te_n, e_m⟩|² = ∑_m ‖T*f_m‖².

(2026-06-11 audit: the former hypothesis `hsum : ∃ C, ∑ n, ‖T (b₁ n)‖² ≤ C`
was dropped — it was never used by the proof and is trivially satisfiable
for a finite sum, so it only narrowed the stated generality.)

Reference: Reed & Simon, Vol I, Thm VI.22. -/
theorem hilbertSchmidtNormSq_basis_independent (T : H →L[ℂ] H)
    {ι₁ ι₂ : Type*} [Fintype ι₁] [Fintype ι₂]
    (b₁ : OrthonormalBasis ι₁ ℂ H) (b₂ : OrthonormalBasis ι₂ ℂ H) :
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

/-- **Cauchy-Schwarz for infinite sums.** For square-summable real families,
∑' f·g ≤ √(∑' f²) · √(∑' g²).

Mathlib (this pin) carries the finite-sum form `Real.sum_mul_le_sqrt_mul_sqrt`
but no tsum version; this lifts it via `tsum_le_of_sum_le'` (every finite
partial sum obeys the finite Cauchy-Schwarz bound, whose right side is
monotone in the index set). No nonnegativity hypotheses are needed: the
finite-sum form holds signed, and the junk-value tsum convention handles
non-summable `f*g` (then the LHS is 0 ≤ RHS).

Reference: Reed & Simon, Vol I, Thm II.4 (Cauchy-Schwarz on ℓ²). -/
theorem tsum_mul_le_sqrt_mul_sqrt {κ : Type*} {f g : κ → ℝ}
    (hf : Summable (fun k => f k ^ 2)) (hg : Summable (fun k => g k ^ 2)) :
    ∑' k, f k * g k ≤ Real.sqrt (∑' k, f k ^ 2) * Real.sqrt (∑' k, g k ^ 2) := by
  refine tsum_le_of_sum_le' (by positivity) (fun t => ?_)
  calc ∑ k ∈ t, f k * g k
      ≤ Real.sqrt (∑ k ∈ t, f k ^ 2) * Real.sqrt (∑ k ∈ t, g k ^ 2) :=
        Real.sum_mul_le_sqrt_mul_sqrt t f g
    _ ≤ Real.sqrt (∑' k, f k ^ 2) * Real.sqrt (∑' k, g k ^ 2) := by
        have h1 : ∑ k ∈ t, f k ^ 2 ≤ ∑' k, f k ^ 2 :=
          hf.sum_le_tsum t (fun k _ => sq_nonneg _)
        have h2 : ∑ k ∈ t, g k ^ 2 ≤ ∑' k, g k ^ 2 :=
          hg.sum_le_tsum t (fun k _ => sq_nonneg _)
        exact mul_le_mul (Real.sqrt_le_sqrt h1) (Real.sqrt_le_sqrt h2)
          (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)

/-- Every Hilbert-Schmidt operator is a compact operator.

The key idea: HS operators are limits (in operator norm) of finite-rank operators.
For a finite set s of basis indices, F s = ∑_{n ∈ s} ⟪e_n, ·⟫ • T(e_n) has finite
rank, and ‖T - F s‖ ≤ (∑_{n ∉ s} ‖Te_n‖²)^{1/2} → 0 along the `atTop` filter of
finite sets by summability. Since each rank-one summand factors through the
locally compact scalar field ℂ (hence is compact), the finite sums are compact,
and compact operators are closed in operator norm (`isCompactOperator_of_tendsto`),
so T is compact.

**Reopened 2026-06-11 (audit), proved 2026-06-12 (session 649).** The previous
sorry-free proof had exploited the vacuity of the old `Fintype`-based
`IsHilbertSchmidt` (it discarded the bound and proved compactness from
finite-dimensionality alone). With the genuine Summable definition, the
finite-rank approximation argument is carried out in full below. Note Mathlib
(v4.30 pin) carries no Hilbert-Schmidt theory at all — this result is in-house
per the Yang-Mills construction charter (Layer 1).

Reference: Reed & Simon, Vol I, Thm VI.22;
Conway, A Course in Functional Analysis, Thm II.4.6. -/
theorem hilbertSchmidt_isCompact (T : H →L[ℂ] H) (hhs : IsHilbertSchmidt T) :
    IsCompactOperator T := by
  classical
  obtain ⟨ι, b, hsum⟩ := hhs
  -- (1) Each finite-rank approximant ∑_{n ∈ s} ⟪b n, ·⟫ • T (b n) is compact:
  -- every rank-one summand factors through the locally compact scalar field ℂ.
  have hrank1 : ∀ n : ι, IsCompactOperator ((innerSL ℂ (b n)).smulRight (T (b n))) := by
    intro n
    have h1 : IsCompactOperator (ContinuousLinearMap.toSpanSingleton ℂ (T (b n))) :=
      isCompactOperator_of_locallyCompactSpace_rng _
    have h2 := h1.comp_clm (innerSL ℂ (b n))
    have heq : ⇑(ContinuousLinearMap.toSpanSingleton ℂ (T (b n))) ∘ ⇑(innerSL ℂ (b n))
        = ⇑((innerSL ℂ (b n)).smulRight (T (b n))) := by
      funext y
      simp [ContinuousLinearMap.toSpanSingleton_apply, ContinuousLinearMap.smulRight_apply,
        Function.comp]
    rwa [heq] at h2
  have hFcompact : ∀ s : Finset ι,
      IsCompactOperator ⇑(∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))) := by
    intro s
    have : (∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))) ∈
        compactOperator (RingHom.id ℂ) H H :=
      Submodule.sum_mem _ (fun n _ => hrank1 n)
    exact this
  -- (2) Pointwise tail bound: ‖T x - (F s) x‖ ≤ √(∑_{n ∉ s} ‖T(b n)‖²) · ‖x‖.
  have key : ∀ (s : Finset ι) (x : H),
      ‖T x - (∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))) x‖ ≤
        Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖T (b n)‖ ^ 2) * ‖x‖ := by
    intro s x
    -- Basis expansion of T x (continuity of T pushes the expansion of x through).
    have hx : HasSum (fun n => b.repr x n • b n) x := b.hasSum_repr x
    have hTx : HasSum (fun n => b.repr x n • T (b n)) (T x) := by
      simpa only [map_smul] using hx.mapL T
    -- Bessel: the coefficient family is square-summable.
    have hcsq : Summable (fun n => ‖b.repr x n‖ ^ 2) := by
      simp_rw [b.repr_apply_apply]
      exact b.orthonormal.inner_products_summable x
    -- The summand norms are summable (AM-GM: ab ≤ (a² + b²)/2).
    have hnorms : Summable (fun n => ‖b.repr x n • T (b n)‖) := by
      refine Summable.of_nonneg_of_le (fun n => norm_nonneg _) (fun n => ?_)
        ((hcsq.add hsum).div_const 2)
      rw [norm_smul]
      nlinarith [sq_nonneg (‖b.repr x n‖ - ‖T (b n)‖), norm_nonneg (b.repr x n),
        norm_nonneg (T (b n))]
    -- F s applied to x is the finite head of the expansion.
    have happ : (∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))) x
        = ∑ n ∈ s, b.repr x n • T (b n) := by
      rw [ContinuousLinearMap.sum_apply]
      refine Finset.sum_congr rfl (fun n _ => ?_)
      rw [ContinuousLinearMap.smulRight_apply, innerSL_apply_apply, b.repr_apply_apply]
    -- Hence T x - (F s) x is the tail of the expansion.
    have hdecomp : T x - (∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))) x
        = ∑' n : {n : ι // n ∉ s}, b.repr x ↑n • T (b ↑n) := by
      rw [happ, ← hTx.tsum_eq, ← hTx.summable.sum_add_tsum_subtype_compl s]
      abel
    rw [hdecomp]
    -- Tail estimate: norm-tsum, then Cauchy-Schwarz, then Bessel on the subfamily.
    calc ‖∑' n : {n : ι // n ∉ s}, b.repr x ↑n • T (b ↑n)‖
        ≤ ∑' n : {n : ι // n ∉ s}, ‖b.repr x ↑n • T (b ↑n)‖ :=
          norm_tsum_le_tsum_norm (hnorms.subtype _)
      _ = ∑' n : {n : ι // n ∉ s}, ‖b.repr x ↑n‖ * ‖T (b ↑n)‖ := by
          simp_rw [norm_smul]
      _ ≤ Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖b.repr x ↑n‖ ^ 2) *
          Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖T (b ↑n)‖ ^ 2) :=
          tsum_mul_le_sqrt_mul_sqrt (hcsq.subtype _) (hsum.subtype _)
      _ ≤ ‖x‖ * Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖T (b ↑n)‖ ^ 2) := by
          have horth : Orthonormal ℂ (⇑b ∘ (Subtype.val : {n : ι // n ∉ s} → ι)) :=
            b.orthonormal.comp _ Subtype.val_injective
          have hb2 : ∑' n : {n : ι // n ∉ s}, ‖b.repr x ↑n‖ ^ 2 ≤ ‖x‖ ^ 2 := by
            simp_rw [b.repr_apply_apply]
            exact horth.tsum_inner_products_le x
          have hsqrt := Real.sqrt_le_sqrt hb2
          rw [Real.sqrt_sq (norm_nonneg x)] at hsqrt
          exact mul_le_mul_of_nonneg_right hsqrt (Real.sqrt_nonneg _)
      _ = Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖T (b ↑n)‖ ^ 2) * ‖x‖ := mul_comm _ _
  -- (3) Operator-norm convergence of the approximants along atTop, and closure.
  have hop : ∀ s : Finset ι,
      ‖(∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))) - T‖ ≤
        Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖T (b n)‖ ^ 2) := by
    intro s
    refine ContinuousLinearMap.opNorm_le_bound _ (Real.sqrt_nonneg _) (fun x => ?_)
    rw [ContinuousLinearMap.sub_apply, norm_sub_rev]
    exact key s x
  have htail : Tendsto
      (fun s : Finset ι => Real.sqrt (∑' n : {n : ι // n ∉ s}, ‖T (b n)‖ ^ 2))
      atTop (𝓝 0) := by
    have h0 : Tendsto (fun s : Finset ι => ∑' n : {n : ι // n ∉ s}, ‖T (b n)‖ ^ 2)
        atTop (𝓝 0) := tendsto_tsum_compl_atTop_zero (fun n => ‖T (b n)‖ ^ 2)
    simpa [Real.sqrt_zero] using h0.sqrt
  have htendsto : Tendsto
      (fun s : Finset ι => ∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n)))
      atTop (𝓝 T) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    exact squeeze_zero (fun s => norm_nonneg _) hop htail
  exact isCompactOperator_of_tendsto htendsto (Eventually.of_forall hFcompact)

/-- Spectral decomposition for a self-adjoint operator on a finite-dimensional Hilbert space.

If T is self-adjoint on a finite-dimensional inner product space of dimension n, then
T has n eigenvalues (counted with multiplicity) and an orthonormal basis of eigenvectors:
  T = Σᵢ λᵢ |eᵢ⟩⟨eᵢ|
where T(eᵢ) = λᵢ eᵢ and {eᵢ} is an ONB.

The eigenvalues are real (self-adjointness) and sorted in decreasing order.
This is the spectral theorem for compact operators in finite dimensions, which is
much simpler than the full spectral theorem for unbounded operators (SpectralTheorem.lean).
(2026-06-11 audit note: until the audit, `IsHilbertSchmidt` was `Fintype`-indexed and
forced H to be finite-dimensional, so this decomposition "sufficed for the transfer
matrix" only via that vacuity. With the genuine Summable form, the finite-dimensional
scope here is carried honestly by the explicit `[FiniteDimensional ℂ H]` instance.)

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

The compact operator hypothesis is included for downstream compatibility
(HS ⟹ compact) but the CFC.sqrt proof only needs self-adjointness +
positivity — `hcompact` is not consumed.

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
assert_no_sorry hilbertSchmidt_isCompact -- re-enabled 2026-06-12 (s649): proved via
--   finite-rank approximation (rank-one sums through locally compact ℂ + tail
--   Cauchy-Schwarz/Bessel bound + isCompactOperator_of_tendsto). Axiom-clean.
assert_no_sorry tsum_mul_le_sqrt_mul_sqrt
assert_no_sorry hilbertSchmidtNormSq_basis_independent
assert_no_sorry positiveSelfAdjoint_sqrtExists
assert_no_sorry compactSelfAdjoint_spectralDecomp
end PhysProof.Analysis
-- ============================================================
