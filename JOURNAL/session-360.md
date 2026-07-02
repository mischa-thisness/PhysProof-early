# Session 360 — 2026-04-29 (Step B foundations: matrix-form encoding)

## Goal

Session 359 closed Step A (the math identity, the list form, the finset
form). Step B is the next leveraged piece: define the four explicit
matrices `yarotskyMLP_W₁`, `yarotskyMLP_b₁`, `yarotskyMLP_W₂`,
`yarotskyMLP_b₂` indexed by `Fin (2 · 2^K)`, and prove
`reluMLP yarotskyMLP_* ... (fun _ => x) 0 = M² · uniformPLApprox K (|x|/M)`.
Estimated multi-iteration MEDIUM (~150-300 LOC).

**Outcome:** Step B foundations land sorry-free in ~50 LOC. The full
equivalence theorem is carried forward to next iteration after a first
attempt hit Lean elaborator friction on the sign-bit case split.

## What we proved

- **Four matrix definitions** (`yarotskyMLP_W₁`, `b₁`, `W₂`, `b₂`):
   - `W₁[i, 0] = +1` if `i.val % 2 = 0` else `−1` (sign by low bit)
   - `b₁[i] = -((i.val / 2 : ℕ) : ℝ) / 2^K · M` (threshold by knot index)
   - `W₂[0, i] = M/2^K` (slope-0 knot, `k=0`) or `M·2/2^K` (offset knots)
   - `b₂[0] = 0`

   Two example sanity checks at `K=2` confirm the layout matches
   `relu_squaring_of_yarotsky_k3`'s hand-built 8-unit matrices
   (`W₂[0,0] = M/4`, `b₁[6] = -3M/4`).

- **`yarotskyMLP_apply_eq_finSum`** (~7 LOC). Direct application of
   `reluMLP_apply_1d_1d`: collapses `reluMLP yarotskyMLP_* ... (fun _ => x) 0`
   to `∑ i : Fin (2 · 2^K), W₂[0,i] · relu (W₁[i,0] · x + b₁[i])`. The
   trailing `+ b₂[0]` vanishes since `b₂ = 0`.

- **`yarotskyMLPIndexEquiv`** (~5 LOC) and **`yarotskyMLPIndexEquiv_apply_val`**
   (~5 LOC). The pair-index equivalence
   `Fin (2^K) × Fin 2 ≃ Fin (2 · 2^K)` packed via
   `finProdFinEquiv.trans (finCongr (Nat.mul_comm (2^K) 2))`. The simp
   lemma proves the underlying nat value is `2k + s`.

## Why these are foundations, not the full equivalence

The s358 carry-forward marked Step B as MEDIUM, multi-iteration. Today's
work landed the *type-level* scaffolding: matrices defined, MLP eval
collapsed to a Fin sum, the re-indexing equiv constructed. The remaining
piece — the equivalence theorem
`yarotskyMLP_apply_eq_uniformPLApprox` — composes these foundations
with s359's `uniformPLApprox_scaled_pos_neg_finset` via:

1. `Fintype.sum_prod_type` to split the Fin product sum into a (knot,
   sign) double sum.
2. `Fin.sum_univ_two` to collapse the inner `Fin 2` sum.
3. `Fin.sum_univ_eq_sum_range` to convert outer `Fin (2^K)` sum to
   `Finset.range (2^K)`.
4. Split off `k = 0` (slope-0 pair) from `k ≥ 1`, reindex `j = k - 1` to
   match `Finset.range (2^K - 1)`, apply s359's lemma.

A first attempt in this iteration hit Lean elaborator friction at step 2:
`simp only [yarotskyMLP_W₁, ..., if_true, if_false, Nat.zero_ne_one]`
left `(if 1 = 0 then 1 else -1)` un-reduced in the `(k, 1)` sign branch,
because `simp only` with the listed lemmas didn't see `1 ≠ 0` as a
simp-rewriting opportunity.

## Patterns earned

- **`finProdFinEquiv` orientation matters.** With `m = 2^K, n = 2`, the
  forward map is `(k, s) ↦ s + 2 * k = 2k + s`. The result is in
  `Fin (2^K * 2)`, NOT `Fin (2 · 2^K)`. The `finCongr (Nat.mul_comm)`
  cast bridges them. Documented in `yarotskyMLPIndexEquiv`.

