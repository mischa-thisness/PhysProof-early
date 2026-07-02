# Session 373 — 2026-04-30 (Path A iteration 8: yarotskyTerms_at_one_sum_finset bridge)

## Goal

After the s372 arc-closure summary, iter 8 extracts the **last
non-arithmetic step** that the failed `_at_one` attempts had needed:
the list-sum-to-Finset.sum bridge for `yarotskyTerms` at `y = 1`.

In both cascade attempts (iter 3 and iter 6), this bridge step
landed cleanly — only the surrounding arithmetic cascaded. Extracting
it as a public lemma decouples the structural bridge from the brittle
arithmetic.

**Outcome:** `yarotskyTerms_at_one_sum_finset` proved sorry-free, ~17
LOC. Build clean (8529/8529).

## What we proved

```lean
lemma yarotskyTerms_at_one_sum_finset (K : ℕ) :
    ((yarotskyTerms K).map (fun p : ℝ × ℝ => p.1 * (1 - p.2))).sum
    = ∑ j ∈ Finset.range (2 ^ K - 1),
        (2 / (2 : ℝ) ^ K) * (1 - ((j : ℝ) + 1) / 2 ^ K)
```

**Proof structure** (~17 LOC, mirrors s359 pattern):

1. `unfold yarotskyTerms`.
2. Replace the do-block with `flatMap (pure ∘ Nat.cast)` via `from rfl`.
3. `List.flatMap_pure_eq_map` collapses to `(List.range _).map Nat.cast`.
4. Compose the maps: `List.map_map` twice.
5. Generalize `n := 2^K - 1`, induct.
6. **Base case** `n = 0`: empty range, both sides 0.
7. **Inductive case**: `List.range_succ` + `List.map_append` +
   `List.sum_append` + `Finset.sum_range_succ` + IH + `simp` for the
   final composed-function-application = direct-form unification.

The fix vs. the failed attempts: the original closing rewrite chain
was `..., Function.comp_apply]` but Lean's elaborator left a residual
`((fun p ↦ p.1 * (1 - p.2)) ∘ ...) ↑n` that didn't reduce to the
expected `(2 / 2^K) * (1 - (↑n + 1) / 2^K)` syntactically. Replacing
the trailing `Function.comp_apply` rewrite with a `simp [Function.comp_apply]`
closes by definitional unification.

## Why this matters

After 8 iterations, the `_at_one` proof skeleton is now:

```lean
@[simp] lemma uniformPLApprox_at_one (K : ℕ) :
    Yarotsky.uniformPLApprox K 1 = 1 := by
  rw [uniformPLApprox_eq_plReluSum]                   -- s358 bridge ✓
  rw [Yarotsky.plReluSum_above_thresholds _ _ _      -- s370 ✓
      (fun p hp => (yarotskyTerms_thresholds_in_unit
                      K p hp).2)]                     -- s371 ✓
  rw [yarotskyTerms_at_one_sum_finset]                -- s373 (THIS) ✓
  -- Goal: 1/2^K * 1 + ∑ j ∈ Finset.range (2^K - 1),
  --                    (2/2^K) * (1 - (j+1)/2^K) = 1
  -- Remaining: pure Finset arithmetic + field_simp.
  ...
```

Three of the four steps in the proof are now one-liners. The
remaining step is a clean Finset arithmetic problem on a known form —
no list-sum, no do-block, no continuity manipulation.

The remaining arithmetic:

```
∑ j ∈ Finset.range (2^K - 1), (2/2^K) * (1 - (j+1)/2^K)
  = (2/2^K) · (Σⱼ 1 - (1/2^K) · Σⱼ (j+1))    [linearity of Σ]
  = (2/2^K) · ((2^K - 1) - (1/2^K) · (2^K · (2^K - 1) / 2))
                                              [Σⱼ ∈ range n, j+1 = n(n+1)/2]
  = (2/2^K) · ((2^K - 1) - (2^K - 1)/2)
  = (2/2^K) · (2^K - 1)/2
  = (2^K - 1) / 2^K
```

Then `1/2^K + (2^K - 1)/2^K = 2^K/2^K = 1` via `field_simp [hpow_ne]`.

This is ~30-50 LOC of standard Finset arithmetic. With the bridge in
place, the remaining cascade points are concentrated to the last 3-4
tactics — much more tractable than the prior 100+ LOC monolithic
attempts.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 786 → 787 (one new lemma).
- Build: clean (8529 jobs).
- This session 366-373: 9 sorry-free lemmas, ~140 LOC.

## In plain language
Picture a cash register that prints a receipt tape, spitting out one line item at a time as a loop runs. This session doesn't add up the total yet — it just proves that the machine-printed tape holds exactly the same entries as a tidy spreadsheet column, where each amount sits in its own numbered row (row 1, 2, 3, up to 2^K - 1). Copying the raw tape into that clean numbered column is the whole job here, so the next step can add everything up with ordinary column arithmetic (and confirm it comes to exactly one whole) instead of wrestling with the printer's tape.
Analogy confidence: 79/100

## What should happen next

**Iteration 9: `_at_one` retry #4** with the fully assembled toolkit:

```lean
@[simp] lemma uniformPLApprox_at_one (K : ℕ) :
    Yarotsky.uniformPLApprox K 1 = 1 := by
  rw [uniformPLApprox_eq_plReluSum]
  rw [Yarotsky.plReluSum_above_thresholds _ _ _
      (fun p hp => (yarotskyTerms_thresholds_in_unit K p hp).2)]
  rw [yarotskyTerms_at_one_sum_finset]
  -- Goal: 1/2^K * 1 + Σ j ∈ Finset.range (2^K - 1),
  --                   (2/2^K) * (1 - (j+1)/2^K) = 1
  have hpow : (0 : ℝ) < (2 : ℝ) ^ K := by positivity
  have hpow_ne : (2 : ℝ) ^ K ≠ 0 := ne_of_gt hpow
  -- Distribute (2/2^K) out of the sum.
  rw [← Finset.mul_sum]
  -- Split the inner sum: Σⱼ (1 - (j+1)/2^K) = Σⱼ 1 - (1/2^K) Σⱼ (j+1)
  -- Evaluate via Finset.sum_const + Finset.sum_range_id
  -- ...
```

Estimated 30-50 LOC for the remaining arithmetic. Cascade-mitigation:

- Use `Finset.sum_congr rfl (fun j _ => ...)` not `(g := ...)`.
- Use `pow_ne_zero` not `Nat.pow_ne_zero`.
- Use `Finset.mul_sum` to distribute constants.
- Avoid `Finset.sum_sub_distrib` (use `Finset.sum_add_distrib` with
  negation).
- Final `field_simp [hpow_ne]; ring`.

Recommendation: focused single-iteration target. With 5 of 5 prior
helpers in place, this is no longer a 200 LOC marathon — it's a 30-50
LOC arithmetic-only step.

## Reference

- New lemma: `yarotskyTerms_at_one_sum_finset`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2730`)
- Mirrors: `uniformPLApprox_scaled_pos_neg_finset` bridge (lines 2772-2812)
- Build verified clean.

## SVG

`JOURNAL/session-373.svg` — visualizes the proof skeleton's remaining
work after 8 iterations: 4 of 5 steps are one-liners (s358 bridge,
s370 above_thresholds, s371 threshold_bounds, s373 sum_finset bridge);
only the final arithmetic step remains. The single-step Finset.sum
form is highlighted as the focused target for iter 9.
