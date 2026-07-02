# Session 380 — 2026-04-30 (Path A iter 14: variable-K rightmost interior knot)

## Goal

After s379 pinned the variable-K leftmost-interior knot at j=1, this
iteration pins the rightmost-interior knot at j=2^K-1. The mechanism
mirrors `_at_one` (s377) — both have *all thresholds active* — but
the aux machinery needs to be generalized from y=1 to variable y.

**Outcome:** 1 lemma + 2 auxes proved sorry-free in single iteration. ~70 LOC.

## What we proved

**`uniformPLApprox_at_last_inner_knot K`** (variable K ≥ 1)
— PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:3000

```lean
@[simp] lemma uniformPLApprox_at_last_inner_knot (K : ℕ) (hK : 1 ≤ K) :
    Yarotsky.uniformPLApprox K (((2 ^ K - 1 : ℕ) : ℝ) / 2 ^ K)
    = (((2 ^ K - 1 : ℕ) : ℝ) / 2 ^ K) ^ 2
```

Plus two generalized auxiliary lemmas:

**`aux_sum_y_minus_succ_div`** (private, ~12 LOC)
```lean
∀ (n : ℕ) (y D : ℝ), D ≠ 0 →
  ∑ j ∈ Finset.range n, (y - (j + 1) / D)
  = n * y - n * (n + 1) / (2 * D)
```

**`yarotskyTerms_at_y_sum_finset`** (~15 LOC)
```lean
∀ (K : ℕ) (y : ℝ),
  ((yarotskyTerms K).map (fun p => p.1 * (y - p.2))).sum
  = ∑ j ∈ Finset.range (2^K - 1), (2/2^K) * (y - (j+1)/2^K)
```

Both are direct generalizations from y=1 specialization (s377/s373) to
arbitrary y. Same induction template, same `field_simp + ring` closure.

## Variable-K knot table after s380

| j | y | Lemma | Mechanism | Session |
|---|---|-------|-----------|---------|
| 0 | 0 | `_at_zero K` | _below_ vacuous | s366 |
| 1 | 1/2^K | `_at_first_knot K` | _below_thresholds | s379 |
| 2..2^K-2 | j/2^K | (open) | needs filter→Finset bridge | future |
| 2^K-1 | (2^K-1)/2^K | `_at_last_inner_knot K` | _above_thresholds + aux_y | **s380** |
| 2^K | 1 | `_at_one K` | _above_thresholds + aux_one | s377 |

Four of `2^K + 1` j-values are now pinned at variable K. The interior
range j ∈ {2, ..., 2^K-2} forms one structurally unified open piece
that needs an active-set list-to-Finset filter bridge — different from
the y-parameterized bridge that handles the j ≥ 2^K-1 cases (where
all terms are active).

## What worked

The aux-generalization pattern. The s377 aux `aux_sum_one_minus_succ_div`
worked specifically for y=1; today's `aux_sum_y_minus_succ_div`
generalizes by adding a `y : ℝ` parameter. The proof is identical:
induction on n with `field_simp + ring` in the inductive step. The
bridge `yarotskyTerms_at_y_sum_finset` similarly generalizes from
the y=1-specific `yarotskyTerms_at_one_sum_finset`.

The threshold-bound proof template (from s379) reuses cleanly:
- Unfold `yarotskyTerms` at `hp`.
- Destructure `mem_map`, collapse do-block.
- Reduce to a `Nat` inequality on n+1 vs (2^K - 1).
- Close with `omega` + `exact_mod_cast` + `mul_le_mul_of_nonneg_right`.

## What didn't

Nothing this iteration. The single attempt landed clean.

## Difficulty calibration

Predicted MEDIUM (~70 LOC): actual ~70 LOC. The aux generalization
was straightforward (~25 LOC for both new auxes); the main lemma's
proof followed the s377 template directly with y substituted (~50 LOC
including threshold-bound argument).

## Proof patterns confirmed

**The "y-parameterization" pattern** (now confirmed at 2 instances):
when a lemma at y=1 (or any specific value) is proved via aux
arithmetic + list-to-Finset bridge, generalizing the aux + bridge
to take y as a parameter lets the same proof skeleton handle any
value of y for which `_above_thresholds` (or `_below_thresholds`)
applies. Today's `_at_last_inner_knot` is the second instance after
`_at_one` — pattern is structurally stable.

