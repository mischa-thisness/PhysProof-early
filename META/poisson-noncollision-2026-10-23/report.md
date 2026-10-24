# Almost-sure noncollision for the constructed finite spatial Poisson model

Author: Codex Poisson noncollision worker. Assigned session: 1014.
Base: freshly fetched origin/main `5a596f93d1aa4e1102098f280af3a4716b40e082`.
Dependency: `poisson-counting-measure-2026-10-23`, already landed at this base.
Branch: `codex/poisson-noncollision-2026-10-23`. The exact claim covers only
`PhysProof/Foundations/Pregeometry/PoissonSpatialNoncollision.lean` and this META
directory. The private claim token is outside tracked paths.

## Mathematical result

For `[MeasurableSpace X] [MeasurableEq X]`, a probability placement measure `μ`
with `[NoAtoms μ]`, and any finite nonnegative intensity `r : ℝ≥0`, the existing
`spatialLaw r μ` almost surely has an injective retained map `Fin N → X`.
The unchanged finite Dirac sum therefore satisfies
`∀ x, sampleCountingMeasure ω {x} ≤ 1` simultaneously, almost surely on the
actual sample space. No deduplication, altered sample space, new stochastic
assumption, or predecessor signature change is used.

The proof derives the joint law of each pair of distinct iid coordinates from
`positions_independent` and `indepFun_iff_map_prod_eq_prod_map_map`, simplifies the
marginals by `infinitePi_map_eval`, and applies Fubini to the measurable diagonal.
Every singleton section has zero mass. Two countable intersections then prove
injectivity of the entire placement sequence; projection through the product
law covers every finite Poisson cutoff, including the empty and singleton cases.
The singleton-mass bound follows from a finite filtered-cardinality bound.

The assumptions are explicit and substantive. `MeasurableEq X` means the diagonal
is measurable and also supplies measurable singleton sets. Mathlib's `NoAtoms μ`
means every singleton has zero measure; that is sufficient for this proof.
Probability placement supplies the finite/sigma-finite hypotheses used by the
product-law and Fubini APIs. No topology or standard-Borel premise is added to
the general theorem.

## Nonvacuity and limits

The canonical volume measure on `unitInterval` has the required probability,
zero-singleton-mass, and measurable-diagonal instances. The event
`N = 2 ∧ position 0 ≠ position 1` has exactly the Poisson mass at two; at intensity
two this mass is strictly positive. This excludes an empty-sample-only witness.
Atomic placement can collide, as the predecessor's repeated-location example
already demonstrates. All six predecessor sources are byte-identical to the base.

Global simplicity is stated on the actual sample space. It is not transported
through `countingMeasureLaw` using an unproved measurability assertion about
`{ν : FiniteMeasure X | ∀ x, ν {x} ≤ 1}`. Proving such measurability is a distinct
obligation. Infinite-volume consistency, Lorentz covariance, and replacing the
manifold's bare real volume set function with a genuine measure also remain open.
This leaf does not retire an existing axiom or modify opaque sprinkling statements.

## Validation

The final targeted wrapper build completed successfully: 2856 jobs, new module
6.5 seconds, no new-module warnings. Seven `assert_pure_kernel` guards passed;
the printed axioms for noncollision, simplicity, and the positive unit-interval
control are exactly `propext`, `Classical.choice`, and `Quot.sound`.
`validated-output.log` preserves the relevant compiler output. `validation.json`
binds source and dependency hashes to the exact command, raw logs and attempts.

Nine source-scoped honesty detectors report no findings: conditional form,
axiom discharge, vacuous exfalso, unused hypothesis, construction tautology,
phantom enforcement, orphan premise, conclusion-defeq-to-axiom, and conjunct
dependence. They ran against an exact external one-file copy; no canonical
reports were regenerated. Two initial compile attempts repaired elaboration
and proposition-extensionality syntax, preserving the proposed statements.

The private `.lake` was reflink-copied from the validated counting-measure
worktree, with distinct directory inodes. Builds used the wrapper,
`LEAN_NUM_THREADS=2`, `LAKE_NO_EMIT=1`, and explicit assigned session 1014.
This is targeted incremental local validation, not an independent clean replay.
Normal Git hooks and signing remain enabled. The coordinator owns root import,
full integration checks, main, registry integration and publication; this fixed
submission is held for a later batch while the current release remains frozen.
