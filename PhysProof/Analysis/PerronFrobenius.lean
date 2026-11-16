/- @dashboard
id: perron_frobenius
label: Perron-Frobenius
phase: 1
difficulty: hard
blocks: lattice_gap, transfer_positive
blockedBy: hilbert_schmidt
desc: Perron-Frobenius theory for compact positive self-adjoint operators — ‖T‖ is an eigenvalue (proved); strict gap proved with simplicity of λ₀ assumed, not derived from positivity-improvement
relevance: The transfer matrix of lattice gauge theory has a strictly positive kernel (exp(-βS) > 0), making it positivity-improving. Perron-Frobenius guarantees the largest eigenvalue λ₀ is simple (non-degenerate ground state) and strictly dominates λ₁ (spectral gap exists). Without this, lattice_massGap_pos cannot be proved — the gap might vanish due to eigenvalue degeneracy.
diffRationale: Requires positive cone theory, Krein-Rutman theorem, and connection to compact operator spectral decomposition. ~300 lines.
integrity: 0
findings: 0
contagion: 0
auditDate: 2026-03-21
ref: Reed & Simon Vol IV, Ch XIII.12
url: https://en.wikipedia.org/wiki/Perron%E2%80%93Frobenius_theorem
links:
  - Perron-Frobenius theorem (Wikipedia) | https://en.wikipedia.org/wiki/Perron%E2%80%93Frobenius_theorem | wiki
  - Krein-Rutman theorem (Wikipedia) | https://en.wikipedia.org/wiki/Krein%E2%80%93Rutman_theorem | wiki
  - Positivity-improving operator | https://en.wikipedia.org/wiki/Positive_operator | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics IV | https://doi.org/10.1016/C2009-0-22278-6 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - IsCompactOperator (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Normed/Operator/Compact.html | mathlib
---
# Perron-Frobenius Theory for Positivity-Improving Operators

The classical Perron-Frobenius theorem states that a matrix with strictly positive
entries has a unique largest eigenvalue (the Perron root), which is simple, positive,
and has a strictly positive eigenvector. The infinite-dimensional generalization
(Krein-Rutman theorem) extends this to compact operators that map a positive cone
into its interior.

For constructive QFT, the transfer matrix T has kernel K(U,V) = exp(-β S(U,V)) > 0.
This makes T "positivity-improving": if f ≥ 0 and f ≢ 0, then (Tf)(x) > 0 for all x.
Perron-Frobenius then guarantees:
1. The largest eigenvalue λ₀ is simple (non-degenerate vacuum)
2. The corresponding eigenvector Ω is strictly positive (vacuum is a probability)
3. λ₀ > λ₁ (there is a spectral gap — the mass gap on a finite lattice)

## Main definitions

* `IsPositivityImproving` — T maps non-negative nonzero functions to strictly
  positive (defined here; this file applies it to no operator. Since session
  1061, `WilsonTransferL2Real.realTransfer_isPositivityImproving` proves it for
  the Wilson link-reflection Gram operator, which is not the lattice transfer
  matrix; see the docstring of `transferKernel_pos`)
* `perronFrobenius_simpleLargestEigenvalue` — ‖T‖ is an eigenvalue (existence; proved)
* `perronFrobenius_gap` — λ₁ < λ₀ given SIMPLICITY of λ₀ as a hypothesis
  (`hsimple`, assumed by this theorem. On real L²(X, μ), `JentzschSimplicity`
  derives it from positivity-improvement in
  `IsPositivityImproving.topEigenspace_simple`, and
  `perronFrobenius_gap_of_positivityImproving` composes the two)
* `transferKernel_pos` — the transfer kernel exp(-βS) is pointwise positive
  (kernel-level only; the positivity-improving property of the transfer-matrix
  integral operator is not yet formalized)

