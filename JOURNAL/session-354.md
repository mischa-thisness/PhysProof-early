# Session 354 — 2026-04-29 (loop iter 7, post-classifier-extension restart)

## Goal

The autonomous loop hit a regression at the iter-6 cycle: the
classifier extension I'd just landed broke `regime-detect.py`'s
`_classify_sorrys()` (hard-coded 3-bucket dict, KeyError on the
new `statement_finding` class). The loop reported "regime=unknown"
and stopped. I patched `regime-detect.py` to handle the 4-bucket
classifier and added the `statement_finding` count to the regime-
state output. Loop restarted, iter 1 cold start (now session 354).

For iter 7's substantive work, plan: heartbeat 137 named the
"general PL-to-2-layer encoding" as the leveraged structural
target repeatedly deferred across 5 iterations. Begin it.

**Outcome:** added the structural scaffolding — `plReluSum` and
`uniformPLApprox` defs in `namespace Yarotsky` plus two warm-up
lemmas. The list-of-(slope-jump, threshold) representation
subsumes the `_k1`, `_k2`, `_k3` sequences uniformly in `k`. Builds
clean. Future iterations can prove the encoding theorem (MLP =
`M²·uniformPLApprox k (|x|/M)`) and the error bound
(`≤ M²/2^(2(k+1))`) on top of this scaffolding without touching
the substrate again.

## What we changed

* **`scripts/regime-detect.py` (regression fix)** — `_classify_sorrys()`
  now initializes a 4-bucket dict `{attackable, fatigued_blocker,
  permanent, statement_finding}` and gracefully degrades to
  `attackable` for any future classifier-key not in the dict.
  `detect()`'s output dict adds `statement_finding` count.
  `format_capsule()` shows `statement_finding=N` in the Sorry
  classes line only when N > 0.

* **`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`**
  — added two noncomputable defs in `namespace Yarotsky`:

  ```
  plReluSum slope0 [(j_1, t_1), …, (j_n, t_n)] y
    = slope0 · y + Σ_i j_i · relu(y - t_i)

  uniformPLApprox k y
    = plReluSum (1/2^k) [(2/2^k, j/2^k) | j ∈ 1..2^k - 1] y
    = depth-(k+1) Yarotsky interpolant of y² on [0, 1]
      with knots at j/2^k
  ```

  Plus two warm-up lemmas (`plReluSum_nil`, `uniformPLApprox_zero_eq`)
  to verify the definition is well-formed and matches `_k1`'s
  `M·|x|` shape at `k = 0`. Foundational axioms only.

## What we noticed

* **End-to-end testing revealed the regime-detect regression.** I
  cycled the loop after committing the classifier extension and
  saw `regime=unknown — stopping loop`. Without the loop's
  feedback, the regression would have shipped silently. The loop's
  end-to-end smoke test (cycle → regime check → continue) is the
  signal. Another argument for the autonomous-loop's audit-hygiene
  signature: it tests its own infrastructure as a side-effect of
  running.

* **The list-based formulation is the right substrate.** I'd been
  worried about the `Fin (2^k − 1)` index-arithmetic for the
  parameterized form. Switching to `List.range (2^k - 1)` plus a
  `List.map` to `(jump, threshold)` pairs sidesteps that: the
  index machinery is hidden inside `List.range`, and `plReluSum`
  takes the list as opaque data. The encoding-as-MLP theorem can
  then walk the list with `List.foldl` or similar — no `Fin n`
  juggling needed.

* **`uniformPLApprox 0 y = y` is the bridge to `_k1`.** The
  `_k1` partial uses `M·|x|` directly. The general formula
  evaluates at `k=0` (the lowest non-trivial level) to `y`. This
  is the load-bearing sanity check: if `uniformPLApprox 0 y` fails
  to equal `y`, the parameterization is wrong. It checks out.

## Carry-forward to next iteration

1. **Encoding theorem.** Construct the explicit
   `W₁, b₁, W₂, b₂` from `uniformPLApprox k`'s data and prove
   `reluMLP W₁ b₁ W₂ b₂ (fun _ => x) 0 = M² · uniformPLApprox k (|x|/M)`.
   Use `reluMLP_apply_1d_1d` (added s348 iter 3) to skip the
   manual sum-unfold pain. Estimated 100-200 LOC.

2. **Error bound.** Prove `|M² · uniformPLApprox k (|x|/M) − x²| ≤
   M² / 2^(2(k+1))` for `|x| ≤ M`. The proof structure: case
   split on which subinterval `|x|` lies in, factor the error as
   a quadratic with zeros at the case boundaries, AM-GM caps the
   product. Variable-`k` case split is the hard part — likely
   needs `Nat.find` or a clever `Finset.exists_le` use.
   Estimated 200-300 LOC.

3. **Compose to close `relu_squaring_of_yarotsky`.** Once #1 and
   #2 land, the headline closes in ~10 LOC: pick `k`, instantiate
   the encoding to get the MLP, apply the error bound. The `_kN`
   partial series can be deprecated or kept as concrete instances.

## Reference

* `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — `Yarotsky.plReluSum`, `Yarotsky.uniformPLApprox`,
  `Yarotsky.plReluSum_nil`, `Yarotsky.uniformPLApprox_zero_eq`.
* `scripts/regime-detect.py` — patched 4-bucket handler.
* `scripts/_sorry_classify.py` — the source-of-truth classifier
  with `STATEMENT_FINDING_PREFIXES`.
* Yarotsky, *Neural Networks* 94 (2017) 103-114, Proposition 2 —
  the deep-MLP construction this scaffolding generalizes the
  2-layer width-blowup form of.

## In plain language
To trace a curved arch (the parabola y = x²) using only straight pieces, you lay down one starting ramp and then add a series of hinges at evenly-spaced marks along it; each hinge tips the line upward by a fixed amount once you pass its mark, so the more hinges you add the more closely the resulting zig-zag of segments hugs the curve. This session built the general hinge-kit: a recipe that takes a base slope plus a list of (bend-amount, position) pairs and folds them into the bent polyline for any number of hinges at once — replacing three separately hand-built fixed-size versions with one formula indexed by how fine you want the mesh. A quick check confirmed that with no interior hinges the recipe just returns the plain starting ramp. (Each hinge is one ReLU term; the base ramp is the leading slope; the evenly-spaced marks are the knots j/2^k.)
Analogy confidence: 85/100
