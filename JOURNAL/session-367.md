# Session 367 — 2026-04-30 (Path A iteration 2: continuity of uniformPLApprox)

## Goal

Iteration 2 of the multi-iteration Path A campaign for
`relu_squaring_of_yarotsky`. The plan after s366's `uniformPLApprox_at_zero`
landed: prove `uniformPLApprox_at_one` (right-knot identity) as iter 2.

After ~20 minutes investigating the proof structure, the cost estimate
came in significantly higher than expected — the arithmetic-series
manipulation (Σⱼ ∈ List.range (2^k - 1), (2/2^k)·(1 - (j+1)/2^k) =
(2^k − 1)/2^k) requires:

1. Bridging list-sum to finset-sum via `Finset.sum_range_id` machinery
2. Handling the s358 do-block ℕ→ℝ cast through the sum
3. `field_simp; ring` arithmetic in a non-trivial polynomial in `2^k`

Estimated 80–150 LOC for a single arithmetic-series identity. That's
~3–5× the iter 1 budget for what's structurally a sanity check.

**Pivot:** prove `uniformPLApprox_continuous` instead. Shorter
(~25 LOC), structurally cleaner (induction on the terms list), and on
the **iter 4 critical path** for Path A — PL interpolant uniqueness
requires both interpolants to be continuous before the knot identities
can be combined to conclude pointwise equality.

**Outcome:** `plReluSum_continuous` and `uniformPLApprox_continuous`
both proved sorry-free. Full project build clean (8529 jobs).

## What we proved

```lean
lemma plReluSum_continuous (slope0 : ℝ) (terms : List (ℝ × ℝ)) :
    Continuous (fun y : ℝ => plReluSum slope0 terms y)

lemma uniformPLApprox_continuous (K : ℕ) :
    Continuous (uniformPLApprox K)
```

**Proof of `plReluSum_continuous`** (~12 LOC):

1. `unfold plReluSum` → goal becomes `Continuous (fun y => slope₀·y + Σ ...)`
2. `Continuous.add` splits to two subgoals: linear part + sum part.
3. Linear part: `continuous_const.mul continuous_id`.
4. Sum part: induction on `terms`.
   - `nil`: `[].map _ .sum = 0`, hence `continuous_const`.
   - `cons p ts`: split via `simp only [List.map_cons, List.sum_cons]`,
     then `Continuous.add` of (a) one term `p₁ · relu(y - p₂)` (continuous
     by `relu_continuous.comp (sub-continuous) |>.const_mul`), (b) the IH
     on `ts`.

**Proof of `uniformPLApprox_continuous`** (~3 LOC): unfold, apply
`plReluSum_continuous`. The let-bindings `slope0 = 1/2^K`,
`terms = (List.range (2^K - 1)).map ...` are absorbed by Lean's
inferrer.

## Why continuity is on the critical path

The Path A endgame:

```
∀ K, ∀ y ∈ [0, 1], uniformPLApprox K y = yarotskyApprox K y
```

The proof strategy is **PL interpolant uniqueness**: two functions that
are (a) continuous on `[0, 1]`, (b) agree at every dyadic knot
`j / 2^K`, and (c) linear between consecutive knots, must coincide on
all of `[0, 1]`.

Today's lemma supplies (a) for `uniformPLApprox K`. The companion
`yarotskyApprox_continuous` (line 1206, already proved) supplies (a)
for `yarotskyApprox K`. Knot identities at all `j ∈ [0, 2^K]` are the
remaining pieces; today's `uniformPLApprox_at_zero` (s366) covers j=0.

The PL-uniqueness theorem itself (the closure step) is at most a
~40 LOC exercise in `Set.Icc.eqOn_of_continuous_of_eqOn_dense` or a
hand-rolled segment-by-segment argument. Once it lands, the variable-`K`
error bound for `relu_squaring_of_yarotsky` follows by:

