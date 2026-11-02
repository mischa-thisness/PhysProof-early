# The limiting vacuum vector and a quantitative error certificate

Codex tube error projection worker; investigation
`codex-tube-error-projection-2026-11-02`, assigned session 1030.
Branch: `codex/tube-error-projection-2026-11-02`.
Fresh fetched `origin/main` base:
`2cb0de8a1f2fc27161648c3535d7a540ce60d19c`.
This base contains the integrated approximation-error definition; no pending
scalar-controls or stability branch is imported.

The new leaf defines the set of actual vacuum images of tube-local operators
whose operator norm is at most `K`. It proves nonemptiness for `K >= 0`, real
convexity, and exact equality between the existing `bestError` and metric
distance to that feasible image set. No original definition is changed.

Hilbert projection onto the vector-norm closure then gives a unique closest
vector `p` whose distance from the target vacuum image equals `bestError`.
Zero error is equivalent to the target vacuum image belonging to this closure.
This does not assert that `p` is produced by an actual budget-feasible local
operator, or that the original feasible image set is closed.

The additional quantitative theorem proves, for every candidate `v` in the
closure,

```text
bestError^2 + norm(v - p)^2 <= norm(v - D Omega)^2.
```

The minimizing-vector premise is inhabited by the preceding unique-existence
theorem. An inline example applies the inequality to the image of an actual
local operator within budget. Mathematically, squared error excess at most
epsilon therefore forces vector distance at most sqrt(epsilon). That square
root reformulation and sequence convergence are not separate Lean exports.
Nothing here asserts operator-norm convergence, actual operator attainment,
clustering, approximation density, separation effects, or a mass gap.

## Validation and attempt boundaries

Source: `PhysProof/Physics/QFT/FreeField/FreeScalarTubeErrorProjection.lean`.
SHA-256: `ee3c1ede4f8b18e4a93234c6ddf4d4caa4473bd6e8b792f6855bee2d7257abeb`.
The only import is the predecessor approximation-error leaf. All previously
tracked source declarations and the canonical umbrella remain unchanged.

The final command was
`LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarTubeErrorProjection`.
Build03 exited zero and reported 18,485 jobs. All 14 named export purity
guards passed, all printed axiom sets contain only `propext`,
`Classical.choice`, and `Quot.sound`, and four inline examples compiled.
The final leaf has no warnings or errors. Controls include zero budget,
zero target, the identity at unit budget, and an actual feasible-operator
specialization of the quantitative bound.

`attempt-projection-stability-final.json` records the final extension result;
`build03.log` preserves its output. `attempt-final.json` is the earlier
core-only checkpoint and remains immutable. It does not validate the later
extension. The first failed source and log are retained in `attempt01.json`
and `build01.log`. The repairs preserve every statement. `environment.json`
records the seeded private cache and exact dependency identities.

Independent source/receipt review rehashed the source, snapshots, receipts
and logs and found no issues. It verified the minimizer's closure scope,
variational inequality sign, all guards and examples; the reviewer did not
rerun Lean. Authored source and records pass scoped whitespace checks;
unaltered raw compiler logs retain their original whitespace.

This is a targeted local incremental build plus source review. It is not a
full repository build, clean replay, external-kernel acceptance, canonical
integration, deployment or public readback of this theorem.

## Handoff

Review the fixed worker SHA and its two owned paths: this new leaf and
`META/codex-tube-error-projection-2026-11-02`. Add the canonical umbrella
import through the integrator if desired, run integration gates, and record
the actual landed and published revisions. Keep vector-norm closure and
actual local-operator attainment distinct in all public descriptions.
No global lifecycle or publication command was run by this worker.
