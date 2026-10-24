# Independent disjoint-region counts

Author: Codex Poisson independence worker. Investigation:
`poisson-spatial-independence-2026-10-23`. Session unassigned; no emitter or
session fallback used.

## Result

The new `PoissonSpatialIndependence.lean` proves:

```lean
theorem countIn_indepFun_of_disjoint (r : ℝ≥0) (μ : Measure X)
    [IsProbabilityMeasure μ] (A B : Set X)
    (hA : MeasurableSet A) (hB : MeasurableSet B) (hAB : Disjoint A B) :
    IndepFun (countIn A) (countIn B) (spatialLaw r μ)
```

`countIn_pair_law_of_disjoint` further identifies the joint pushforward as
the product of the real-valued Poisson laws of intensities `r*μ(A)` and
`r*μ(B)`. These are the existing count observables and spatial probability
model, not replacement definitions. No conclusion appears as a premise.

## Construction and nonvacuity

For an arbitrary continuous real linear functional `L` on `ℝ × ℝ`, the
single-position pair of disjoint indicators has characteristic function

`1 + μ(A)*(exp(i*L(1,0))-1) + μ(B)*(exp(i*L(0,1))-1)`.

The proof evaluates its three possible values directly. Independence of
coordinate *pairs* then gives the nth power for a fixed cutoff `n`.
The two regions are not assumed independent at this stage: sharing a fixed
cutoff would in general prevent that.

The joint integrand has unit norm. The proof explicitly obtains integrability
using the predecessor's domination theorem before Fubini. Averaging the nth
powers over the independent Poisson cutoff uses `integral_poisson_power`,
whose own integrability was established independently of its evaluation.
The result is the exponential of a sum of the two regional exponents.
`Complex.exp_add` and Mathlib's `indepFun_iff_charFunDual_prod` then prove
independence. This uses the ordinary characteristic-function convention
`exp(i*t*x)`; there is no Fourier normalization factor.

The positive control takes the fair Boolean placement measure, sample-size
rate 2 and disjoint regions `{true}` and `{false}`. Both are proper and
nonempty, each with probability one half. `fairBoolean_pair_law` proves
that the joint count law is the product of two unit-rate Poisson laws.
`fairBoolean_both_one_pos` proves strictly positive probability that each
count is one. Thus the model admits simultaneous nonzero counts in both
regions, and the Poisson marginals remain nondegenerate.

## Ownership and dependency

The parent reviewed the regional-law source and explicitly authorized this
successor from its signed submitted commit
`aa8ce3465bbcb0d98afc07ec2bad7ee16acd6822`.
Registry dependency: `poisson-regional-law-2026-10-23`.

Managed worktree:
`/home/mischa/.codex/worktrees/poisson-spatial-independence/PhysProof`.
Branch: `codex/poisson-spatial-independence-2026-10-23`.
Only the new module and this META directory are claimed. The private `.lake`
was copied by reflink from the completed predecessor, and is neither a
symlink nor the same directory inode. Mandatory routing was rerun; the
manuals are byte-identical to the just-reviewed predecessor versions.

## Validation

Final command is recorded exactly in `validation.json`: targeted
`bash scripts/lake-build.sh PhysProof.Foundations.Pregeometry.PoissonSpatialIndependence`
with `LEAN_NUM_THREADS=2`, `LAKE_NO_EMIT=1`, explicit worker identity and
`PHYSPROOF_SESSION_ID` unset.

- Exit 0; 2,837 jobs; new module 4.2 seconds; no new-module warnings or errors.
- Seven pure-kernel guards pass. Actual printed axiom output for the main
  independence theorem and the simultaneous-count positive control contains
  only `propext`, `Classical.choice`, `Quot.sound`.
- Scoped repository detectors: zero conditional-form, axiom-discharge and
  exfalso findings; zero new axiom declarations and zero sorry tokens.
- Only one import is added: the reviewed regional-law module. No whole-Mathlib
  import or dependency pin changes.

The first build exposed elaboration issues in zero pairs, integrals of sums
and coordinate-pair sum projections. The second resolved them without
changing any theorem's hypotheses or conclusion. Raw logs remain outside
source; their hashes, source hash, manifest, toolchain and dependency-source
hashes are in the compact receipt. `validated-output.log` is the actual
successful final-module output. This is a targeted incremental local build,
not a fresh independent replay or combined integration build.

## Limits and handoff

No existing axiom is retired. The opaque Sprinkling propositions, finite
injective embedding interface and nonnegative geometric set-volume function
are unchanged. Counts retain multiplicity. Mutual independence for arbitrary
finite families, atomless noncollision, a geometric volume adapter, full
point-process consistency and Lorentz covariance remain separate obligations.

Integrator request: after the regional-law dependency, import
`PhysProof.Foundations.Pregeometry.PoissonSpatialIndependence` into the root
module and validate the combined source. Worker submission, integration and
publication are distinct. No main merge, canonical regeneration, global
lifecycle or deployment is performed by this worker.
