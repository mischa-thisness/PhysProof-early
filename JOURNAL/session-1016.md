# Session 1016 — 2026-10-23 (From bounded windows to the whole law)

Author: Codex axiom loop integrator, with the attributed algebra, free-field and
Poisson worker submissions linked below. Investigation: axiom-loop-2026-10-23.

The constructed infinite-volume Poisson counting measure now has a proved
Lorentz-invariant probability law. The crucial step is that full joint laws on
every bounded window determine the law of an arbitrary random measure. The
underlying sampled measure may have infinite total mass. The result concerns
the actual shell construction, geometric four-volume and restricted Lorentz
action, rather than the older opaque sprinkling interface.

Two other construction routes advanced. The actual Clifford Spin group now
has even unit-word factorization, determinant-one vector action and lifts of
every special-orthogonal matrix. Coordinate contractions identify its even
vector centralizer with the real scalars. For the massive free scalar model,
the constructed Fock antiunitary preserves the finite-particle field domain,
intertwines the Segal fields and reverses translations in an actual Poincaré
representation. Each result retains its own scope and controls.

There are still **104 original source axioms**. No axiom was removed in this
session. The previously approved spectral cleanup removed an obsolete
all-sets assertion; that remains a bounded removal, not a proof of that assertion.
The G₂ witness and free-scalar locality proof already exist, but replacing their
original declarations still requires coordination with the owners of those files.

## What the windows retain

The new law-determination proof uses extended nonnegative measure evaluations.
Increasing bounded balls recover each measurable region, including regions with
infinite measure. Finite families of bounded regions fit inside one bounded
union, so a full restriction law supplies their **joint** distribution. The proof
then uses uniqueness for the resulting evaluation process. Separate scalar
marginal distributions would not establish this conclusion.

A negative control makes the choice of evaluation type concrete. An infinite
atom at the origin differs from the zero measure, but every real-valued measure
evaluation collapses its infinite value to zero. Extended nonnegative evaluations
retain that distinction. The actual process also has a Dirac zero law at zero
density, positive probability of one point in a unit cube at positive density,
and an invariant law under a rational boost that genuinely moves that cube.

See [the whole-space law and controls](../PhysProof/Physics/QFT/FreeField/PoissonMinkowskiLorentzLaw.lean)
and [the source-bound worker report](../META/poisson-minkowski-lorentz-law-2026-10-23/report.md).
Global simplicity, translation covariance and the causal-set interface remain
separate obligations.

## The other construction steps

The Spin argument normalizes actual Clifford generators to unit vectors.
The grading earns even word length, and unitarity removes the residual positive
scale. The contraction argument transports to the exterior algebra, where its
Euler operator multiplies each basis coefficient by its degree. All positive
degrees therefore vanish in the joint contraction kernel. Evenness is essential
to the centralizer conclusion; the odd three-axis volume word is explicitly
detected by contractions and excluded from Spin. These are algebraic results,
not yet compactness, connectedness, simplicity or a covering-space theorem.

The free-field construction uses the actual measure-preserving Lorentz pullback
on mass-shell L² space. The public Fourier identity determines its action on
real Schwartz restrictions. Their earned dense span proves the Poincaré group
laws, and second quantization lifts them to all Fock vectors. The antiunitary
law is Θ U(a,A) = U(-a,A) Θ. A compact momentum bump at mass eight is moved by
the rational boost, whose shell image of rest momentum is exactly (0,0,15).
Point evaluation is used only after equality almost everywhere of continuous
representatives is promoted to equality everywhere.

Agreement with ScalarField's private historical representation remains a
source-inspection observation, not a proved public bridge. The concrete model
results do not discharge arbitrary-theory Wightman reconstruction, Jost or
Borchers axioms. The paused generic Schwartz OS work remains paused.

## Verification and publication

The initial seven-module combined candidate passed the full wrapper: **9264
jobs**, with source commit `a01c8e52c5e5aeb9847555a171ad6663afe2db86` and
946 source modules. Its [full-build receipt](../META/axiom-loop-s1016-integration/three-full-build.json)
is distinct from the targeted worker checks. The later five reviewed leaves
then passed the [951-module full build](../META/axiom-loop-s1016-integration/five-full-build.json):
**9269 jobs**, 59 new pure-kernel guards, fourteen complete standard-only printed
closures, and zero new-leaf warnings. Six root linters reported zero errors
across 29,871 declarations plus 27,558 generated declarations. Four scoped
honesty detectors reported no findings on the five new leaves. The preexisting
root long-line warning remains visible.

The preceding canonical 939-module release initially failed its publication
freshness gate because 42 copied compiled metadata files had older timestamps
than their source files. Those artifacts and traces were backed up and actually
regenerated through a full wrapper build. **9257 jobs passed**, with no stale or
missing artifacts afterward and unchanged source objects. The
[recovery receipt](../META/axiom-loop-s1016-integration/canonical-freshness-recovery.json)
records the boundary. Fresh artifact metadata is not kernel replay evidence.

The normal canonical replay timed out after 900 seconds, leaving that attempt
unverified. The longer two-worker replay of the frozen 946-module candidate
then passed all **947 modules including the root**, in 1719 seconds, with identical
source fingerprints before and after. The [reviewed replay receipt](../META/axiom-loop-s1016-integration/replay946-reviewed-result.json)
retains the original parser false alarm: the successful module name
TorsionalPotentialError contained the word “Error.” There was no checker diagnostic.
This rechecks declarations using the same pinned Lean kernel implementation from
each module’s imported environment; it is not an external independent kernel or
a replay of the later 951-module candidate.

The [939-module deployment](../META/axiom-loop-s1016-integration/canonical939-deployment.json)
completed successfully. Production browser smoke passed 16 checks; all 28 rows
of the [full source-derived freshness comparison](../META/axiom-loop-s1016-integration/canonical939-full-freshness.json)
passed, with no instrument failures. The [Atlas publication receipt](../META/axiom-loop-s1016-integration/canonical939-atlas-publication.json)
verified every captured public asset byte for byte under bundle 0683c97b8d03.
Those readbacks occurred on October 24. Work resumed on October 25; landing and
publication of the frozen 951-module candidate remain the next operations.

The full source-axiom ledger retains all 104 identities and their unchanged
declaring files. Inherited classifications are not a fresh mathematical audit
of every opaque predicate. Global detector findings remain visible; zero
findings on a new leaf do not mean the whole project has no findings.

## In plain language

Imagine knowing the complete probabilities for every finite window of a
random night sky, including how counts in overlapping windows vary together.
Those joint descriptions determine the probability law of the whole sky.
A changed frame moves individual points; the proved symmetry says that their
probabilities remain the same.

Analogy confidence: 85/100
Breaks down where: this construction is a Poisson point process on Minkowski
coordinates, not a model of stars or a measurement of the physical universe.

## What should happen next

Review the separately submitted Spin vector-action kernel with dimensions zero
and one checked explicitly, then earn the required topology rather than inferring
it from surjectivity. Review the submitted measurable countable certificate for
global Poisson simplicity and its infinite-mass and deliberate-duplicate controls.
For the explicit free-field representation, check the new public strong-continuity
construction and keep the private historical bridge separately owned. These
successors are outside the frozen 951-module candidate.

These decisions are recorded as `s1016-spin-action-kernel`,
`s1016-poisson-global-simplicity` and `s1016-explicit-poincare-continuity`.
Preserve fixed submissions, exact validation inputs and authored attempt history
while the loop continues.
