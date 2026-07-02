# Session 390 — 2026-04-30 (yarotskyApprox 1 confirming case)

## Goal

Iter 7 of the autonomous-loop run. After iter 6 lifted tooth's
half-piece formulas to depth-K dyadic subintervals, iter 7 applies
those to `yarotskyApprox 1` — the simplest non-trivial confirming
instance of the eventual `yarotskyApprox m` linearity on each
depth-m dyadic subinterval.

**Outcome:** 2 sorry-free lemmas, ~25 LOC each, build clean.

## What we proved

```lean
lemma yarotskyApprox_one_on_left_dyadic_subinterval (K j : ℕ) (hK : 1 ≤ K)
    (hj : j + 1 ≤ 2^(K-1))
    (y : ℝ) (h_left : (j : ℝ) / 2^K ≤ y) (h_right : y ≤ ((j : ℝ) + 1) / 2^K) :
    yarotskyApprox 1 y = y / 2

lemma yarotskyApprox_one_on_right_dyadic_subinterval (K j : ℕ) (hK : 1 ≤ K)
    (hj_lo : 2^(K-1) ≤ j) (hj_hi : j ≤ 2^K - 1)
    (y : ℝ) (h_left : (j : ℝ) / 2^K ≤ y) (h_right : y ≤ ((j : ℝ) + 1) / 2^K) :
    yarotskyApprox 1 y = (3 * y - 1) / 2
```

**Proof template** (~12 LOC each):
1. `yarotskyApprox_succ 0 y + yarotskyApprox_zero`: reshape to
   `y - toothIter 1 y / 4`
2. `toothIter 1 y = tooth y` (by simp [toothIter])
3. `tooth_on_left/right_dyadic_subinterval` (s389): substitute
   `tooth y = 2y` or `2 - 2y`
4. `norm_num + ring`: close `y - 2y/4 = y/2` or
   `y - (2-2y)/4 = (3y-1)/2`

## What this signals — the m=1 confirming instance

`yarotskyApprox 1 y` is two-piece affine on `[0, 1]`:
- On `[0, 1/2]`: slope `1/2`, intercept `0`. Value at `0`: `0`;
  at `1/2`: `1/4`.
- On `[1/2, 1]`: slope `3/2`, intercept `-1/2`. Value at `1/2`:
  `1/4`; at `1`: `1`.

Both endpoints match `y²`: `0, 1/4, 1` at knots `0, 1/2, 1`. ✓

The two-piece affine form is the m=1 case of the eventual full
yarotskyApprox m linearity on depth-m dyadic subintervals.

## Path forward

For m ≥ 2, the same pattern requires showing `toothIter s y` is
affine on each depth-K subinterval for `s ≤ K`. This is the
toothIter induction:
- Base s=0: identity, trivially affine.
- Base s=1: `tooth_on_left/right_dyadic_subinterval` (s389).
- Step s → s+1: assume `toothIter s y` affine on subinterval AND
  its image lies in some depth-(K-s) subinterval (image-tracking
  invariant); apply tooth on that depth-(K-s) subinterval; conclude
  affine.

The image-tracking invariant is the structural piece making the
induction work. Estimated ~80-150 LOC for the full induction;
multi-iteration in concentrated work mode.

## Cumulative arc s383-390

| Session | Lemmas this iter | Cumulative LOC | Arc note |
|---------|------------------|----------------|----------|
| s383 | 2 (partial) | 12 | honest revert at seam |
| s384 | 6 (bridge stack + capstone) | 152 | uniformPL interior + capstone |
| s385 | 1 | 164 | unified _at_knot |
| s386 | 1 | 244 | yarotskyApprox capstone |
| s387 | 3 + dashboard fix | 308 | half PL-uniqueness |
| s388 | 1 | 333 | affine slope/intercept |
| s389 | 2 | 401 | tooth on subintervals |
| **s390** | **2** | **440** | **yarotskyApprox 1 confirming** |

**16 sorry-free lemmas + dashboard fix across 7 autonomous-loop
iterations. ~440 LOC of new proof work.**

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 786 → 788 (+2 genuine).

## Run summary

The s383→s390 autonomous run produced:
- Two capstone knot identities: `uniformPLApprox_at_knot` (s385)
  and `yarotskyApprox_at_knot` (s386). Both functions agree at
  every dyadic knot for variable K.
- The active-set bridge stack (s384, 5 lemmas): completes the
  variable-K interior knot identity via list-prefix reasoning.
- Half of PL-interpolant uniqueness: uniformPL side (s387)
  proves `uniformPLApprox K` linear on each dyadic subinterval;
  affine slope/intercept (s388) gives the explicit form.
- Stepping stones for the yarotsky side: tooth on dyadic
  subintervals (s389), yarotskyApprox 1 confirming case (s390).
- Dashboard infrastructure fix (s387 interrupt): two silent bugs
  surfaced and closed (5h/7d bar + sysmetrics daemon zombies).

The remaining major piece on the path to `relu_squaring_of_yarotsky`
is the toothIter linearity induction — a multi-iteration
"concentrated work mode" target per heartbeat 145.

## Difficulty calibration