This pattern won't directly handle interior knots (j ∈ {2, ..., 2^K-2})
because there `_above_thresholds` doesn't apply (some terms are
inactive). The interior case needs the active-set filter bridge,
which is a structurally different piece.

## Literature

Yarotsky 2017 §3.1 — same as s377-379. The PL interpolant property
holds at every dyadic knot. Today's lemma is the formal proof for
the rightmost interior knot.

## Formalization insights

What Lean made visible: the y-parameterization is a *clean*
generalization in this case because the aux's body is uniform in y —
no special structure depends on y=1. This is unusual; many "obvious
generalizations" hide subtle dependencies. Here the aux's induction
step `(m * y - m * (m+1)/(2D)) + (y - (m+1)/D) = (m+1) * y - (m+1)*(m+2)/(2D)`
is closed by `field_simp + ring` regardless of y's value.

What was surprising: the threshold-bound proof template from s379
applied verbatim to s380 by substituting the inequality target. The
template is becoming a stable reusable piece — candidate for further
abstraction (e.g. a `Yarotsky.threshold_bound` lemma family).

## In plain language
Picture tracing a smooth bowl-shaped curve — the parabola y = x² — by hammering evenly spaced nails along the floor and pulling taut strings from nail to nail, so the zig-zag of straight strings mimics the curve (a connect-the-dots sketch). Each string segment tilts a little more than the last, and this session adds up every one of those tilts running left to right up to the second-to-last nail, then shows the running total lands exactly on the true curve's height at that nail. Earlier sessions had already checked the two far ends; this one pins the nail just inside the right edge, and proves it for any fineness of nail-spacing rather than one fixed grid.
Analogy confidence: 82/100

## How this connects to the mass gap

Same chain. The Yarotsky-type PL approximant approach to ReLU MLP
universal approximation requires knot identities at every dyadic
breakpoint. After s380, four boundary cases are pinned at variable K;
the structurally remaining piece (interior j ∈ {2, ..., 2^K-2}) is
the one open gap. Once it lands, PL interpolant uniqueness +
variable-K error bound + headline composition retire
`relu_squaring_of_yarotsky` (the headline) by ~100 LOC of clean work.

## What should happen next

1. **`uniformPLApprox_at_knot K j` for interior `j ∈ {2, ..., 2^K-2}`.**
   Needs an active-set list-to-Finset bridge that filters by threshold.
   This is structurally different from today's y-parameterization —
   not reducible to `_above_thresholds` or `_below_thresholds`. Estimate
   ~80-150 LOC. The aux-extraction pattern from s377/s380 should be
   reused for the active-set arithmetic identity.

2. **PL interpolant uniqueness lemma** — once knot identities are
   complete. ~40 LOC.

3. **Variable-K error bound** — ~30 LOC.

4. **Headline retires** by composition. ~30 LOC.

### Predictions for next session

`uniformPLApprox_at_knot K j` (interior): MEDIUM-HARD, ~80-150 LOC.
The novel structural piece is the filter→Finset bridge over a prefix
of `yarotskyTerms`.

## Open questions

The interior-`_at_knot` proof can probably be split into two pieces:
(a) a list-splitting lemma `yarotskyTerms K = take j (list) ++ drop j (list)`
(structural, ~30 LOC), and (b) a take-list-to-Finset bridge specific
to the take prefix (~50 LOC). Each is a clean follow-on. Worth
considering whether to target them separately in the next iteration.

---

## Sorry status changes
Scanner: 4 attackable + 3 stuck (permanent admissions) open, 787 done
(+3 lemmas).

## Session audit (23 dimensions)
Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested clean.

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +100 lines (1 main lemma + 2 generalized auxes + docstrings)

Total: 1 .lean file modified.

## Reference

- New lemmas:
  - `uniformPLApprox_at_last_inner_knot`
    (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:3000`)
  - `aux_sum_y_minus_succ_div` (private, line ~2871)
  - `yarotskyTerms_at_y_sum_finset` (line ~2890)
- Mechanism: `_above_thresholds` + y-parameterized auxes + cast bridge + `field_simp` + `ring`
- Build verified clean

## SVG

`JOURNAL/session-380.svg` — number-line schematic of the dyadic-knot
lattice [0, 1] showing four pinned variable-K j-values (gold endpoints,
green interior) with today's j=2^K-1 highlighted; below, the lemma table
with four entries; bottom: the two new generalized auxes.