Strict positivity of the Perron eigenvector (`perronFrobenius_positiveEigenvector`
in Reed & Simon's development) is NOT formalized here.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics IV*, Thm XIII.43-44
* Glimm & Jaffe, *Quantum Physics*, Ch. 3.4
* Krein & Rutman, *Doklady* (1948)
-/

/- NARRATIVE
Perron-Frobenius theory guarantees that a compact positive operator with a strictly
positive kernel has a unique largest eigenvalue (the Perron root), which is simple
and has a strictly positive eigenvector. In lattice gauge theory, the transfer matrix
kernel exp(-beta S(U,V)) is strictly positive because the Wilson action is real-valued
and the exponential is everywhere positive. What this file actually proves is the
eigenvalue-existence half of that story: for a compact positive self-adjoint operator,
the operator norm is an eigenvalue with a unit eigenvector
(perronFrobenius_simpleLargestEigenvalue), and GIVEN simplicity of that top eigenvalue
as a hypothesis, every other eigenvalue is strictly smaller (perronFrobenius_gap). The
remaining Perron-Frobenius content -- deriving simplicity and strict positivity of the
eigenvector from the positivity-improving property, and connecting the
IsPositivityImproving predicate to the transfer-matrix integral operator at all -- is
not yet formalized; transferKernel_pos records only the pointwise positivity of the
kernel.
-/

/- PLAIN
Imagine plucking a guitar string: of all the ways it can vibrate, **one mode rings loudest and most stably** while fainter overtones stay quieter, and this file proves that such a dominant mode genuinely exists and can be pinned down exactly for a well-behaved "stretching" operation. The proof chases a sequence of guesses that get louder and louder, then shows the guesses settle onto that one true loudest note rather than wandering off forever.
confidence: 78
breaks: A real plucked string has finitely many modes that converge trivially; the actual theorem lives in infinite dimensions, where compactness is precisely what stops the climbing guesses from escaping to no limit.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="38" x2="12" y2="50" stroke="var(--text2)"/>
  <line x1="68" y1="38" x2="68" y2="50" stroke="var(--text2)"/>
  <line x1="12" y1="44" x2="68" y2="44" stroke="var(--text2)"/>
  <path d="M12 44 Q40 4 68 44" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M12 44 Q26 34 40 44 Q54 54 68 44" stroke="var(--amber)" stroke-width="1.3"/>
  <circle cx="22" cy="39" r="1.5" stroke="var(--text2)"/>
  <circle cx="29" cy="34" r="1.7" stroke="var(--text2)"/>
  <circle cx="35" cy="29" r="2" stroke="var(--text2)"/>
  <circle cx="40" cy="24" r="2.8" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon, Vol IV, Thm XIII.43
  url: https://doi.org/10.1016/B978-0-12-585004-9.X5001-1
  doi: 10.1016/B978-0-12-585004-9.X5001-1

PAPER: Reed & Simon, Vol IV, Thm XIII.44
  url: https://doi.org/10.1016/B978-0-12-585004-9.X5001-1
  doi: 10.1016/B978-0-12-585004-9.X5001-1
-/

import PhysProof.Analysis.HilbertSchmidt
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.Topology.Sequences
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof.Analysis

variable {X : Type*} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] (μ : MeasureTheory.Measure X)
  [MeasureTheory.IsFiniteMeasure μ]

/-- A bounded operator T on L²(X, μ) is positivity-improving if whenever f ≥ 0
almost everywhere and f ≢ 0, then (Tf)(x) > 0 for μ-almost every x.

This is stronger than just "positive" (T maps f ≥ 0 to Tf ≥ 0). The strict
positivity means T mixes all regions — no part of X is isolated under T.
For the transfer matrix, this follows from K(U,V) = exp(-βS) > 0.

Reference: Reed & Simon, Vol IV, Def. XIII.43. -/
def IsPositivityImproving
    (T : MeasureTheory.Lp (α := X) ℝ 2 μ → MeasureTheory.Lp (α := X) ℝ 2 μ) : Prop :=
  -- gemini-suggest: ensure this definition is linked to the lattice transfer matrix construction in later phases to prove the uniqueness of the vacuum state and the existence of a spectral gap.
  -- STATUS: ACCEPTED — correct connection to Phase 4.
  ∀ f : MeasureTheory.Lp (α := X) ℝ 2 μ,
    (∀ᵐ x ∂μ, (f : X → ℝ) x ≥ 0) →
    ¬(f = 0) →
    ∀ᵐ x ∂μ, (T f : X → ℝ) x > 0

/-- The transfer matrix kernel exp(-β S(U,V)) is pointwise strictly positive.

**Honesty note (2026-06-11 audit; formerly named
`transferKernel_positivityImproving`).** This theorem states ONLY the
pointwise positivity of the kernel — `Real.exp` is positive on all of ℝ, for
any β and any action S, so the proof is one application of `Real.exp_pos`
(the former group/compactness/continuity hypotheses were unused
window-dressing and have been dropped). It does NOT prove that the integral
operator with this kernel `IsPositivityImproving`: that operator-theoretic
claim — pointwise-positive kernel plus a positive-measure support argument
implies (Tψ)(U) = ∫ exp(-βS(U,V)) ψ(V) dμ(V) > 0 — requires an integral-
operator construction on L², which this file does not contain.

Update (session 1061): `WilsonTransferL2Real.realTransfer_isPositivityImproving`
proves `IsPositivityImproving` for one integral operator with a kernel of this
form: the operator of the glued Wilson weight exp(-β S) on real L² of the
half-link configurations of the four-dimensional side-four torus, at `0 ≤ β`,
in one finite volume. Its proof uses a uniform positive lower bound on that
kernel (`WilsonTransferL2Real.kernel_ge_of_compact`), not this theorem. That
operator is the link-reflection (reflection-positivity) Gram operator, NOT the
lattice transfer matrix `Constructive.transferMatrix`; no declaration connects
`IsPositivityImproving` to the transfer matrix. `JentzschSimplicity` also
proves the predicate for small control operators (for example
`JentzschControls.avgOp_isPositivityImproving`).

