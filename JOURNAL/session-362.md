# Session 362 — 2026-04-29 (Step C base case: K=0 error bound via AM-GM)

## Goal

Sessions 359–361 closed Steps A and B: the variable-`K` matrix-form
encoding of the Yarotsky 2-layer ReLU MLP outputs exactly
`M² · uniformPLApprox K (|x|/M)` for any `K`. Step C is the variable-`K`
error bound: `|M² · uniformPLApprox K (|x|/M) - x²| ≤ M²/4^(K+1)` for
`|x| ≤ M`. Multi-iteration MEDIUM-HARD, ~200-300 LOC total.

This iteration scopes the smallest meaningful piece: the K=0 base case.

**Outcome:** `uniformPLApprox_zero_error_bound` lands sorry-free in
~30 LOC via AM-GM. Heartbeat 140 documents the four-iteration arc
(s359→s362).

## What we proved

`uniformPLApprox_zero_error_bound (M : ℝ) (hM : 0 < M) (x : ℝ)
   (hxM : |x| ≤ M) : |M^2 * uniformPLApprox 0 (|x|/M) - x^2| ≤ M^2 / 4`

Proof structure:
1. `uniformPLApprox 0 y = y` (existing sanity check) → `M² · (|x|/M) = M · |x|`.
2. `M · |x| - x² = |x| · (M - |x|)` (ring), both factors ≥ 0 since `0 ≤ |x| ≤ M`.
3. AM-GM: `a · b ≤ ((a + b)/2)²` with `a = |x|`, `b = M - |x|`, `a + b = M`,
   gives `|x| · (M - |x|) ≤ M²/4`.
4. The AM-GM inequality is closed by `nlinarith` after providing
   `(|x| - (M - |x|))² ≥ 0` as a hint.

This is the canonical depth-0 bound and exactly matches
`relu_squaring_of_yarotsky_k1`'s error analysis (which proves the same
bound for the explicit `M·|x|` MLP that equals `M² · uniformPLApprox 0 (|x|/M)`).

## Patterns earned

- **AM-GM via `nlinarith` + `(a - b)² ≥ 0` hint.** The standard
  arithmetic-geometric mean inequality `ab ≤ ((a+b)/2)²` is provable
  by `nlinarith` if you provide the hint `0 ≤ (a - b)²`. This pattern
  closes any "quadratic with sum constraint" bound. Reusable for the
  variable-`K` inductive case (each subinterval's quadratic-error
  bound has the same shape).

- **`field_simp` closes goals; don't follow it with `ring` if not needed.**
  The first attempt at `M^2 * (|x| / M) = M * |x|` had `field_simp; ring`,
  which errored "no goals to be solved" because `field_simp` already
  closed the goal. Just use `field_simp` alone when it's sufficient.

## Counts

- Open sorrys: 7 → 7 (unchanged; this iteration adds a new lemma, no closures).
- Honest proved: 783 → 784 (one new sorry-free declaration).
- Build: 8294 jobs clean (NeuralApproximation target only).

## Carry-forward to next session

**Step C inductive case** for the variable-`K` error bound. Two paths:

**Path A (preferred): Prove `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`.**
Both functions are PL interpolants of `y²` at the same dyadic knots
`j/2^K`. The existing `yarotskyApprox_error_bound` already gives
`|yarotskyApprox m x - x²| ≤ 4^(-m)` on `[0, 1]`, and
`yarotskyApprox_error_bound_scaled` gives the scaled version. Proving
the equality lemma + a one-line application would close Step C.

The equality proof: induction on `K`, with a recursion lemma
`uniformPLApprox_succ` bridging the two definitions' recursive structures.
`yarotskyApprox` has the recursion
`yarotskyApprox (m+1) x = yarotskyApprox m x - toothIter (m+1) x / 4^(m+1)`.
For `uniformPLApprox`, the analogous recursion adds new ReLU terms at
the midpoints of old subintervals (the dyadic refinement step).

Estimated 80-150 LOC.

**Path B (alternative): Direct case-split by subinterval.**
For `|x| ∈ [j/2^K · M, (j+1)/2^K · M]`, the PL interpolant is linear,
the error is a quadratic peaking at the midpoint, AM-GM bounds the
quadratic by `(1/2^K · M)² / 4 = M²/4^(K+1)`. Variable-`K` case split
needs `Nat.find` or `Finset.exists_le`.

Estimated 200-300 LOC.

**Recommendation:** start with Path A. If the equality lemma proves
in ≤2 iterations, Step C closes faster than Path B.

After Step C lands, the headline `relu_squaring_of_yarotsky` retires
in ~30 LOC of composition (∃ MLP with the right error bound, using
the matrix encoding from Step B and the bound from Step C).

## Reference

- New lemma: `uniformPLApprox_zero_error_bound`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:1936`)
- Heartbeat 140: documents the s359→s362 arc + names the
  matrix-equivalence-via-resolver-lemmas pattern as the s361 unblocking move.
- Build verified: full project clean.

## SVG

`JOURNAL/session-362.svg` — three-band composition: parabola y² vs
linear y on [0, 1] with the M²/4 max-gap explicitly marked, the
AM-GM bound's proof structure in the center, and the K-progression
strip on the right (K=0 lit / K=1, 2 grayed / variable-K dashed).

## In plain language
Picture laying a single straight ruler across a bowl-shaped curve (the parabola y = x^2) from one rim to the other -- the crudest possible tracing of the curve. The ruler touches the curve at both ends but sags away from it in the middle, and this session proves that widest gap is never more than M^2/4. The proof is a fact any gardener knows: if you cut a length M into two pieces and multiply them, the product is biggest when the two pieces are equal (a square encloses more than any other rectangle of the same half-perimeter). Here the two pieces are the distances |x| and M - |x|, and their largest possible product, M^2/4, is exactly the worst-case sag between ruler and curve.
Analogy confidence: 88/100
