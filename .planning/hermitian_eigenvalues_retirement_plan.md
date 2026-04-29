# `hermitian_eigenvalues₀_continuous` retirement plan

Updated **session 346 iter 11**. Tracks per-`n` and per-`k` retirement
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
| 3 | s345           | **s346 (k=1, this commit)** | s344         |
| ≥ 4 | s345         | **OPEN — Mathlib-blocked** | s344            |

For `n ∈ {0, 1, 2, 3}`, the axiom is now structurally redundant — the
relevant continuity is provable via:
- `n = 0`: trivial (vacuous, no Fin 0 indices).
- `n = 1`: only one eigenvalue, equal to trace, continuous via `matrix_trace`.
- `n = 2`: two indices `⟨0⟩` (largest, s345) and `⟨1⟩ = ⟨n-1⟩` (smallest, s344).
- `n = 3`: three indices: `⟨0⟩` (s345), `⟨1⟩` (this commit, trace decomposition),
  `⟨2⟩` (s344).

## What's left

For `n ≥ 4`, individual continuity of mid-indices `k ∈ {1, …, n-2}`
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

## Trace-band decomposition (not enough for n ≥ 4)

This commit's `hermitian_middle_eigenvalues_sum_continuous` proves: for
any `n ≥ 2`,
```
trace - eigenvalues₀ ⟨0⟩ - eigenvalues₀ ⟨n-1⟩
```
is continuous in the matrix entries. By Vieta this equals
`eigenvalues₀ ⟨1⟩ + … + eigenvalues₀ ⟨n-2⟩`, the SUM of the middle
band. For `n = 3` the band has a single eigenvalue, so this gives
individual continuity. For `n ≥ 4` it gives only the sum.

Adding `Matrix.trace (A^k) = ∑ eigenvalues₀ i ^ k` (Newton's power sums)
plus `Matrix.det A = ∏ eigenvalues₀ i` would give us all elementary
symmetric polynomial relations, but the inverse map (sym poly → sorted
roots) is still discontinuous at degenerate matrices without sorted-
root infrastructure.

## Consumer impact

The two Mathlib-debt axiom call sites in NeuralGapDetection.lean:

* `continuous_gapExtendedScalar n` — calls
  `spectralGapMatrix_continuous n (fun k => hermitian_eigenvalues₀_continuous n k)`.
  Universally quantified over `n`. Cannot specialize to `n=3` without
  a runtime case split on `n`.
* `continuous_gapExtended n` — same, universally quantified over `n`.

Migrating these to use only `n=3` would require a downstream API change.
The `n=3` case remains open as a separate retirement target. With the
trace-decomposition approach, `spectralGapMatrix_n3_continuous_unconditional`
is now available as a Mathlib-debt-free version — a future commit could
restructure `gapExtended` to specialize `n=3` and discharge the axiom
in that branch unconditionally.

## Next session preferences (informational)

* Tier 1 (full retirement, n ≥ 4): block on Mathlib upstream
  (Grassmannian topology OR sorted polynomial root continuity).
* Tier 2 (partial coverage, n ∈ {2, 3, 4}): for n=4, can we extend the
  trace+det+power-sum approach? Need
  `Matrix.trace_eq_sum_eigenvalues_sq` (sum of squares = trace(A²)) or
  similar. Combined with `Matrix.det_eq_prod_eigenvalues`, four
  symmetric polynomials in four eigenvalues might suffice if we can
  invert the elementary-symmetric-to-sorted map continuously. This is
  again the sorted-polynomial-root-continuity gap.
* Tier 3 (consumer-side): restructure `gapExtended` to special-case
  `n ∈ {2, 3}` and use the unconditional sub-lemmas in those branches.
  Mechanical refactor; ~50 LOC.
