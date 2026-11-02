# Remote preparation has a proved operator-norm cost

Codex remote box error floor worker; investigation
`codex-remote-box-error-floor-2026-11-02`, assigned session 1030.
Branch: `codex/remote-box-error-floor-2026-11-02`.
Fresh fetched `origin/main` base:
`2cb0de8a1f2fc27161648c3535d7a540ce60d19c`.

This leaf applies the already proved free-scalar locality collar to actual
operators in increasingly distant translated boxes. It obtains a positive
approximation-error floor and a finite-distance exponential norm-cost bound
without assuming the unproved all-region `BoundedCovarianceEstimate`.

Let `m > 0`, let `A` belong to the actual `box` algebra, and let the ambient
target `D` have nonzero connected covariance with `A`. Write
`c = norm(cov(A,D)) > 0` and `a = norm(A) > 0`.

- For each fixed nonnegative budget `K`, eventually in real `L -> infinity`,
  every `B` in the actual `translatedBox L` algebra with `norm(B) <= K` has
  forward-vacuum error at least `c/(2a) > 0`. One distance threshold works
  for every admissible operator, including an operator chosen anew at each
  distance.
- At each finite `L > 4`, an actual local `B` whose error is at most `c/(2a)`
  must satisfy

```text
norm(B) >= (c/(2a)) * exp((2*pi*m)*(L-4)).
```

The finite estimate starts from the proved collar of radius `L-4` and the
locality-decay theorem, giving `norm(cov(A,B)) <= a*norm(B)*exp(-2*pi*m*(L-4))`.
The coefficient-one covariance/error estimate and triangle inequality yield
`c <= a*norm(B)*exp(-2*pi*m*(L-4)) + a*error(B,D)`. Exponential decay gives
the eventual floor; the stated accuracy premise and exponential cancellation
give the finite-distance cost.

An existing actual separated nonzero pair supplies a nonvacuous control at
`K = norm(D) + 1`. The proof verifies that this budget strictly exceeds both
the target operator norm and its vacuum-image norm. Thus the positive floor
persists with enough norm budget for the target operator itself. The argument
uses the existing separated pair, without asserting nonzero covariance at a
prescribed translation such as `L=5`. Zero and identity targets have exact
local controls at every translation.

## Scope

These are the existing spatially translated bounded boxes in the massive
free-scalar model. No original thin-tube approximation premise, all-region
uniform clustering estimate, completed-region separation claim, cyclicity,
or new mass-gap theorem is proved. No minimizing operator or approximating
sequence is assumed.

The finite-distance theorem is a necessary norm-cost condition for an
operator satisfying its explicit accuracy premise. It does not assert that
such an approximant exists, that the exponential lower bound is attainable
or optimal, or that operator norm is an energy, probability, or laboratory
resource cost. All original definitions and existing statements are preserved.

## Validation and attempt boundaries

Source:
`PhysProof/Physics/QFT/FreeField/FreeScalarRemoteBoxApproximationObstruction.lean`.
SHA-256: `6698e1d71d35c4e87a161d22f7931c183f742f8fbdc4f839e612adb283322af7`.

`LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarRemoteBoxApproximationObstruction`
passed on build04, reporting 18,485 jobs. All eight named export guards pass;
all printed axiom sets contain only `propext`, `Classical.choice`, and
`Quot.sound`. Three inline examples compile, and the final leaf has no
warnings or errors. Independent source/receipt review rehashed the source,
snapshots, logs and receipts and found no issues; the reviewer did not rebuild.

`attempt-norm-cost-final.json` and `build04.log` bind the final extension.
The earlier `attempt-final.json` and `attempt-typecheck-final.json` remain
separate successful checkpoints. They do not validate the later norm-cost
extension. The first failed source and log are also preserved.

Attempt01 omitted the positive-mass binder from the scalar decay helper and
failed; it was never a validated result. Attempt02 added `include hm in` to
restore the intended hypothesis. Attempt03 explicitly printed the helper's
`(hm : 0 < m)` type, and build04 retains that diagnostic. The approved main
physical statement is unchanged; the failed helper signature required this
correction. Authored source and records pass scoped whitespace checks, while
raw compiler logs retain their original whitespace.

`environment.json` records the private seeded cache, toolchain and exact
source/dependency identities. This is targeted local wrapper validation and
source review, not full build, clean replay, external-kernel acceptance,
canonical integration, deployment, or public verification of this theorem.

## Handoff

Review the fixed worker SHA and its two owned paths: this new leaf and the
matching META directory. It depends only on source already present at the
fresh fetched base, not on pending projection or attainment branches. Add the
canonical umbrella import through the integrator, run the integration gates,
and record the landed and published revisions separately. Keep translated-box
and thin-tube statements distinct in every public description. The worker
did not run global lifecycle or deployment commands.