Reference: Glimm & Jaffe, Quantum Physics, Prop. 3.4.1 (for the intended
operator statement). -/
theorem transferKernel_pos
    {G : Type*} (β : ℝ) (S : G → G → ℝ) :
    ∀ (U V : G), (0 : ℝ) < Real.exp (-β * S U V) := by
  intro U V
  exact Real.exp_pos _

section CompactSelfAdjointEigenvalue

/-! ### Eigenvalue existence for compact positive self-adjoint operators

For a compact, self-adjoint, positive operator T ≠ 0 on a real Hilbert space,
the operator norm ‖T‖ is an eigenvalue. The proof proceeds by:

1. Constructing a maximizing sequence x_n with ⟨Tx_n, x_n⟩ → ‖T‖ on the unit sphere
2. Using compactness to extract a convergent subsequence of Tx_n
3. Showing ‖Tx_n - ‖T‖ x_n‖ → 0, so x_n also converges
4. The limit is the desired eigenvector

Reference: Reed & Simon, Methods of Modern Mathematical Physics I, Thm VI.11. -/

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]

/-- Key inequality: for SA and positive T with ‖x‖ = 1,
‖Tx - ‖T‖x‖² = ‖Tx‖² - 2‖T‖⟨Tx,x⟩ + ‖T‖².
Since ‖Tx‖² ≤ ‖T‖², this is ≤ 2‖T‖(‖T‖ - ⟨Tx,x⟩).

This means: if ⟨Tx,x⟩ is close to ‖T‖, then Tx is close to ‖T‖x. -/
private theorem norm_sub_smul_sq_le (T : H →L[ℝ] H)
    (_hsa : ∀ f g : H, @inner ℝ H _ (T f) g = @inner ℝ H _ f (T g))
    (x : H) (hx : ‖x‖ = 1) :
    ‖T x - ‖T‖ • x‖ ^ 2 ≤ 2 * ‖T‖ * (‖T‖ - @inner ℝ H _ (T x) x) := by
  -- ‖Tx - ‖T‖x‖² = ‖Tx‖² - 2‖T‖⟨Tx,x⟩ + ‖T‖²  (since ‖x‖=1)
  -- 2‖T‖(‖T‖ - ⟨Tx,x⟩) = 2‖T‖² - 2‖T‖⟨Tx,x⟩
  -- So need: ‖Tx‖² + ‖T‖² ≤ 2‖T‖², i.e., ‖Tx‖² ≤ ‖T‖²
  have hTx_le : ‖T x‖ ≤ ‖T‖ := by
    calc ‖T x‖ ≤ ‖T‖ * ‖x‖ := T.le_opNorm x
    _ = ‖T‖ := by rw [hx, mul_one]
  have hTx_sq_le : ‖T x‖ ^ 2 ≤ ‖T‖ ^ 2 := by
    exact sq_le_sq' (by linarith [norm_nonneg (T x)]) hTx_le
  -- Expand ‖Tx - ‖T‖x‖² using inner product
  -- ‖Tx - ‖T‖x‖² ≤ ‖Tx‖² - 2‖T‖⟨Tx,x⟩ + ‖T‖² ≤ 2‖T‖(‖T‖ - ⟨Tx,x⟩)
  -- We use: ‖a - b‖² = ‖a‖² - 2 re⟨a,b⟩ + ‖b‖² (from Mathlib)
  have hnorm_smul : ‖‖T‖ • x‖ ^ 2 = ‖T‖ ^ 2 := by
    rw [norm_smul, Real.norm_of_nonneg (norm_nonneg T), hx, mul_one]
  -- For real inner product: ⟨Tx, ‖T‖•x⟩ = ‖T‖ * ⟨Tx, x⟩
  have hinner_right : @inner ℝ H _ (T x) (‖T‖ • x) =
      ‖T‖ * @inner ℝ H _ (T x) x := by
    rw [inner_smul_right]
  have h1 : ‖T x - ‖T‖ • x‖ ^ 2 =
      ‖T x‖ ^ 2 - 2 * @inner ℝ H _ (T x) (‖T‖ • x) + ‖‖T‖ • x‖ ^ 2 :=
    norm_sub_sq_real (T x) (‖T‖ • x)
  rw [hnorm_smul, hinner_right] at h1
  rw [h1]
  linarith

end CompactSelfAdjointEigenvalue

