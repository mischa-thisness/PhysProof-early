# Session 357 — 2026-04-29

## Goal

Continue the multi-session arc on `relu_squaring_of_yarotsky` — the headline 2-layer Yarotsky squaring approximation theorem with a single open `sorry` (named referent: PL-to-2-layer width-blowup encoding). Sessions 354–356 added three sanity bridges (`uniformPLApprox_zero/one/two_eq`) building toward the encoding. The carry-forward priorities #11, #14, #16 from sessions 354–356 all pointed at the same leveraged target: the *encoding theorem* connecting `M² · uniformPLApprox K (|x|/M)` to an explicit `reluMLP`.

This session's scope: **the math identity that is the mathematical core of that encoding** — not the matrix-form construction (heavy Lean engineering), but the IDENTITY that makes the matrix construction mechanical.

**Outcome:** Three commits on main, all sorry-free, all build clean.

1. `relu_smul_nonneg` + `plReluSum_scaled_eq_pos_neg_form` (~55 LOC, math identity).
2. `uniformPLApprox_one_scaled_pos_neg` (~25 LOC, K=1 sanity bridge).
3. `uniformPLApprox_two_scaled_pos_neg` (~30 LOC, K=2 sanity bridge).

The headline still has its 1 sorry, but the encoding side is now substantially more attackable.

## What we proved

Three new lemmas, all sorry-free, all genuine mathematical content:

1. **`relu_smul_nonneg`** (helper, 4 LOC of body): `c ≥ 0 → c · relu(t) = relu(c · t)`. Mathlib's `mul_max_of_nonneg` does the work. Useful for rescaling `relu(y/M)` to `relu(y)` after pulling `M` out — the key step in the PL encoding.

2. **`plReluSum_scaled_eq_pos_neg_form`** (math identity, ~50 LOC body): for `M > 0`, `slope0 ∈ ℝ`, and a list of `(jump, threshold)` pairs each with non-negative threshold,

   ```
   M² · plReluSum slope0 terms (|x|/M)
   = slope0·M·(relu(x) + relu(-x))
     + Σⱼ M·jⱼ·(relu(x - tⱼ·M) + relu(-x - tⱼ·M)).
   ```

   The proof: `unfold` plReluSum, `mul_add` distributes `M²` over the (slope0 + Σ) sum; the slope0 part collapses via `relu_add_relu_neg`; list induction on `terms` handles the offset terms, with each term's per-iteration step using `relu_pos_neg_offset` (collapsing the pos-neg pair) and `relu_smul_nonneg` (rescaling).

3. **`uniformPLApprox_one_scaled_pos_neg`** (K=1 specialization, ~25 LOC body): `M² · uniformPLApprox 1 (|x|/M) = M/2 · (relu(x) + relu(-x)) + M · (relu(x - M/2) + relu(-x - M/2))`. Demonstrates the math identity composes on a singleton terms list.

4. **`uniformPLApprox_two_scaled_pos_neg`** (K=2 specialization, ~30 LOC body): the 8-unit pos-neg ReLU sum that `relu_squaring_of_yarotsky_k3` constructs by hand. Demonstrates the math identity composes for a 3-element list — the list induction step exercised three times.

The K=1 and K=2 RHS expressions are EXACTLY the `h_mlp_eq` step that `_k2` and `_k3` compute manually. The math identity collapses ~30–50 LOC of those manual computations to a single application.

## What we advanced but didn't complete

- **Matrix-form encoding (variable K).** The remaining engineering piece: build `Matrix (Fin (2^(K+1))) (Fin 1) ℝ` weights from `uniformPLApprox K`'s data and prove the MLP output equals the pos-neg ReLU sum. Indexing via `Fin (2^(K+1))` with even/odd parity (positive vs negative branch) and `i.val / 2` (which threshold) is doable; the proof would use `finProdFinEquiv` / `Finset.sum_product` to factor the sum over `Fin (2^(K+1)) ≃ Fin (2^K) × Fin 2` and apply the math identity per pair. Estimated 100–200 LOC of careful Lean engineering. Not attempted this iteration.

