# Session 363 — 2026-04-29 (Step C scoping: Path A is multi-iteration)

## Goal

Step C inductive case (variable-`K` error bound) is the only remaining
piece between Step B's matrix encoding and the headline
`relu_squaring_of_yarotsky` retirement. Two paths:
- **Path A:** prove `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`,
  inherit existing `yarotskyApprox_error_bound`.
- **Path B:** direct case-split by subinterval, AM-GM per subinterval.

This iteration scopes Path A.

## Outcome: Path A is genuinely multi-iteration

I explored Path A's structural requirements:

1. **No `uniformPLApprox_succ` recursion exists.** `yarotskyApprox` has a
   clean recursion
   `yarotskyApprox (m+1) x = yarotskyApprox m x − toothIter (m+1) x / 4^(m+1)`,
   but `uniformPLApprox` is defined as `plReluSum (1/2^K) (yarotskyTerms K) y`,
   where the terms list changes shape (length `2^K - 1` → `2^(K+1) - 1`,
   slope0 changes, threshold positions interleave) going from `K` to `K+1`.
   The recursion isn't direct — the new ReLU terms in `uniformPLApprox (K+1)`
   subtract a tooth-shaped function from `uniformPLApprox K`, but proving
   this requires nontrivial structural work.

2. **Interpolation property as alternative anchor.** Both `uniformPLApprox K`
   and `yarotskyApprox K` are PL functions interpolating `y² = (·)²` at
   the same dyadic knots `j/2^K` for `j = 0, …, 2^K`. If both are continuous
   and PL with the same knots and same values, they're equal. But proving
   "PL with these knots and these values" for `uniformPLApprox K` requires
   proving the value-at-knot property `uniformPLApprox K (j/2^K) = j²/4^K`
   for every `j`, which is itself an arithmetic-heavy lemma involving the
   sum of `1, 2, …, 2^K - 1` (telescopes to `2^K (2^K - 1)/2`).

3. **The do-block desugaring complicates pointwise reasoning.** I attempted
   `uniformPLApprox_value_at_zero K : uniformPLApprox K 0 = 0` as the
   simplest endpoint case. The proof needs to navigate the `do { a ← l;
   pure ↑a }` desugaring inside `yarotskyTerms K`, which the `simp`
   normalization handles inconsistently. The s359 `flatMap_pure_eq_map`
   bridge would help here, but the proof grows beyond a 30-LOC quick win.

**Recommendation:** Path A is genuinely multi-iteration (~100-200 LOC).
Either:
- Pivot to Path B (direct case-split, ~200-300 LOC). Heavier but more
  direct.
- Continue Path A across 2-3 iterations: first land
  `uniformPLApprox_value_at_zero/_one`, then build up to
  `uniformPLApprox_value_at_knot`, then prove the equality with
  `yarotskyApprox`.

Both are viable. The autonomous loop's natural shape suggests Path B
because it's more local (each subinterval independently bounded) and
doesn't require the structural equality lemma. Path A's appeal is
re-using existing `yarotskyApprox_error_bound`, but if the equality
proof is itself ~150 LOC and the bound proof via case-split is ~250 LOC,
the saving isn't dramatic.

## What this iteration adds

Nothing committable to the Lean code (the attempted lemmas surfaced
the structural complexity above and were reverted). The contribution
is **strategic clarification**: Path A's complexity is now documented,
the trade-offs between Paths A and B are clear, and the next
iteration can choose deliberately.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 784 → 784 (unchanged).
- Build: clean.

## Carry-forward to next session

**Decision point: Path A or Path B for Step C?**

If Path A (recommended over multiple iterations):
1. Iteration 1: prove `uniformPLApprox_value_at_zero K = 0` (~30 LOC,
   needs `flatMap_pure_eq_map` bridge for the do-block).
2. Iteration 2: prove `uniformPLApprox_value_at_one K = 1` (~50 LOC,
   needs `Finset.sum_range_id` for the arithmetic series).
3. Iteration 3: prove general `uniformPLApprox_value_at_knot K j` for
   `j ∈ {0, …, 2^K}` (~80 LOC).
4. Iteration 4: prove `uniformPLApprox K = yarotskyApprox K` on
   `[0, 1]` via uniqueness of PL interpolant (~50 LOC).
5. Iteration 5: derive `uniformPLApprox_error_bound` from existing
   `yarotskyApprox_error_bound` + the equality (~10 LOC).
6. Iteration 6: retire headline `relu_squaring_of_yarotsky` (~30 LOC
   composition).

If Path B (direct):
1. Iteration 1-2: prove `uniformPLApprox_per_subinterval_bound K j`
   (~100 LOC per iteration, with `Nat.find` or `Finset.exists_le` to
   identify the subinterval).
2. Iteration 3: combine into `uniformPLApprox_error_bound` (~50 LOC).
3. Iteration 4: retire headline (~30 LOC).

Both estimate ~5-6 iterations to retire the headline.

**Smaller scoped alternative:** continue with `_kN` partial retirements
(land `_k4`, `_k5`, mechanical extensions). Each is ~30-50 LOC and
closes a specific case. Less leveraged than the variable-`K` route
but more incremental.

## Reference

- s362's `uniformPLApprox_zero_error_bound` is the K=0 base case for
  Path B's direct error bound.
- s361's `yarotskyMLP_apply_eq_uniformPLApprox` is Step B closure;
  unaffected by Step C path choice.
- Build verified clean, no new sorrys.

## SVG

(No new SVG this iteration — the work was strategic scoping rather than
new Lean content. The s362 SVG remains the most recent
session-end artifact.)

## In plain language
Picture tracing the smooth arc of a parabola (the curve y = x squared) using only straight ruler segments hinged end to end: at each finer level you double the number of hinge points and shave off a tiny triangular sliver of error, so the zigzag hugs the true curve ever more tightly (Yarotsky's ReLU-squaring construction). The very same zigzag can be described two ways: peel off one triangular tooth at a time (the clean recursion), or stack up a pile of straight ramps (the sum-of-ReLU form). This session laid no new track at all: it was a surveyor's afternoon, comparing two possible routes to prove the zigzag stays inside a guaranteed error band, costing out how much work each route would take, and recommending which one to build across the next several iterations.
Analogy confidence: 80/100
