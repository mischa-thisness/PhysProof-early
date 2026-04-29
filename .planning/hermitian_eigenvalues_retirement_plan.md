# `hermitian_eigenvalues₀_continuous` retirement plan

Updated **session 346 iter 12**. Tracks per-`n` and per-`k` retirement
status of the Mathlib-debt axiom in
`PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean`:

```lean
axiom hermitian_eigenvalues₀_continuous (n : ℕ)
    (k : Fin (Fintype.card (Fin n))) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ k)
```

## Current retirement status

| n | k = 0 (largest) | k ∈ {1, …, n-2} (mid) | k = n-1 (smallest) |
|---|----------------|------------------------|---------------------|
| 0 | ∅ (no Fin 0)   | ∅                      | ∅                   |
| 1 | trivial (only) | ∅                      | trivial (only)      |
| 2 | s345           | ∅                      | s344                |
| 3 | s345           | s346 iter 11 (k=1)     | s344                |
| 4 | s345           | **s346 iter 12 (k=1, k=2, this commit)** | s344     |
| ≥ 5 | s345         | **OPEN — Mathlib-blocked** | s344            |

For `n ∈ {0, 1, 2, 3, 4}`, the axiom is now structurally redundant — the
relevant continuity is provable via:
- `n = 0`: trivial (vacuous, no Fin 0 indices).
- `n = 1`: only one eigenvalue, equal to trace, continuous via `matrix_trace`.
- `n = 2`: two indices `⟨0⟩` (largest, s345) and `⟨1⟩ = ⟨n-1⟩` (smallest, s344).
- `n = 3`: three indices: `⟨0⟩` (s345), `⟨1⟩` (s346 iter 11, trace decomposition),
  `⟨2⟩` (s344).
- `n = 4`: four indices: `⟨0⟩` (s345), `⟨1⟩` (this commit, Newton-Girard +
  quadratic formula), `⟨2⟩` (this commit, Newton-Girard + quadratic
  formula), `⟨3⟩` (s344).

## What's left

For `n ≥ 5`, individual continuity of mid-indices `k ∈ {1, …, n-2}`
requires either:

1. **Courant-Fischer min-max with subspace constraints** — `eigenvalues₀ k =
   sup_{V : dim V = k+1} inf_{x ∈ V \ {0}} rayleigh(x)`. Requires a
   topology on the Grassmannian `Gr(k+1, ℝⁿ)`, which Mathlib v4.30 does
   not have packaged for finite-dim subspaces. Mathlib has `Submodule
   ℝ ℝⁿ` but no `TopologicalSpace` instance via subspace-distance.

2. **Sorted polynomial root continuity** — `eigenvalues₀ k = (sort_decr (
   eigenvalues_unsorted))[k]`. Combining `Matrix.IsHermitian.sort_roots_charpoly_eq_eigenvalues₀`
   (Mathlib `Analysis/Matrix/Spectrum.lean:174`) with continuity of
   sorted real polynomial roots in the coefficients (Horn-Johnson App. D,
   not in Mathlib).

3. **Weyl perturbation `|λᵢ(A) - λᵢ(B)| ≤ ‖A - B‖_op`** — Bhatia Thm
   VI.2.1 / Kato Ch. II §5. Direct Lipschitz-continuity. Requires
   formalizing the Courant-Fischer characterization first (option 1).

Any of these three would close `n ≥ 4` mid-indices; all three are
Mathlib-adjacent and not in v4.30.0-rc1.

## Newton-Girard / Vieta + quadratic formula (s346 iter 12)

Iter 12 adds the SECOND continuous symmetric invariant beyond `trace`:
the elementary symmetric polynomial `e₂ = ∑_{i<j} λᵢλⱼ`. By Newton-Girard
this equals `(trace² − trace(A²))/2`, where the spectral identity
`trace(A²) = ∑ eigenvalues₀ i ²` (proved in this commit via Mathlib's
`spectral_theorem` + `diagonal_mul_diagonal` + `trace_mul_cycle`)
provides matrix-entry continuity for `e₂` directly.

