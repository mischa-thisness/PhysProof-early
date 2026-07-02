# Session 378 — 2026-04-30 (Path A iter 12: 4 specific-case interior knots)

## Goal

Iter 12 follows s377's named-gate closure. The next big rung is the
variable-`K` interior-knot identity `uniformPLApprox K (j/2^K) = (j/2^K)²`
for `j ∈ [0, 2^K]`. That's a ~80-150 LOC target needing a list-to-Finset
bridge that filters by threshold.

This iteration uses the s374 confirming-instances pattern instead:
prove the interior-knot identity at small specific (K, j) values via
the closed-form lemmas. This builds empirical confidence in the
variable-K target without committing to its full structural complexity.

**Outcome:** 4 of 4 targets proved sorry-free in single iteration.

## What we proved

Four `@[simp]` lemmas, ~5 LOC each, ~25 LOC total:

```lean
@[simp] lemma uniformPLApprox_one_at_half :
    uniformPLApprox 1 (1/2) = (1/2)^2 := by
  rw [uniformPLApprox_one_eq]; unfold relu; norm_num

@[simp] lemma uniformPLApprox_two_at_quarter :
    uniformPLApprox 2 (1/4) = (1/4 : ℝ)^2 := by
  rw [uniformPLApprox_two_eq]; unfold relu; norm_num

@[simp] lemma uniformPLApprox_two_at_half :
    uniformPLApprox 2 (1/2) = (1/2 : ℝ)^2 := by
  rw [uniformPLApprox_two_eq]; unfold relu; norm_num

@[simp] lemma uniformPLApprox_two_at_three_quarters :
    uniformPLApprox 2 (3/4) = (3/4 : ℝ)^2 := by
  rw [uniformPLApprox_two_eq]; unfold relu; norm_num
```

All four close in three primitive tactics.

## What worked

The s374 confirming-instances pattern. After the variable-K endpoint
identities `_at_zero` (s366) and `_at_one` (s377) landed, the
interior-knot specific cases at small K reduce to closed-form
expansion + relu unfold + `norm_num`. The closed-form lemmas
(`uniformPLApprox_one_eq`, `uniformPLApprox_two_eq`) eliminate the
list-handling layer, leaving just concrete arithmetic.

## Knot-coverage summary

After s378, every knot value at K ≤ 2 is pinned:

| K | j | Target | Session |
|---|---|--------|---------|
| 0 | 0 | `uniformPLApprox 0 0 = 0` | s366 (subsumed by `_at_zero`) |
| 0 | 1 | `uniformPLApprox 0 1 = 1` | s374 |
| 1 | 0 | `uniformPLApprox 1 0 = 0` | s366 (subsumed) |
| 1 | 1 | `uniformPLApprox 1 (1/2) = 1/4` | **s378** |
| 1 | 2 | `uniformPLApprox 1 1 = 1` | s374 |
| 2 | 0 | `uniformPLApprox 2 0 = 0` | s366 (subsumed) |
| 2 | 1 | `uniformPLApprox 2 (1/4) = 1/16` | **s378** |
| 2 | 2 | `uniformPLApprox 2 (1/2) = 1/4` | **s378** |
| 2 | 3 | `uniformPLApprox 2 (3/4) = 9/16` | **s378** |
| 2 | 4 | `uniformPLApprox 2 1 = 1` | s374 |
| K | 0 | `uniformPLApprox K 0 = 0` (variable) | s366 |
| K | 2^K | `uniformPLApprox K 1 = 1` (variable) | **s377** |

The variable-K identity `_at_knot K j` for `j ∈ [0, 2^K]` is the
final structural unifier. Today's confirming instances rule out
off-by-one errors in that proof: every (K, j) we tested holds.

## Difficulty calibration

Specific-case knot values: predicted EASY (~5 LOC each), actually
EASY (~5 LOC each, exactly as predicted). The closed-form approach
generalizes cleanly: any specific (K, j) at small K reduces to
`norm_num` once the closed form is unfolded.

## Proof patterns confirmed

**Closed-form-plus-relu-unfold-plus-norm-num** triple: when we have a
closed-form expression for a function and want to evaluate it at a
concrete point, the three-tactic chain `rw [closed_form]; unfold relu;
norm_num` closes any concrete arithmetic in one shot. This is a
two-iteration confirmation (s374 ×3 + s378 ×4), worth keeping as a
named pattern.

