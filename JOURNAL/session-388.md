# Session 388 — 2026-04-30 (explicit affine form: slope ladder)

## Goal

Iter 5 of the autonomous-loop run. After iter 4 landed
`uniformPLApprox_eq_active_sum_on_subinterval` (uniformPL linearity
on each dyadic subinterval), iter 5 surfaces the explicit slope
and intercept as a clean corollary.

**Outcome:** 1 sorry-free lemma, ~25 LOC, build clean.

## What we proved

```lean
lemma uniformPLApprox_affine_on_subinterval
    (K j : ℕ) (hj : j ≤ 2^K - 1) (y : ℝ)
    (h_left : (j : ℝ) / 2^K ≤ y)
    (h_right : y ≤ ((j : ℝ) + 1) / 2^K) :
    Yarotsky.uniformPLApprox K y
    = ((2 * (j : ℝ) + 1) / 2^K) * y - (j : ℝ) * ((j : ℝ) + 1) / 4^K
```

Slope: `(2j + 1) / 2^K`. Intercept: `-j(j+1) / 4^K`. The slope
jumps by `2/2^K` between adjacent subintervals — exactly the
ReLU contribution at each breakpoint of the plReluSum encoding.

**Sanity at left endpoint** `y = j/2^K`:
`((2j+1)/2^K)·(j/2^K) - j(j+1)/4^K = (2j² + j)/4^K - (j² + j)/4^K
  = j²/4^K = (j/2^K)²` — matches `uniformPLApprox_at_knot K j`.

**Proof template** (~25 LOC):
1. `_eq_active_sum_on_subinterval` (s387): expose the
   active-sum form
2. `_take_at_y_sum_finset` (s384): bridge to Finset.sum
3. `min_eq_left hj`: collapse `min j (2^K - 1)` to `j`
4. `← Finset.mul_sum`: factor out `2/2^K`
5. `aux_sum_y_minus_succ_div` (s380): arithmetic-series identity
6. `4^K = 2^K * 2^K` cast bridge
7. `field_simp` + `ring`

## What this signals — slope-additivity confirmed structurally

The slope law `(2j + 1) / 2^K` for the j-th subinterval is the
formal statement of "each ReLU activation adds `2/2^K` to the
slope as `y` crosses each threshold." Subinterval 0 has slope
`1/2^K` (just the `slope0` term, no ReLUs active). Subinterval 1
has slope `3/2^K = 1/2^K + 2/2^K` (one ReLU activated). Subinterval
`j` has slope `(2j+1)/2^K = 1/2^K + j · (2/2^K)`. Each successive
subinterval's slope tells us exactly how many ReLU breakpoints
have been crossed.

This explicit slope/intercept form is downstream-friendly:
- For PL-uniqueness, the slope/intercept on each subinterval is
  what one must match between two candidate PL functions.
- For computing the bound `|uniformPLApprox K y - y²|` on each
  subinterval, the explicit form lets us write the difference
  exactly and bound it via AM-GM.

## Path forward

The remaining piece for the bridge `uniformPLApprox K = yarotskyApprox K`
on `[0, 1]` is showing **`yarotskyApprox K`** is also linear on
each dyadic subinterval. This requires showing each
`toothIter s y / 4^(s+1)` is linear on `[j/2^K, (j+1)/2^K]` for
`s ≤ K-1` — the classical Yarotsky construction's PL property.

The `toothIter` linearity is non-trivial because each iteration
maps a depth-K subinterval to a depth-(K-s) subinterval, and the
proof needs to track which half-piece (`tooth_eq_left` or
`tooth_eq_right`) applies at each iteration. This is the heaviest
remaining piece; estimated ~100-150 LOC, multi-iteration.

## Cumulative arc s383-388

| Session | Lemma(s) | Note |
|---------|----------|------|
| s383 | take_eq + drop_eq | partial; honest revert |
| **s384** | bridge stack (5) + _at_knot_le_pred | uniformPL interior knot |
| **s385** | unified _at_knot | uniformPL capstone |
| **s386** | yarotskyApprox_at_knot | recursion side capstone |
| **s387** | partial bridge + drop_ge + uniformPL linearity | half PL-uniqueness + dashboard fix |
| **s388** | uniformPL affine slope/intercept | explicit form |

**Cumulative s384-388: 12 sorry-free lemmas + dashboard fix
(2 silent infrastructure bugs surfaced and closed via Mischa
dispatch). ~321 LOC of new proof.**

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 783 → 784 (+1 genuine).

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +43 lines (theorem + docstring)
- `JOURNAL/session-388.md` — this file
- `JOURNAL/session-388.svg` — slope-ladder visualization (8 segments
  at K=3, each labeled with its (2j+1)/2^K slope)
