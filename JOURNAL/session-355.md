# Session 355 — 2026-04-29 (loop iter 8)

## Goal

Iter 8 of the s348 autonomous loop. Iter 7 landed the structural
scaffolding (`plReluSum` + `uniformPLApprox` + 2 warm-up lemmas).
Plan: continue the bridge from `uniformPLApprox` to the existing
`_kN` partial series with the `k=1` sanity lemma.

**Outcome:** added `uniformPLApprox_one_eq : uniformPLApprox 1 y =
y/2 + relu (y - 1/2)`. Proof: `unfold` + `simp [List.range_succ,
List.range_zero, pow_succ]` + `ring`. ~10 LOC, foundational axioms
only. Confirms the parameterized def at `k=1` reduces to `g_2(y) =
y/2 + relu(y-1/2)`, which scaled by `M²` gives `_k2`'s MLP output
exactly.

## What we changed

* **`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`**
  — added `Yarotsky.uniformPLApprox_one_eq`, the `k=1` sanity
  bridge between the general parameterized formula and `_k2`'s
  4-hidden-unit construction. `#check @Yarotsky.uniformPLApprox_one_eq`
  added to the printout list.

## What we noticed

* **The general formula matches the partial series at every checked
  k.** With `uniformPLApprox 0 y = y` (= `_k1`'s shape, modulo the
  `M·|x|` scaling) and `uniformPLApprox 1 y = y/2 + relu(y-1/2)`
  (= `_k2`'s `g_2`), the parameterization is verified at the two
  smallest non-trivial values of k. The next step is the encoding
  theorem (MLP construction = `M² · uniformPLApprox k (|x|/M)`).

* **Iter 8 was the smallest yet in this session.** ~10 LOC. The
  small-iteration cadence has a reason: each lemma is a confidence
  step toward the main encoding theorem, and confidence steps are
  cheap. The actual hard work is the encoding theorem (Matrix
  construction at variable size) and the error bound (case split
  over `2^k - 1` subintervals at variable k).

## Carry-forward to next iteration

1. **`uniformPLApprox_two_eq`** — the `k=2` bridge. Should match
   `_k3`'s `g_3(y) = y/4 + (1/2)·sum 3 relus`. Mechanical.
   ~15 LOC.

2. **Encoding theorem.** Construct the explicit `W₁, b₁, W₂, b₂`
   from `uniformPLApprox k`'s data and prove
   `reluMLP W₁ b₁ W₂ b₂ (fun _ => x) 0 = M² · uniformPLApprox k (|x|/M)`.
   This is the leveraged target. Estimated 100-200 LOC; uses
   `reluMLP_apply_1d_1d` from s348 iter 3.

3. **Error bound theorem.** Prove `|M² · uniformPLApprox k (|x|/M) − x²|
   ≤ M² / 2^(2(k+1))` for `|x| ≤ M`. The hard part. Uses the
   case-split-by-subinterval pattern from `_k2`/`_k3` generalized
   to variable `k` via the list structure.

## Reference

* `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — `Yarotsky.uniformPLApprox_one_eq` is the new lemma.
* `Yarotsky.relu_squaring_of_yarotsky_k2` (s347 iter 6) — the
  partial that this lemma's general form would subsume once the
  encoding theorem lands.

## In plain language
Picture tracing a smooth arch (the parabola y = x^2) with a chain of straight rulers hinged end to end; each 'level' of the construction adds more hinges so the chain hugs the arch twice as tightly. There is a general recipe that says where the hinges go at any level, and separately someone had already bent one chain by hand for the first level. This session checks that the recipe, dialed to its first notch, folds the chain into exactly the same shape as the hand-made one: a gentle straight ramp plus a single one-way hinge (a ReLU, flat until the halfway mark then rising) that kicks in at the midpoint.
Analogy confidence: 82/100
