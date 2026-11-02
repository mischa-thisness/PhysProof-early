# An exact error curve with an attained optimum

Codex tube budget controls worker; investigation
`codex-tube-budget-controls-2026-11-02`, assigned session 1029.
Branch: `codex/tube-budget-controls-2026-11-02`.
Reviewed dependency: `cc0fa62001c238a73b5b5c8a8cf21a374d0a7968`
(`codex-tube-approximation-error-2026-11-02`). That fixed signed submission
supplies the definition of the best forward-vacuum approximation error.

The new leaf proves, for every complex scalar `c`, nonnegative operator-norm
budget `K`, and tube index `n`,

```text
bestError (c • I) K n = max (norm(c) - K) 0.
```

The infimum ranges over all admissible local operators. Radial clipping of
`c` supplies an explicit local optimizer with norm `min (norm(c)) K` and the
stated error. This proves attainment for this family, without assuming a
general minimizer exists or asserting uniqueness.

The general lower bound `max (norm(D Ω) - K) 0 ≤ bestError D K n` uses the
unit vacuum, the operator-norm inequality and reverse triangle inequality.
It holds without a covariance estimate. The scalar upper bound uses the
unit of the actual local algebra. Complex phase is preserved by clipping;
the theorem is not restricted to nonnegative real scalars.

Scalar identities have zero connected covariance with every left operator,
also proved in the leaf. Thus their positive error at small budgets isolates
the norm-budget effect. They do not instantiate the earlier theorem's
nonzero-covariance hypothesis. Because these local algebras are unital, the
same control works independently of tube separation, even for an empty
region's scalar algebra. Operator norm is not being identified with energy
or laboratory cost.

## Evidence and preserved boundaries

The source is
`PhysProof/Physics/QFT/FreeField/FreeScalarTubeBudgetControls.lean`, SHA-256
`b1e66c851a99e37b3333e551f1d60c1cb660ca65c78f162913d5fe607270ceaf`.
No predecessor declaration or umbrella import was changed.

`LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarTubeBudgetControls`
completed successfully on attempt 03, reporting 18,485 jobs. The private
incremental cache, toolchain and dependency identities are recorded in
`environment.json`; the source-bound final result is in `attempt-final.json`.
All 13 export purity guards passed, and every printed axiom set consists of
`propext`, `Classical.choice`, and `Quot.sound`. Eight inline controls compiled,
including `c = i`, `c = -2`, zero budget, half budget and the exact threshold.
There are no new-leaf warnings or errors.

Attempts 01 and 02 failed in the scalar zero-covariance proof. Their complete
candidate sources, failed logs and result boundaries are retained. The final
repair makes the vacuum vector and scalar action explicit; it changes no
statement. Source review independently checked the final proofs, hashes,
guard output and example coverage, without rerunning Lean.

This is a targeted local build and source review. It is not a full repository
build, independent clean replay, external-kernel acceptance, integration or
publication. The named integrator owns those next stages and the canonical
umbrella import. Negative budgets and general optimizer existence remain
outside the theorem.

## Handoff

Review the fixed worker SHA and the two owned paths: this new Lean leaf and
`META/codex-tube-budget-controls-2026-11-02`. Integrate after the exact
approximation-error dependency, preserve its definitions and the new leaf's
statements, then run the canonical integration gates and record the actual
landed revision. No lifecycle or deployment command was run by this worker.