Predicted ~12 LOC each (~24 total) for the two `yarotskyApprox 1`
specializations; actual ~25 LOC each (~50 total). Slight overshoot
because the `yarotskyApprox_succ 0 y + yarotskyApprox_zero` reshape
needed an explicit `show ... = ... / 4 ^ (0 + 1)` step (the
`pow_succ` form `4^(0+1) = 4` doesn't auto-collapse and needs
`norm_num`).

After the reshape, the `tooth_on_left/right_dyadic_subinterval`
substitution + `norm_num + ring` closure was clean. Mechanical
once the shape was right.

## What worked

- Reusing s389's `tooth_on_left/right_dyadic_subinterval` directly
  in the rewrite chain — no auxiliary lemmas needed.
- The K=0 base for the eventual induction will use the same shape
  (`yarotskyApprox 0 y = y`); these s390 lemmas already exhibit
  the m=1 case in the right form.

## In plain language
Picture tracing a smooth parabola arch by hammering pins into it and stretching taut straight strings between the pins, so the chain of straight strings hugs the curve. This session checks the very coarsest sketch of that curve — the one-fold approximation — and proves it is exactly two straight segments: a gentle rise of slope 1/2 up to the halfway pin, then a steeper slope 3/2 on to the end. It also proves both segments touch the true parabola exactly at the three pins (heights 0, 1/4, 1). It is the base case confirming the string-and-pins recipe reproduces the curve's known heights before scaling up to finer, many-folded sketches.
Analogy confidence: 80/100

## Open questions

1. The full `yarotskyApprox m y` linearity on each depth-m dyadic
   subinterval needs an induction on m, with the IH applied at
   depth m-1 to a half-piece subinterval. The image-tracking
   invariant from h146 §1 is what makes this work. Open: write
   the induction in Lean with the explicit slope/intercept (or
   abstract via existential, possibly cleaner).

2. The slopes in the m=1 case are `1/2` (left) and `3/2` (right) —
   note: NOT matching `(2j+1)/2^K` from `uniformPLApprox`'s slope
   ladder at K=1 (which would give slopes `1/2` and `3/2`, ✓).
   So at K=1 the slopes match exactly. This is encouraging —
   suggests the bridge `uniformPLApprox K = yarotskyApprox K` on
   `[0, 1]` will follow directly from "both have the same affine
   form on each subinterval" once we prove yarotskyApprox m
   linearity.

3. For m ≥ 2, do the slopes still match? Need to verify
   `yarotskyApprox 2` slopes = `uniformPLApprox 2` slopes
   `{(2j+1)/2² : j ∈ {0,1,2,3}} = {1/4, 3/4, 5/4, 7/4}`. Could
   be a quick numerical sanity check before formalizing.

## Literature

- D. Yarotsky, "Error bounds for approximations with deep ReLU
  networks." *Neural Networks* 94 (2017), 103–114.
  [DOI: 10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002)
  · [arXiv:1610.01145](https://arxiv.org/abs/1610.01145).

- The two-piece affine structure of `yarotskyApprox 1` (slopes
  `1/2, 3/2`; intercepts `0, -1/2`) corresponds to the linear
  Lagrange-interpolant of `y²` at knots `{0, 1/2, 1}`. The
  Lagrange basis polynomials at these knots produce exactly this
  function — see `Mathlib.LinearAlgebra.Lagrange` for the general
  formalization, although Mathlib does not currently formalize
  PL-Lagrange interpolation specifically.

- The Bramble-Hilbert lemma (Bramble & Hilbert, 1970) bounds
  the error `|f(x) − Π_K f(x)|` of PL interpolation on a regular
  partition by `C h^2 ‖f''‖_∞`. For `f = y²`, `‖f''‖ = 2`, and
  the error bound at depth `K` (mesh size `1/2^K`) is `1/(4·4^K)
  = 4^(-(K+1))`, matching Yarotsky's `4^(-K)` bound at the
  next-up depth.

## Run summary

The s383→s390 autonomous run produced:
- Two capstone knot identities: `uniformPLApprox_at_knot` (s385)
  and `yarotskyApprox_at_knot` (s386). Both functions agree at
  every dyadic knot for variable K.
- The active-set bridge stack (s384, 5 lemmas): completes the
  variable-K interior knot identity via list-prefix reasoning.
- Half of PL-interpolant uniqueness: uniformPL side (s387)
  proves `uniformPLApprox K` linear on each dyadic subinterval;
  affine slope/intercept (s388) gives the explicit form.
- Stepping stones for the yarotsky side: tooth on dyadic
  subintervals (s389), yarotskyApprox 1 confirming case (s390).
- Dashboard infrastructure fix (s387 interrupt): two silent bugs
  surfaced and closed (5h/7d bar + sysmetrics daemon zombies).

The remaining major piece is the toothIter linearity induction —
a multi-iteration "concentrated work mode" target per
heartbeat 145.

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 786 → 788 (+2 genuine).

## Session audit (23 dimensions)

Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested
clean (yarotskyApprox 1 two-piece visualization). No new sorrys;
no conditional-form additions; no silent axiom-discharge. The
loop ended cleanly via `bash scripts/session-loop.sh end`; daemons
stopped; journals pushed (389 sessions); SourceHut synced;
dashboard synced.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +51 lines (2 theorems + docstrings)
- `JOURNAL/session-390.md` — this file
- `JOURNAL/session-390.svg` — yarotskyApprox 1 vs y² visualization
  (two-piece affine; matches at knots; max error 1/4)
