# Session 361 — 2026-04-29 (Step B closure: matrix-form encoding equivalence theorem)

## Goal

Session 360 landed Step B foundations: the four matrix definitions
(`yarotskyMLP_W₁/b₁/W₂/b₂`), the Fin-sum form
(`yarotskyMLP_apply_eq_finSum`), and the index equivalence
(`yarotskyMLPIndexEquiv : Fin (2^K) × Fin 2 ≃ Fin (2 · 2^K)`). The
remaining piece — the equivalence theorem
`yarotskyMLP_apply_eq_uniformPLApprox` — was the next-iteration carry-forward.
A first attempt in s360 hit Lean elaborator friction on the (k, 1) sign
branch.

**Outcome:** Step B is closed. The equivalence theorem lands sorry-free
in ~80 LOC across three resolver lemmas, an inner-sum reduction, and the
main 8-step proof. The headline `relu_squaring_of_yarotsky` is now one
step away — Step C (the variable-`K` error bound) is the only remaining
non-composition piece.

## What we proved

**Three resolver lemmas** (~10 LOC each):
- `yarotskyMLP_W₁_at`: `W₁` at `yarotskyMLPIndexEquiv (k, s)` resolves to
  `if s.val = 0 then 1 else -1`. Uses `omega` to reduce `(2k+s) % 2 = s.val`
  for `s : Fin 2`.
- `yarotskyMLP_b₁_at`: `b₁` at the equiv-mapped index resolves to
  `-(k.val : ℝ) / 2^K * M`. Uses `omega` for `(2k+s) / 2 = k.val`.
- `yarotskyMLP_W₂_at`: `W₂` at the equiv-mapped index resolves to
  `if k.val = 0 then M/2^K else M·2/2^K`. Uses the same Nat reduction.

These three lemmas isolate the matrix-resolution step from the sum-manipulation
step. They were the missing piece in s360's first attempt — without them,
the inline `simp only [yarotskyMLP_W₁, ...]` couldn't reduce the
`if s.val = 0` ifs because the simp lemma list didn't include
`(1 = 0) = False` as a numeric equality.

**Inner-sum reduction** (`yarotskyMLP_inner_sum_eq`, ~25 LOC):
For each knot `k : Fin (2^K)`, the inner `Fin 2` sum collapses to
`(if k.val = 0 then M/2^K else M·2/2^K) · (relu(x − thr·M) + relu(−x − thr·M))`
where `thr = k.val / 2^K`. Uses `Fin.sum_univ_two` to expand `(k, 0) + (k, 1)`,
then the resolver lemmas to evaluate matrix entries, then `ring` to combine.

**The equivalence theorem** (`yarotskyMLP_apply_eq_uniformPLApprox`, ~50 LOC):
The 8-step structural composition:

1. `rw [yarotskyMLP_apply_eq_finSum, uniformPLApprox_scaled_pos_neg_finset M hM K x]`
2. `rw [← (yarotskyMLPIndexEquiv K).sum_comp _]` (re-index the Fin sum
   via Equiv.sum_comp)
3. `rw [Fintype.sum_prod_type]` (split the product sum into double sum)
4. `simp_rw [yarotskyMLP_inner_sum_eq M K x]` (collapse inner Fin 2 per knot)
5. `rw [Fin.sum_univ_eq_sum_range fun k : ℕ => ...]` (outer Fin to range,
   with explicit function so Lean can match the `f ↑i` pattern)
6. `Finset.sum_range_succ'` to peel off the slope-0 knot `k = 0` from the
   front
7. `rw [Nat.succ_sub_one, add_comm]` to align `n.succ - 1 = n` and commute
   the slope-0 term to match the RHS layout
8. `Finset.sum_congr` + `if_neg (Nat.succ_ne_zero k)` + `push_cast` + `ring`
   to match the offset coefficients (`M·2/2^K = M·(2/2^K)`).

## Patterns earned

- **Matrix-equivalence-via-resolver-lemmas pattern.** When a matrix
  definition uses `if-then-else` on `i.val % 2`, `i.val / 2`, etc.,
  proving `(matrix at equiv-mapped index) = (clean form)` as separate
  resolver lemmas (one per matrix entry) cleanly handles the
  simp-elaborator friction on the sign-bit branches. Without them, the
  inline `simp only [yarotskyMLP_*, ...]` can't reduce `(if 1 = 0 then ...)`
  because numeric equality isn't a default simp rewrite.

- **`Fin.sum_univ_eq_sum_range` requires explicit function argument.**
  The Mathlib pattern `∑ i, f ↑i = ∑ i ∈ Finset.range n, f i` requires
  Lean to infer `f` from the goal. When the function uses `↑i` inside
  conditionals, Lean's pattern matching can fail. Provide the function
  explicitly: `rw [Fin.sum_univ_eq_sum_range fun (k : ℕ) => ...]`.

