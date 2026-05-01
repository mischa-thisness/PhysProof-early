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

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +51 lines (2 theorems + docstrings)
- `JOURNAL/session-390.md` — this file
- `JOURNAL/session-390.svg` — yarotskyApprox 1 vs y² visualization
  (two-piece affine; matches at knots; max error 1/4)
