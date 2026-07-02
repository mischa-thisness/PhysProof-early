# Session 386 — 2026-04-30 (recursion-side knot agreement: yarotskyApprox_at_knot)

## Goal

Iter 3 of the autonomous-loop run that opened in session 384. After:
- iter 1 (s384): bridge stack + variable-K interior knot identity
  `uniformPLApprox_at_knot_le_pred`
- iter 2 (s385): unified `uniformPLApprox_at_knot` capstone

iter 3 takes up the dual: variable-K knot agreement for the
recursion-defined `yarotskyApprox`. This is the second capstone of
the run.

**Outcome:** 1 sorry-free theorem, ~80 LOC, build clean. With both
knot identities now in hand, `uniformPLApprox = yarotskyApprox` on
`[0, 1]` is the next bridge piece.

## What we proved

```lean
theorem yarotskyApprox_at_knot :
    ∀ (m j : ℕ), j ≤ 2 ^ m →
      yarotskyApprox m ((j : ℝ) / 2 ^ m) = ((j : ℝ) / 2 ^ m) ^ 2
```

Inside the `Yarotsky` namespace (matching the convention of related
`yarotskyApprox_at_*` lemmas at lines 1506-1583).

**Proof structure.** Induction on `m`:

- **Base m = 0**: `j ≤ 2^0 = 1`, so `j ∈ {0, 1}`. Both cases close
  via `simp` (using existing `_at_zero` and `_at_one`).

- **Step m → m+1**: Apply `yarotskyApprox_succ_recursion`:
  `yarotskyApprox (m+1) x = x − tooth(x)/2 + yarotskyApprox m (tooth x) / 4`.

  Then `by_cases h_le : j ≤ 2^m`:
  - **Case A (j ≤ 2^m)**: `j/2^(m+1) ≤ 1/2`, so `tooth_eq_left`
    gives `tooth(j/2^(m+1)) = 2 · j/2^(m+1) = j/2^m`. Apply IH at
    depth `m` with the same `j`. Algebra collapses
    `j/2^(m+1) - (j/2^m)/2 + (j/2^m)²/4 = j²/4^(m+1)` via
    `field_simp` + `ring`.
  - **Case B (j > 2^m)**: `j/2^(m+1) ≥ 1/2`, so `tooth_eq_right`
    gives `tooth(j/2^(m+1)) = 2 - 2·(j/2^(m+1)) = (2^(m+1) - j)/2^m`.
    Apply IH at depth `m` with `j' = 2^(m+1) - j ≤ 2^m`. Algebra
    collapses
    `j/2^(m+1) − ((2^(m+1)−j)/2^m)/2 + ((2^(m+1)−j)/2^m)²/4 = j²/4^(m+1)`
    via `field_simp` + `ring`.

Both case-A and case-B algebraic collapses needed only `field_simp;
ring` after the IH application — no cascade, no manual cast bridges
beyond the standard `Nat.cast_sub` for `j' = 2^(m+1) - j`.

## What this signals — both capstones in three iterations

| Iter | Session | Lemma(s) | LOC | Note |
|------|---------|----------|-----|------|
| 1 | 384 | bridge stack (5) + `_at_knot_le_pred` | ~140 | uniformPL side, interior |
| 2 | 385 | unified `uniformPLApprox_at_knot` | ~12 | uniformPL capstone |
| 3 | 386 | `yarotskyApprox_at_knot` | ~80 | recursion side, full range |

**8 sorry-free lemmas, ~232 LOC, no reverts.**

The bridge-then-close pattern (heartbeat 144) repeated for the
recursion side: the pattern was already established by iter 1's
active-set bridge stack, and iter 3 used the same template with
the existing `tooth_eq_left/right` + `yarotskyApprox_succ_recursion`
as its bridge.

The recursion-side proof was structurally simpler than the
plReluSum-side proof because the bridge already existed in the file
(s346 era). The induction template + the case-split + `field_simp;
ring` was sufficient — no new structural lemmas needed.

## Path to relu_squaring_of_yarotsky

Status update with both capstones in hand:

- ✅ Variable-K knot agreement (uniformPL side): `uniformPLApprox_at_knot` (s385)
- ✅ Variable-K knot agreement (yarotsky side): `yarotskyApprox_at_knot` (s386)
- 🔄 `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`: needs PL
  uniqueness OR a clever direct argument
- ⏳ PL-to-2-layer ReLU MLP encoding for `M² · uniformPLApprox K (|x|/M)`
- ⏳ `relu_squaring_of_yarotsky` headline composition

The bridge at step 3 is the gating piece. With both functions PL on
the same dyadic knot lattice, agreeing at every knot, the natural
argument is:

