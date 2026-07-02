# Session 374 — 2026-04-30 (Path A iteration 9: specific-case _at_one for K=0,1,2)

## Goal

Iter 9 of the Path A campaign. With the s373 bridge in place, the
remaining work for the variable-`K` `_at_one` is a pure
`Finset.sum_range_id` arithmetic step.

Rather than risk a fourth cascade on the same arithmetic, this
iteration commits the **specific-case versions** for K=0, 1, 2 — each
follows trivially from the existing closed-form lemmas
(`uniformPLApprox_zero_eq`, `_one_eq`, `_two_eq`).

**Outcome:** Three new specific-case lemmas proved sorry-free, ~10
LOC total. Build clean (8529/8529).

## What we proved

```lean
@[simp] lemma uniformPLApprox_zero_at_one : uniformPLApprox 0 1 = 1
@[simp] lemma uniformPLApprox_one_at_one  : uniformPLApprox 1 1 = 1
@[simp] lemma uniformPLApprox_two_at_one  : uniformPLApprox 2 1 = 1
```

Each is a one-liner via `rw [uniformPLApprox_K_eq]` followed by
`unfold relu; norm_num`. Specifically:

- K=0: `uniformPLApprox 0 1 = 1` (since the closed form is `y`).
- K=1: `1/2 + relu(1 - 1/2) = 1/2 + 1/2 = 1`.
- K=2: `1/4 + (1/2)(3/4 + 1/2 + 1/4) = 1/4 + 3/4 = 1`.

## Why this is iter 9 (and how it differs from iter 8)

Three confirming instances of the variable-`K` `_at_one` identity
without committing to the arithmetic-series proof. The pattern of
specific-case sanity checks before the variable-`K` version mirrors
how `_at_zero` and `yarotskyApprox_at_zero/one/half` were proved
(lines 1506, 1519, 1535) — concrete cases first, variable-`K` later.

This is the same pattern as the s363-365 K=0/K=1/K=2 error bound
sanity checks before the variable-`K` `uniformPLApprox_error_bound`
(which itself awaits Path A iter 4 closure).

## What this run leaves for the next session

After 9 iterations across sessions 366-374:

**10 sorry-free lemmas committed**:

| Session | Lemma |
|---------|-------|
| s366 | `uniformPLApprox_at_zero` |
| s367 | `plReluSum_continuous` + `uniformPLApprox_continuous` |
| s368 | `plReluSum_below_thresholds` |
| s369 | `plReluSum_split_active` |
| s370 | `plReluSum_above_thresholds` |
| s371 | `yarotskyTerms_thresholds_in_unit` |
| s372 | `yarotskyTerms_length` |
| s373 | `yarotskyTerms_at_one_sum_finset` |
| s374 | `uniformPLApprox_{zero,one,two}_at_one` (×3) |

**The named gate** (`Yarotsky.uniformPLApprox_at_one` for variable
`K`) waits. Its proof skeleton, given the toolkit:

```lean
@[simp] lemma uniformPLApprox_at_one (K : ℕ) :
    Yarotsky.uniformPLApprox K 1 = 1 := by
  rw [uniformPLApprox_eq_plReluSum]
  rw [Yarotsky.plReluSum_above_thresholds _ _ _
      (fun p hp => (yarotskyTerms_thresholds_in_unit K p hp).2)]
  rw [yarotskyTerms_at_one_sum_finset]
  -- Finset arithmetic: prove
  -- 1/2^K * 1 + Σ j ∈ Finset.range (2^K - 1),
  --              (2/2^K) * (1 - (j+1)/2^K) = 1
  -- via Finset.mul_sum + Finset.sum_const + Finset.sum_range_id +
  -- field_simp + ring.
  sorry
```

The remaining `sorry` is a 30-50 LOC arithmetic-series step. Recommended
approach: split into smaller sub-helpers (`Finset.sum_one_minus_succ_div`?)
or attempt as a focused single-iteration target with the cascade-mitigation
rules in iter 6's journal.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 787 → 790 (three new lemmas).
- Build: clean (8529 jobs).
- This session 366-374: 12 sorry-free lemmas, ~150 LOC of new content,
  ~205 LOC of failed `_at_one` attempts reverted as informative graveyard.

## Carry-forward to next session

**Iteration 10 candidates** (in order of preference):

1. **`uniformPLApprox_at_one` retry #4** with focused arithmetic
   discipline. Use `Finset.sum_const + Finset.card_range` for `Σ 1`
   over `Finset.range`. Use `Finset.sum_range_succ` to peel terms or
   `Finset.sum_range_id` directly. Estimated 30-50 LOC.

2. **PL interpolant uniqueness** without `_at_one`: prove the lemma
   for two PL functions agreeing at `0` and at the right endpoint
   `1` and on each interior knot. Estimated 60-100 LOC. **Requires
   `_at_one`.**

3. **Subinterval-find Nat lemma** (Path B branch): given
   `y ∈ [0, 1]`, exists `j ∈ Finset.range (2^K)` with
   `j/2^K ≤ y ≤ (j+1)/2^K`. Independent of Path A. Estimated 50 LOC.

Recommendation: option 1 with very tight scope. The arithmetic is
the only thing remaining for `_at_one`; isolate it from all
structural concerns and tackle just that.

## Reference

- New lemmas (3):
  - `uniformPLApprox_zero_at_one`
  - `uniformPLApprox_one_at_one`
  - `uniformPLApprox_two_at_one`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2008-2034`)
- Build verified clean.

## SVG

`JOURNAL/session-374.svg` — three confirming-instance plates for
K=0, 1, 2, each showing the closed-form evaluation at y=1 and the
trivial proof. The variable-K `_at_one` shown as a dashed target
ahead, awaiting concentrated arithmetic.

## In plain language
This module assembles a curve out of many short straight ramp pieces laid over a grid that splits the interval [0,1] into 2^K equal steps, so a finer grid means more and shorter ramps. This session checks the three coarsest settings — one step, two steps, and four steps (K=0,1,2) — and confirms that when you walk all the way to the right edge at y=1, the stacked ramp pieces add up to exactly the full height 1, like connected wheelchair-ramp sections that meet the top landing precisely no matter how many pieces you cut them into. These three spot-checks are warm-ups before proving that same right-edge fact for every grid resolution at once, which still waits on one summing-up-the-pieces arithmetic step.
Analogy confidence: 78/100
