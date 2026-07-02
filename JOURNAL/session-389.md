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

## Difficulty calibration

Predicted ~30 LOC each (~60 total) for the two stepping-stone
lemmas; actual ~34 LOC each (~68 total). Slight overshoot owed
entirely to the `2^K = 2 * 2^(K-1)` bridge.

**Notable cascade and rescue:** Initial proof used
`rw [show K = (K - 1) + 1 from by omega, pow_succ]; ring` and
*failed* with the surprising error `2^(K-1) * 2 = 2^(1 + (K-1) -1) * 2`.
Diagnosis: the rewriter substituted K with `(K-1)+1` everywhere,
including INSIDE the `K - 1` subterm — turning `K - 1` into
`((K-1)+1) - 1`. Lean treats `K - 1` syntactically as `HSub.hSub
K 1` so K is a subterm. Workaround:
`conv_lhs => rw [show K = (K-1)+1 from (Nat.sub_add_cancel hK).symm]`
restricts the rewrite to LHS only, avoiding the K-1 clobber.

Pattern documented for downstream sessions: when rewriting a Nat
in an expression that also contains `K - 1` etc., use `conv` to
target the rewrite scope.

The `omega` failure on `j + 1 ≤ 2^K` (line 1167 in the original
edit) was fixed by adding `Nat.one_le_two_pow` as an explicit
hint: `2^K ≥ 1` is needed because omega treats `2^K` as opaque.

## What worked

- The half-piece lemmas `tooth_eq_left/right` (s346, already proved)
  did all the heavy lifting; the new lemmas just reduce
  "subinterval-in-half" via algebra.
- `nlinarith` closed the `(j+1) * 2 ≤ 2 * 2^(K-1) * 1` goal cleanly
  once the cast bridge `(2:ℝ)^K = 2 * 2^(K-1)` was in scope.

## What didn't (initially)

- The naive `rw [show K = (K-1)+1, pow_succ]` cascade described
  above. Worth two attempts to find the `conv_lhs` workaround.

## In plain language
The 'tooth' function is a symmetric A-frame roof: it climbs in a straight line to a peak over the midpoint, then descends in a straight line back down. This session sliced the floor under the roof into a row of equally spaced narrow planks and proved that any plank lying entirely on the left slope sits beneath the plain rising board (height 2y), while any plank lying entirely on the right slope sits beneath the plain falling board (height 2 - 2y) -- so above each narrow plank the roofline is one straight slat, never a bend. This nails down the roof one plank at a time as the setup for later stacking many such peaks into a fine sawtooth.
Analogy confidence: 89/100

## Open questions

1. The full toothIter induction for s ≤ K-1 needs an
   image-tracking invariant (which depth-(K-s) subinterval the
   image lands in). Lifting `tooth_on_left/right_dyadic_subinterval`
   to `toothIter_on_dyadic_subinterval (s : ℕ)` requires this
   invariant to make the inductive step go through. Open: how to
   formalize the image-subinterval index cleanly.

2. Could a `Fin (2^K)` parameterization make the induction cleaner?
   Each dyadic-knot subinterval is indexed by `j : Fin (2^K)`,
   and the image under tooth maps to `Fin (2^(K-1))` deterministically
   based on whether j < 2^(K-1) or j ≥ 2^(K-1). The image map is
   essentially `Fin.castSucc` or its mirror. Worth exploring.

3. The boundary cases `j = 2^(K-1) - 1` (last left-half subinterval)
   and `j = 2^(K-1)` (first right-half) meet at `y = 1/2`. At this
   point both formulas give the same value: `2 * 1/2 = 1` and
   `2 - 2 * 1/2 = 1`. ✓ The continuity of tooth at the half-point
   is consistent with both subinterval formulas.

## Literature

- D. Yarotsky, "Error bounds for approximations with deep ReLU
  networks." *Neural Networks* 94 (2017), 103–114.
  [DOI: 10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002)
  · [arXiv:1610.01145](https://arxiv.org/abs/1610.01145).

- The sawtooth function `tooth(y) = 2 max(0, y) − 4 max(0, y − 1/2)
  + 2 max(0, y − 1)` and its iterates appear in Yarotsky 2017 §3.
  The fact that `toothIter s` produces a `2^s + 1`-knot piecewise-
  linear sawtooth on `[0, 1]` is the classical structure behind
  the `yarotskyApprox` approximation construction.

- Schauder's hat-function basis (1927) for `C[0, 1]`: the basis
  is `{φ_{j,K} : K ≥ 0, 0 ≤ j ≤ 2^K}` where `φ_{j,K}` is the
  hat function centered at `j/2^K` with support
  `[(j-1)/2^K, (j+1)/2^K]`. The Yarotsky construction's
  `toothIter` iterates correspond to a specific weighted sum of
  hat functions at depth K.

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 784 → 786 (+2 genuine).

## Session audit (23 dimensions)

Build clean (8294 jobs) after fix. First build attempt failed with
the `K - 1` clobber error; diagnosed and resolved within ~10 min.
All Wave-1 checks PASS post-fix. SVG smoke-tested clean. No new
sorrys; no conditional-form additions; no silent axiom-discharge.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +68 lines (2 theorems + docstrings)
- `JOURNAL/session-389.md` — this file
- `JOURNAL/session-389.svg` — tooth function with K=3 partition,
  left-half segments green→cyan, right-half purple→amber, both
  half-piece formulas annotated
