# Session 369 — 2026-04-30 (Path A iteration 4: plReluSum_split_active)

## Goal

Iteration 4 of the Path A campaign for `relu_squaring_of_yarotsky`.
Per s368 carry-forward, the **structural anchor** for variable-`K`
linearity-on-subinterval: prove that `plReluSum` splits into the
slope-0 term plus a sum over active (threshold ≤ y) terms only.

**Outcome:** `plReluSum_split_active` proved sorry-free, ~30 LOC.
Build clean (8529/8529).

## What we proved

```lean
lemma plReluSum_split_active (slope0 y : ℝ) (terms : List (ℝ × ℝ)) :
    plReluSum slope0 terms y
    = slope0 * y
      + (terms.map
          (fun p : ℝ × ℝ =>
            if p.2 ≤ y then p.1 * (y - p.2) else 0)).sum
```

Mechanism: each term `p.1 * relu (y - p.2)` evaluates as either:

- **Active case** (`p.2 ≤ y`): `relu (y - p.2) = y - p.2`, so the
  term equals `p.1 * (y - p.2)`.
- **Inactive case** (`p.2 > y`): `relu (y - p.2) = 0`, so the term
  equals 0.

**Proof structure** (~30 LOC):

1. `unfold plReluSum`.
2. `congr 1` — focus on the sum (the `slope0 * y` parts match).
3. `apply congrArg List.sum` — reduce to list-equality.
4. `apply List.map_congr_left` — reduce to per-element equality.
5. `intros p _hp; rcases le_or_gt p.2 y with h | h` — case-split.
6. Active branch: `if_pos h` + `relu = max_eq_right` + `rfl`.
7. Inactive branch: `if_neg (not_le_of_gt h)` + `relu = max_eq_left` +
   `mul_zero`.

Mechanical lemma lookup hits: `le_or_gt` (note: `le_or_lt` doesn't
exist with that name in Mathlib v4.30; standard is `le_or_gt`),
`not_le_of_gt` (standard).

## Why this is the structural anchor

Every Path A endgame question reduces to evaluating `uniformPLApprox K`
at specific `y` values. With `plReluSum_split_active` in hand:

- **`uniformPLApprox K 0`**: every threshold `(i+1)/2^K > 0`, so all
  terms inactive. Active sum = 0. Total = `(1/2^K) * 0 + 0 = 0`. ✓
  (already proved as `_at_zero`).
- **`uniformPLApprox K 1`**: every threshold `(i+1)/2^K ≤ 1` (with
  `i ≤ 2^K - 2`), so all terms active. Active sum =
  `Σⱼ ∈ Finset.range (2^K - 1), (2/2^K) * (1 - (j+1)/2^K)`. With
  arithmetic-series identity, equals `(2^K - 1)/2^K`. Total =
  `1/2^K + (2^K - 1)/2^K = 1`. (Path A iter 5+.)
- **`uniformPLApprox K (j/2^K)` at general dyadic knot `j`**: terms
  with index `< j` active, with index `≥ j` inactive. Active sum
  evaluates to `j(j-1)/4^K`. Total = `j/4^K + j(j-1)/4^K = j²/4^K`.
- **Linearity on `[j/2^K, (j+1)/2^K]`**: within this subinterval,
  the active set is fixed at `{0, 1, …, j-1}`. Active sum is then
  linear in `y` (each active contributes `(2/2^K)(y - (i+1)/2^K)`,
  linear in `y`). Combined with slope-0 term, also linear.

This is the structural foundation for both Path A and Path B endgames.

## The active-set indexing identity

A subtle point: the splitting depends on the threshold ordering. In
`uniformPLApprox K`, thresholds are `(i+1)/2^K` for `i = 0, …, 2^K-2`,
strictly increasing. For `y` in `[j/2^K, (j+1)/2^K)`:

- threshold `(i+1)/2^K ≤ y` iff `i+1 ≤ y · 2^K` iff `i+1 ≤ j` iff
  `i ≤ j-1`.

So for any `y` strictly inside the j-th subinterval (excluding the
right endpoint), exactly indices `0, …, j-1` are active — which is
`j` of the `2^K - 1` terms. (At `y = j/2^K`, threshold `(j-1+1)/2^K = j/2^K = y`
is on the boundary — `≤ y` so active. At `y = (j+1)/2^K`, threshold
`(j+1)/2^K = y` is on the boundary — `≤ y` so active too.)

This subtlety means the active set jumps by one at each knot, with
the boundary case included on the right. The continuity of
`uniformPLApprox K` (s367) is preserved because the contribution of
the just-activated term at the knot is zero (`y - threshold = 0` at
the moment it activates).

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 782 → 783 (one new lemma).
- Build: clean (8529 jobs).

## In plain language
Picture a rising reservoir behind a wall of floodgates, each gate set at a different lip height. A gate stays shut while the water level y sits below its lip and contributes nothing; once the water climbs past the lip it opens and passes flow proportional to how far the level has risen above it (y minus that gate's height), scaled by the gate's width. This session proved the bookkeeping identity that the total outflow equals a steady baseline trickle (slope0 times y) plus only the flows from gates the water has already reached — you can throw away every still-shut gate from the tally, because at the instant a gate first opens its overflow is exactly zero, so nothing jumps.
Analogy confidence: 85/100

## What should happen next

**Iteration 5 candidates** (in order of preference):

1. **`uniformPLApprox_at_one` retry** — with `plReluSum_split_active`
   in hand, the proof skeleton becomes:
   - Apply `plReluSum_split_active` to convert to `slope0·y + Σ active`.
   - Show every `i` is active at `y = 1` (since `(i+1)/2^K ≤ 1` for
     `i ≤ 2^K - 2`).
   - Evaluate the active sum via `Finset.sum_range_id`.
   - Combine: `1/2^K + (2^K - 1)/2^K = 1`.
   - Estimated 60–80 LOC.

2. **`uniformPLApprox_at_knot K j` for general dyadic knot `j`** — the
   most leveraged lemma; subsumes `_at_zero` and `_at_one`. Same
   pattern but with parametric splitting.
   - Estimated 100–150 LOC.

3. **`plReluSum_linear_on_subinterval` — bring linearity in on each
   subinterval explicitly.** This bridges to PL interpolant uniqueness.
   - Estimated 60–100 LOC.

Recommendation: option 1 (`_at_one`). It's the most concrete and
finishes the deferred iter 2 goal. With the structural anchor in hand,
the arithmetic should land cleanly.

## Reference

- New lemma: `plReluSum_split_active`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2017`)
- Generalizes: `plReluSum_below_thresholds` (s368)
- Build verified clean.

## SVG

`JOURNAL/session-369.svg` — visualizes the active/inactive split for
`uniformPLApprox K` at a generic point `y` inside subinterval
`[j/2^K, (j+1)/2^K]`. Three thresholds shown — those at `i ≤ j-1`
"active" (relu fires positive); the rest "inactive" (relu = 0).
Right panel shows the proof structure (case-split + congr) and the
downstream applications (knot identities, linearity-on-subinterval).
