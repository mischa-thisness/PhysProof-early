# Session 180 — 2026-04-10 ("the missing hypothesis")

## Goal
Prove `transferMatrix_memLp` — showing the transfer matrix integral operator maps L2 functions to L2 functions on the lattice gauge configuration space. This sorry blocks `transferMatrix` (the L2-wrapped operator) which in turn blocks the entire eigenvalue chain: `transferMatrix_eigenvalues`, `_largestEigenvalue`, `_secondEigenvalue`, `latticeMassGap`, and ultimately `lattice_massGap_pos`. The strategy was to decompose into (A) AEStronglyMeasurable and (B) pointwise bound, then prove each.

**Outcome:** 1 theorem proved (`temporalPlaquetteAction_abs_le`), 1 critical hypothesis gap discovered. The original theorem is UNPROVABLE as stated — it requires two physical hypotheses (`Continuous trace`, `SecondCountableTopology G`) that are absent from the signature. Documented the complete proof strategy for both sub-goals.

## What we proved
- **`temporalPlaquetteAction_abs_le`** — The temporal plaquette action is bounded when the trace function is bounded: `|S| <= |beta| * (card(SpatialSite N) * 3) * (1 + M/n)` where M bounds |trace g|. Proved by: (1) `abs_mul` to extract |beta|, (2) double application of `Finset.abs_sum_le_sum_abs` for the triangle inequality on the nested finite sums over SpatialSite N and Fin 3, (3) `norm_sub_le` for the per-term bound `|1 - (1/n) trace(hol)| <= 1 + |1/n * trace(hol)| <= 1 + M/n`, (4) `Finset.sum_const` to collect the 3N^3 identical terms. ~40 lines. The key insight was using `norm_sub_le` (the normed group triangle inequality) instead of trying to find a standalone `abs_sub_le_abs_add_abs` lemma, since `|a - b| <= |a| + |b|` follows from `||a - b|| <= ||a|| + ||b||` with `Real.norm_eq_abs`.

## What we advanced but didn't complete
- **`transferMatrix_memLp` Sub-goal (B) pointwise bound** — The chain from `temporalPlaquetteAction_abs_le` to the full bound needs 3 more steps: (1) bound `||Complex.exp(-(beta:C) * S)||` using `norm_exp` + `Real.exp_le_exp` + the action bound, giving kernel bound B; (2) bound the inner integral `||integral_V exp dmu|| <= B * mu_temporal(univ)` using `norm_integral_le_of_norm_le`; (3) bound the outer integral using Holder's inequality (L2 on finite measure embeds into L1). Each step is ~20-30 lines. All require `Continuous trace` (sorry'd) for the trace bound M.

- **`transferMatrix_memLp` Sub-goal (A) AEStronglyMeasurable** — The chain requires `SecondCountableTopology G` to get `Pi.borelSpace` hence `OpensMeasurableSpace` on `SpatialGaugeConfig G N`, then `Continuous trace` to show the kernel is strongly measurable via `StronglyMeasurable.integral_prod_right`, then `AEStronglyMeasurable.integral_prod_right'` for the final result. Documented in detail but not attempted — needs the physical hypotheses first.

## What worked / what didn't
- **Worked:** Deep analysis of WHY the sorrys resist proof. The original theorem claims `MemLp` for an integral operator applied to an L2 function, but `trace : G -> R` is a completely unconstrained function. Without boundedness (from continuity on compact G), the kernel `exp(-beta * S)` is unbounded, making the L2 membership false in general. And without `SecondCountableTopology G`, the measurable space `MeasurableSpace.pi` on `SpatialLink N -> G` disagrees with `borel (Pi.topologicalSpace)`, breaking ALL measurability arguments. These are genuine mathematical gaps in the formalization, not "hard proofs" — the theorem NEEDS these hypotheses.
- **Didn't work:** Trying to prove the bound without `Continuous trace`. Multiple creative approaches were considered: (1) using `Continuous.aestronglyMeasurable` directly (requires `OpensMeasurableSpace` which requires `SecondCountableTopology`), (2) approximation by simple functions (still needs kernel measurability), (3) Pettis measurability theorem (still needs parameterized integral measurability). All paths converge on the same two missing hypotheses.
- **Considered but rejected:** Adding `Continuous trace` and `SecondCountableTopology G` as explicit parameters to `transferMatrix_memLp` and propagating to all 15+ downstream definitions. This would be correct but very invasive (every definition from `transferMatrix` through `lattice_massGap_pos` would need the new parameters). Instead, documented the hypotheses as sorry'd `haveI`/`have` inside the proof, keeping 2 sorry tokens (same as original) but with much clearer documentation of what's needed.

## Formalization insights
**(a) Missing hypotheses are a distinct failure mode from hard proofs.** Sessions 176-179 documented `transferMatrix_memLp` as "hard" or "needs Mathlib API bridge." But the actual blocker is simpler: the theorem statement is incomplete. An arbitrary `trace : G -> R` could be non-measurable or unbounded, making the conclusion false. The sorry was protecting against a false statement, not a hard proof. This is a systematic risk in lattice gauge theory formalization: physical "obvious" properties (trace is continuous, configuration space is metrizable) aren't part of the typeclass hierarchy.

**(b) The `norm_sub_le` pattern for `|1 - x| <= 1 + |x|`.** The triangle inequality for subtraction `|a - b| <= |a| + |b|` doesn't have a standalone Mathlib lemma for absolute value on reals. The correct path is `norm_sub_le` (the normed group version) + `Real.norm_eq_abs` + `abs_one`. This pattern will recur in any lattice gauge bound.

## In plain language
Picture a recipe card that promises: put in a reasonable dish and you get back a reasonable dish (the transfer operator that should send square-summable functions to square-summable functions). The session set out to certify that promise and found the card is missing two required lines — that the key seasoning (the group's 'trace') has to be an ordinary bounded one, and that the kitchen is a standard, measurable one. Leave those unsaid and someone could stir in an infinitely strong dose, so the output overflows and the promise is actually false as written; the stuck step was never a hard calculation, just an impossible one until the missing lines are added back. The one clean thing proved along the way: if every dash of seasoning is capped at strength M, the whole dish's intensity stays under a fixed ceiling.
Analogy confidence: 80/100

## What should happen next
1. **Extend `CompactSimpleLieGroup`** with a continuous faithful finite-dimensional representation. This gives `Continuous trace` for free (trace of matrix rep is continuous) and could give `SecondCountableTopology G` (subspace of `M_n(C)` which is second countable). This is the RIGHT fix — adding hypotheses to individual theorems is a workaround.
2. **Complete the kernel bound chain** — 3 more steps from `temporalPlaquetteAction_abs_le` to the full pointwise bound. Each is standard Mathlib inequalities, ~20-30 lines.
3. **Prove AEStronglyMeasurable** via `integral_prod_right'` — needs `Pi.borelSpace` infrastructure.
4. **Dashboard deploy** — still pending from session 178.

### Predictions for next session
- Extending CompactSimpleLieGroup: MEDIUM (design decision + propagation)
- Kernel bound chain completion: MEDIUM (~60-90 lines with `norm_exp` + `norm_integral_le_of_norm_le`)
- Full AEStronglyMeasurable: HARD (many Mathlib API steps for product measure chain)

---

**Sorry status changes:**
- `temporalPlaquetteAction_abs_le`: NEW, sorry-free (key bound for transfer matrix kernel)
- `transferMatrix_memLp`: 2 sorrys (unchanged count), but now with documented proof strategy and identified missing hypotheses

Scanner: 113 open, 568 done (no change — new theorem was a new addition, not closing an existing sorry)