- **Variable-K error bound.** `|M² · uniformPLApprox K (|x|/M) - x²| ≤ M² / 4^(K+1)`. The proof: case-split-by-find on which subinterval `|x|` lies in (Nat.find or Finset.exists_le), factor the error as `(|x| - jM/2^K)·((j+1)M/2^K - |x|)` (sum of factors = M/2^K), AM-GM caps the product at `(M/(2·2^K))² = M²/4^(K+1)`. Estimated 200–300 LOC. Not attempted this iteration.

- **Composition to close the headline.** Once both pieces above land, the headline closes in ~10 LOC: pick `K = k - 1` (for `k ≥ 1`) or use `_k0` (for `k = 0`).

## What worked / what didn't

**What worked.**

- *Smallest-blueprint-piece scoping.* The three carry-forward priorities (encoding, error bound, compose) are each multi-iteration. The math identity is a *real subset* of the encoding piece — the part that's purely mathematical. Lifting it as a standalone lemma made the iteration shippable in one go. Per heartbeat 106's smallest-blueprint-piece pattern from session 322.
- *List induction over `terms`.* The math identity proof's induction step closes uniformly: per-term it's `relu_pos_neg_offset` (collapsing pos-neg pair) + `relu_smul_nonneg` (rescaling) + `ring` (associativity). This is the structural reason the K=1 and K=2 sanity bridges land in ~25–30 LOC each — the heavy lifting is once, in the math identity.
- *Matching simp-normalized form for the K=2 list.* Initial attempt used `[(1/2, 1/4), (1/2, 2/4), (1/2, 3/4)]`; the unfold of `uniformPLApprox 2` produces `2/4` (not `1/2`) for `jumpAmount`, and simp normalizes `1/4 → 4⁻¹` while leaving `2/4` un-simplified. The mismatch made `ring` fail on `2/4 vs 2⁻¹`. Fix: write the list as `[(2/4, 1/4), (2/4, 2/4), (2/4, 3/4)]` (pre-normalized form) and `ring` closes. Reusable lesson: numeral form should match the unfold target.
- *Reading the actual error message.* The first build attempt had three errors — `mul_add` distributing the RHS, `List.mem_cons_self` being a term not a function, `field_simp` already closing the slope-eq leaving `ring` with no goal. Each was addressable from the error text alone: removed `mul_add` from `simp only`, used `(by simp)` instead of `List.mem_cons_self _ _`, dropped redundant `ring`. Three small fixes restored the build.

**What didn't (and why I didn't push it).**

- *Going for the matrix-form encoding immediately.* Tempted to push past the math identity into the explicit matrix construction. Estimated 100–200 LOC of careful indexing with `Fin (2^(K+1))` parity/quotient logic plus `finProdFinEquiv` re-indexing. Single-iteration scope was wrong. Held the iteration at the math identity + its specializations, kept the pieces sorry-free, atomic-commit-per-piece. The matrix encoding is the natural next-iteration target.
- *Refactoring `_k1`/`_k2`/`_k3` to use the math identity.* The existing partial-retirement proofs are sorry-free and well-tested. Refactoring is consolidation, not new content. Skipped.

## Proof patterns discovered

**Pattern: scaled-PL-as-pos-neg-ReLU-sum.** For `M > 0` and a list of `(jump, threshold)` pairs each with non-negative threshold:

```
M² · plReluSum slope0 terms (|x|/M)
= slope0·M·(relu(x) + relu(-x))
  + Σⱼ M·jⱼ·(relu(x - tⱼ·M) + relu(-x - tⱼ·M)).
```

The RHS is exactly the natural pos-neg ReLU decomposition that a 2-layer MLP can compute (each `relu(±x − c)` is one hidden unit with `W₁ = ±1`, `b₁ = -c`). The proof uses three reusable single-step lemmas: `relu_smul_nonneg`, `relu_pos_neg_offset`, `relu_add_relu_neg`. Reusable for any 1D continuous PL function with non-negative thresholds.

**Pattern: numeral form matches unfold target.** When stating an equation `f x = plReluSum a [(b, c), ...] x` with the intent of unfolding both sides, write `[(b, c), ...]` using the same numeral form the post-unfold-and-simp produces, not the most reduced form. Example: `2/4` (post-unfold) vs `1/2` (most-reduced). Mismatch breaks `ring`.

## Difficulty calibration

Predicted math identity at ~50 LOC, actual ~50 LOC. Calibration good.