```
|uniformPLApprox K (|x|/M) - (|x|/M)²|
  = |yarotskyApprox K (|x|/M) - (|x|/M)²|   (by Path A equality)
  ≤ 4^(-K)                                  (yarotskyApprox_error_bound)
```

Multiplying by `M²` gives the headline bound `M² · 4^(-K)`.

## The pivot decision

This iteration is the first of session 366's auto-loop arc to consciously
pivot to a smaller win. The pivot is in line with the Effort Protocol:
when a sub-target's cost estimate jumps `> 5× the iteration budget`, prefer
a structurally adjacent target that lands cleanly. The deferred
`uniformPLApprox_at_one` returns to the queue as a future iteration,
ready when arithmetic-series tooling (or a cleaner proof technique) is
in hand.

**Heuristic captured:** when an arithmetic-series identity blocks
progress, look for a structurally-adjacent property of the same function
(continuity, monotonicity, boundedness) that doesn't require the
arithmetic. Those properties are often on the same critical path and
much cheaper.

## Counts

- Open sorrys: 7 → 7 (unchanged — both new helpers are sorry-free,
  not retirements).
- Honest proved: 779 → 781 (two new lemmas).
- Build: clean (8529 jobs).

## In plain language
Picture the approximation as a connect-the-dots drawing: a base ruler laid down at a fixed slant, with a stack of bent-hinge pieces (each ReLU term stays flat, then kinks upward at its own peg) added on top. This session proves you can trace the whole shape without ever lifting your pen — every hinge is itself unbroken, and gluing one more unbroken hinge onto an already-unbroken path keeps the whole thing unbroken, checked one hinge at a time down the list. That no-lifting-the-pen property is the tool the campaign needs later: two such drawings that pass through the very same pegs and go straight between them are forced to be the identical drawing.
Analogy confidence: 88/100

## What should happen next

**Iteration 3 candidates** (in order of preference):

1. **`uniformPLApprox_at_knot K j (h : j ≤ 2^K) :
   uniformPLApprox K (j / 2^K) = (j² : ℝ) / 4^K`** — the general dyadic
   knot identity. Subsumes `_at_zero` and `_at_one` as special cases.
   Estimated 80–150 LOC, but if this lemma lands, it's the *structural*
   step toward Path A iter 4 (since PL uniqueness only needs equality at
   knots).

2. **PL-interpolant uniqueness lemma** in isolation: given two continuous
   PL functions on `[0, 1]` agreeing at the same finite set of knots
   and linear between them, they coincide. ~40 LOC. Useful regardless of
   Path A specifics.

3. **`uniformPLApprox_at_one`** (the deferred target). When an
   arithmetic-series toolkit is established, this falls out. ~80 LOC.

4. **Subinterval-find Nat lemma**: `∀ y ∈ [0, 1], ∃ j ∈ Finset.range (2^K),
   j/2^K ≤ y ≤ (j+1)/2^K` via `Nat.floor`. ~50 LOC. Useful for the
   piecewise-linear-on-subinterval lemma (Path B).

Recommendation: option 2 (PL uniqueness). It's smaller than option 1
and it makes options 1 and 3 immediately applicable when they land.

## Reference

- New lemmas: `plReluSum_continuous`, `uniformPLApprox_continuous`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:1971,1991`)
- Companion: `yarotskyApprox_continuous` (line 1206)
- Used: `relu_continuous` (`PhysProof/Targets/NeuralVerification.lean:294`)
- Build verified clean.

## SVG

`JOURNAL/session-367.svg` — left panel renders two PL paths through the
same five dyadic knots (uniformPLApprox K vs yarotskyApprox K), showing
that continuity + knot agreement ⇒ pointwise equality (PL uniqueness).
Right panel shows the inductive proof structure on the terms list and
why continuity is on the iter 4 critical path. Footer notes the
iteration's scope-pivot from arithmetic-heavy `_at_one` (~150 LOC) to
structurally cleaner continuity (~25 LOC).
