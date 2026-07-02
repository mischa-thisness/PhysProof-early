# Session 381 — 2026-04-30 (Path A iter 15: K=3 closed form + K=3 knot cases)

## Goal

Iter 15. After s380's variable-K rightmost-interior knot landed (4 of
2^K+1 j-values pinned at variable K), the natural next move on the
variable-K interior was structurally complex. So this iteration extends
the K-axis empirical depth: derive `uniformPLApprox_three_eq` (K=3
closed form, continuing the K=0/1/2 sequence), then prove K=3 specific
knot cases as confirming instances.

**Outcome:** 5 sorry-free lemmas in single iteration. ~30 LOC.

## What we proved

**`uniformPLApprox_three_eq`** (K=3 closed form, ~10 LOC):

```lean
lemma uniformPLApprox_three_eq (y : ℝ) :
    uniformPLApprox 3 y =
      y / 8 + (1 / 4) * relu (y - 1 / 8) + (1 / 4) * relu (y - 2 / 8)
            + (1 / 4) * relu (y - 3 / 8) + (1 / 4) * relu (y - 4 / 8)
            + (1 / 4) * relu (y - 5 / 8) + (1 / 4) * relu (y - 6 / 8)
            + (1 / 4) * relu (y - 7 / 8) := by
  unfold uniformPLApprox plReluSum
  simp [List.range_succ, List.range_zero, pow_succ,
        show (2 : ℝ) ^ 3 = 8 from by norm_num]
  ring
```

Plus 4 K=3 specific knot cases (each ~5 LOC):

| Lemma | Statement |
|-------|-----------|
| `uniformPLApprox_three_at_two_eighths` | `uniformPLApprox 3 (2/8) = (2/8)²` |
| `uniformPLApprox_three_at_three_eighths` | `uniformPLApprox 3 (3/8) = (3/8)²` |
| `uniformPLApprox_three_at_four_eighths` | `uniformPLApprox 3 (4/8) = (4/8)²` |
| `uniformPLApprox_three_at_six_eighths` | `uniformPLApprox 3 (6/8) = (6/8)²` |

Each closes via `rw [uniformPLApprox_three_eq]; unfold relu; norm_num`.

## What worked

The K=2 closed-form template generalized cleanly to K=3. Same `simp`
hints (`List.range_succ`, `List.range_zero`, `pow_succ`) plus the
explicit `2^3 = 8` evaluator close the unfolding chain. Then `ring`
normalizes.

The s378 confirming-instances pattern continues to apply at K=3 with
no new technique.

## What didn't

Nothing this iteration. The pattern is now stable across K=0, 1, 2, 3.

## K-axis empirical coverage table

After s381:

| K | closed form | endpoints | interior knots |
|---|------|----------|----------------|
| 0 | `_zero_eq` | s366: y=0; s374: y=1 | (none, only endpoints) |
| 1 | `_one_eq` | s366: y=0; s374: y=1 | s378: j=1 (y=1/2) |
| 2 | `_two_eq` | s366: y=0; s374: y=1 | s378: j=1, 2, 3 (y=1/4, 1/2, 3/4) |
| 3 | `_three_eq` (s381) | s366: y=0; s374: y=1 (subsumed) | **s381**: j=2, 3, 4, 6 |

Plus variable-K identities for j=0, 1, 2^K-1, 2^K (s366, s379, s380, s377).

## Difficulty calibration

`uniformPLApprox_three_eq`: predicted ~10-15 LOC, actual ~10 LOC.
Each K=3 specific case: predicted ~5 LOC, actual ~5 LOC.

The pattern is now mechanical at any small K. Could continue to K=4
(15 relu terms, 14 interior knots) but diminishing returns — the
structural insight is complete after K=3 because no new failure modes
appear.

## Proof patterns confirmed

**Closed-form derivation template** (now confirmed at K=0, 1, 2, 3):

```lean
unfold uniformPLApprox plReluSum
simp [List.range_succ, List.range_zero, pow_succ, show (2 : ℝ) ^ K = 2^K_val from by norm_num]
ring
```

This template handles any specific K with constant complexity. The
tactic works because the do-block desugaring + range expansion chain
unfolds in `simp` once the `2^K` value is concretely evaluated.

## Literature