- **Matrix index conventions: convention 1 vs convention 2.** Convention
  1 (low bits = sign, high bits = knot) interleaves `(+, -, +, -, ...)`
  matching the `_k3` example. Convention 2 (low bits = knot, high bits =
  sign) groups `(+, +, ..., -, -, ...)`. Convention 1 chosen for
  consistency with `_k3`; it requires the `Nat.mul_comm` cast in
  `yarotskyMLPIndexEquiv`. The choice is locked in via
  `yarotskyMLP_W₁`'s `i.val % 2` test.

## Carry-forward to next session

**Step B equivalence theorem** (`yarotskyMLP_apply_eq_uniformPLApprox`).
Estimated 100-150 LOC, MEDIUM. Concrete plan (each numbered step is a
~15-30 LOC chunk in the proof):

1. `rw [yarotskyMLP_apply_eq_finSum, uniformPLApprox_scaled_pos_neg_finset M hM K x]`
2. `rw [← (yarotskyMLPIndexEquiv K).sum_comp _]` (Equiv.sum_comp)
3. `rw [Fintype.sum_prod_type]` (split product sum)
4. Inner `Fin 2` sum: `Fin.sum_univ_two`. **Approach the sign branch with
   `by_cases` on `s = 0` vs `s = 1` BEFORE substituting matrix entries**
   — this avoids the `simp only` un-reduction issue today's attempt hit.
5. Outer `Fin (2^K)` sum → `Finset.range (2^K)` via
   `Fin.sum_univ_eq_sum_range`.
6. Split off `k = 0` term: `Finset.sum_range_succ'` or
   `Finset.sum_eq_single 0 ...` with `k = 0` separated from
   `k ∈ Finset.Ico 1 (2^K)`.
7. Reindex offset sum `j = k - 1`: `Finset.sum_Ico_eq_sum_range` or
   manual via `Finset.sum_bij`.
8. Match coefficients `M·2/2^K = M·(2/2^K)` (ring), threshold
   `(j+1)/2^K = (k - 0)/2^K` after reindex.

**Approach for the simp-friction issue (step 4)**: rather than
`simp only [yarotskyMLP_W₁, ..., if_true, if_false, Nat.zero_ne_one]`,
use `by_cases hs : s = 0` first, then `subst` the sign value into
the W₁/b₁/W₂ entries. This way the `if` reduces deterministically.

After Step B equivalence lands, Step C (variable-`K` error bound) closes
the headline `relu_squaring_of_yarotsky` in `~30 LOC` of composition.

## Reference

- `yarotskyMLP_W₁`/`b₁`/`W₂`/`b₂`:
  `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2416-2435`
- `yarotskyMLP_apply_eq_finSum`: line 2461
- `yarotskyMLPIndexEquiv`: line 2475
- s359 prerequisite: `uniformPLApprox_scaled_pos_neg_finset` (line 2352)
- Build verified: `lake build PhysProof.Foundations.ComputableAnalysis.NeuralApproximation`
  → 0 errors, 1 sorry (the headline `relu_squaring_of_yarotsky`, unchanged).

## SVG

`JOURNAL/session-360.svg` — three-band composition: four matrix
boxes on the left (W₁/b₁ top, W₂/b₂ bottom), the Fin-sum form via
`reluMLP_apply_1d_1d` in the center, the `yarotskyMLPIndexEquiv` bridge
on the right. The arrow from boxes → Fin-sum → re-indexed product
shows the structural progression Step B's foundations enable.

## In plain language
Picture approximating a smooth curved ramp (the parabola x-squared) out of a row of little straight door-wedges, each one flat until its own trip-point and then tilting up at a fixed slope. This session writes out the exact parts-list for those wedges as four number-tables -- where each wedge trips (the thresholds), which way it leans (the plus/minus signs), and how tall it stands (the slopes) -- and proves that the whole assembled ReLU network's output is nothing more than the running total of every individual wedge's contribution. It also builds a tidy relabeling that pairs each wedge's (position-slot, up-or-down) tag with a single ticket number, so the two ways of counting the same wedges always agree.
Analogy confidence: 84/100
