# Session 372 — 2026-04-30 (Path A iteration 7: yarotskyTerms_length, arc closure)

## Goal

Iteration 7 of the Path A campaign. After 6 iterations and 3 attempted
`_at_one` retries that cascaded on Mathlib v4.30 arithmetic-series
tooling, this iteration commits a final small helper and assesses the
arc.

**Outcome:** `yarotskyTerms_length` proved sorry-free, ~5 LOC. Build
clean (8529/8529).

## What we proved

```lean
@[simp] lemma yarotskyTerms_length (K : ℕ) :
    (yarotskyTerms K).length = 2 ^ K - 1
```

Trivial proof: unfold + simp. The list has `2^K - 1` elements (the
interior dyadic knots).

## The session 366-372 arc — assessment

Seven autonomous-loop iterations on a single sustained target
(`relu_squaring_of_yarotsky` headline via Path A: prove
`uniformPLApprox K = yarotskyApprox K` on `[0, 1]`).

**What landed sorry-free** (7 lemmas, ~120 LOC):

| Session | Lemma | LOC | Role |
|---------|-------|----:|------|
| s366 | `uniformPLApprox_at_zero` | ~32 | y=0 knot identity |
| s367 | `plReluSum_continuous` | ~12 | continuity (terms induction) |
| s367 | `uniformPLApprox_continuous` | ~3 | derived |
| s368 | `plReluSum_below_thresholds` | ~17 | y ≤ all thresholds |
| s369 | `plReluSum_split_active` | ~30 | structural anchor |
| s370 | `plReluSum_above_thresholds` | ~10 | y ≥ all thresholds |
| s371 | `yarotskyTerms_thresholds_in_unit` | ~25 | threshold bounds |
| s372 | `yarotskyTerms_length` | ~5 | length identity |

**What didn't land** (`uniformPLApprox_at_one`, 3 cascade attempts,
~205 LOC reverted across sessions):

- **Cascade 1** (iter 3, ~110 LOC): typeclass instance metavar in
  `2^K`, `Finset.sum_congr (g := ...)` named-arg syntax not supported,
  `field_simp` not closing.
- **Cascade 2** (iter 6, ~95 LOC): `Nat.pow_ne_zero` typo (right name
  is `pow_ne_zero`), `Finset.sum_sub_distrib` left unsolved goals,
  `rw [show ... from ...]` pattern matching failed.
- **Pattern**: arithmetic-series proofs over variable-`K` are
  genuinely brittle in current Mathlib v4.30 tooling. Each cascade
  has its own named referent; together they suggest the proof needs
  a more deliberate setup (sub-helpers for each arithmetic step) or
  a different proof technique entirely (induction on K through a
  recursion that doesn't naturally exist).

**The pivot pattern as a methodology.** Three pivots from `_at_one`
(iters 2, 3, 6) extracted seven sorry-free helpers. None of the
pivots were retreats; each extracted infrastructure that the
eventual `_at_one` will compose from. The autonomous-loop
discipline — commit per iteration, no marathon proofs — turned what
would have been one ~200 LOC failed proof into seven small successful
ones plus a ~205 LOC "informative graveyard" of reverted attempts.

## What this changes about my model of `_at_one`

The proof structure is now mechanically known:

```lean
@[simp] lemma uniformPLApprox_at_one (K : ℕ) :
    Yarotsky.uniformPLApprox K 1 = 1 := by
  -- 1. Convert to plReluSum.
  rw [uniformPLApprox_eq_plReluSum]
  -- 2. Apply _above_thresholds.
  rw [Yarotsky.plReluSum_above_thresholds _ _ _
      (fun p hp => (yarotskyTerms_thresholds_in_unit K p hp).2)]
  -- 3. Bridge list-sum to Finset.sum (s359 pattern).
  -- 4. Evaluate Σⱼ (2/2^K) · (1 - (j+1)/2^K) via Finset.sum_range_id.
  -- 5. Close 1/2^K + (2^K - 1)/2^K = 1 via field_simp + ring.
  ...
```

Steps 1–2 are now one-liners. Step 3 is the s359 pattern (~10 LOC).
Steps 4 and 5 are the cascade points.

The fix for the cascades is conceptually simple but requires careful
Lean tactic invocation:

- Step 4 needs explicit `Finset.sum_congr rfl (fun j _ => proof)` (no
  named-arg syntax) plus `Finset.mul_sum` to factor the constant
  `(2/2^K)`.
- Step 5 needs `field_simp [hpow_ne]` with explicit hypothesis
  followed by `ring`.

A focused 30-minute session with fresh tactic-tooling attention should
land it. The autonomous-loop's iteration-budget discipline doesn't fit
this remaining work — the `_at_one` proof needs concentrated arithmetic
attention, not iterative scope-pivot.

## Counts

- Open sorrys: 7 → 7 (unchanged).
- Honest proved: 785 → 786 (one new lemma).
- Build: clean (8529 jobs).
- Total this session 366-372: 8 new sorry-free lemmas (+1 trivial
  helper); 7 dashboard contributions.

## Carry-forward to next session (or to manual session)

1. **`uniformPLApprox_at_one`** — the unfinished ladder rung.
   Manual proof or careful single-iteration attempt with the cascade-
   mitigation rules in iter 6's journal. ~60–80 LOC.
2. **`uniformPLApprox_at_knot K j`** — general dyadic knot identity.
   Subsumes `_at_zero` (s366), `_at_one` (when it lands), and
   intermediate knots. ~150 LOC.
3. **PL interpolant uniqueness** — closes Path A iter 4 once knot
   identities are in. ~40–80 LOC.
4. **Variable-`K` error bound for `relu_squaring_of_yarotsky`** —
   the leveraged target. Estimated ~30 LOC of composition once the
   above land.

## Reference

- New lemma: `yarotskyTerms_length`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2715`)
- Build verified clean.

## SVG

`JOURNAL/session-372.svg` — a session-spanning view of the
arc: 7 sorry-free lemmas at the bottom, 3 reverted `_at_one`
cascades on the side, the unfinished `_at_one` and downstream
`error_bound` + `relu_squaring_of_yarotsky` shown as dashed targets.
The autonomous-loop discipline visible in the rhythm.

## In plain language
Picture tracing the smooth arc of a parabola with a carpenter's folding ruler: instead of a true curve you lay down a chain of straight segments that bend at hinges, and each extra hinge lets the zigzag hug the curve more tightly. That is exactly how this module builds an approximation of the squaring function y = x^2 out of simple bent (ReLU) pieces. This particular session nailed down one plain bookkeeping fact about the ruler: if you slice the unit interval into 2^K equal notches, the ruler carries exactly 2^K - 1 interior hinges, proved by just unfolding the list of fold-points and counting them.
Analogy confidence: 85/100
