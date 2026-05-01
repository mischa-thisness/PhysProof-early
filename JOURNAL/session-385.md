# Session 385 — 2026-04-30 (consolidation: every dyadic knot pinned)

## Goal

Iter 2 of the autonomous-loop run that opened in session 384. Iter 1
(s384) closed the variable-K interior dyadic knot identity
`uniformPLApprox_at_knot_le_pred` via the active-set bridge stack.
Iter 2 consolidates: combine `_at_knot_le_pred` (j ≤ 2^K - 1) with
`_at_one` (j = 2^K) under one unified ergonomic statement covering
the full range `j ∈ {0, …, 2^K}`.

**Outcome:** 1 sorry-free lemma, ~12 LOC of proof, build clean.

## What we proved

```lean
theorem uniformPLApprox_at_knot (K j : ℕ) (hj : j ≤ 2 ^ K) :
    Yarotsky.uniformPLApprox K ((j : ℝ) / 2^K) = ((j : ℝ) / 2^K)^2 := by
  rcases lt_or_eq_of_le hj with hj_lt | hj_eq
  · exact uniformPLApprox_at_knot_le_pred K j (by omega)
  · subst hj_eq
    have hpow_pos : (0 : ℝ) < (2 : ℝ) ^ K := by positivity
    have hpow_ne : (2 : ℝ) ^ K ≠ 0 := ne_of_gt hpow_pos
    have hcast : ((2 ^ K : ℕ) : ℝ) = (2 : ℝ) ^ K := by push_cast; rfl
    rw [hcast, div_self hpow_ne, Yarotsky.uniformPLApprox]
    have h_at_one : Yarotsky.uniformPLApprox K 1 = 1 := uniformPLApprox_at_one K
    rw [Yarotsky.uniformPLApprox] at h_at_one
    rw [h_at_one]
    norm_num
```

The case-split is internal:
- `j < 2^K` → reduces to `_at_knot_le_pred K j (j ≤ 2^K - 1)` via `omega`
- `j = 2^K` → cast `((2^K : ℕ) : ℝ) / 2^K = 1`, then apply `_at_one`

After this lemma, every dyadic knot `j/2^K` of the variable-`K`
Yarotsky PL interpolant is pinned in **one callable place**.

## What this consolidates

The unified lemma subsumes:
- `uniformPLApprox_at_zero` (s366, K=0 case; j=0 instance)
- `uniformPLApprox_at_first_knot` (s379, j=1 instance)
- `uniformPLApprox_at_last_inner_knot` (s380, j=2^K-1 instance)
- `uniformPLApprox_at_one` (s377, j=2^K instance, used internally)
- `uniformPLApprox_at_knot_le_pred` (s384, j ≤ 2^K-1 family, used internally)
- All four K=3-specific knot lemmas (s381)

The earlier specialized lemmas remain as named instances for ergonomic
use-site reasoning; the unified form is the canonical referent for any
future proof needing variable-K knot agreement.

## What this signals — iter shape

Iter 1 was a breakthrough (6 lemmas, ~140 LOC, the bridge stack +
the closure). Iter 2 was consolidation (1 lemma, ~12 LOC, a clean
case-split capstone).

This is a healthy iteration shape: the major structural work happens
in concentrated bursts, followed by ergonomic consolidation that
makes the result easy to use. Iter 2's job wasn't to prove something
new — it was to make the s384 iter 1 result accessible from one
point. That's good loop discipline.

## What should happen next

The next major bridge piece is `yarotskyApprox_at_knot K j (hj : j ≤ 2^K)`
— the variable-K dyadic-knot agreement for the **recursion-defined**
`yarotskyApprox` (currently only proved for j=0, j=1, j=2^(m-1), and
j=1/m via specialized lemmas).

The proof structure is induction on K with case-split on `j ≤ 2^K`
vs `j > 2^K`:

- Base K=0: j ∈ {0, 1}, handled by existing `_at_zero`/`_at_one`
- Step K → K+1: use `yarotskyApprox_succ_recursion`:
  `yarotskyApprox (K+1) x = x - tooth(x)/2 + yarotskyApprox K (tooth x)/4`
  - Case j ≤ 2^K: `tooth(j/2^(K+1)) = j/2^K`. Apply IH at depth K.
  - Case j > 2^K (j ≤ 2^(K+1)): `tooth(j/2^(K+1)) = (2^(K+1)-j)/2^K`.
    Apply IH at depth K with j' = 2^(K+1) - j.

The algebra in both cases collapses to `j²/4^(K+1)` cleanly. Estimated
~80-150 LOC. This is iter 3's natural target.

With both `uniformPLApprox_at_knot` and `yarotskyApprox_at_knot`, the
bridge `uniformPLApprox K = yarotskyApprox K` on `[0, 1]` becomes the
density-of-dyadic-knots argument: both functions are continuous on
`[0, 1]`, agree at every dyadic knot, dyadic knots are dense in
`[0, 1]`, hence equal on `[0, 1]` by extension by continuity.

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 778 → 779 (+1 genuine).

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +33 lines (theorem + docstring)
- `JOURNAL/session-385.md` — this file
- `JOURNAL/session-385.svg` — three-band consolidation visualization
