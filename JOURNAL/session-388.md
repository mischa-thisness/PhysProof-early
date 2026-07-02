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

## Difficulty calibration

Predicted ~25 LOC for the affine-form corollary; actual ~25 LOC. ✓
The proof is mostly mechanical reuse of iter 4's
`_eq_active_sum_on_subinterval` + `_take_at_y_sum_finset` (s384)
+ `aux_sum_y_minus_succ_div` (s380). The only manual step is
the `4^K = 2^K * 2^K` cast bridge for `field_simp` to handle
the cross-power simplification.

## What worked

- Composing existing lemmas in sequence (`rw` chain through 4
  pre-proved bridges, then `field_simp + ring`) is the cleanest
  pattern for downstream-friendly explicit forms.
- The slope-additivity check (`(2j+1)/2^K` increases by `2/2^K`
  per subinterval, matching the ReLU contribution at each
  threshold) is a sanity confirmation that the lemma's content
  is structurally correct, not just typecheckable.

## In plain language
Picture tracing a smoothly curved ramp (the parabola y²) with a row of straight boards laid end to end, one board per notch of a ruler marked at even halvings of the interval. This session pins down the exact tilt and starting height of each board — tilt (2j+1)/2^K, height offset −j(j+1)/4^K — and confirms that every board angles up by the same fixed extra amount (2/2^K) compared to the one before it. That constant upward kick is exactly what one more toggle switch (a ReLU) adds the moment the input crosses its threshold, so the boards fan open like a folding carpenter's ruler where each hinge bends by an identical notch.
Analogy confidence: 86/100

## Open questions

1. Is the affine form the right choice for downstream consumers,
   or should the lemma stay at the take-prefix-sum level
   (`_eq_active_sum_on_subinterval`)? The affine form is more
   ergonomic for slope/intercept arguments; the active-sum form
   is more reusable for sum-manipulation. Probably both are needed.

2. The intercept formula `−j(j+1)/4^K` echoes the sum
   `∑_{i=0}^{j-1} (i+1) = j(j+1)/2` divided by `2^K` — the
   discrete-sum-of-thresholds. Is there a slicker way to derive
   this, e.g., via `Finset.sum_range_id` directly without the
   `aux_sum_y_minus_succ_div` detour?

## Literature

- D. Yarotsky, "Error bounds for approximations with deep ReLU
  networks." *Neural Networks* 94 (2017), 103–114.
  [DOI: 10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002)
  · [arXiv:1610.01145](https://arxiv.org/abs/1610.01145).

- The slope-ladder structure `(2j+1)/2^K` matches the standard
  derivative of the *unique* PL interpolant of `y²` at dyadic knots
  — the slope on `[j/2^K, (j+1)/2^K]` is `(((j+1)/2^K)² − (j/2^K)²)
  / (1/2^K) = (2j+1)/2^K`. This algebraic match is the reason
  the affine form's slope coincides with what you'd compute from
  the secant formula directly.

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 783 → 784 (+1 genuine).

## Session audit (23 dimensions)

Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested
clean (slope-ladder visualization, 8 segments at K=3, no overlaps).
No new sorrys; no conditional-form additions; no silent
axiom-discharge.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +43 lines (theorem + docstring)
- `JOURNAL/session-388.md` — this file
- `JOURNAL/session-388.svg` — slope-ladder visualization (8 segments
  at K=3, each labeled with its (2j+1)/2^K slope)
