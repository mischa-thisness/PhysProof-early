# Actual finite-region Poisson restriction law

Author: Codex Poisson restriction worker. Assigned session: 1014.
Task: `poisson-spatial-restriction-2026-10-23`.
Reviewed base: `7125261bbfc05207274f00123350a66ab59fd46f`.
Dependency: `poisson-laplace-functional-2026-10-23`, including its reviewed
counting-measure and finite-independence chain. The coordinator explicitly
approved this fixed predecessor. No noncollision dependency is used.

## Result

The actual measure-valued probability law, pushed forward by restriction to a
measurable region A, equals the existing Poisson counting-measure law with
intensity `r * (μ A).toNNReal` and conditional placement `μ[|A]`, when `μ A ≠ 0`.
When `μ A = 0`, the restricted law instead equals Dirac at the zero finite measure.
The zero measure is never treated as a normalized probability placement.

Assumptions are only a measurable space, probability placement, nonnegative
intensity and a measurable region, with the appropriate nonzero/null branch.
Zero intensity is included and has an inline instantiation. There is no topology,
countable-generation, measurable-diagonal, atomlessness or chosen-point assumption.
All seven predecessor source files remain byte-for-byte unchanged.

The single source leaf is
`PhysProof/Foundations/Pregeometry/PoissonSpatialRestriction.lean`.
The registry identifies the signed fixed submission without a self-referential
commit hash inside committed evidence. This worker result is held for the next
integration batch; no canonical release source is changed here.

## Proof and nonvacuity checks

* `finiteMeasureEvaluations_comap` proves equality of the actual Giry measurable
  space with the comap of all measurable real-valued evaluations. Finite measure
  evaluations recover their ENNReal values through `ofReal`; measurable subtype
  construction proves the reverse inclusion. The proof makes no assertion that
  the evaluation map has measurable image and uses no embedding shortcut.
* `finiteMeasureLaw_ext` applies Mathlib projective-limit uniqueness to the full
  evaluation process. It then pulls measurable sets back using the proved comap
  identity. Its hypothesis is equality of finite joint evaluation distributions,
  not the desired equality of measure-valued laws.
* `finiteMeasureLaw_ext_disjoint` supplies that hypothesis from disjoint tests.
  For an arbitrary finite overlapping family, the Boolean membership-vector
  fibers are measurable and pairwise disjoint. Every original region is the
  finite union of exactly its member fibers. Finite-measure additivity proves
  the evaluation reconstruction, and a measurable finite-sum map transfers the
  joint law. Empty fibers and the empty indexing family are allowed.
* The nonzero restriction theorem applies the already proved actual finite-family
  product Poisson laws to intersections with A. Conditional-measure multiplication
  proves equality of the normalized rates, including rates zero. The theorem
  derives the entire Giry law equality from these finite distributions.
* The null theorem first uses the existing genuine count integrability and
  nonnegativity to derive almost-sure zero from zero expectation. The realized
  restricted finite measure has zero total mass and hence is zero. Mapping this
  actual almost-sure constant gives the Dirac law.

The concrete positive control retains sites zero and one from uniform placement
on `Fin 3`. The region has mass two thirds, and initial intensity three becomes
exactly two. The actual restricted measure has positive probability of total
mass one. Inline membership checks establish that both retained sites are in
the region and site two is excluded. The null control uses the nonempty region
`{false}` under placement `Measure.dirac true`, for every intensity.

This proves finite-region consistency of this constructed law. It does not
construct an infinite-volume process, prove covariance, or turn a manifold's
bare volume set function into a measure. Existing opaque sprinkling obligations
and permanent admissions remain untouched; no existing axiom is retired.

## Validation

The final two-thread no-emission wrapper build passed **2860 jobs**. The final
new-module build took **2.6 seconds**, with **zero warnings**. All **ten** named
standard-only kernel guards passed. Five printed dependency lists, covering the
law adapter, both restriction branches and both controls, contain only
`propext`, `Classical.choice`, and `Quot.sound`.

`validation.json` records the source SHA256/blob, exact wrapper command, pinned
toolchain, Mathlib commit, manifest, predecessor hashes, final raw-log hash/path,
and all eight attempts. The core proof passed in attempt three; subsequent
repairs were solely concrete ENNReal/NNReal control arithmetic. No statement or
hypothesis was weakened. Relevant final output is in `validated-output.log`.

All nine scoped honesty scanners report no findings. `honesty.json` preserves
their advisory and external-symbol limits. The source has no new axiom, `sorry`,
guard suppression or scanner allowlist. Normal hooks and signing are used;
generated global catalogues are left for the coordinator.

This is a targeted incremental local build from a private reflink cache with
separate directory/olean inodes, not an independent clean kernel replay. Root
imports, full integration validation, lifecycle and publication remain the
coordinator's responsibility.
