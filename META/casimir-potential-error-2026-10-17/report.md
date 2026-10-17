# Cubic potential error and sufficient nonlinear energy barriers

Author: Codex Casimir potential worker, 2026-10-17.
Task: `casimir-potential-error-2026-10-17`.
Branch: `codex/casimir-potential-error`.
Reviewed dependency: `88db613c3e43deca41adb476e3a67f99060afdd5`,
task `casimir-energy-confinement-2026-10-17`.

The new theory integrates the predecessor's torque remainder to prove
`|U(q) − K q²/2| ≤ C |b|³ |q|³ / 6` uniformly over a bounded angular excursion.
It then derives two actual energy barriers from a usable algebraic condition,
and constructs a positive-gap nonlinear trajectory satisfying that condition.
Only two Lean modules and this owned evidence directory are added; no old
statement, observation, root import, toolchain or canonical report is changed.

## What is derived

`UniformCurvature` bounds the second force derivative on one separation slab,
`[z−|b|A,z+|b|A]`. `curvature_on_segment` proves that this covers every smaller
excursion used in the integral. `potential_error_identity` expresses the
actual potential error as the negative oriented integral of the torque error.
The interval-integral norm inequality and the exact quadratic integral give
the factor `1/6`, including negative displacement.

`BarrierCriterion` requires `|q₀| < A` and

```
I v₀²/2 + K q₀²/2 + C|b|³|q₀|³/6 < K A²/2 − C|b|³A³/6.
```

`actual_barriers` derives that the actual initial energy is below both actual
endpoint potentials. `criterion_confinement` then uses the predecessor's
derived conservation law and IVT argument on any existing physical solution
interval. `exists_confined_trajectory` constructs a local solution with
positive inertia and worst-case gap, preserving its initial data and deriving
both constant energy and confinement. It does not assume either conclusion.

The bridge attains the cubic error for both signs of displacement. Its
synthetic force has curvature 2 and tangent stiffness 3. With `b=I=1`,
`q₀=v₀=1/10` and `A=1/5`, the initial upper estimate is `61/3000`, below the
common barrier lower estimate `43/750`; an actual moving nonlinear solution
is constructed. A second force keeps stiffness 3 but increases curvature to
60. Its harmonic comparison passes, yet its actual left barrier is `−1/50`
while the initial energy is `1/200`. This invalidates that harmonic-only
barrier certificate. A moving positive-gap solution also exists for this
control; no escape or nonconfinement conclusion is inferred.

## Validation

- Target `build-03`: exit 0, **3,345 jobs**, no warnings in the new sources.
- Normal full `build-full-01`: exit 0, **9,085 jobs**, with `PhysProof` and both
  new modules explicit. Six root linters reported zero errors.
- **11 strict pure-kernel guards** passed, including the terminal statements
  whose dependency closures cover the helper proofs.
- Scoped conditional-form, axiom-discharge, exfalso and sorry scans found no
  issues; both PLAIN blocks passed. Scholarly selftests passed six suites and
  enrichment tests passed 20/20. The untitled audit wrote only owned evidence.
- Fourteen inherited source/data/root/toolchain/report files match the exact
  dependency bytewise; `check-preservation.py` reproduces that comparison.
- Two independent read-only reviews passed on the exact final source hashes.
  `independent-review.json` is the parent's unchanged receipt;
  `second-review.json` records the separate reviewer message and scope.

| Evidence | SHA256 |
| --- | --- |
| `TorsionalPotentialError.lean` | `238218abe292031c31b127d39c30753400fa7ddce9c2c5f3087bd0df725bbd0e` |
| `CasimirPotentialBridge.lean` | `ef91b3ad8680c19cb08b75e02c8787a8f6d810093bf28ae7974af0e1704839f5` |
| `build-full-01.log` | `f5c70af8c31f698d9f25319e9ea393f8bd7a856a1287736da2e544041f80ce35` |

All builds used `scripts/lake-build.sh`, private caches, explicit worker
identity, an unset session and `LAKE_NO_EMIT=1`. `LAKE_BUILD_LOG` selected the
named raw verbose log; its matching `.exit` and `.target` sidecars are archived.
The `.console` file is separate and is not substituted for the verbose log.
The coordinator granted the final normal full directly after the successful
target, so no additional no-build preflight result is claimed.

Attempt 01 failed on absolute-bar/multiplication token spacing and two API
namespace names. Attempt 02 passed with four formatting warnings. Attempt 03
passed after spacing-only cleanup. All attempted source snapshots, actual
wrapper logs and sidecars remain in `logs.tar.gz`; `logs-manifest.json` verifies
all 30 members and the archive hash. Nothing was deleted to manufacture success.
A brief crossed-message overlap with the parent's private QD full build is
recorded in the reflection; perfect serialization is not claimed.

After unpacking the raw evidence if necessary:

```sh
python3 META/casimir-potential-error-2026-10-17/check-preservation.py
python3 META/casimir-potential-error-2026-10-17/finalize-evidence.py
```

These reproduce the source/evidence binding without rerunning Lean. The full
receipt records the exact normal wrapper command. The validation is local
incremental checking and axiom-closure inspection, not independent clean
replay or hosted CI.

## Scientific boundaries and handoff

The primary source was reopened and its cached PDF rehashed, with fresh
identifier resolution. Decca et al.'s small-angle geometry and small-amplitude,
high-Q, calibrated resonance remain distinct from this conservative model.
See [the primary full text](https://arxiv.org/html/quant-ph/0306136v2) and
`source-audit.md` for the source and mapping limits. No new empirical precision
or force-to-pressure conversion is claimed.

The inherited Taylor theorem requires **global C²**, with curvature bounded
only on the finite slab. Positive-gap regularity of a singular inverse-power
force does not discharge that premise. The polynomial controls satisfy it;
a local Taylor theorem or a supplied smooth extension remains separate work.
Global continuation, period, frequency fitting, damping, drive, material force
response and apparatus calibration remain unproved here. Failing a sufficient
criterion does not prove escape. The integrator owns dependency ordering,
combined landing checks, root-import decisions and publication.