Yarotsky 2017 §3.1 — same as prior iterations. Today's K=3 closed form
is the formal counterpart to the paper's depth-3 PL approximation
construction (Figure 1's third row).

## Formalization insights

What Lean made visible: the K-indexed family of closed forms is *not*
provable by a single induction on K — each K needs explicit unfolding
of `2^K` to a concrete value (1, 2, 4, 8, 16, ...) so `simp` can
expand the range. A variable-K closed form would be:

```lean
uniformPLApprox K y = y / 2^K + (2 / 2^K) * (Σⱼ ∈ range (2^K - 1), relu(y - (j+1)/2^K))
```

which is essentially `uniformPLApprox_eq_plReluSum` followed by
unfolding. The variable-K form already exists; the K=0,1,2,3 specific
forms are *evaluated* presentations that `norm_num` can compute on.

What was surprising: at K=3 the explicit form has 7 relu terms in
the displayed closed-form, but the proof is the same length as K=2
(3 relus). The complexity is in the displayed form, not the proof
mechanism.

## In plain language
Picture tracing the smooth curved ramp of the parabola y = x² with a folding carpenter's rule made of straight segments joined by hinges. Each ReLU term is one hinge that lets the rule bend a little more steeply upward at a fixed spot, so the more hinges you add the more tightly the folded rule hugs the curve. This session writes down the exact bend pattern for the case with seven evenly spaced hinges (at 1/8, 2/8, ..., 7/8) and checks that at four of those hinge points the folded rule touches the true curve precisely, with no gap.
Analogy confidence: 85/100

## How this connects to the mass gap

Same chain. Today's K=3 confirming instances and closed form continue
the empirical foundation for the variable-K Yarotsky construction.
The path to `relu_squaring_of_yarotsky` (the headline) still requires
the interior `_at_knot K j` for j ∈ {2, ..., 2^K - 2}, then PL
uniqueness, then error bound, then composition.

## What should happen next

Continuing the loop, options for iter 6:

1. **Variable-K interior `_at_knot K j`** — the structurally novel piece.
   ~80-150 LOC. Needs an active-set list-to-Finset filter bridge.
2. **PL interpolant uniqueness** — independent of `_at_knot`. Could
   pivot to this if the active-set bridge cascades.
3. **Variable-K error bound** — depends on `_at_knot`.
4. **Headline composition** — depends on all of the above.

The interior `_at_knot K j` is the bottleneck. After 5 iterations of
boundary infrastructure (s377-381), the next iteration should attempt
either the active-set bridge (single component) or a structural
helper toward it.

### Predictions for next session

`yarotskyTerms_take_eq` or similar list-splitting helper: MEDIUM,
~30-50 LOC. Sets up the active-set bridge.

OR

`uniformPLApprox_at_knot K j` for interior j: MEDIUM-HARD, ~80-150 LOC.
Risky — first attempt without intermediate infrastructure may cascade.

## Open questions

The five-iteration arc s377-381 has accumulated 12 sorry-free lemmas
(7 boundary + 5 K=3 today) over ~200 LOC. Each iteration: one focused
target, one clean win. The pattern is sustainable. The question for
the next iteration: continue the K-axis (K=4 closed form + cases) or
pivot to the structurally-novel interior `_at_knot K j`?

The answer depends on cumulative loop budget, which is currently
"unknown" per the budget script. Continuing K-axis is safer; pivoting
is more leveraged.

---

## Sorry status changes
Scanner: 4 attackable + 3 stuck (permanent admissions) open, 792 done
(+5 sorry-free lemmas).

## Session audit (23 dimensions)
Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested clean.

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +48 lines (1 closed form + 4 K=3 specific cases + docstrings)

Total: 1 .lean file modified.

## Reference

- New lemmas:
  - `uniformPLApprox_three_eq` (K=3 closed form, line ~1924)
  - `uniformPLApprox_three_at_{two,three,four,six}_eighths` (lines 2113-2138)
- Build verified clean

## SVG

`JOURNAL/session-381.svg` — overlaid plot of y = x² with K=1, K=2, K=3
PL approximants superimposed; 4 green dots highlight today's K=3 knot
confirming instances; right side lists the closed-form sequence
K=0→1→2→3 and the four new K=3 specific cases.
