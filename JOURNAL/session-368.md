# Session 368 — 2026-04-30 (Path A iteration 3: structural pivot to plReluSum_below_thresholds)

## Goal

Iteration 3 of the multi-iteration Path A campaign for
`relu_squaring_of_yarotsky`. After s367 landed continuity, the planned
iter 3 was the deferred `uniformPLApprox_at_one` (right-knot identity).

**Attempt and outcome:** First-pass proof of `_at_one` via specialization
of `uniformPLApprox_scaled_pos_neg_finset` at `M = 1, x = 1` hit a
three-fold cascade:

1. **Typeclass metavar** at `Nat.pos_iff_ne_zero.mpr (pow_ne_zero K _)` —
   the `2^K` could be ℕ or ℝ; Lean couldn't pick.
2. **Finset.sum_congr `(g := ...)` syntax** — the named-arg form for
   substituting the summand isn't supported in this Mathlib; needed
   `simp_rw` or explicit `Finset.sum_congr ... (fun j _ => proof)`.
3. **`field_simp` not closing** the final
   `1/2^K + (2^K - 1)/2^K = 1` step — a clean arithmetic identity but
   the simp set didn't produce a `ring`-closable normal form.

The proof reached ~110 LOC before the cascade was uncovered. **Reverted**
the failed attempt and pivoted to a structurally simpler generalization:
`plReluSum_below_thresholds` (~17 LOC).

**Outcome:** `plReluSum_below_thresholds` proved sorry-free. Build clean
(8529/8529).

## What we proved

```lean
lemma plReluSum_below_thresholds (slope0 y : ℝ) (terms : List (ℝ × ℝ))
    (h : ∀ p ∈ terms, y ≤ p.2) :
    plReluSum slope0 terms y = slope0 * y
```

When the input `y` lies below every threshold in `terms`, every relu
fires zero, and `plReluSum slope0 terms y` reduces to the affine
`slope0 · y`. Generalizes `uniformPLApprox_at_zero` (which is the
`slope0 = 1/2^K`, `terms = yarotskyTerms K`, `y = 0` instance — every
threshold `(j+1)/2^K > 0`).

**Proof** (~17 LOC):

1. `unfold plReluSum`.
2. Show the inner list-sum equals 0 via `List.sum_eq_zero`.
3. For each mapped element `p.1 * relu (y - p.2)`: by hypothesis
   `y ≤ p.2`, so `y - p.2 ≤ 0`, so `relu (y - p.2) = 0`, so the term
   is 0.
4. Combined: `plReluSum slope0 terms y = slope0 * y + 0 = slope0 * y`.

The key advantage over the original `_at_zero` proof: no need to
navigate the s358 do-block trap. The `terms` list can have arbitrary
shape; the lemma applies via just the `∀ p ∈ terms, y ≤ p.2`
hypothesis.

## Why this matters for Path A

The variable-`K` PL interpolant `uniformPLApprox K` has thresholds at
`(j+1)/2^K` for `j ∈ {0, …, 2^K − 2}`. The smallest threshold is
`1/2^K`. By `plReluSum_below_thresholds`:

- For `y ≤ 0`: `uniformPLApprox K y = (1/2^K) · y`.
- For `0 ≤ y < 1/2^K`: same, `uniformPLApprox K y = y/2^K`.

This is the **leftmost subinterval** behavior — `uniformPLApprox K` is
linear with slope `1/2^K` on `[−∞, 1/2^K]`. The same structural fact
holds on each subinterval `[j/2^K, (j+1)/2^K]`, with progressively
larger slopes (`1/2^K`, `3/2^K`, `5/2^K`, …, `(2^K - 1)/2^K`).

The Path A iter 4 closure (PL interpolant uniqueness) needs both
`uniformPLApprox K` and `yarotskyApprox K` to be linear on each
subinterval. `plReluSum_below_thresholds` is the leftmost-subinterval
case for `uniformPLApprox K`. The companion lemmas — middle and right
subintervals — follow the same template (relus split into "active for
i ≤ j" and "inactive for i > j" cases).

## Pivot lessons captured

The s367→s368 sequence is the second consecutive iteration with a
scope pivot. Two lessons worth keeping:

1. **Arithmetic-series proofs over variable-K need careful tooling
   setup.** The `Finset.sum_range_id` machinery + `field_simp` chain is
   non-trivial in Lean 4 / Mathlib v4.30; a `_at_one` proof needs the
   bridge to be set up cleanly before attempting. Skipping that setup
   produces cascade failures.

2. **Piecewise structural lemmas are cheaper than knot-value
   identities.** `plReluSum_below_thresholds` (a structural property of
   `plReluSum` family) is ~17 LOC. The corresponding knot identity
   (`_at_one`, value at a specific point) is ~80–150 LOC because it
   needs full sum evaluation. When stuck on a knot identity, look for
   a structural lemma that subsumes it.

These lessons are particularly relevant for the Path A endgame: rather
than proving knot identities at every `j`, prove `plReluSum_at_subinterval`
(a structural lemma) and apply it to each subinterval.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 781 → 782 (one new lemma).
- Build: clean (8529 jobs).

## In plain language
Picture a river rising against a bank lined with floodgates, each with its sill set at a different height; once the water climbs past a sill, that gate adds flow in proportion to how far above the sill the water now stands. This lemma covers the stretch below the lowest sill: no gate has opened, so the only flow is the base channel, which grows in simple proportion to the water level. The total is then exactly the base rate times the height — a dead-straight line, with every gate contributing precisely zero.
Analogy confidence: 87/100

## What should happen next

**Iteration 4 candidates** (in order of preference):

1. **`plReluSum_at_subinterval` — the structural anchor.** Given
   `terms` partitioned by threshold ≤ `y` vs > `y`, the relu sum
   collapses to a sum over the "active" terms only. The full structural
   linearity-on-subinterval lemma. Estimated 30–60 LOC. **This is
   the structural heart of Path A** (and Path B).

2. **`uniformPLApprox_at_one` — retry with the arithmetic-series
   tooling set up properly.** Specifically: Finset.sum_congr with
   `(s : Finset ℕ) (h : ∀ x ∈ s, f x = g x) : ∑ x ∈ s, f x = ∑ x ∈ s, g x`
   (positional args, no named-arg syntax), then `Finset.sum_range_id`
   on the simplified summand. Estimated 80–100 LOC if tooling cooperates.

3. **PL interpolant uniqueness lemma.** ~40 LOC if linearity-on-subinterval
   is in hand. Currently blocked on (1).

Recommendation: option 1 (`plReluSum_at_subinterval`). It's the
structural heart of the Path A endgame and unblocks the rest.

## Reference

- New lemma: `plReluSum_below_thresholds`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:1991`)
- Generalizes: `uniformPLApprox_at_zero` (s366)
- Failed attempt: `uniformPLApprox_at_one` via
  `uniformPLApprox_scaled_pos_neg_finset` specialization — reverted
  due to typeclass + sum_congr + field_simp cascade.
- Build verified clean.

## SVG

`JOURNAL/session-368.svg` — visualizes the leftmost-subinterval behavior:
`uniformPLApprox K` is linear with slope `1/2^K` on `[0, 1/2^K]`
because every threshold in `terms` is at or above `1/2^K`. Companion
visual to s367's continuity diagram, completing the structural picture
of `uniformPLApprox K` as a variable-`K` continuous PL function.
