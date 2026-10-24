# The actual random finite counting measure

Author: Codex Poisson counting measure worker. Assigned session: 1014.

This dependent leaf starts at reviewed, signed finite-family submission
`615e0aafafe7f41c8695982a613b6eb5756de3e3`, as explicitly authorized by the
coordinator. Its task depends on `poisson-finite-independence-2026-10-23`; the
branch is `codex/poisson-counting-measure-2026-10-23`.

The sole source scope is
`PhysProof/Foundations/Pregeometry/PoissonSpatialCountingMeasure.lean`.
All five predecessor Poisson modules are preserved. No opaque sprinkling
statement or existing axiom is changed or retired.

## Constructed object and proved properties

The sample is the actual finite sum of Dirac measures at the first N positions.
It is a countably additive `Measure X`, with a proved `IsFiniteMeasure` instance,
packaged as `FiniteMeasure X`. Its total mass is N. On every measurable region,
its real-valued evaluation equals the previously constructed finite indicator
sum `countIn`; the existing integer-cardinality theorem therefore applies.

Measurability into the space of measures uses measurable Dirac maps and finite
sums at each cutoff. The countable first coordinate handles the random cutoff.
The finite-measure subtype inherits the Giry evaluation sigma-algebra; no
identification with a weak-topology Borel sigma-algebra is asserted.

The new `countingMeasureLaw` is the pushforward of the existing spatial sampling
law through that measurable finite-measure-valued map. It is proved to be a
probability measure. Map composition and the evaluation identity transfer the
actual Poisson marginal law and finite joint product law. Mutual independence
of disjoint-region evaluations follows from that product law. None of these
properties is assumed in the definition of the random finite measure.

Only a measurable source space and probability placement are required. Regions
must be measurable, and joint product/independence theorems require finite
pairwise-disjoint families. Atomlessness and a measurable diagonal are not
assumed. Multiplicity is retained, as checked by a concrete sample with two
identical positions whose measure is twice the corresponding Dirac measure.

The stochastic control uses uniform placement at three locations with total
intensity three. Evaluations of the random finite measure have the product of
three Poisson(1) laws, and the event of one count at every location has positive
probability. This transfers an established nondegenerate control to the newly
constructed random object.

## Validation and limits

The final targeted wrapper build passed, exit code 0: 2851 jobs, new module
2.5 seconds, no new-module warnings. Seven pure-kernel assertions passed.
Actual axiom prints for finite-measure measurability, the joint law, and the
positive control contain only `propext`, `Classical.choice`, and `Quot.sound`.
`validation.json` binds this evidence to the source SHA256 and Git blob;
`validated-output.log` contains the actual compact output. Raw logs remain
private with recorded hashes.

The first build established the Dirac-sum construction, total mass, region
evaluation, and measurability, but downstream law signatures needed explicit
`FiniteMeasure` lambda binders: a type ascription on the coerced value alone
caused Lean to infer the unbundled domain `Measure X`. The repair adds those
annotations and preserves all mathematical hypotheses and conclusions.

The source was checked with the repository's conditional-form, axiom-discharge,
and exfalso detectors, scoped to this module without writing canonical reports.
No findings, new axioms, or sorry tokens were found. Normal Git hooks and signing
remain enabled; shared generated catalogue updates belong to the integrator.

The private cache was reflink-copied from the validated finite-family worktree.
Builds used `LAKE_NO_EMIT=1`, `LEAN_NUM_THREADS=2`, and explicit session 1014.
This is a targeted incremental local build, not an independent clean replay.
Root import, full integration build, registry integration, and publication remain
the coordinator's responsibility.

Almost-sure noncollision is still deferred: it requires zero singleton mass and
a measurable diagonal. Infinite-spacetime consistency and Lorentz covariance
are not proved. The manifold's current nonnegative real volume set function is
not silently treated as a measure, and the opaque expected-count proposition
does not acquire a construction merely from this separate finite-volume model.
