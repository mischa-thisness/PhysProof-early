# Session 364 — 2026-04-29 (Step C path B iteration 1: K=1 error bound)

## Goal

s363's scoping concluded that both Path A (equality with `yarotskyApprox`)
and Path B (direct case-split) are multi-iteration for the variable-`K`
error bound. This iteration commits to Path B and lands the K=1 case as
the structural template.

**Outcome:** `uniformPLApprox_one_error_bound` proves sorry-free in ~70
LOC. The K=1 proof is the structural template for variable-`K`: case
split on subinterval, factor error as quadratic with zeros at boundaries,
AM-GM via `nlinarith`.

## What we proved

`uniformPLApprox_one_error_bound (M : ℝ) (hM : 0 < M) (x : ℝ)
    (hxM : |x| ≤ M) : |M^2 * uniformPLApprox 1 (|x|/M) - x^2| ≤ M^2 / 16`

Proof structure:

1. `rw [uniformPLApprox_one_eq]` → explicit form
   `uniformPLApprox 1 y = y/2 + relu(y - 1/2)`.

2. Substitute `x² = |x|²` via `(sq_abs x).symm`.

3. **Case split** on `|x| ≤ M/2` vs `M/2 < |x| ≤ M`:

   **Lower half (`|x| ≤ M/2`):**
   - `relu(|x|/M - 1/2) = 0` since the argument is ≤ 0.
   - `M² · uniformPLApprox 1 (|x|/M) = M·|x|/2`.
   - Error `M·|x|/2 − |x|² = |x|·(M/2 − |x|)`, both factors ∈ `[0, M/2]`.
   - AM-GM: `a + b = M/2 ⇒ a·b ≤ (M/4)² = M²/16`.

   **Upper half (`M/2 < |x| ≤ M`):**
   - `relu(|x|/M - 1/2) = |x|/M - 1/2` (positive).
   - `M² · uniformPLApprox 1 (|x|/M) = 3M·|x|/2 - M²/2`.
   - Error `3M·|x|/2 − M²/2 − |x|² = (M − |x|)·(|x| − M/2)`, factors ∈ `[0, M/2]`.
   - AM-GM: same bound `M²/16`.

Both AM-GM bounds close via `nlinarith [sq_nonneg (a - b)]` with the
appropriate `(a, b)` pair.

## The structural template

K=0 (s362) and K=1 (this) follow the same shape:
1. `rw [uniformPLApprox_*_eq]` to get explicit form.
2. Case split on subinterval(s).
3. Each case: rewrite affine form, factor error as quadratic, AM-GM via `nlinarith`.

For K=2: 4 subintervals, each ~15 LOC → ~80 LOC total. Pattern-extends
mechanically.

For variable-`K`: `2^K` subintervals. Need a parametric case split via
`Nat.find` (find the unique `j` with `j/2^K ≤ |x|/M < (j+1)/2^K`) or
`Finset.exists_le`. Per-subinterval bound is the same shape — quadratic
with zeros at the case boundaries, AM-GM caps at `(1/2^K)²/4 = 1/4^(K+1)`,
multiply by `M²` to get `M²/4^(K+1)`.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 784 → 785 (one new sorry-free declaration).
- Build: clean.

## Carry-forward to next session

**Two paths from here:**

**Option 1: K=2 mechanical extension (~80 LOC).** Same structural
template, four subintervals: `[0, M/4], [M/4, M/2], [M/2, 3M/4],
[3M/4, M]`. Each is a quadratic with the factored form ≤ M²/64.
Mechanical pattern-extension; valuable for extracting the inductive
shape but not a leap toward variable-`K`.

**Option 2: Variable-`K` via `Nat.find` (~150-250 LOC, multi-iteration).**
The leveraged target. Requires:
- A Nat-level lemma: `∀ y ∈ [0, 1], ∃ unique j ∈ Finset.range (2^K), j/2^K ≤ y < (j+1)/2^K` (or `≤ 1` at the right end). Use `Nat.find` on the predicate `(j+1)/2^K > y`.
- A linearity-on-subinterval lemma: `j/2^K ≤ y < (j+1)/2^K → uniformPLApprox K y = j²/4^K + (2j+1)·(y - j/2^K)/2^K`. This is the hard part — requires showing the relu sum collapses to the linear interpolant on each subinterval.
- The pointwise bound: `y ∈ [j/2^K, (j+1)/2^K] → |linear(y) - y²| ≤ 1/4^(K+1)`.
- Combine + scale by `M²`.

**Recommendation:** Option 2 is the right move — the K=1 proof's
structural template applies, and the linearity-on-subinterval lemma
is the key new piece. Option 1 (K=2 mechanical extension) doesn't add
new structural insight.

## Reference

- New lemma: `uniformPLApprox_one_error_bound`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:1972`)
- s362 base case: `uniformPLApprox_zero_error_bound` (line 1937)
- Build verified clean.

## SVG

`JOURNAL/session-364.svg` — three-band composition: parabola y² with
the K=1 PL interpolant overlaid, two subintervals' error structure
shown side-by-side. The pattern visually generalizes — with K
subintervals, each a quadratic factored at the boundaries.

## In plain language
Picture tracing a curved skate ramp (the parabola x-squared) with just a couple of straight boards laid end to end. Each board touches the curve at its ends but sags away from it in between, and the gap is always widest right in the middle of the span, like a straight string pulled across a shallow bowl. This session proves that with two boards the worst gap never exceeds one-sixteenth of the ramp's size: at any point the gap equals the distance to one board-end times the distance to the other, and that product peaks exactly when you're halfway between them (equal distances give the largest product).
Analogy confidence: 83/100