/-- Helper: for a positive SA T, there exists a sequence on the unit sphere
with Rayleigh quotients approaching ‖T‖. Specifically, for each n, there
exists x_n with ‖x_n‖ = 1 and ⟨Tx_n, x_n⟩ > ‖T‖ - 1/(n+1). -/
private theorem exists_maximizing_seq
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    (T : H →L[ℝ] H)
    (hsa : ∀ f g : H, @inner ℝ H _ (T f) g = @inner ℝ H _ f (T g))
    (hnonzero : T ≠ 0)
    (hpos : ∀ x : H, 0 ≤ @inner ℝ H _ (T x) x) :
    ∃ x : ℕ → H, (∀ n, ‖x n‖ = 1) ∧
      Filter.Tendsto (fun n => @inner ℝ H _ (T (x n)) (x n)) Filter.atTop (nhds ‖T‖) := by
  have hT_pos : 0 < ‖T‖ := norm_pos_iff.mpr hnonzero
  have hsym : (T : H →ₗ[ℝ] H).IsSymmetric := fun x y => hsa x y
  -- ‖T‖ = sup_x |rayleighQuotient(x)|
  have hT_eq_sup : ‖T‖ = ⨆ x, |T.rayleighQuotient x| :=
    T.norm_eq_iSup_rayleighQuotient hsym
  -- For each n, choose a unit vector x_n with ⟨Tx_n, x_n⟩ close to ‖T‖.
  -- On the unit sphere, ⟨Tx, x⟩ = rayleighQuotient(x), and for positive T this is ≥ 0.
  -- Step 1: For each n, find a unit vector with inner product close to ‖T‖
  have hchoice : ∀ n : ℕ, ∃ x : H, ‖x‖ = 1 ∧
      ‖T‖ - 1 / (↑n + 1) < @inner ℝ H _ (T x) x := by
    intro n
    have hlt : ‖T‖ - 1 / (↑n + 1) < ‖T‖ := by
      linarith [Nat.one_div_pos_of_nat (n := n) (α := ℝ)]
    -- Since ‖T‖ = sup |rayleighQuotient|, there exists y with |rayleighQuotient(y)| close to ‖T‖
    have : ¬ (∀ y : H, |T.rayleighQuotient y| ≤ ‖T‖ - 1 / (↑n + 1)) := by
      intro hall
      have hle : (⨆ x, |T.rayleighQuotient x|) ≤ ‖T‖ - 1 / (↑n + 1) :=
        ciSup_le hall
      linarith [hT_eq_sup]
    push_neg at this
    obtain ⟨y, hy⟩ := this
    by_cases hy0 : y = 0
    · -- When y = 0: |rayleighQuotient(0)| = 0, so ‖T‖ - 1/(n+1) < 0.
      -- Any unit vector works since ⟨Tv, v⟩ ≥ 0 > ‖T‖ - 1/(n+1).
      simp [hy0, ContinuousLinearMap.rayleighQuotient_apply_zero] at hy
      -- hy : ‖T‖ < (↑n + 1)⁻¹
      have ⟨z, hz⟩ : ∃ z : H, z ≠ 0 := by
        by_contra h; push_neg at h
        exact hnonzero (ContinuousLinearMap.ext (fun x => by simp [h x]))
      refine ⟨‖z‖⁻¹ • z, ?_, ?_⟩
      · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.mpr hz)]
      · have h1d : 1 / ((n : ℝ) + 1) = ((↑n : ℝ) + 1)⁻¹ := one_div _
        have hneg : ‖T‖ - 1 / (↑n + 1) < 0 := by rw [h1d]; linarith
        linarith [hpos (‖z‖⁻¹ • z)]
    · -- y ≠ 0: normalize y
      refine ⟨‖y‖⁻¹ • y, ?_, ?_⟩
      · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.mpr hy0)]
      · -- ⟨T(y/‖y‖), y/‖y‖⟩ = rayleighQuotient(y)
        -- Use homogeneity of rayleighQuotient
        have hynorm : (‖y‖ : ℝ) ≠ 0 := norm_ne_zero_iff.mpr hy0
        -- rayleighQuotient(‖y‖⁻¹ • y) = rayleighQuotient(y)
        have hsmul := T.rayleigh_smul y (inv_ne_zero hynorm)
        -- On a unit vector, rayleighQuotient = reApplyInnerSelf = inner product (for ℝ)
        have hnorm_unit : ‖‖y‖⁻¹ • y‖ = 1 := by
          rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hynorm]
        -- rayleighQuotient(v) = ⟪Tv, v⟫ / ‖v‖² = ⟪Tv, v⟫ / 1 = ⟪Tv, v⟫ for ‖v‖ = 1
        have : T.rayleighQuotient (‖y‖⁻¹ • y) =
            @inner ℝ H _ (T (‖y‖⁻¹ • y)) (‖y‖⁻¹ • y) := by
          simp [ContinuousLinearMap.rayleighQuotient, ContinuousLinearMap.reApplyInnerSelf_apply,
            hnorm_unit, RCLike.re_to_real]
        rw [← this, hsmul]
        -- Now need: ‖T‖ - 1/(n+1) < rayleighQuotient(y)
        -- We have: ‖T‖ - 1/(n+1) < |rayleighQuotient(y)|
        -- And rayleighQuotient ≥ 0 for positive T
        have hrayleigh_nonneg : 0 ≤ T.rayleighQuotient y := by
          simp only [ContinuousLinearMap.rayleighQuotient,
            ContinuousLinearMap.reApplyInnerSelf_apply, RCLike.re_to_real]
          exact div_nonneg (hpos y) (sq_nonneg _)
        linarith [abs_of_nonneg hrayleigh_nonneg]
  -- Step 2: Build the sequence
  choose x hx_norm hx_inner using hchoice
  refine ⟨x, hx_norm, ?_⟩
  -- Squeeze: ‖T‖ - 1/(n+1) < ⟨Tx_n, x_n⟩ ≤ ‖T‖, and 1/(n+1) → 0
  -- Upper bound: ⟨Tx, x⟩ ≤ ‖T‖ for unit vectors
  have hinner_le : ∀ n, @inner ℝ H _ (T (x n)) (x n) ≤ ‖T‖ := by
    intro n
    calc @inner ℝ H _ (T (x n)) (x n)
        ≤ ‖@inner ℝ H _ (T (x n)) (x n)‖ := le_abs_self _
      _ ≤ ‖T (x n)‖ * ‖x n‖ := norm_inner_le_norm _ _
      _ ≤ (‖T‖ * ‖x n‖) * ‖x n‖ := by gcongr; exact T.le_opNorm _
      _ = ‖T‖ := by rw [hx_norm n, mul_one, mul_one]
  -- Squeeze between ‖T‖ - 1/(n+1) (which → ‖T‖) and ‖T‖ (constant)
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le
  · -- Lower bound: ‖T‖ - 1/(n+1) → ‖T‖
    have h0 : Filter.Tendsto (fun n : ℕ => (1 : ℝ) / ((↑n : ℝ) + 1))
        Filter.atTop (nhds 0) := tendsto_one_div_add_atTop_nhds_zero_nat
    have hsub : Filter.Tendsto (fun n : ℕ => ‖T‖ - (1 : ℝ) / ((↑n : ℝ) + 1))
        Filter.atTop (nhds (‖T‖ - 0)) := tendsto_const_nhds.sub h0
    simp only [sub_zero] at hsub
    exact hsub
  · exact tendsto_const_nhds
  · intro n; exact le_of_lt (hx_inner n)
  · exact hinner_le

