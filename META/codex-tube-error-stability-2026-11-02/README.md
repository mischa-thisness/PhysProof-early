# Sharp stability without assuming an optimizer

Codex tube error stability worker; investigation
`codex-tube-error-stability-2026-11-02`, assigned session 1029.
Branch: `codex/tube-error-stability-2026-11-02`.
Reviewed dependency: `cc0fa62001c238a73b5b5c8a8cf21a374d0a7968`
(`codex-tube-approximation-error-2026-11-02`). The leaf imports only that
predecessor, so it is independent of the sibling scalar-controls submission.

For nonnegative budgets and a fixed tube index, the new leaf proves

```text
|bestError D K n - bestError E L n| <= norm((D - E) Omega) + |K - L|.
```

Reusing every feasible operator gives the target bound. Scaling each
`L`-feasible local operator by `K/L` gives the ordered-budget bound
`0 <= bestError D K n - bestError D L n <= L-K` when `0 <= K <= L`.
The zero-denominator case is handled separately. Infimum order properties
pass both comparisons to best errors, without selecting an exact or
approximate optimizer. Combining the bounds gives the displayed estimate.

The leaf also proves equality of best errors for equal vacuum images, an
operator-norm corollary, budget antitonicity, and finite and eventual positive
floor transfer under an explicit target perturbation budget. Floor transfer
is conditional on the supplied floor; it does not manufacture a covariance
estimate. Concrete identity examples attain the coefficient one in both
target and budget estimates.

All comparisons fix the tube index. No monotonicity of the tube sequence,
energy interpretation, general minimizer existence, or equality of target
operators on other vectors is asserted.

## Source and validation

Source: `PhysProof/Physics/QFT/FreeField/FreeScalarTubeErrorStability.lean`.
SHA-256: `8b7bafc9ee944461859cb6dac40549ff6e15bc19342652acbe35427974369119`.
No existing declaration or umbrella import was changed.

`LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarTubeErrorStability`
passed on final attempt 06, reporting 18,485 jobs. All 13 export purity guards
passed and all printed axiom sets contain only `propext`, `Classical.choice`
and `Quot.sound`. Four inline controls compiled, including the two sharpness
controls. No warning or error originates in the new leaf.

`validation.json` binds the final source, log and six attempt snapshots;
`environment.json` records the private cache and dependency identities.
Attempts 01 and 02 failed on elaboration/simplification; attempt 03 passed
the basic target-stability checkpoint. Attempt 04 passed the joint extension;
attempt 05 failed in the newly added concrete budget example. Attempt 06
passes the entire final file. Earlier success never validates a later failed
candidate. All snapshots and raw logs remain intact, including compiler
output whitespace. Authored source and records pass scoped whitespace checks.

Independent source/receipt review found no issues and checked the zero-budget
case, same-algebra scaling, all guards, examples and hashes. The reviewer did
not rebuild. This is a targeted local incremental build, not full repository
validation, independent clean replay, external-kernel acceptance, integration
or publication.

## Why attainment remains a separate question

The actual Segal local algebra is defined by operator-norm closure in
`PhysProof/Physics/QFT/FreeField/SegalFieldLocalAlgebras.lean`, and
`FreeScalarVacuumAlgebraNet.lean` uses it for the region algebra. The existing
`ModularTheory.BoundedRecovery.isClosed_bounded_orbit` in
`PhysProof/Analysis/ModularTheory/TomitaFundamental.lean` instead takes a
von Neumann algebra and a separating vector. A source audit did not establish
those concrete bridges or closedness of the actual bounded vacuum orbit.
It also did not independently certify that older theorem's transitive axioms.

Norm closure alone cannot justify the generic inference: continuous
multiplication operators on `L2([0,1])`, with vacuum vector `1` and budget `1`,
can approximate the half-interval indicator using continuous ramps, while no
continuous multiplier attains zero error. This is a mathematical sanity check,
not a new Lean theorem or a nonattainment result for the actual free-scalar
algebra. The new stability proof does not depend on resolving this gap or
replacing the specified algebra by a larger closure.

## Handoff

Review the fixed worker commit and the two owned paths: this new leaf and
`META/codex-tube-error-stability-2026-11-02`. Integrate after the exact
approximation-error dependency, add the canonical umbrella import if desired,
run the canonical integration gates, and record the actual landed and
published revisions. The worker did not run global lifecycle or deployment.