For `n = 4`, the two middle eigenvalues `λ₁, λ₂` satisfy:
- `λ₁ + λ₂ = trace − λ₀ − λ₃`           (continuous via s346 iter 11)
- `λ₁ · λ₂ = e₂ − (λ₀ + λ₃)·(λ₁ + λ₂) − λ₀ · λ₃`   (continuous via Vieta)

So `λ₁, λ₂` are the two real roots of `x² − sx + p = 0` with continuous
coefficients `s, p`. The discriminant `Δ = s² − 4p = (λ₁ − λ₂)² ≥ 0`
is automatically nonnegative because the eigenvalues are real, and
`Real.sqrt` is continuous on all of ℝ. The quadratic formula gives
- `λ₁ = (s + √Δ) / 2`,    `λ₂ = (s − √Δ) / 2`,

both continuous on the Hermitian subtype, with `λ₁ ≥ λ₂` enforced by
`Matrix.IsHermitian.eigenvalues₀_antitone` for the choice of root sign.

For `n ≥ 5` this still doesn't suffice: with three mid-indices
{`λ₁, λ₂, λ₃`}, we'd need the cubic-formula generalization, which
algebraically exists (Cardano) but is much harder to formalize cleanly.
The algebraic-formula approach gets exponentially uglier as the band
size grows; for the eventual `n ≥ 5` retirement, the right path is
either Courant-Fischer min-max (option 1 below) or sorted-polynomial-root
continuity (option 2).

## Consumer impact

The two Mathlib-debt axiom call sites in NeuralGapDetection.lean:

* `continuous_gapExtendedScalar n` — calls
  `spectralGapMatrix_continuous n (fun k => hermitian_eigenvalues₀_continuous n k)`.
  Universally quantified over `n`. Cannot specialize to `n ∈ {3, 4}` without
  a runtime case split on `n`.
* `continuous_gapExtended n` — same, universally quantified over `n`.

Migrating these to use only specific `n` would require a downstream API
change. With the trace-decomposition + Newton-Girard approach, both
`spectralGapMatrix_n3_continuous_unconditional` and
`spectralGapMatrix_n4_continuous_unconditional` are now available as
Mathlib-debt-free versions — a future commit could restructure
`gapExtended` to specialize `n ∈ {2, 3, 4}` and discharge the axiom
in those branches unconditionally.

## Session 346 iter 13: consumer-side case-split refactor (Path A)

Iter 13 lands the **Tier 3 consumer-side refactor** as Path A
(non-breaking — adds new theorems alongside the existing consumers,
preserving the existing API). Seven new theorems land in
`PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean`:

1. `spectralGapMatrix_n2_continuous_unconditional` — the missing n=2
   bridge, composing s345's `hermitian_largest_eigenvalue_continuous`
   (⟨0⟩ = ⟨n-2⟩) and s344's `hermitian_smallest_eigenvalue_continuous`
   (⟨1⟩ = ⟨n-1⟩) via `spectralGapMatrix_continuous_split 2`. Pure-kernel.
2. `spectralGapMatrix_continuous_for_n_le_4` — `match n, hn`-based
   dispatch through proven theorems for `n ∈ {0, 1, 2, 3, 4}`. The
   degenerate `n ∈ {0, 1}` cases use the constant-zero argument
   (since the `if 2 ≤ n` branch yields 0). Pure-kernel.
3. `continuous_gapExtendedScalar_for_n_le_4` — composes (2) with
   `continuous_symmUnflatSubtype`. Pure-kernel.
4. `continuous_gapExtended_for_n_le_4` — same composition for the
   vector-valued `gapExtended`. Pure-kernel.
5. `spectralGapMatrix_continuous_unconditional` — case-splits on
   `n ≤ 4` vs `n ≥ 5`. The `n ≤ 4` branch is pure-kernel, the
   `n ≥ 5` branch falls back to the Mathlib-debt axiom.
6. `continuous_gapExtendedScalar_unconditional` — composes (5).
7. `continuous_gapExtended_unconditional` — composes (5).

**Net axiom impact**:
- Existing universally-quantified consumers (`continuous_gapExtended`,
  `continuous_gapExtendedScalar`) are unchanged — still depend on the
  axiom for general `n`.