- **`Finset.sum_range_succ'` peels from the front.** Where
  `Finset.sum_range_succ` peels the *last* term `f n` from
  `∑ i ∈ Finset.range (n+1), f i`, the primed variant peels the *first*
  term `f 0` and shifts indices: `∑ i ∈ Finset.range (n+1), f i =
  (∑ i ∈ Finset.range n, f (i+1)) + f 0`. Useful for splitting off a
  "base case" term from a parametric sum.

## Counts

- Open sorrys: 7 → 7 (unchanged; this iteration adds new theorems, no closures)
- Honest proved: 778 → 783 (5 new sorry-free declarations: 3 resolver lemmas
  + inner_sum_eq + main theorem)
- Build: 8529 jobs clean.

## Carry-forward to next session

**Step C: variable-`K` error bound theorem** (multi-iteration, MEDIUM-HARD,
~200-300 LOC).

Statement (proposed):
```
lemma uniformPLApprox_error_bound_scaled (M : ℝ) (hM : 0 < M) (K : ℕ)
    (x : ℝ) (hxM : |x| ≤ M) :
    |M^2 * Yarotsky.uniformPLApprox K (|x|/M) - x^2| ≤ M^2 / 4^(K+1)
```

Proof strategy (s355 / s358 carry-forward):
- Case split on which subinterval `|x|` lies in: `|x| ∈ [j/2^K · M, (j+1)/2^K · M]`
  for `j ∈ {0, 1, …, 2^K − 1}`.
- On each subinterval, `uniformPLApprox K (|x|/M)` is linear (the PL
  interpolant of `(·)²` between two knots).
- The error `M² · linear − x² = (M·|x|/2^K... wait let me re-derive)`.
  More carefully: let `y = |x|/M ∈ [j/2^K, (j+1)/2^K]`. Then
  `M² · uniformPLApprox K y − x² = M² · (linear in y on subinterval) − M²·y²`
  = `M² · (linear − y²)`. The error `linear − y²` on a subinterval of
  width `1/2^K` is a quadratic with zeros at the endpoints, so AM-GM
  caps it by `(1/2^K)² / 4 = 1/4^(K+1)`. Multiply by `M²` to get
  `M²/4^(K+1)`.
- Variable-`K` case split is the hard part — likely needs `Nat.find` or
  a clever `Finset.exists_le` use.

After Step C lands, the headline `relu_squaring_of_yarotsky` retires in
`~30 LOC` of composition:

```lean
theorem relu_squaring_of_yarotsky (M : ℝ) (k : ℕ) (hM : 0 < M) :
    ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin 1) ℝ) (b₁ : Fin m → ℝ)
      (W₂ : Matrix (Fin 1) (Fin m) ℝ) (b₂ : Fin 1 → ℝ),
      ∀ x : ℝ, |x| ≤ M →
        |reluMLP W₁ b₁ W₂ b₂ (fun _ => x) 0 - x^2| ≤ 2^(-(2 * k : ℤ)) * M^2 := by
  -- Convention: headline's k = K + 1 (where K is uniformPLApprox depth).
  -- For headline's k = 0, output is constant 0; pick K = 0 trivially.
  rcases k with _ | K
  · -- k = 0: bound is M²; trivial MLP outputting 0.
    sorry
  · -- k = K + 1: use yarotskyMLP K
    refine ⟨2 * 2^K, yarotskyMLP_W₁ K, yarotskyMLP_b₁ K M,
            yarotskyMLP_W₂ K M, yarotskyMLP_b₂ K, ?_⟩
    intro x hxM
    rw [yarotskyMLP_apply_eq_uniformPLApprox M hM K x]
    -- Apply Step C error bound
    sorry
```

## Reference

- New theorem: `yarotskyMLP_apply_eq_uniformPLApprox`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2543`)
- Three resolver lemmas: lines 2487-2521
- Inner-sum reduction: `yarotskyMLP_inner_sum_eq` (line 2528)
- Build verified: 8529 jobs clean, headline relu_squaring_of_yarotsky
  remains the only open sorry in NeuralApproximation.lean.

## SVG

`JOURNAL/session-361.svg` — three-band composition: resolver lemma
columns on the left feeding into the central 8-step proof trunk, with
the convergence point on the right showing the final equality
`reluMLP yarotskyMLP_… = M² · uniformPLApprox K (|x|/M)` and pointing
forward to Step C.

## In plain language
Picture approximating the curve y = x² by driving a row of evenly spaced pegs into a board and stretching straight lines between neighboring pegs — a connect-the-dots outline that hugs the parabola. Now picture a little machine wired up from a fixed panel of switches (the four weight tables of a ReLU neural net). This session proves that when the switches are set exactly as specified, the machine traces the identical connect-the-dots outline, peg for peg. Most of the labor is a decoding step: the switch panel stores its settings in a scrambled slot order, so three helper lemmas first read off which peg and which of its two ramp units each numbered slot actually controls before the machine's output and the outline can be shown equal.
Analogy confidence: 80/100
