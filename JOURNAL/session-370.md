# Session 370 — 2026-04-30 (Path A iteration 5: plReluSum_above_thresholds)

## Goal

Iteration 5 of the Path A campaign for `relu_squaring_of_yarotsky`.
The structural anchor `plReluSum_split_active` (s369) split the relu
sum into active vs inactive branches. The natural dual to s368's
`plReluSum_below_thresholds`: prove the rightmost-subinterval form.

**Outcome:** `plReluSum_above_thresholds` proved sorry-free, ~10 LOC
as a clean corollary of `plReluSum_split_active`. Build clean
(8529/8529).

## What we proved

```lean
lemma plReluSum_above_thresholds (slope0 y : ℝ) (terms : List (ℝ × ℝ))
    (h : ∀ p ∈ terms, p.2 ≤ y) :
    plReluSum slope0 terms y
    = slope0 * y + (terms.map (fun p => p.1 * (y - p.2))).sum
```

Mechanism: when every threshold lies at or below `y`, every `if-then-else`
in the `_split_active` form collapses to the `then` branch. The sum
becomes a clean `Σ p.1 · (y - p.2)`.

**Proof** (~10 LOC):

1. `rw [plReluSum_split_active]` — convert to the if-then-else form.
2. `congr 1; apply congrArg List.sum; apply List.map_congr_left`
   — focus on per-element equality.
3. `intros p hp; rw [if_pos (h p hp)]` — the if collapses for each
   active term.

The brevity reflects the **compositional clarity** of the s368→s369→s370
ladder:

| s368 | `_below_thresholds`  | y ≤ all thresholds  | sum = 0 |
| s369 | `_split_active`      | mixed                | sum split by threshold |
| s370 | `_above_thresholds`  | all thresholds ≤ y  | sum = full Σ |

## Why this matters for `_at_one`

At `y = 1`, every threshold `(j+1)/2^K ≤ (2^K - 1)/2^K < 1` (for
`j ≤ 2^K - 2`), so `plReluSum_above_thresholds` applies directly to
`uniformPLApprox K 1` (after the `uniformPLApprox_eq_plReluSum` bridge).

The sum then becomes:

```
uniformPLApprox K 1 = (1/2^K) + Σ p ∈ yarotskyTerms K, p.1 · (1 - p.2)
                   = (1/2^K) + (2/2^K) · Σ_j (1 - (j+1)/2^K)
                   = (1/2^K) + (2/2^K) · ((2^K - 1) - (2^K - 1)/2)
                   = (1/2^K) + (2^K - 1)/2^K
                   = 1
```

The remaining work for `_at_one` is the arithmetic-series step
`Σ_j (j+1) = (2^K - 1) · 2^K / 2`, which is `Finset.sum_range_id` after
the do-block bridge. Iter 6 should close.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 783 → 784 (one new lemma).
- Build: clean (8529 jobs).

## In plain language
Picture a tall water tank with a row of overflow spouts drilled at different heights up its side; each spout stays dry until the water rises past its own lip, then pours in proportion to how far the level sits above it. A ReLU sum is exactly this stack of threshold-triggered spouts, and this session nails down the cleanest corner case: when the water level is above every spout, all of them pour at once, so the grand total is just the plain sum of each spout's contribution with no dry, switched-off spouts to bookkeep. It is the mirror image of the earlier result where the level sat below every spout and nothing poured at all, and together with the mixed case it completes the three-rung below/split/above ladder.
Analogy confidence: 82/100

## What should happen next

**Iteration 6:** retry `uniformPLApprox_at_one` with the full toolkit:

1. `rw [uniformPLApprox_eq_plReluSum]` — convert to `plReluSum (1/2^K)
   (yarotskyTerms K) 1`.
2. `rw [plReluSum_above_thresholds (h := every-threshold-≤-1)]` — the
   sum becomes a clean `Σ p, p.1 · (1 - p.2)` over `yarotskyTerms K`.
3. Unfold `yarotskyTerms`, handle the do-block via the s358 pattern.
4. Substitute `p.1 = 2/2^K`, `p.2 = (j+1)/2^K`.
5. Bridge list-sum to finset-sum (the s359 `uniformPLApprox_scaled_pos_neg_finset`
   proof has the bridge pattern at lines 2696–2714).
6. Evaluate via `Finset.sum_range_id`.
7. Close with `field_simp + ring` and explicit `2^K ≠ 0`.

Estimated 60–80 LOC. The lessons from the s368 cascade are encoded:
typeclass annotations, no `(g := ...)` named-arg, explicit non-zero
hypotheses for `field_simp`.

## Reference

- New lemma: `plReluSum_above_thresholds`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2069`)
- Uses: `plReluSum_split_active` (s369)
- Companion: `plReluSum_below_thresholds` (s368)
- Build verified clean.

## SVG

`JOURNAL/session-370.svg` — visualizes the rightmost-subinterval
behavior: at `y > t_max`, every threshold is below `y`, every relu
fires positive, the sum is fully active. The composition with s368
and s369 covers the three structural cases (below / mixed / above).
The right panel shows the s368→s369→s370 ladder converging on
`_at_one` (iter 6).
