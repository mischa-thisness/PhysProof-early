# Session 389 — 2026-04-30 (tooth on dyadic subintervals)

## Goal

Iter 6 of the autonomous-loop run. After iter 5's explicit affine
form for `uniformPLApprox K`, iter 6 begins the parallel work for
`yarotskyApprox K` linearity by lifting the half-piece tooth
formulas from `[0, 1/2] / [1/2, 1]` to depth-K dyadic subintervals.

**Outcome:** 2 sorry-free lemmas, ~70 LOC, build clean.

## What we proved

### Tooth on left-half dyadic subintervals

```lean
lemma tooth_on_left_dyadic_subinterval (K j : ℕ) (hK : 1 ≤ K)
    (hj : j + 1 ≤ 2^(K-1))
    (y : ℝ) (h_left : (j : ℝ) / 2^K ≤ y) (h_right : y ≤ ((j : ℝ) + 1) / 2^K) :
    tooth y = 2 * y
```

When the dyadic subinterval `[j/2^K, (j+1)/2^K]` lies entirely in
`[0, 1/2]` (which holds when `j+1 ≤ 2^(K-1)`), tooth simplifies to
the left-half formula `2y`.

### Tooth on right-half dyadic subintervals

```lean
lemma tooth_on_right_dyadic_subinterval (K j : ℕ) (hK : 1 ≤ K)
    (hj_lo : 2^(K-1) ≤ j) (hj_hi : j ≤ 2^K - 1)
    (y : ℝ) (h_left : (j : ℝ) / 2^K ≤ y) (h_right : y ≤ ((j : ℝ) + 1) / 2^K) :
    tooth y = 2 - 2 * y
```

Companion: when the subinterval lies entirely in `[1/2, 1]`,
tooth simplifies to the right-half formula `2 - 2y`.

**Proof template** (~30 LOC each): derive `y ∈ [0, 1/2]` (or `[1/2, 1]`)
from the hypothesis, then apply `tooth_eq_left` (or `_eq_right`).
The `2^K = 2 * 2^(K-1)` bridge needed `conv_lhs +
Nat.sub_add_cancel.symm + pow_succ + ring` — naive `rw` clobbers
the `K-1` subterm because the rewriter substitutes K everywhere
(including inside `K - 1`).

## What this signals — toothIter induction is set up

Together: **tooth is linear on every depth-K dyadic subinterval
(K ≥ 1)**.

This is the `s = 1` case of the eventual `toothIter s` linearity
induction. For `s > 1`:

`toothIter (s+1) y = tooth (toothIter s y)`

If `toothIter s y` is affine on `[j/2^K, (j+1)/2^K]` and its image
lies entirely in one half-piece `[0, 1/2]` or `[1/2, 1]`, then
applying tooth gives an affine function of `toothIter s y`, which
is affine in `y` (composition of affine maps). The induction:
- Base s = 0: `toothIter 0 y = y`, linear trivially.
- Step s → s+1: assume `toothIter s y` affine on subinterval; show
  the image lies in one half (uses the subinterval-tracking
  invariant from the iteration); apply `tooth_eq_left/right`;
  conclude affine.

The image-tracking invariant is the missing piece. Each iteration
of tooth halves the depth: starting at depth K, after s iterations
the image is a depth-(K-s) subinterval. For s ≤ K-1, depth-(K-s) ≥ 1,
so the image is contained in one of the two half-pieces. This is
the structural fact making the induction work.

Estimated ~80-150 LOC for the full toothIter linearity. Multi-iteration.

## Cumulative arc s383-389

| Session | Lemma(s) | Note |
|---------|----------|------|
| s383 | take/drop_eq | partial; honest revert |
| s384 | bridge stack (5) + _at_knot_le_pred | uniformPL interior knot |
| s385 | unified _at_knot | uniformPL capstone |
| s386 | yarotskyApprox_at_knot | recursion side capstone |
| s387 | partial bridge + drop_ge + uniformPL linearity + dashboard fix | half PL-uniqueness |
| s388 | uniformPL affine slope/intercept | explicit form |
| **s389** | tooth on left/right dyadic subintervals | toothIter induction setup |

**Cumulative s384-389: 14 sorry-free lemmas + dashboard fix.
~389 LOC of new proof.**

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 784 → 786 (+2 genuine).

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +68 lines (2 theorems + docstrings)
- `JOURNAL/session-389.md` — this file
- `JOURNAL/session-389.svg` — tooth function with K=3 partition,
  left-half segments green→cyan, right-half purple→amber, both
  half-piece formulas annotated