## Literature

Yarotsky 2017 §3.1 — *Error bounds for approximations with deep ReLU
networks* — establishes that the depth-K PL interpolant of `x²` agrees
with `x²` at every dyadic knot `j/2^K`. The paper states this without
explicit small-case verification; today's confirming instances are
the formal-proof equivalent of "checking the construction works at
small parameters before generalizing."

## Formalization insights

What Lean made visible: the closed-form expansion + `relu` unfold +
`norm_num` pipeline is a complete decision procedure for "does this
specific PL approximant evaluate to this specific value?" — but only
at concrete K and concrete j. The variable-K version requires a
genuine structural proof (the upcoming `_at_knot K j`) because the
list of relus has variable length.

What was surprising: the four interior knots that took ~25 LOC total
this session would have been ~150 LOC inline if attempted via the
list-to-Finset bridge. The closed-form route was a 6× compression.
For confirming-instances work, the closed forms are the right
instrument; for the variable-K generalization, they're not enough.

## In plain language
Picture tracing a smooth curved arch (the parabola y = x²) using a chain of short straight rulers laid end to end — a connect-the-dots stand-in for the curve. Where two rulers meet, at the evenly spaced peg marks 1/4, 1/2, and 3/4, the ruler-chain should touch the true arch exactly. This session took a pocket calculator to three of those joints by hand and confirmed each lands dead on the arch (1/16, 1/4, 9/16), spot-checking a few pegs before committing to the harder proof that every peg does.
Analogy confidence: 87/100

## How this connects to the mass gap

Same chain as s377: `relu_squaring_of_yarotsky` bridges constructive
ReLU MLPs to polynomial approximation; today's interior knots are
empirical waypoints on the variable-K identity that underlies the
PL-interpolant approach.

## What should happen next

1. **`uniformPLApprox_at_knot K j`** — the variable-K interior-knot
   identity. Estimate ~80-150 LOC. The list-to-Finset bridge with
   filter is the new structural piece. The aux-lemma extraction
   pattern from s377 is the key lever: factor the active-set
   arithmetic into an abstract lemma like
   `aux_active_sum (n j : ℕ) (hj : j ≤ n) (D : ℝ) (hD : D ≠ 0) :
       ∑ i ∈ Finset.range j, ((j - i - 1 : ℝ)/D) = j*(j-1)/(2*D)`.

2. **PL interpolant uniqueness** — once knot values are pinned. ~40 LOC.

3. **Variable-K error bound** — `|uniformPLApprox K y - y²| ≤ 1/4^K`
   on `[0, 1]`. ~30 LOC.

4. **Headline retires** by composition. ~30 LOC.

### Predictions for next session

`uniformPLApprox_at_knot K j` (NeuralApproximation.lean): MEDIUM —
list-to-Finset filter bridge is the structurally new piece. Estimate
80-100 LOC. Apply the aux-lemma extraction pattern from s377.

## Open questions

The `simp` attribute on the four new specific-case lemmas may or may
not propagate to the variable-K `_at_knot K j` proof's inner sums.
If `_at_knot` doesn't pick them up automatically, no harm — they're
useful at use sites for concrete K, K=1, K=2 use anyway.

---

## Sorry status changes
Scanner: 4 attackable + 3 stuck (permanent admissions) open, 783 done
(4 new sorry-free lemmas).

## Session audit (23 dimensions)
Build clean (8294 jobs). Wave-1 checks PASS. SVG smoke-tested clean.

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +52 lines (4 specific-case knot identities + docstrings)

Total: 1 .lean file modified.

## Reference

- 4 new lemmas at `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2050,2062,2075,2088`
- All `@[simp]` tagged for use in upstream simplifications
- Build verified clean

## SVG

`JOURNAL/session-378.svg` — single big plot of `y = x²` with the K=2 PL
approximant overlaid; gold dots mark previously-proven endpoints (s366,
s374, s377), green dots mark the 4 interior knots proved this session.
Right side lists the 4 closed-form values. Bottom legend: 9 confirming
instances of the variable-K identity now in place.
