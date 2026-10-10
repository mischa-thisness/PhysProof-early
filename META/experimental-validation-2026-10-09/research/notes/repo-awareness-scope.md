---
id: repo-awareness-scope
title: "A2 cognition constraints: conditional physical premises and compactness"
url: repository:PhysProof/Foundations/Cognition/A2Constraint.lean
type: note
tags: [physics-validation-expansion, post-critic-fill]
---

Actual source inspected at `PhysProof/Foundations/Cognition/A2Constraint.lean`. SHA-256: `bc7e89968b73366034f2c64b69c31f1d0298cba8c24a06278d551f6eb60a77cd`. This is repository architecture evidence, not a cognition experiment.

`PhysProof.Cognition.a2Landauer_entailed_by_physics` (line 127) assumes an arbitrary real `l` between 0.6931 and 0.6932, a metered state at exactly 20 W and 310 K, nonnegative erasure rate, and the explicit premise `hlandauer`: erasure rate × kB × temperature × l ≤ power. It concludes the rate is below 6.8 × 10²¹ erasures/s. The theorem therefore derives an arithmetic ceiling under a Landauer budget assumption; it neither proves that physical budget from cognition data nor measures an actual agent's erasure rate. The scalar is bracketed but is not identified with `Real.log 2` by this theorem's type.

`a2LandauerAt_entailed_by_physics` (line 186) similarly assumes positive temperature and positive `l`, matching meter readings, and the same budget inequality, then divides by the positive denominator. `a2Finitude_holds` (line 156) proves a finite metric cover for a compact set at positive precision. Compactness is a supplied mathematical hypothesis; the result is not evidence that measured neural or cognitive states instantiate that state space.

A future cognition validation needs an operational mapping from recorded cognitive transitions to erasures and dissipated energy, a justified physical regime, measured power/temperature with uncertainty, and a concrete model-to-observable test. Generic Landauer apparatus results or these conditional proofs cannot count as validation of awareness. Existing code is not asserted to be mathematically invalid; its empirical applicability remains unestablished by this file. No Lean edits or rebuild were performed.