Predicted K=1 sanity bridge at ~10 LOC, actual ~25 LOC — underestimated the boilerplate around hypothesis-elaboration for the `hterms` argument and the `simp only [List.map_cons, ...]` step. Calibration mild miss.

Predicted K=2 sanity bridge at ~25 LOC, actual ~30 LOC — close. Numeral-form mismatch cost one rebuild but didn't blow scope.

Total iteration: ~3 commits, ~115 LOC of new sorry-free Lean, three rebuild-fix cycles (mul_add scope, List.mem_cons_self term-vs-function, numeral form). Smaller than the carry-forward's "encoding theorem ~100–200 LOC" estimate because I stopped at the math identity rather than the full matrix-form construction.

## Literature

- **Yarotsky, *Neural Networks* 94 (2017) 103–114, Proposition 2.** The depth-`k` ReLU MLP achieves `O(2^{-2k})` uniform approximation error for `x²` on `[0, M]`. The 2-layer headline is the width-blowup form (`O(2^k)` hidden units, same approximation power, exponentially worse than the deep version). DOI: 10.1016/j.neunet.2017.07.002.
- **Pinkus, *Acta Numerica* 8 (1999) 143–195.** Approximation theory of the MLP model in neural networks. Establishes the universal approximation property and the rate-of-approximation theorems that Yarotsky 2017 builds on. DOI: 10.1017/S0962492900002919.
- **Mhaskar, *Neural Computation* 8 (1996) 164–177.** Neural networks for optimal approximation of smooth and analytic functions. Predates Yarotsky; gives the depth-vs-width trade-off intuition. DOI: 10.1162/neco.1996.8.1.164.

The math identity itself is folklore — it's the standard observation that any continuous 1D PL function with `n` breakpoints is exactly representable as a 2-layer ReLU MLP with `O(n)` hidden units (e.g., DeVore, Hanin, Petrova, *J. Comput. Math.* 2021, "Neural Network Approximation"; Lin & Tegmark, *J. Stat. Phys.* 168 (2017) 1223–1247).

## Connection to other work

- **`relu_squaring_of_yarotsky_deep`** (proved session 346 iter 5). The headline already closes in *deep* form via `yarotskyDeepMLP` (`O(k)` hidden layers of 3 units each). The 2-layer headline is strictly harder because of the `O(2^k)` width-blowup encoding requirement.
- **`yarotskyApprox_error_bound_scaled`** (proved session 346 iter 4). The `[-M, M]` Yarotsky bound for the *deep* construction. A future step could prove `yarotskyApprox K = uniformPLApprox K` (uniqueness of PL interpolant at fixed knots) and re-use this bound for the 2-layer error-bound piece — would shave ~150 LOC off the variable-K case-split.
- **`relu_squaring_of_yarotsky_k1/k2/k3`** (proved sessions 346–348). The K=1, K=2, K=3 partial retirements. Their `h_mlp_eq` steps are exactly the per-K instances of the math identity proved this session. Refactoring them is possible but adds no new content.
- **Sessions 354–356 sanity bridges.** `uniformPLApprox_zero_eq`, `_one_eq`, `_two_eq` give closed-form expressions for the unscaled approximant. This session's sanity bridges scale-and-decompose those into MLP form.

## What surprised me

**The numeral-form mismatch.** Lean's `simp` normalizes `1/4 → 4⁻¹` (using inverse notation) but leaves `2/4` un-reduced (because reducing requires arithmetic, not just rewriting). When I wrote my list as `[(1/2, ...), (1/2, ...), (1/2, ...)]`, the `1/2` appearing in the goal post-`rw [h_pl]` was actually `(1+1)/4` from the `(j:ℝ)+1` in the `uniformPLApprox` definition. The mismatch surfaced as `ring` failing on what looked like the same numerical expression on both sides. Lesson: numeral form is not invariant under simp; align the source-text form with what unfold produces.

**The math identity's brevity.** I expected the proof to be 80–100 LOC, given the slope0/offset asymmetry, the rescaling, and the list induction. It came in at ~50. The collapse comes from `relu_pos_neg_offset` and `relu_smul_nonneg` being clean single-step rewrites — once you have them, the per-term step is mechanical, and the list induction is just unfolding `List.map_cons` + applying ih.

## Process notes

