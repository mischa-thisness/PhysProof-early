# Session 371 — 2026-04-30 (Path A iteration 6: yarotskyTerms_thresholds_in_unit)

## Goal

Iteration 6 of the Path A campaign for `relu_squaring_of_yarotsky`.
After the s368→s369→s370 structural ladder
(`_below_thresholds` → `_split_active` → `_above_thresholds`), iter 6
plan was the `_at_one` retry with the full toolkit.

**Attempt and outcome:** The retry hit a *second* arithmetic-cascade —
this time on the Finset.sum bridge + Finset.sum_sub_distrib + the
final field_simp normalization. Specific failures:

1. `Nat.pow_ne_zero` — wrong name (it's `pow_ne_zero` without `Nat.`).
2. `Finset.sum_sub_distrib` — left unsolved goals.
3. `rw [show (∀ j, ...) ...]` — pattern matching failed.
4. Final `field_simp` — couldn't close `1/2^K * 1 + (2^K - 1)/2^K = 1`
   without explicit hypothesis chain.

Reverted ~95 LOC.

**Pivot:** Extract a smaller building block — `yarotskyTerms_thresholds_in_unit`
(~25 LOC). Both bounds (`0 ≤ p.2 ≤ 1`) for every threshold in
`yarotskyTerms K`, packaged as a public lemma. The `≤ 1` half is the
precise hypothesis needed to apply `plReluSum_above_thresholds` at
`y = 1`.

**Outcome:** `yarotskyTerms_thresholds_in_unit` proved sorry-free,
~25 LOC. Build clean (8529/8529).

## What we proved

```lean
lemma yarotskyTerms_thresholds_in_unit (K : ℕ) :
    ∀ p ∈ yarotskyTerms K, (0 : ℝ) ≤ p.2 ∧ p.2 ≤ (1 : ℝ)
```

**Proof structure:**

1. `unfold yarotskyTerms at hp; rcases List.mem_map.mp hp` —
   destructure outer map.
2. `simp only [List.bind_eq_flatMap, List.mem_flatMap, ...] at hj_mem` —
   collapse the do-block desugaring to extract the underlying ℕ
   witness `n` (s358 pattern).
3. Two refinements: `0 ≤ ((↑n : ℝ) + 1) / 2^K` (via `div_nonneg`) and
   `((↑n : ℝ) + 1) / 2^K ≤ 1` (via `div_le_one` + `n + 1 ≤ 2^K` via
   `omega` since `n < 2^K - 1`).

The lemma extracts work that was previously inlined in
`uniformPLApprox_scaled_pos_neg` (s358, lines 2629–2645). With it as
a public lemma, future knot-identity proofs can apply
`(yarotskyTerms_thresholds_in_unit K p hp).2 : p.2 ≤ 1` directly.

## Why this is iter 6 (not iter 7)

The session has now had **two** scope pivots from `_at_one`:

- **Iter 2 (s367):** pivoted to continuity (~25 LOC) when arithmetic-
  series cost estimate jumped.
- **Iter 3 (s368):** pivoted to `_below_thresholds` (~17 LOC) after
  `_at_one` cascade #1 (typeclass + `Finset.sum_congr` + `field_simp`).
- **Iter 6 (s371):** pivoted to `yarotskyTerms_thresholds_in_unit`
  (~25 LOC) after `_at_one` cascade #2 (`Nat.pow_ne_zero` typo +
  `Finset.sum_sub_distrib` + `field_simp`).

The pattern is consistent: the arithmetic-series proof of `_at_one`
keeps cascading. Each cascade reveals new infrastructure to extract.

After three pivots, the toolkit for `_at_one` is now:

| Lemma | Session | Role |
|-------|---------|------|
| `plReluSum_continuous` | s367 | continuity |
| `plReluSum_below_thresholds` | s368 | y < all thresholds |
| `plReluSum_split_active` | s369 | structural anchor |
| `plReluSum_above_thresholds` | s370 | y ≥ all thresholds |
| `yarotskyTerms_thresholds_in_unit` | s371 | bounds for `_above` hypothesis |

Iter 7 retry should have a *concrete* hypothesis chain:

```lean
have h_all_le_one : ∀ p ∈ yarotskyTerms K, p.2 ≤ 1 :=
  fun p hp => (yarotskyTerms_thresholds_in_unit K p hp).2
rw [Yarotsky.plReluSum_above_thresholds _ _ _ h_all_le_one]
```

That removes ~10 LOC of inline argument from the `_at_one` proof. The
remaining work is the bridge to Finset.sum + arithmetic-series.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 784 → 785 (one new lemma).
- Build: clean (8529 jobs).

## In plain language
This session builds a fan out of many simple hinge pieces (ReLU units), each hinge folding at its own crease along a paper strip of length 1. It proves one small bookkeeping fact the larger proof needs: every crease position — the evenly spaced marks at 1/2^K, 2/2^K, up to (2^K-1)/2^K — really does land on the strip, never falling before its start (0) or past its end (1). It is the 'all the tick marks are actually on the ruler' check, pulled out as a reusable stand-alone lemma so later proofs can grab it directly instead of re-deriving it inline.
Analogy confidence: 80/100

## What should happen next

**Iteration 7 retry of `_at_one`** — the third attempt. With the
threshold-bounds lemma in hand, the proof skeleton is:

```lean
@[simp] lemma uniformPLApprox_at_one (K : ℕ) :
    Yarotsky.uniformPLApprox K 1 = 1 := by
  rw [uniformPLApprox_eq_plReluSum]
  have hpow : (0 : ℝ) < 2 ^ K := by positivity
  rw [Yarotsky.plReluSum_above_thresholds _ _ _
      (fun p hp => (yarotskyTerms_thresholds_in_unit K p hp).2)]
  -- Bridge list-sum to Finset.sum (s359 pattern, lines 2696-2714)
  -- Evaluate via Finset.sum_range_id
  -- Close with field_simp + ring
  ...
```

Specific cascade-mitigation rules:

- Use `pow_ne_zero K (by norm_num : (2 : ℝ) ≠ 0)` not `Nat.pow_ne_zero`.
- Replace `Finset.sum_sub_distrib` with hand-rolled `Finset.sum_congr`.
- For `Σ j ∈ range n, f(j) = (constant) * (Σ j, j)`, rewrite via
  `Finset.mul_sum` then evaluate inner sum via `Finset.sum_range_id`.
- For the final `1/2^K + (2^K - 1)/2^K = 1`, use `field_simp [hpow_ne]`
  followed by `ring`.

Estimated 60–80 LOC.

## Reference

- New lemma: `yarotskyTerms_thresholds_in_unit`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2685`)
- Used: `List.bind_eq_flatMap`, `List.mem_flatMap`, `List.mem_singleton`,
  `List.pure_def` (the s358 do-block bridge), `div_nonneg`, `div_le_one`,
  `omega`.
- Build verified clean.

## SVG

`JOURNAL/session-371.svg` — visualizes the threshold lattice for
`yarotskyTerms K`: 2^K - 1 thresholds at `1/2^K, 2/2^K, …, (2^K-1)/2^K`,
all in `[0, 1)`. Right panel shows the s367-s371 toolkit accumulating
toward `_at_one` retry, framed as the third pivot.
