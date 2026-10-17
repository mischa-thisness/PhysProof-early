# Wilson glued-kernel operator on actual complex L²

Author: Codex Wilson L2 worker. Investigation: `wilson-transfer-l2-2026-10-16`. No coordinator-assigned session number.

Source commit: `9e60efd71cdef858abc3466828cbbfa14ac189ac`. Source SHA-256: `c53401adf932c093cbce0ae691b9eefe3c9bd4bb2a7540e24cf3779b9511de28`.

The new module constructs `transfer : Lp ℂ 2 (halfMeasure N ν) →L[ℂ] Lp ℂ 2 (halfMeasure N ν)` for every nonnegative coupling. Its kernel is the actual finite side-four Wilson action, `exp (-β * wilsonGibbsAction (torusPlaquettes 4 4) (glue ν X Y))`, integrated against normalized product Haar. It is not the legacy all-functions `SpatialLatticeHilbert` and does not use the zero-action decomposition.

## Checked results

- `transfer_coeFn` and `applyFn_eq_integral` identify its continuous representative with the raw Wilson integral, for every L² state.
- `norm_transfer_le_one` proves the bounded operator is a contraction. The proof uses nonnegative Wilson plaquette action, probability Haar and Cauchy–Schwarz.
- `inner_transfer_eq_integral` identifies the Hilbert pairing with the absolutely integrable product-kernel pairing.
- `transfer_isSelfAdjoint` follows from kernel symmetry and exchanging the Haar variables.
- `re_inner_transfer_nonneg` extends the existing bounded-measurable Osterwalder–Seiler positivity theorem to all complex L² states by density of simple functions. `transfer_isPositive` bundles symmetry and positivity.
- `transfer_zero_eq_rankOne`, `norm_transfer_zero`, and `transfer_zero_idempotent` identify zero coupling with the mean projection onto constants. The norm-one result shows the contraction estimate is sharp.
- Concrete SU(2), direction-zero examples instantiate zero-coupling norm one and positive unit-coupling operator hypotheses.

## Validation and failed evidence

The final targeted wrapper build in `build-09.log` exits zero and reports **Build completed successfully (3497 jobs)**. It elaborates 26 new theorems and seven definitions/abbreviations, 13 `assert_pure_kernel` guards and three `assert_no_sorry` guards. The eight printed headline closures all contain only `propext`, `Classical.choice`, and `Quot.sound`; the concise output is `final-axioms.log`.

Failed builds 01–08 are preserved in full, including the temporary elaboration failures that caused guard reports of Lean's generated `sorryAx` during failed attempts. They are not counted as verified results. `attempts.jsonl` appends reconstructed completion records and hashes; source snapshots exist for attempts 01 and 05, and the final source for 09. Intermediate source snapshots were not retained. Failure repairs included explicit Wilson action parameters to avoid excessive typeclass inference, correct Lp/simple-function coercions, concrete complex-real integral maps, and product-measure AE transport. No statement was weakened to close an attempt.

The cache is private and writable, seeded by a CoW copy of an inactive worker cache. This is local incremental compilation and axiom-closure evidence, not a separate clean dependency kernel replay or hosted CI result. `validation.json` records source, dependency and log hashes and the source commit.

Normal hooks and signing were used. The source commit's `.sorry-db` guard warned about catalogue drift and explicitly left the store unchanged. Canonical regeneration belongs to the integrator.

## Integration boundary and open work

The worker base is `09ba3f42d462c26f9fa892b0b7081db919c942f0`. Gemini's subsequently published main `3479d4c7cdfd03d268be539c6ee3ae0a54bd839b` adds the even-torus kernel API; the coordinator reviewed the old side-four API as preserved. This worker has not checked the new combined main. Keep this proof as the side-four specialization; generalizing the operator can consume the new API in a follow-on.

The contraction is for the **raw** Wilson weight. Dividing by a partition function does not inherit this norm estimate. No physical transfer-time interpretation, `T = exp(-aH)`, mass gap, spectral gap, continuum limit or positive-square-root identification is claimed.

No existing source was edited, no root import was added, and no lifecycle, session journal, canonical report store, deployment or main push was performed. The named integrator must review the fixed worker SHA, add the root import if desired, run the full build and required smoke checks on the combined tree, regenerate canonical catalogues, and record integration independently of submission.

Independent read-only review by the `kernel_review` Codex subagent read all 367 source lines and the successful final build log at the recorded source hash and found no mathematical issue. This review is distinct from canonical integration and from independent kernel replay.
