# Finite mutual independence of spatial Poisson counts

Author: Codex Poisson finite independence worker. Assigned session: 1014.

This dependent leaf starts at the exact reviewed pair-independence commit
`d45b25d273be70980489e4a156262084da5906ec`. The coordinator explicitly authorized
that predecessor rather than an unrelated fresh-main start. The branch is
`codex/poisson-finite-independence-2026-10-23`; the shared task depends on
`poisson-spatial-independence-2026-10-23`.

The only owned source is
`PhysProof/Foundations/Pregeometry/PoissonSpatialFiniteIndependence.lean`.
All four predecessor Poisson source modules and the opaque sprinkling declarations
are preserved. No existing axiom is retired by this prerequisite construction.

## Mathematical content

The model is the existing product of a Poisson sample size with an independent
iid sequence of positions. For any finite family of pairwise-disjoint measurable
regions, the new module computes the entire count-vector characteristic function.
It derives mutual independence and the product of the Poisson marginal laws.
Neither pairwise independence of counts nor the desired joint distribution is
assumed. The fixed-size lemma requires independence of position marks, which
comes from the constructed infinite product placement law.

Before Fubini, the bounded complex character is explicitly proved integrable.
Before averaging its powers over the Poisson law, its norm is bounded by one.
The one-position transform follows from the pointwise alternatives: no region,
or exactly one region. This gives the required finite sum in the exponent.

The source requires a measurable placement space and a probability measure, a
finite index type, measurable regions, and pairwise disjointness. It does not
require a nonempty family: the empty-family law is valid as well. The control
uses three proper nonempty singleton regions in uniform `Fin 3` placement with
total intensity three. Their joint law is the product of three Poisson(1) laws;
the event with one count in each region has strictly positive probability.

## Verification status

The final targeted wrapper build passed: 2840 jobs, new module 9.6 seconds,
exit code 0, and no new-module warnings. All seven pure-kernel assertions passed.
Actual printed axiom closures for the mutual-independence theorem and the
three-region positive control contain only `propext`, `Classical.choice`, and
`Quot.sound`. The source-bound receipt is `validation.json`; the compact actual
output is `validated-output.log`. Raw logs remain private at their recorded
paths and SHA256 hashes.

The first build already proved the full source, with three minor linter warnings.
The final edit removed an unused simp argument, shortened a dashboard line, and
replaced the unnecessary enumeration hypothesis on the independence-only theorem
by `[Finite ι]`, choosing an enumeration internally. The product-law theorem still
uses `[Fintype ι]`. These changes preserve the intended finite-family content.
The final scoped honesty scan covers nine theorems and finds no conditional-form,
axiom-discharge, or exfalso findings, no new axioms, and no sorry tokens.

The private `.lake` was seeded by reflink copy from the validated pair predecessor,
with distinct directory inodes. Both targeted builds used the wrapper,
`LEAN_NUM_THREADS=2`, `LAKE_NO_EMIT=1`, and explicit session 1014. Dependencies were
replayed from cache; there was no unexpected dependency rebuild. A targeted local
incremental build is not an independent clean multi-kernel replay. Integration,
root import, full build, and publication remain the coordinator's responsibility.

## Exact API findings and deferred work

The selected route uses Mathlib's `iIndepFun_iff_charFunDual_pi` and
`iIndepFun_iff_map_fun_eq_pi_map`. The real finite output space supplies their
complete/Borel/second-countable structure; no topology on the source placement
space is smuggled into the assumptions. `ContinuousLinearMap.single` represents
the coordinate directions. `PMF.uniformOfFintype_apply`, `Measure.pi_singleton`,
and the existing positive Poisson singleton lemma provide the three-region
control.

Noncollision is deferred to its own leaf. A direct proof needs
`[MeasurableEq X]` and `[NoAtoms μ]`, in addition to probability placement.
`Measure.ae_prod_iff_ae_ae`, null singleton sections, independent pairs of
coordinates, and `Filter.eventually_countable_forall` should establish almost
sure injectivity of the whole countable placement sequence. The measurable
diagonal assumption is needed for the reverse Fubini implication. The canonical
measure on `unitInterval` already has probability and no-atom instances and is a
nonvacuous continuous control. The finite atomic controls here do not satisfy
the noncollision assumptions.

Random finite-counting-measure bundling is also deferred. The intended actual
measure is `sum i < N, Measure.dirac (position i)`, with multiplicity. Mathlib's
finite-sum `IsFiniteMeasure` instance, measurable Dirac map and addition, and
Giry evaluation sigma-algebra support a measurable map into `FiniteMeasure X`.
Its measurable-set evaluations can be proved equal to `countIn` and inherit
these distribution and independence results. Atomlessness is not needed for
that construction, only for later simplicity.

The geometric interface remains a separate gap: the current
`LorentzianManifold.volume` is a nonnegative real set function, not a measure.
Finite-volume normalization needs a genuine measurable space and a nonzero
finite measure; noncollision needs a measurable diagonal and zero singleton
mass. Infinite-volume consistency and measure-preserving Lorentz covariance
are not established by this finite sampling model.
