# The exact missing condition for actual local minimizers

Codex tube error attainment worker; investigation
`codex-tube-error-attainment-2026-11-02`, assigned session 1030.
Branch: `codex/tube-error-attainment-2026-11-02`.
Explicit reviewed dependency:
`06b88cc9f53d7c40fe810c05301e5f1fb6cf18a5`
(`codex-tube-error-projection-2026-11-02`). That signed, pushed submission
supplies the unique nearest vector in the feasible image set's norm closure.
Its canonical integration is a separate step.

For each fixed tube and nonnegative norm budget, this leaf proves the exact
equivalence

```text
(every ambient target operator has an actual budget-feasible local minimizer)
    iff
(the original feasible vacuum-image set is closed in vector norm).
```

Closedness makes the previously proved closest closure-vector an actual
feasible image, so its local operator witness realizes `bestError`.
Conversely, normalized-vacuum rank-one operators realize every ambient
vector as a target vacuum image. A closure point has zero best error; a
minimizer supplied for its rank-one target must therefore produce that exact
vector. Universal attainment consequently forces closure points into the
original feasible image set.

The target quantifier ranges over every ambient bounded operator, without
assuming it is local or within the approximating budget. The recovered
minimizer must belong to the original local algebra and obey the original
budget. This is a substantive equivalence between two properties, not a
proof that either property holds at positive budgets for the actual algebra.
No closure is substituted for the specified algebra.

Nonnegative budget is essential to the projection/nonemptiness argument.
At zero budget, the actual zero local operator minimizes every target and
the feasible image set is the closed singleton zero. The zero target also
has an actual zero-operator minimizer at every nonnegative budget. These
are unconditional, nonvacuous controls for the characterization.

## Source and validation

Source: `PhysProof/Physics/QFT/FreeField/FreeScalarTubeErrorAttainment.lean`.
SHA-256: `ad15c00163aeb64632a61fcf120d78aa99d4df9e68a8dc50e8231992847d41ba`.
Only the reviewed projection leaf is imported. All predecessor statements,
definitions, and the canonical umbrella remain unchanged.

`LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarTubeErrorAttainment`
passed on build02, reporting 18,487 jobs. All eight named export guards pass,
and their printed axiom sets contain only `propext`, `Classical.choice`,
and `Quot.sound`. Three inline examples compile; no warning or error comes
from the final leaf. `attempt-final.json` binds the source and full build log;
`environment.json` records the private cache and dependency identities.

The failed first attempt and its complete source/log are retained. It failed
in the zero-target control's zero-operator simplification; the repair changes
no statement. Independent source/receipt review checks the rank-one argument,
both directions, source hashes, guards and examples. It does not rerun Lean.
Authored source and records pass scoped whitespace checks; raw compiler output
keeps its original whitespace.

Evidence is a targeted local incremental build and source review. It is not
a full build, clean replay, external-kernel acceptance, canonical integration,
deployment, public readback, or proof of concrete positive-budget closedness.

## Handoff

Integrate only after the exact reviewed projection dependency. Review the
fixed worker SHA and its two owned paths, this new leaf and matching META
directory; add the canonical umbrella import through the integrator and run
the canonical integration gates. Record integration and publication revisions
separately. No global lifecycle or deployment command was run by this worker.
