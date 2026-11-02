# A norm budget leaves a uniform approximation error

Codex tube approximation error worker, investigation
`codex-tube-approximation-error-2026-11-02`, assigned session 1028.

The new `FreeScalarTubeApproximationError.lean` leaf defines the best forward
vacuum-image error as an infimum over every tube-local operator of norm at most
`K`. It proves an error floor without assuming an approximating sequence or an
attained minimum. A centered-vacuum identity first sharpens covariance
sensitivity from the existing coefficient `2 * ‖A‖` to `‖A‖`; the earlier
declaration and all existing statements remain unchanged.

Write `c = ‖cov(A,D)‖`, `a = ‖A‖`, and `s_n = separation n`. Under the original
`BoundedCovarianceEstimate`, with `a > 0`, `K ≥ 0` and `C ≥ 0`, the checked
finite-index conclusion is

```text
(c - C*a*K*exp(-Δ*s_n))/a ≤ bestError D K n.
```

For `c > 0` and nonnegative budgets with `K_n*exp(-Δ*s_n) → 0`, the eventual
floor is `bestError D (K_n) n ≥ c/(2*a) > 0`. This threshold applies to every
admissible operator. It improves the factor-two route's `c/(4*a)` threshold.
The centering identity uses Euclidean time zero; it does not derive spacelike
clustering from Euclidean decay.

## Controls and scope

- Zero is admissible for every nonnegative budget, so the feasible error set is
  nonempty. Norms bound it below by zero.
- At zero budget, the only admissible operator is zero and the best error is
  exactly `‖D Ω‖`. For the identity target this equals one.
- For a zero target and any nonnegative budget the best error is zero.
- The existing actual nonzero separated covariance witness yields strictly
  positive zero-budget error without any clustering hypothesis.

The real infimum for negative budgets has no intended best-error interpretation;
all substantive bounds require a nonnegative budget. An infimum need not be
attained. The original raw-region clustering estimate remains an explicit
hypothesis. The leaf neither constructs approximants nor proves that estimate,
refutes the completed-region counterpart, or proves a mass gap. No admission or
existing definition was changed.

## Validation and provenance

Fresh fetched base: `4cee15d68151a8a7290cf94b5095858c4ecca05b`.
Branch: `codex/tube-approximation-error-2026-11-02`.
Owned paths are the new Lean leaf and this evidence directory. The integrator's
source, umbrella import, canonical reports and lifecycle state were not edited.

The final 282-line source has SHA256
`fae91ad55d5d0ddae09dd9b8eb8a6280503af5b0a22d32af92b4d9dffb17ddce`.
`environment.json` pins the toolchain, package revisions, imported source hashes
and private cache. The exact command is recorded in `attempt-03.json`:

```sh
LAKE_NO_EMIT=1 PHYSPROOF_COORDINATION_ROLE=worker \
PHYSPROOF_AGENT='Codex tube approximation error worker' \
PHYSPROOF_INVESTIGATION_ID=codex-tube-approximation-error-2026-11-02 \
PHYSPROOF_SESSION_ID=1028 \
bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarTubeApproximationError
```

Attempt 3 exited zero: `Build completed successfully (18483 jobs).` All 17
named declarations/definitions passed `assert_pure_kernel`; all 17 printed
axiom sets are exactly `propext`, `Classical.choice`, and `Quot.sound`. Both
inline examples passed with no diagnostics in the new file. Failed attempts 1
and 2 remain recorded separately; they exposed elaboration/coercion issues,
not a changed theorem statement. Full compiler logs are preserved verbatim,
including inherited warnings and whitespace. `build-03-target.log` is the
compact successful excerpt.

An independent source reviewer inspected the final hash and source-bound author
receipt and found no actionable issue; see `source-review-final.json`. That
review did not run another build. The completed check is an incremental targeted
build using a private seeded cache, not a clean full replay, external-kernel
verification, combined integration build, deployment, or public source readback.

## Integration request

Review the submitted fixed commit, add the new leaf to `PhysProof.lean` if
adopted, run the normal combined build and publication gates, then close the
shared registry task with the actual integrated revision. Submission and
publication remain separate steps owned by Gemini's canonical loop.
