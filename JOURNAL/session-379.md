# Session 379 — 2026-04-30 (Path A iter 13: variable-K first-knot identity)

## Goal

Iter 13 builds on s377 (variable-K `_at_one`) and s378 (4 specific
interior knots). The natural next variable-K target is the **leftmost
interior knot at j = 1**: `uniformPLApprox K (1/2^K) = (1/2^K)²` for
every K. Mechanism is clean: at `y = 1/2^K` every threshold `(n+1)/2^K`
satisfies `1/2^K ≤ (n+1)/2^K`, so `plReluSum_below_thresholds` (s368)
collapses every relu, leaving the slope-0 contribution.

This is a structurally easy variable-K lemma — the leftmost-interior
case is the one where the entire `_below_thresholds` machinery applies.
The interior j = 2, ..., 2^K - 1 cases need an active-set list-to-Finset
filter bridge that doesn't yet exist.

**Outcome:** 1 of 1 targets proved sorry-free in single attempt.

## What we proved

```lean
@[simp] lemma uniformPLApprox_at_first_knot (K : ℕ) :
    Yarotsky.uniformPLApprox K (1 / 2^K) = (1 / 2^K)^2 := by
  rw [uniformPLApprox_eq_plReluSum]
  rw [Yarotsky.plReluSum_below_thresholds _ _ _ (fun p hp => ?h)]
  · ring
  case h =>
    unfold yarotskyTerms at hp
    rcases List.mem_map.mp hp with ⟨(j : ℝ), hj_mem, rfl⟩
    simp only [List.bind_eq_flatMap, List.mem_flatMap, List.mem_singleton,
               List.pure_def] at hj_mem
    rcases hj_mem with ⟨n, _, rfl⟩
    have hpow : (0 : ℝ) < (2 : ℝ) ^ K := by positivity
    have hn : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
    have h1 : (1 : ℝ) ≤ (n : ℝ) + 1 := by linarith
    have hinv_nn : (0 : ℝ) ≤ ((2 : ℝ) ^ K)⁻¹ := by positivity
    rw [div_eq_mul_inv, div_eq_mul_inv]
    exact mul_le_mul_of_nonneg_right h1 hinv_nn
```

~25 LOC. PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2912.

## Variable-K knot table after s379

| j | y | Lemma | Mechanism | Session |
|---|---|-------|-----------|---------|
| 0 | 0 | `uniformPLApprox_at_zero K` | _below_ (vacuous, all thresholds > 0) | s366 |
| 1 | 1/2^K | `uniformPLApprox_at_first_knot K` | _below_ (1/2^K ≤ all thresholds) | **s379** |
| 2..2^K-1 | j/2^K | (open) | needs filter→Finset active-set bridge | future |
| 2^K | 1 | `uniformPLApprox_at_one K` | _above_ (all thresholds ≤ 1) | s377 |

The variable-K identity is now pinned at three j-values across the
dyadic-knot lattice: leftmost endpoint, leftmost interior, rightmost
endpoint. The interior j = 2, …, 2^K - 1 cases form one structurally
unified open piece.

## What worked

The cascade-mitigation rules from s368/s371/s373/s375/s377 + the
new s379 calibration:

