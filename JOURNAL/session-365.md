# Session 365 — 2026-04-29 (Step C path B iteration 2: K=2 error bound)

## Goal

Confirm the K=0/K=1 structural template extends to K=2 (4 subintervals).
This is the third instance of the same case-split + AM-GM pattern,
locking in the template before attempting the variable-`K` parametric
case split via `Nat.find`.

**Outcome:** `uniformPLApprox_two_error_bound` proves sorry-free in
~115 LOC. Three instances of the structural template (K=0, K=1, K=2)
now landed. The variable-`K` case is next.

## What we proved

`uniformPLApprox_two_error_bound (M : ℝ) (hM : 0 < M) (x : ℝ)
    (hxM : |x| ≤ M) : |M^2 * uniformPLApprox 2 (|x|/M) - x^2| ≤ M^2 / 64`

Proof: 4-way nested case split on `|x|` vs `M/4, M/2, 3M/4`. Each of
4 subintervals reduces:

- **`[0, M/4]`:** all relus 0, error `|x|·(M/4 − |x|)`, bound `M²/64`.
- **`[M/4, M/2]`:** `relu(y - 1/4)` active, error `(M/2 − |x|)·(|x| − M/4)`, bound `M²/64`.
- **`[M/2, 3M/4]`:** two relus active, error `(3M/4 − |x|)·(|x| − M/2)`, bound `M²/64`.
- **`[3M/4, M]`:** all three relus active, error `(M − |x|)·(|x| − 3M/4)`, bound `M²/64`.

Each AM-GM: `a + b = M/4` (subinterval width), `a·b ≤ (M/8)² = M²/64`,
closed via `nlinarith [sq_nonneg (a - b)]`.

## The structural template (3 confirming instances)

| K | bound | subintervals | factored error pattern |
|---|------:|:------------:|------------------------|
| 0 | M²/4  | 1 | `\|x\|·(M − \|x\|)` |
| 1 | M²/16 | 2 | `\|x\|·(M/2 − \|x\|)` (lower), `(M − \|x\|)·(\|x\| − M/2)` (upper) |
| 2 | M²/64 | 4 | 4 cases, each `(top_endpoint − \|x\|)·(\|x\| − bottom_endpoint)` |

For variable-`K`:
- `2^K` subintervals.
- On the j-th subinterval `[j/2^K · M, (j+1)/2^K · M]`:
  - Error = `(top − |x|)·(|x| − bottom)` where `top = (j+1)/2^K · M`, `bottom = j/2^K · M`.
  - Sum = `top + (M − bottom) = M/2^K` (the subinterval width on `[0, M]`).
  - AM-GM caps at `(M/2^(K+1))² = M²/4^(K+1)`.

The variable-`K` proof requires:
1. **Subinterval indexing lemma:** `∀ y ∈ [0, 1], ∃ unique j ∈ Finset.range (2^K), j/2^K ≤ y ≤ (j+1)/2^K` (with the right end's `≤` carefully defined).
2. **Linearity-on-subinterval lemma:** `j/2^K ≤ y ≤ (j+1)/2^K → uniformPLApprox K y = j²/4^K + (2j+1)/2^K · (y - j/2^K)`. The relu sum collapses to a linear function on each subinterval.
3. **Per-subinterval bound:** the factored quadratic AM-GM, mechanical extension of K=0/K=1/K=2.
4. **Composition:** invoke (1) to find `j`, apply (2)+(3) at that `j`.

Item 2 is the structurally hard piece — requires showing the relu sum
is linear on each subinterval (relus active for `i ≤ j`, inactive for `i > j`).

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 785 → 786 (one new sorry-free declaration).
- Build: clean.

## In plain language
Picture tracing the smooth curve of a skateboard ramp (the parabola y = x squared) with straight wooden planks laid end to end. One long plank across the whole span leaves a fat gap under its middle; cut to two planks, then four, and each halving of the spans makes the planks hug the curve so much tighter that the widest remaining gap shrinks fourfold every time you double the plank count (a quarter of M-squared, then a sixteenth, then a sixty-fourth). On any single plank the gap is fattest exactly at its midpoint, and it can be no larger than a little rectangle whose two sides are the distances from your spot to the plank's two ends — a product that is biggest when those distances are equal, i.e. dead center. This session laid the four-plank case and confirmed the same halve-and-cap pattern holds, locking in the template before generalizing to any number of planks.
Analogy confidence: 86/100

## What should happen next

**Variable-`K` error bound** (multi-iteration target).

The leveraged piece. Approach:
1. Prove subinterval indexing via `Nat.find` on `(j+1)/2^K · M ≥ |x|`
   (or `Finset.exists_le`).
2. Prove linearity-on-subinterval — the structural heart of the proof.
   Uses the s359 finset form: on `[j/2^K, (j+1)/2^K]`, the relus
   `relu(y - i/2^K)` for `i ≤ j` active, for `i > j` inactive.
3. Apply per-subinterval bound (factored quadratic AM-GM).

Estimated 100-200 LOC across 1-2 iterations.

After variable-`K` lands: scaled bound `uniformPLApprox_error_bound_scaled`
follows in ~10 LOC. Then headline `relu_squaring_of_yarotsky` retires
in ~30 LOC.

**Alternative:** start with the linearity-on-subinterval lemma in
isolation. Its proof is the structural anchor for variable-`K`.

## Reference

- New lemma: `uniformPLApprox_two_error_bound`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2049`)
- s364 K=1 case: `uniformPLApprox_one_error_bound` (line 1979)
- s362 K=0 case: `uniformPLApprox_zero_error_bound` (line 1937)
- Build verified clean.

## SVG

`JOURNAL/session-365.svg` — three-band composition: parabola y² with
the K=2 PL interpolant overlaid (4-segment), the 4-case factored error
structure in the center, and the K-progression strip on the right
(K=0, 1, 2 lit / K=variable dashed).