> Two continuous PL functions on `[0, 1]` with knots at the same set,
> agreeing at every knot, are equal on `[0, 1]`.

This requires either:
- Formalizing PL function uniqueness (~100-300 LOC)
- An induction on K with the recursion formulas (could be cleaner)
- A direct algebraic equality (probably hard — definitions differ)

Heartbeat 144's frame: the bridge IS the concentrated work,
externalized into reusable lemmas. The next iteration's task is to
either prove PL uniqueness as a standalone lemma, or find a direct
inductive proof of the equality.

## Difficulty calibration

Predicted ~80-150 LOC for the recursion-side induction; actual ~80
LOC. On target — the cleanness owes entirely to:
- `yarotskyApprox_succ_recursion` (s346) was already proved.
- `tooth_eq_left/right` (s346) gave the half-piece simplifications.
- The case-split `j ≤ 2^m` vs `j > 2^m` mapped naturally onto
  `tooth(j/2^(m+1)) = j/2^m` vs `tooth(j/2^(m+1)) = (2^(m+1)-j)/2^m`.

Two near-cascade points that resolved cleanly:
- `rcases le_or_lt` failed (unknown identifier in current Mathlib);
  fixed by `by_cases h_le : j ≤ 2^m` + `push_neg at h_le` for the
  negative branch.
- `Nat.cast_sub hj` for the case-B cast bridge required `hj :
  j ≤ 2^(m+1)`; this is exactly the hypothesis of the theorem.

## What worked

- Stating the IH as `∀ j, j ≤ 2^m → ...` (not just for fixed j)
  is essential: the step applies IH at depth m with EITHER j (case A)
  or `j' = 2^(m+1) - j` (case B). Single-j IH would not suffice.
- `interval_cases j` for the K=0 base case neatly enumerates
  j ∈ {0, 1} via the `j ≤ 2^0 = 1` bound.

## In plain language
Picture sketching the smooth parabola y = x-squared using only straight segments strung between pegs spaced along a ruler. This session proves that if you place the pegs at evenly-spaced marks and keep doubling their number round after round by a fixed halving rule, every single peg lands exactly on the true parabola: the jagged straight-segment sketch kisses the smooth curve with zero error at each mark, even though between marks it just chords straight across the gap. The proof verifies this peg by peg, doubling the number of marks each round.
Analogy confidence: 80/100

## Open questions

1. Is `yarotskyApprox_at_knot` worth marking `@[simp]`? The j=0,
   j=1, j=2^m, j=2^(m-1) instances are already simp-tagged via
   specialized lemmas. Adding the general form would let simp
   unfold ANY dyadic-knot evaluation automatically. Risk: simp
   loops if used in the wrong direction. Leave un-simp for now.

2. The `j' = 2^(m+1) - j` substitution in case B uses Nat
   subtraction. The `Nat.cast_sub` cast bridge requires
   `j ≤ 2^(m+1)` (which we have). If the statement were over ℤ
   instead, no cast bridge needed — but ℕ is more natural for
   indexing dyadic knots.

3. Connection to "It from Bit": this lemma says the recursion-defined
   yarotskyApprox encodes y² *exactly* at every computable rational
   of the form `j/2^m`. The error bound `4^(-m)` comes from the
   classical Bramble-Hilbert lemma — but here we have *exact*
   agreement at the knots, no approximation. The sub-question:
   does *exact agreement on a dense subset* + continuity force
   exact agreement everywhere on `[0, 1]`? No — that's the bridge
   lemma (PL uniqueness) we still need.

## Literature

- D. Yarotsky, "Error bounds for approximations with deep ReLU
  networks." *Neural Networks* 94 (2017), 103–114.
  [DOI: 10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002)
  · [arXiv:1610.01145](https://arxiv.org/abs/1610.01145).
  Proposition 2 establishes `|f_m(x) − x²| ≤ 4^(-m)` on `[0, 1]`;
  the *exact* knot-value identity proved here is the corresponding
  classical fact behind the construction.

- The classical sawtooth iteration construction: appears in
  Yarotsky 2017 §3 as the "sawtooth function with `2^m + 1` knots,"
  also called Schauder's hat-function basis in the
  approximation-theory literature.

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 779 → 780 (+1 genuine).

## Session audit (23 dimensions)

Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested
clean after one band-gutter fix on caption layout. No new sorrys;
no conditional-form additions; no silent axiom-discharge. The
recursion-side capstone is now in place alongside the s385 plReluSum
side capstone — both target the same right-hand side `(j/2^m)²`
from structurally distinct definitions.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +92 lines (theorem + docstring)
- `JOURNAL/session-386.md` — this file
- `JOURNAL/session-386.svg` — two-paths-meet-at-the-knot-lattice motif