- **`plReluSum_below_thresholds` for first-knot identity.** When y equals the smallest threshold, "below" with `≤` (not `<`) handles the boundary case cleanly. Equality is fine — the relu evaluates to 0 at exactly the threshold.
- **`mul_le_mul_of_nonneg_right` instead of `div_le_div_iff` / `gcongr`.** `gcongr` did not make progress on `1/2^K ≤ (n+1)/2^K` (likely because the goal wasn't in a recognized form). `div_le_div_iff` had a renaming issue in the current Mathlib v4.30. Using `div_eq_mul_inv` + `mul_le_mul_of_nonneg_right` is more elementary and robust to Mathlib name changes.

## What didn't

The `gcongr` and `div_le_div_iff` paths both failed. The fallback to
explicit `div_eq_mul_inv` + multiplication monotonicity is the safe
choice when the high-level tactics don't fire.

## Difficulty calibration

`uniformPLApprox_at_first_knot K`: predicted EASY (~15-20 LOC), actually EASY (~25 LOC including the inner inequality fallback). The
fallback added ~5-10 LOC vs the planned `gcongr`/`div_le_div_iff` chain.
Calibration was correct; only the closing tactic chain shifted.

## Proof patterns confirmed

**Threshold-bound proof template** (variable K):
- Unfold `yarotskyTerms` at the membership hypothesis.
- Destructure `List.mem_map` to get the threshold form `(n+1)/2^K`.
- Collapse the do-block via `List.bind_eq_flatMap` + `List.mem_flatMap` + `List.mem_singleton` + `List.pure_def`.
- Destructure to get the underlying ℕ witness.
- Close the inequality with elementary multiplication monotonicity.

This template will be reused for any future variable-K threshold lemma
(e.g. proving an `_at_knot K j` would need to bound thresholds by j/2^K).

## Literature

Yarotsky 2017 — *Error bounds for approximations with deep ReLU
networks*, §3.1 (the squaring construction). The PL interpolant
property `uniformPLApprox K agrees with x² at every dyadic knot j/2^K`
is implicit in the construction. Today's lemma proves it formally
at j = 1, building on s366's j = 0 and s377's j = 2^K.

## Formalization insights

What Lean made visible: the difference between `gcongr` (a goal-shape
matcher that needed a slightly different goal form here) and explicit
multiplicative monotonicity. The latter is verbose but robust; the
former is concise but brittle to small mismatches. For Mathlib-edge
arithmetic, the explicit form is the durable choice.

The `simp` set on `List.bind_eq_flatMap`, `List.mem_flatMap`,
`List.mem_singleton`, `List.pure_def` is a 4-lemma do-block destructor
that has now appeared in 5+ proofs across the Yarotsky module —
candidate for refactoring into a single `simp` set or auxiliary tactic.

## In plain language
Picture approximating a smoothly curving ramp (the parabola x²) with a folding carpenter's rule built from straight segments hinged at evenly spaced marks, where each hinge only begins bending the rule once you slide past its mark. This session checks the very first mark just past the start: since none of the later hinges have engaged yet, the folded rule sits exactly on the true curve there — and it proves that this exact touch holds at that first mark no matter how finely you subdivide the rule (any number of hinges).
Analogy confidence: 80/100

## How this connects to the mass gap

Same chain as s377/s378. The PL-interpolant approach to
`relu_squaring_of_yarotsky` requires both endpoint and knot identities.
After s379, three of the dyadic knots are pinned at variable K; the
remaining interior knots are the structurally remaining piece, and
they all reduce to the same active-set filter bridge.

## What should happen next

1. **`uniformPLApprox_at_knot K j` for j ∈ {2, ..., 2^K - 1}** — the
   structurally-novel variable-K interior-knot identity. Needs an
   active-set list-to-Finset bridge with a filter on threshold ≤ y.
   Estimate ~80-150 LOC. The aux-lemma extraction pattern from s377
   should be reused for the active-set arithmetic.

2. **PL interpolant uniqueness lemma** — once knot identities are
   pinned. ~40 LOC.

3. **Variable-K error bound** — `|uniformPLApprox K y - y²| ≤ 1/4^K`
   on `[0, 1]`. ~30 LOC.

4. **Headline** retires by composition. ~30 LOC.

### Predictions for next session

`uniformPLApprox_at_knot K j` (NeuralApproximation.lean): MEDIUM —
filter→Finset bridge is the new structural piece. Estimate 80-120 LOC.

## Open questions

The `simp`-tagged `_at_first_knot` may be useful for downstream proofs
that need to evaluate `uniformPLApprox` at the leftmost interior knot.
Whether it propagates well in `simp` chains is to be discovered.

---

## Sorry status changes
Scanner: 4 attackable + 3 stuck (permanent admissions) open, 784 done
(1 new sorry-free lemma).

## Session audit (23 dimensions)
Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested clean.

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +37 lines (uniformPLApprox_at_first_knot + docstring)

Total: 1 .lean file modified.

## Reference

- New lemma: `uniformPLApprox_at_first_knot`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2912`)
- Mechanism: `plReluSum_below_thresholds` + elementary mul monotonicity
- Build verified clean

## SVG

`JOURNAL/session-379.svg` — schematic of the dyadic-knot lattice [0, 1]
with three pinned j-values (gold endpoints, green leftmost interior)
and the open interior j ∈ (1, 2^K) range; right side shows the lemma
statement and the next structural piece (`_at_knot K j`); middle shows
the 4-line proof skeleton.