/-- Helper: from a maximizing sequence, extract a convergent eigenvector.
If x_n is on the unit sphere with ⟨Tx_n,x_n⟩ → ‖T‖, and T is compact,
then (a subsequence of) x_n converges to an eigenvector of T with eigenvalue ‖T‖. -/
private theorem eigenvector_from_maximizing_seq
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    (T : H →L[ℝ] H)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : H, @inner ℝ H _ (T f) g = @inner ℝ H _ f (T g))
    (hnonzero : T ≠ 0)
    (x : ℕ → H) (hx_norm : ∀ n, ‖x n‖ = 1)
    (hx_rayleigh : Filter.Tendsto (fun n => @inner ℝ H _ (T (x n)) (x n))
      Filter.atTop (nhds ‖T‖)) :
    ∃ (v : H), ‖v‖ = 1 ∧ T v = ‖T‖ • v := by
  have hT_pos : 0 < ‖T‖ := norm_pos_iff.mpr hnonzero
  -- T(x_n) lives in closure(T(closedBall 0 1)) which is compact
  have hK : IsCompact (closure (T '' Metric.closedBall 0 1)) :=
    hcompact.isCompact_closure_image_closedBall 1
  -- x_n ∈ closedBall 0 1 since ‖x_n‖ = 1
  have hx_ball : ∀ n, x n ∈ Metric.closedBall (0 : H) 1 := by
    intro n; rw [Metric.mem_closedBall, dist_zero_right]; exact le_of_eq (hx_norm n)
  -- T(x_n) ∈ T(closedBall 0 1) ⊆ closure(T(closedBall 0 1))
  have hTx_in : ∀ n, T (x n) ∈ closure (T '' Metric.closedBall 0 1) := by
    intro n
    exact subset_closure (Set.mem_image_of_mem T (hx_ball n))
  -- Extract convergent subsequence T(x_{φ(n)}) → w
  obtain ⟨w, hw_mem, φ, hφ_mono, hφ_tendsto⟩ := hK.tendsto_subseq hTx_in
  -- The subsequence Rayleigh quotients also converge:
  -- ⟨T(x ∘ φ)(n), (x ∘ φ)(n)⟩ → ‖T‖
  have hφ_rayleigh : Filter.Tendsto
      (fun n => @inner ℝ H _ (T (x (φ n))) (x (φ n))) Filter.atTop (nhds ‖T‖) :=
    hx_rayleigh.comp hφ_mono.tendsto_atTop
  -- From norm_sub_smul_sq_le and the above, ‖T(x(φ n)) - ‖T‖ x(φ n)‖ → 0
  -- which means ‖T‖ · x(φ n) → w, so x(φ n) → w/‖T‖ =: v
  -- Then T v = ‖T‖ v by continuity, and ‖v‖ = 1 by limit of unit vectors.
  -- The key step is extracting the limit of x ∘ φ from the two convergences:
  --   T(x(φ n)) → w  and  T(x(φ n)) - ‖T‖ x(φ n) → 0
  -- giving ‖T‖ x(φ n) → w, i.e., x(φ n) → w/‖T‖.
  -- Notation: let v := ‖T‖⁻¹ • w (the candidate eigenvector)
  -- Key step: ‖T(x(φ n)) - ‖T‖ • x(φ n)‖ → 0
  -- From norm_sub_smul_sq_le: ‖T x - ‖T‖ • x‖² ≤ 2‖T‖(‖T‖ - ⟨Tx, x⟩) → 0
  -- Note: hφ_tendsto is about (fun n => T (x n)) ∘ φ
  have hTxφ : Filter.Tendsto (fun n => T (x (φ n))) Filter.atTop (nhds w) := hφ_tendsto
  -- The gap ‖T‖ - ⟨T(x(φ n)), x(φ n)⟩ → 0
  have hgap_tends : Filter.Tendsto (fun n => ‖T‖ - @inner ℝ H _ (T (x (φ n))) (x (φ n)))
      Filter.atTop (nhds 0) := by
    have h1 : Filter.Tendsto (fun _ : ℕ => ‖T‖) Filter.atTop (nhds ‖T‖) :=
      tendsto_const_nhds
    have h2 := h1.sub hφ_rayleigh
    simp only [sub_self] at h2; exact h2
  -- Upper bound for ⟨Tx,x⟩ on unit vectors
  have hinner_le_norm : ∀ n, @inner ℝ H _ (T (x (φ n))) (x (φ n)) ≤ ‖T‖ := by
    intro n
    calc @inner ℝ H _ (T (x (φ n))) (x (φ n))
        ≤ ‖@inner ℝ H _ (T (x (φ n))) (x (φ n))‖ := le_abs_self _
      _ ≤ ‖T (x (φ n))‖ * ‖x (φ n)‖ := norm_inner_le_norm _ _
      _ ≤ (‖T‖ * ‖x (φ n)‖) * ‖x (φ n)‖ := by gcongr; exact T.le_opNorm _
      _ = ‖T‖ := by rw [hx_norm (φ n), mul_one, mul_one]
  -- ‖T(x(φ n)) - ‖T‖ • x(φ n)‖ → 0 via squeeze with √(2‖T‖ * gap)
  -- Upper bound: 2‖T‖ * gap → 0
  have hbound_tends : Filter.Tendsto (fun n =>
      2 * ‖T‖ * (‖T‖ - @inner ℝ H _ (T (x (φ n))) (x (φ n))))
      Filter.atTop (nhds 0) := by
    have h1 := hgap_tends.const_mul (2 * ‖T‖)
    simp only [mul_zero] at h1
    exact h1.congr (fun n => by ring)
  -- √(bound) → 0
  have hsqrt_tends : Filter.Tendsto (fun n =>
      Real.sqrt (2 * ‖T‖ * (‖T‖ - @inner ℝ H _ (T (x (φ n))) (x (φ n)))))
      Filter.atTop (nhds 0) := by
    rw [show (0 : ℝ) = Real.sqrt 0 from Real.sqrt_zero.symm]
    exact Filter.Tendsto.sqrt hbound_tends
  -- T(x(φ n)) - ‖T‖ • x(φ n) → 0 via squeeze_zero_norm
  have hresid : Filter.Tendsto (fun n => T (x (φ n)) - ‖T‖ • x (φ n))
      Filter.atTop (nhds 0) := by
    apply tendsto_zero_iff_norm_tendsto_zero.mpr
    exact squeeze_zero_norm (fun n => by
      rw [Real.norm_of_nonneg (norm_nonneg _)]
      calc ‖T (x (φ n)) - ‖T‖ • x (φ n)‖
          = Real.sqrt (‖T (x (φ n)) - ‖T‖ • x (φ n)‖ ^ 2) :=
            (Real.sqrt_sq (norm_nonneg _)).symm
        _ ≤ Real.sqrt (2 * ‖T‖ * (‖T‖ - @inner ℝ H _ (T (x (φ n))) (x (φ n)))) :=
            Real.sqrt_le_sqrt (norm_sub_smul_sq_le T hsa (x (φ n)) (hx_norm (φ n))))
      hsqrt_tends
  -- ‖T‖ • x(φ n) → w
  have hsmul_conv : Filter.Tendsto (fun n => ‖T‖ • x (φ n))
      Filter.atTop (nhds w) := by
    have : Filter.Tendsto (fun n => T (x (φ n)) - (T (x (φ n)) - ‖T‖ • x (φ n)))
        Filter.atTop (nhds (w - 0)) := hTxφ.sub hresid
    simp only [sub_sub_cancel, sub_zero] at this
    exact this
  -- Define v := ‖T‖⁻¹ • w
  set v' := ‖T‖⁻¹ • w with hv'_def
  -- x(φ n) → v'
  have hx_conv : Filter.Tendsto (fun n => x (φ n)) Filter.atTop (nhds v') := by
    rw [hv'_def]
    have : Filter.Tendsto (fun n => ‖T‖⁻¹ • (‖T‖ • x (φ n)))
        Filter.atTop (nhds (‖T‖⁻¹ • w)) :=
      hsmul_conv.const_smul ‖T‖⁻¹
    simp only [smul_smul, inv_mul_cancel₀ (ne_of_gt hT_pos), one_smul] at this
    exact this
  refine ⟨v', ?_, ?_⟩
  · -- ‖v'‖ = 1: limit of unit vectors
    have hnorm_conv : Filter.Tendsto (fun n => ‖x (φ n)‖) Filter.atTop (nhds ‖v'‖) :=
      hx_conv.norm
    have hconst : Filter.Tendsto (fun _ : ℕ => (1 : ℝ)) Filter.atTop (nhds ‖v'‖) :=
      hnorm_conv.congr (fun n => hx_norm (φ n))
    exact (tendsto_nhds_unique tendsto_const_nhds hconst).symm
  · -- T v' = ‖T‖ • v'
    have hTv : Filter.Tendsto (fun n => T (x (φ n))) Filter.atTop (nhds (T v')) :=
      (T.continuous.tendsto v').comp hx_conv
    have hTv_w : T v' = w := tendsto_nhds_unique hTv hTxφ
    rw [hTv_w, hv'_def, smul_smul, mul_inv_cancel₀ (ne_of_gt hT_pos), one_smul]

/-- **Perron-Frobenius: a compact positive self-adjoint operator has ‖T‖ as eigenvalue.**

If T is compact, self-adjoint, and positive (⟨Tx,x⟩ ≥ 0 for all x) on a real
Hilbert space, and T ≠ 0, then ‖T‖ is an eigenvalue of T with a unit eigenvector.

The proof uses the maximizing-sequence + compactness argument:
1. Take x_n with ⟨Tx_n, x_n⟩ → ‖T‖ on the unit sphere
2. Show ‖Tx_n - ‖T‖x_n‖ → 0
3. Use compactness of T to extract convergent subsequence Tx_{n_k} → w
4. Then x_{n_k} → w/‖T‖, and T(w/‖T‖) = ‖T‖ · (w/‖T‖)

Note: the hypothesis `hpos` (positivity) ensures that ‖T‖ (not -‖T‖) is the
eigenvalue. Without positivity, one can only guarantee |λ| = ‖T‖ for some
eigenvalue λ. The positivity-improving condition (used by the transfer matrix)
implies positivity, so this is the appropriate hypothesis for Perron-Frobenius.

Reference: Reed & Simon, Vol I, Thm VI.11; Vol IV, Thm XIII.43;
Glimm & Jaffe, Quantum Physics, Thm 3.4.2. -/
theorem perronFrobenius_simpleLargestEigenvalue
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    (T : H →L[ℝ] H)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : H, @inner ℝ H _ (T f) g = @inner ℝ H _ f (T g))
    (hnonzero : T ≠ 0)
    (hpos : ∀ x : H, 0 ≤ @inner ℝ H _ (T x) x) :
    ∃ (v : H), ‖v‖ = 1 ∧ T v = ‖T‖ • v := by
  obtain ⟨x, hx_norm, hx_rayleigh⟩ := exists_maximizing_seq T hsa hnonzero hpos
  exact eigenvector_from_maximizing_seq T hcompact hsa hnonzero x hx_norm hx_rayleigh

/-- **Helper: eigenvalues of a positive self-adjoint operator are bounded by ‖T‖.**

For a self-adjoint positive operator T, if v is a unit eigenvector with eigenvalue λ,
then 0 ≤ λ ≤ ‖T‖. The lower bound comes from positivity: λ = ⟨Tv,v⟩ ≥ 0.
The upper bound comes from the operator norm: |λ| = |⟨Tv,v⟩| ≤ ‖T‖. -/
private theorem eigenvalue_le_norm
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    (T : H →L[ℝ] H)
    (_hsa : ∀ f g : H, @inner ℝ H _ (T f) g = @inner ℝ H _ f (T g))
    (hpos : ∀ x : H, 0 ≤ @inner ℝ H _ (T x) x)
    (v : H) (hv : ‖v‖ = 1) (ev : ℝ) (hev : T v = ev • v) :
    0 ≤ ev ∧ ev ≤ ‖T‖ := by
  -- Key computation: ⟨Tv, v⟩ = ev · ⟨v, v⟩ = ev (since ‖v‖ = 1)
  have hvv : @inner ℝ H _ v v = 1 := by
    rw [real_inner_self_eq_norm_sq, hv, one_pow]
  have hinner : @inner ℝ H _ (T v) v = ev := by
    rw [hev]
    simp only [real_inner_smul_left, hvv, mul_one]
  constructor
  · -- Positivity: ev = ⟨Tv, v⟩ ≥ 0 since T is positive
    linarith [hpos v]
  · -- Upper bound: ev = ⟨Tv, v⟩ ≤ |⟨Tv, v⟩| ≤ ‖Tv‖ · ‖v‖ ≤ ‖T‖ · ‖v‖ = ‖T‖
    have hpos_ev : 0 ≤ ev := by linarith [hpos v]
    calc ev = |ev| := (abs_of_nonneg hpos_ev).symm
      _ = |@inner ℝ H _ (T v) v| := by rw [hinner]
      _ ≤ ‖T v‖ * ‖v‖ := abs_real_inner_le_norm (T v) v
      _ ≤ (‖T‖ * ‖v‖) * ‖v‖ := by gcongr; exact T.le_opNorm v
      _ = ‖T‖ := by rw [hv, mul_one, mul_one]

/-- **Perron-Frobenius: strict spectral gap for positivity-improving operators.**

For a compact, self-adjoint, positive operator T on a real Hilbert space, if
the eigenspace for ‖T‖ is 1-dimensional (simple eigenvalue), then any other
eigenvalue is strictly smaller than ‖T‖.

More precisely: if v₀ is a unit eigenvector for eigenvalue ‖T‖, and v₁ is a
unit eigenvector for eigenvalue λ₁ that is orthogonal to v₀ (i.e., belongs to
a different eigenspace or a different component of the same eigenspace), then
λ₁ < ‖T‖.

The simplicity hypothesis `hsimple` says: if w is any eigenvector for ‖T‖,
then w is a scalar multiple of v₀. This theorem assumes it and does not
derive it. On real L²(X, μ) the derivation from `IsPositivityImproving` is
formalized in `JentzschSimplicity`: `IsPositivityImproving.topEigenspace_simple`
proves `hsimple` from one nonzero eigenvector for ‖T‖, and
`perronFrobenius_gap_of_positivityImproving` supplies it to this theorem.

This is the mathematical foundation of the mass gap on a finite lattice:
the transfer matrix eigenvalues satisfy λ₀ > λ₁, hence the lattice mass gap
Δ = -log(λ₁/λ₀)/a > 0.

Reference: Reed & Simon, Vol IV, Thm XIII.44;
Glimm & Jaffe, Quantum Physics, Thm 3.4.3. -/
theorem perronFrobenius_gap
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    (T : H →L[ℝ] H)
    (_hcompact : IsCompactOperator T)
    (hsa : ∀ f g : H, @inner ℝ H _ (T f) g = @inner ℝ H _ f (T g))
    (_hnonzero : T ≠ 0)
    (hpos : ∀ x : H, 0 ≤ @inner ℝ H _ (T x) x)
    -- v₀ is the Perron eigenvector (unit eigenvector for ‖T‖)
    (v₀ : H) (hv₀_norm : ‖v₀‖ = 1) (_hv₀_eig : T v₀ = ‖T‖ • v₀)
    -- Simplicity: the eigenspace for ‖T‖ is spanned by v₀
    (hsimple : ∀ w : H, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀)
    -- v₁ is another unit eigenvector, orthogonal to v₀
    (v₁ : H) (hv₁_norm : ‖v₁‖ = 1)
    (hv₁_ortho : @inner ℝ H _ v₀ v₁ = 0)
    (ev₁ : ℝ) (hv₁_eig : T v₁ = ev₁ • v₁) :
    ev₁ < ‖T‖ := by
  -- Step 1: ev₁ ≤ ‖T‖ from eigenvalue_le_norm
  have ⟨_, hev₁_le⟩ := eigenvalue_le_norm T hsa hpos v₁ hv₁_norm ev₁ hv₁_eig
  -- Step 2: ev₁ ≠ ‖T‖ from simplicity
  have hev₁_ne : ev₁ ≠ ‖T‖ := by
    intro heq
    -- If ev₁ = ‖T‖, then v₁ is an eigenvector for ‖T‖
    -- By simplicity, v₁ = c • v₀ for some c
    rw [heq] at hv₁_eig
    obtain ⟨c, hc⟩ := hsimple v₁ hv₁_eig
    -- But v₁ ⊥ v₀ and ‖v₁‖ = 1, so v₁ ≠ 0
    -- v₁ = c • v₀ gives ⟨v₀, v₁⟩ = c · ⟨v₀, v₀⟩ = c · ‖v₀‖² = c
    have hinner : @inner ℝ H _ v₀ v₁ = c * @inner ℝ H _ v₀ v₀ := by
      rw [hc, inner_smul_right]
    rw [hv₁_ortho] at hinner
    have hv₀v₀ : @inner ℝ H _ v₀ v₀ = 1 := by
      rw [real_inner_self_eq_norm_sq, hv₀_norm, one_pow]
    rw [hv₀v₀, mul_one] at hinner
    -- c = 0 so v₁ = 0, contradicting ‖v₁‖ = 1
    have hv₁_zero : v₁ = 0 := by rw [hc, hinner.symm, zero_smul]
    rw [hv₁_zero, norm_zero] at hv₁_norm
    exact zero_ne_one hv₁_norm
  -- Step 3: Combine
  exact lt_of_le_of_ne hev₁_le hev₁_ne

end PhysProof.Analysis

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Analysis
assert_no_sorry perronFrobenius_simpleLargestEigenvalue
assert_no_sorry eigenvector_from_maximizing_seq
assert_no_sorry exists_maximizing_seq
assert_no_sorry perronFrobenius_gap
assert_no_sorry eigenvalue_le_norm
end PhysProof.Analysis
-- ============================================================
