# Actual bounded-window laws and moving-window Lorentz covariance

Author: Codex Poisson window law worker. Assigned session: 1015.
Task: `poisson-minkowski-window-law-2026-10-23`.
Branch: `codex/poisson-minkowski-window-law-2026-10-23`.
Exact reviewed dependency/base: `e6fa747af4589057ff3cb59be5cd2dca59417b2e`, task
`poisson-minkowski-bounded-law-2026-10-23`. The coordinator approved this dependency
base explicitly. The only new source is
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiWindowLaw.lean`; all other changes
are in this claimed META directory. Every predecessor source/interface is preserved.

Source SHA-256:
`9a6f5bec654546069df0c7f51c23b5ff314e9dfdb84f4ee8b5e2093ccf37bdc6`.

## Mathematical result

`sampleWindow W hW hbW` bundles the actual measure `(sampleMeasure ω).restrict W`
as a `FiniteMeasure Spacetime`. Its finiteness is earned pointwise from the existing
bounded-count construction. The definition uses no fallback on nonintegrable,
infinite or exceptional samples. `sampleWindow_measurable` proves measurability
for the actual Giry measurable space using region evaluations and restriction.
`sampleWindowLaw` is the actual pushforward of the existing infinite sampling law.

For any nonnegative density and bounded measurable positive-volume window,
`sampleWindowLaw_eq_windowLaw` identifies the entire finite-measure law with the
previous normalized finite-window construction. It assumes only measurability,
boundedness and positive window volume, not the desired law or independence.
The proof uses `finiteMeasureLaw_ext_disjoint` and the actual finite joint count
law on `B i ∩ W` for every finite disjoint measurable test family `B`. These
intersections are bounded even when the test regions themselves are unbounded.
The existing adapter then supplies full Giry law equality, including overlapping
joint evaluations; scalar marginals alone are not used to infer law equality.

`window_regional_rate` uses `cond_mul_eq_inter'`, whose premise is finite window
mass. Ambient Lebesgue volume is not treated as a finite or probability measure.
The conditional probability instance is earned with
`cond_isProbabilityMeasure_of_finite` and positive finite actual four-volume.

`sampleWindowLaw_eq_dirac_of_zero_mean` first uses earned bounded-count
integrability and nonnegative count to obtain almost-sure zero total mass, then
uses `Measure.restrict_eq_zero` to obtain the entire zero restricted measure.
Consequently `sampleWindowLaw_of_null` proves the Dirac-zero law for null windows,
without normalizing them, and `sampleWindowLaw_zero_density` proves the same for
zero density in every bounded window.

`countingMeasureLaw_restrict_bounded` connects this bundled law to the actual
restriction pushforward of `PoissonMinkowskiLocallyFinite.countingMeasureLaw`.
`sampleWindowLaw_lorentz` proves covariance of the actual window restriction law
under every existing restricted Lorentz transformation, with the window moved to
its image. Image measurability, boundedness and equal actual volume are derived.
The theorem includes null windows and zero density by handling the null case
separately. It does not assert that a fixed box is invariant.

## Nonvacuity controls

- `cross_shell_window_one_pos` uses the actual annulus with radii one half and
  three halves. Its intersections with shells zero and one both have positive
  four-volume, and its actual restricted law gives positive probability to one
  retained point at density one.
- `rationalBoost_cube_law` contains both the previously earned fact that the
  rational boost moves the unit cube to a different window and the new full-law
  covariance identity for the infinite sample's actual restrictions.
- `rationalBoost_cube_one_pos` proves positive one-event probability in that
  moved cube.
- `origin_window_dirac` treats the nonempty null window consisting of the origin
  at every density. An explicit example verifies its nonemptiness.
- A zero-density example uses the positive-volume cross-shell annulus.

The target was checked for nonvacuity, circularity and finite-vs-infinite measure
semantics before implementation. The existing attempt-history query for
`sprinklingExpectedCount` reported no recorded attempts. No result here claims to
retire that opaque declaration or to change the deterministic Sprinkling interface.

## Validation and limits

The private wrapper passed with two threads and `LAKE_NO_EMIT=1`: **8317 jobs**,
new leaf **11 seconds**, **zero new-module warnings**. All **12 named
standard-only guards** pass. Four printed theorem closures contain exactly
`propext`, `Classical.choice`, and `Quot.sound`. `validation-output.txt` preserves
the actual relevant compiler output; `validation.json` binds the exact source
hash/Git blob, command, pins and diagnostics. No new admissions, axioms or unsafe
proofs were introduced.

All **nine scoped honesty scans** have zero findings; full outputs are in
`honesty.json`. The first failed elaboration involved three coercion/rewrite
issues, fixed without changing statements or mathematical premises. Its relevant
diagnostics are retained in `failed-attempts.txt`; both source snapshots and raw
logs remain outside Git with exact hashes and paths in the receipt.

The private writable `.lake` was reflinked from the stable reviewed predecessor
only after all existing Lean sources and toolchain/config files matched. The
selected dependency olean has a distinct inode. `cache.json` records those checks.
This is a targeted incremental build, not an independent clean replay, multi-kernel
verification or a full-project integration build. Codex transcript reading
coverage remains unverified by the Claude-specific verifier; no synthetic reading
transcript was produced.

Whole-space law determination, global Lorentz invariance, arbitrary unbounded
region laws, partition independence and simplicity remain separate obligations.
The old manifold volume set-function and opaque Sprinkling interfaces were not
restated or weakened. Permanent In-Verse Elephant admissions are untouched.

The coordinator owns fixed-SHA integration, the root import, combined full build,
canonical reports and publication. This worker has not run global lifecycle,
merged main or deployed anything. Submitted, integrated and published are distinct
statuses.
