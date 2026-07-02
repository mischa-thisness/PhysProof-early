# Session 366 — 2026-04-30 (Path A iteration 1: variable-K knot value at y=0)

## Goal

After s359–365 closed the K=0/K=1/K=2 base cases of the
`uniformPLApprox_*_error_bound` ladder via case-split + AM-GM, the next
structural anchor is the variable-`K` proof. Heartbeat 140's open
wondering proposed two paths:

- **Path A:** prove `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`
  and inherit the existing `yarotskyApprox_error_bound`.
- **Path B:** direct case-split on `|x|/M ∈ [j/2^K, (j+1)/2^K]` for
  variable `j`.

Path A is preferred — it bridges to already-proved infrastructure
(`yarotskyApprox_error_bound`, s348 iter 4) and leverages PL-interpolant
uniqueness rather than re-doing the variable-`K` AM-GM.

The smallest tractable first step is the **left-knot identity**:
`uniformPLApprox K 0 = 0` for every `K : ℕ`. It mirrors the existing
`yarotskyApprox_at_zero` (line 1506).

**Outcome:** `uniformPLApprox_at_zero` proves sorry-free, ~32 LOC,
`@[simp]`. Build clean (8529/8529).

## What we proved

```lean
@[simp] lemma uniformPLApprox_at_zero (k : ℕ) : uniformPLApprox k 0 = 0
```

The proof is structurally clean once the s358 do-block trap is
navigated:

1. `unfold uniformPLApprox plReluSum`
2. `simp only [mul_zero, zero_add]` — handles the `let`-bound form
   that `rw` couldn't traverse.
3. `apply List.sum_eq_zero`; intro the outer-mapped real.
4. `obtain ⟨p, _, rfl⟩ := List.mem_map.mp hx` — destructures the
   ℝ × ℝ pair from the inner map.
5. `rcases List.mem_map.mp hp_mem with ⟨(j : ℝ), hj_mem, rfl⟩` —
   binder is ℝ because of the `(j : ℝ)` ascription in the original
   `uniformPLApprox` lambda.
6. `simp only [List.bind_eq_flatMap, List.mem_flatMap, …]
   at hj_mem` — extracts the underlying ℕ witness `n`
   from the do-block desugaring.
7. With `n : ℕ` in hand, `(n : ℝ) + 1 > 0`, hence threshold
   `((n:ℝ) + 1) / 2^k > 0`, hence `relu (0 - threshold) = 0`,
   hence the term vanishes.

## The do-block trap (s358 / heartbeat 140 confirmed)

When `uniformPLApprox`'s definition uses
`(List.range (2^k - 1)).map (fun j => (jumpAmount, ((j : ℝ) + 1) / n))`,
the `(j : ℝ)` ascription forces Lean's elaborator to infer `j : ℝ` for
the binder. To map a `List ℕ` through a `ℝ`-binder lambda, Lean inserts
an implicit `Nat.cast` over the input list — desugared as
`do let a ← List.range (2^k - 1); pure ↑a`.

Consequence at use-sites: `obtain ⟨j, _, rfl⟩ := List.mem_map.mp hx`
binds `j : ℝ`, not `j : ℕ`. To recover the ℕ witness, the
`flatMap_pure_eq_map` family of simp lemmas (`List.bind_eq_flatMap`,
`List.mem_flatMap`, `List.mem_singleton`, `List.pure_def`) must be
applied to the ℝ-membership hypothesis.

This is the s358 type-ascription-vs-coercion pattern, applied in s358
to `uniformPLApprox_scaled_pos_neg` step 2 (line ~2587). The s359
heartbeat carry-forward named the workaround as
**`flatMap_pure_eq_map` bridge**. Today's lemma is the third confirmed
instance of this pattern.

## Counts

- Open sorrys: 7 → 7 (unchanged — this is a new genuine helper, not a
  sorry retirement).
- Honest proved: 778 → 779 (one new `@[simp]` lemma).
- Build: clean (8529 jobs).

## In plain language
This session builds a bumpy stand-in for the smooth parabola y = x-squared by laying down a row of hinged ramps (ReLU units), each of which lies flat on the floor until you walk past its own hinge point and only then tilts up to add height. The lemma proves that right at the starting line (x = 0) every hinge still sits ahead of you, so all the ramps are flat and the total height is exactly zero — the piecewise stand-in touches the ground at the origin precisely where the true parabola starts. It nails down the leftmost pin of the folding contraption so the rest of the ramp ladder can be pinned to the real curve.
Analogy confidence: 88/100

## What should happen next

**Path A iteration 2:** `uniformPLApprox_at_one (k : ℕ) :
uniformPLApprox k 1 = 1` — the right-knot identity. Harder than y=0
because every relu fires (every threshold `< 1`), so the sum is
non-trivial:

- slope₀ · 1 = `1/2^k`
- offset terms: `(2/2^k) · Σⱼ relu(1 - (j+1)/2^k)
                = (2/2^k) · Σⱼ (1 - (j+1)/2^k)`
- Sum simplifies via `Finset.sum_range_id` (arithmetic series) to
  `(2^k - 1) / 2^k`.
- Total: `1/2^k + (2^k - 1)/2^k = 1`.

Estimated ~50 LOC. Same do-block-aware destructuring scaffold.

**Iteration 3:** `uniformPLApprox_at_knot (k : ℕ) (j : ℕ) (hj : j ≤ 2^k) :
uniformPLApprox k (j / 2^k) = j^2 / 4^k`. The general dyadic-knot
identity. Harder because the sum is parametrized — relus split into
"active for index < j" and "inactive for index ≥ j" cases.

**Iteration 4:** `uniformPLApprox K = yarotskyApprox K on [0,1]`
via PL-interpolant uniqueness (both functions are continuous PL
through the same dyadic knots).

**Iteration 5:** `uniformPLApprox_error_bound` via composition with
`yarotskyApprox_error_bound`, then `uniformPLApprox_error_bound_scaled`
in ~10 LOC, then headline `relu_squaring_of_yarotsky` in ~30 LOC.

## Reference

- New lemma: `uniformPLApprox_at_zero`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:1935`)
- Existing companion: `yarotskyApprox_at_zero` (line 1506)
- s358 do-block-aware destructuring pattern at line ~2587
  (`uniformPLApprox_scaled_pos_neg` step 2)
- Build verified clean.

## SVG

`JOURNAL/session-366.svg` — left panel renders y² overlaid with K=0/1/2/3
PL interpolants on `[0, 1]`, all converging at the highlighted (0, 0)
left knot (the structural fact this lemma confirms). Right panel shows
the proof structure (slope₀·0, threshold positivity, relu vanishing) and
the multi-iteration ladder toward Path A closure. Footer caption names
the do-block trap and the `flatMap_pure_eq_map` workaround.