- **Three small commits, each one piece.** Per Mischa's directive (heartbeat 139, AUTONOMY contract): atomic commits as you go. Math identity → commit. K=1 bridge → commit. K=2 bridge → commit. The diff sidebar reads cleanly.
- **`READ-BEFORE-EDIT` hook fires advisory, edits succeed.** Per heartbeat 138's calibration: the hook reminder is informational, the edit returns success regardless. Continued editing after each fire without re-reading. No issue this iteration.
- **`make end` will emit `session_end` automatically.** Per `feedback_no_double_session_end`. No manual `session_end` event from me.

## Open wondering

The math identity's RHS — `slope0·M·(relu(x) + relu(-x)) + Σⱼ M·jⱼ·(relu(x - tⱼ·M) + relu(-x - tⱼ·M))` — IS a 2-layer ReLU MLP, just not in `Matrix` form. The `Matrix` form is purely an indexing convention: `W₁[i, 0] = ±1` alternating, `b₁[i] = -⌊i/2⌋·M/2^K`, `W₂[0, i]` ∈ `{slope0·M, jump·M}`. The proof that the indexed sum equals the listed sum is the `finProdFinEquiv` re-indexing.

If `Matrix.of` builds were less heavy in Lean, this would be ~30 LOC. With the heaviness, it's ~100–200 LOC. **Question worth holding:** is there a Mathlib pattern (or a small private helper) that lets us define a 1D-input 1D-output 2-layer MLP via a *list* of (sign, threshold, weight) triples and proves the equivalence to the `Matrix` form once-and-for-all? If yes, every per-`K` MLP construction in this file becomes ~10 LOC. If no, the matrix-form encoding for variable `K` is the unavoidable next bottleneck.

## What this session built on

Sessions 354 (plReluSum + uniformPLApprox scaffolding), 355 (`_one_eq` bridge), 356 (`_two_eq` bridge). The pattern of these sessions: **add one small sanity bridge per iteration**, slowly building toward the encoding closure. This iteration shifted the pattern from "literal closed-form sanity" to "scaled pos-neg form sanity" — the bridges are now connecting toward the MLP architecture, not just the unscaled PL function.

The shape of the multi-session arc: the scaffolding accumulates without closing the headline yet, but each layer is solid and reusable. The matrix-form encoding (next iteration's natural target) builds on top of this layer.

## In plain language
Picture a ReLU as a hinged flap that lies flat on the floor until it reaches its own tipping point, then rises at a fixed angle — a doorstop wedge. The zigzag ramp that traces out the curve of x squared is like a carpenter's folding rule bent into a staircase of straight segments. This session proves an exact identity: that whole folded rule can be rebuilt, piece for piece, by laying down a fixed stack of these hinged flaps (one pair tipping up leftward and rightward at each breakpoint) and adding their heights — and that shrinking the blueprint by a scale factor M just resizes every flap uniformly, so the scale slides cleanly through. It then checks the assembly by hand on the one-breakpoint and two-breakpoint versions.
Analogy confidence: 82/100

## What should happen next

The natural next pieces are independent and either could land first:

1. **Matrix-form encoding for variable `K`.** Define `yarotskyMLP K M` as four explicit matrices, prove `reluMLP yarotskyMLP K M (fun _ => x) 0 = M^2 · uniformPLApprox K (|x|/M)` using `finProdFinEquiv` re-indexing + this session's math identity.

2. **Variable-K error bound.** `|M² · uniformPLApprox K (|x|/M) - x²| ≤ M²/4^(K+1)` for `|x| ≤ M`. Proof: case-split-by-find on which subinterval, factor, AM-GM. Estimated 200–300 LOC.

3. **Compose to close the headline.** ~10 LOC once both above land.

If a single multi-hour session is available, all three together close the headline. If iterating, (1) before (2) — the matrix-form encoding gives concrete scaffolding the error bound can target.

## Session audit

- All three commits land sorry-free. Build clean (8294 jobs).
- No new axioms introduced. Used Mathlib's `mul_max_of_nonneg` (Level 1 trust).
- No statement-level findings or vacuous proofs.
- Three commits on `main`, all pushed via `make end` (the session-end protocol handles push).
- No backwards-compatibility shims, no dead code, no half-finished implementations.
- All three new lemmas have docstrings citing their role in the encoding pattern.