- New `_for_n_le_4` consumers are **pure-kernel** (no axiom dependency).
- New `_unconditional` consumers see the axiom only in the `n ≥ 5`
  branch; specialised callers with concrete `n ≤ 4` resolve to the
  axiom-free branch via kernel unfolding.

**Net axiom count change: 0.** The axiom remains in
`#print axioms continuous_gapExtended` (legacy consumer), in
`#print axioms continuous_gapExtended_unconditional` (case-split,
n ≥ 5 branch consumes), and in
`#print axioms hermitian_eigenvalues₀_continuous` (the axiom itself).

**Net contagion-graph downstream count change**: significantly
negative for practical use cases. Any downstream proof that fixes
`n ≤ 4` and uses `_for_n_le_4` instead of the legacy consumer
no longer transitively depends on the axiom. The headline targets
(`neural_extends_bf_gap_detection_unconditional`) still consume
`continuous_gapExtended n` for general `n`, but a future migration
to `continuous_gapExtended_unconditional n` (drop-in replacement)
would route through the pure-kernel branch for the n ≤ 4 case
without changing the public statement.

**Effort log (iter 13)**: ~3 build cycles, ~15min token spend,
clean first-try compile after the n=2 lemma + 4-arm `match` dispatch
template stabilised. Active surface shrinkage move (Tier 3) — does
not retire the axiom, but reduces the active call-site surface
that consumes it.

## Next session preferences (informational)

* Tier 1 (full retirement, n ≥ 5): block on Mathlib upstream
  (Grassmannian topology OR sorted polynomial root continuity).
  Mathlib v4.30 has `Polynomial.coeff_le_of_roots_le` (sup-norm bounds)
  and `Polynomial.continuous_eval` (eval continuous in the input
  variable, not the coefficients), but no theorem of the form "if
  coefficients converge, sorted real roots converge."
* Tier 2 (partial coverage, n = 5): Cardano cubic formula extension.
  For `n = 5`, the three mid-indices `{1, 2, 3}` satisfy a cubic
  Vieta system. The roots of a real cubic with real coefficients are
  real-valued continuous functions of the coefficients (when the
  discriminant is nonzero), but the trichotomy at the discriminant
  zero set requires careful sign tracking. Estimated ~500 LOC of
  Lean for a full proof.
* Tier 3 (consumer-side): restructure `gapExtended` to special-case
  `n ∈ {2, 3, 4}` and use the unconditional sub-lemmas in those
  branches. Mechanical refactor; ~50 LOC. With the iter-12 closure
  of n=4, this would cover all consumer-relevant cases up to 4×4
  matrices unconditionally.

## Mathlib-search summary (s346 iter 12)

Comprehensive search of Mathlib v4.30.0-rc1 for "polynomial root
continuity" infrastructure was negative:

- `.lake/packages/mathlib/Mathlib/Topology/Algebra/Polynomial.lean`:
  `Polynomial.continuous_eval` (eval continuous in input), but
  no `roots_continuous` or `continuous_roots`.
- `.lake/packages/mathlib/Mathlib/Algebra/Polynomial/Roots.lean`:
  has `coeff_le_of_roots_le`, `coeff_bdd_of_roots_le` (sup-norm
  bounds — but these go from roots to coefficients, not the other
  direction).
- No `Tuple.sort_continuous`, no `Multiset.continuous_sort`,
  no `Polynomial.real_roots_continuous_of_sorted`.
- No `Hurwitz`/`Rouche` theorems for root counting.

Newton-Girard infrastructure (`MvPolynomial.psum_eq_mul_esymm_sub_sum`)
exists in `Mathlib/RingTheory/MvPolynomial/Symmetric/NewtonIdentities.lean`,
but applying it would require bridging
`Multiset` (charpoly roots) ↔ `Fin n → ℝ` (sorted eigenvalues₀),
which is tantamount to closing the missing Mathlib gap.

**Verdict**: Mathlib genuinely lacks the polynomial-root-continuity
theorem needed for `n ≥ 5` general-mid-index continuity. The named
referent for the Mathlib upstream is
`Polynomial.real_roots_continuous_of_sorted` (or similar) — see
`mathlib4#XXXXX` for any future PR.
