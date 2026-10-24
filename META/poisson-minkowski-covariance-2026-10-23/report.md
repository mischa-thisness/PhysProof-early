# Finite-window Poisson Lorentz covariance

Author: Codex Poisson Minkowski covariance worker. Assigned session: 1014.
Task: `poisson-minkowski-covariance-2026-10-23`.
Reviewed dependency/base: `poisson-spatial-restriction-2026-10-23` at
`d8e250dfbd3b48772714daadf37d8cc756ae7210`, explicitly approved by the coordinator.
The fixed restriction predecessor supplies genuine Giry law determination.
The registry records the signed submission SHA, without a self-referential hash
inside committed evidence. Submission is held for a subsequent integration batch.

## Result and scope

The actual finite counting-measure law in a measurable positive finite-volume
Minkowski window, pushed forward by the actual proper orthochronous Lorentz
map, equals the same-density law in the image window. This is equality of
probability measures on `FiniteMeasure (EuclideanSpace ℝ (Fin 4))`, not just
an expectation identity. Multiplicities are retained.

The new source is
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiCovariance.lean`. It directly
imports only the reviewed `PoissonSpatialRestriction` and the existing
`PoincareFourierAction`. This bridge location avoids a new reverse import from
Foundations into Physics. The latter import supplies the actual Lorentz
continuous linear equivalence, proved four-volume preservation, and existing
nontrivial rational boost without duplicating their construction.

Assumptions of the geometric endpoint are exactly a nonnegative density,
`RestrictedLorentzGroup`, a measurable window A, `volume A ≠ 0`, and
`volume A ≠ ∞`. Zero density is included, with an explicit inline instance.
The hypotheses are instantiated by a concrete volume-one unit cube and a
boost that actually moves it. No covariance premise, conclusion-shaped law
hypothesis, atomlessness, or physical free-field axiom enters the result.

All existing sources, opaque sprinkling statements and permanent admissions
remain unchanged. No existing axiom is retired. Infinite-volume construction,
causal order, and a bridge to the abstract `LorentzianManifold.volume` field
remain separate. That field is only a nonnegative real-valued set function;
its type alone does not supply countable additivity, a measurable space, or a
geometric measure. The finite `Sprinkling` skeleton has no probability law.

## Proof and controls

* `finiteMeasure_map_measurable` proves measurability of pushforward for the
  actual Giry sigma-algebra. `countingMeasureLaw_map` then proves full law
  transport for any measurable function f and probability placement μ.
  Preimages of disjoint measurable regions remain disjoint. The existing
  genuine product Poisson region laws give equal finite joint evaluations,
  and the reviewed evaluation-law adapter gives equality of the entire laws.
  Injectivity is unnecessary because image collisions retain multiplicity.
* `lorentz_window_measurable` uses the actual Lorentz homeomorphism.
  `lorentz_window_volume` uses its established measure-preserving theorem
  and its injective image/preimage identity, proving equality of actual
  four-dimensional Lebesgue volumes.
* `lorentz_window_placement_map` proves pushforward of restricted, normalized
  volume equals normalized volume of the image. Restriction commutes with
  the genuine measurable equivalence; image volume equality supplies the
  normalizing coefficient. `lorentz_window_rate` supplies the corresponding
  Poisson rate equality. These conclusions are derived, not assumed.
* `windowLaw` uses `cond_isProbabilityMeasure_of_finite` with the window's
  nonzero finite mass. The ambient Lebesgue measure has infinite total mass
  and is never treated as a probability measure. `windowLaw_lorentz`
  combines proved placement/rate transport with `countingMeasureLaw_map`.
* `unitCube` is the image of the coordinate cube [0,1]^4 under the standard
  measurable equivalence to the Euclidean normed space. Its actual volume is
  exactly one. `rationalBoost_moves_unitCube` uses the existing boost matrix
  with time/third-space block (17/8,15/8;15/8,17/8): the unit time corner is
  carried outside the cube. Thus image and original windows are different.
* `rationalBoost_unitCube_law` specializes the full law equality to those
  distinct windows. `rationalBoost_unitCube_one_pos` proves both unit-density
  laws have strictly positive probability of total count one, using the
  actual regional Poisson marginal. The general positive-density control
  first establishes positivity of the finite Poisson rate from the volume
  hypotheses. There is no deterministic one-point replacement.

Covariance compares a window with its image. It does not assert invariance of
a fixed finite box under boosts or a finite global law on all spacetime.

## Validation and provenance

The final two-thread no-emission wrapper build passed **8314 jobs**, with the
new module taking **19 seconds** and producing **zero warnings**. All **nine**
named standard-only kernel guards passed. Four printed dependency lists cover
the generic map law, Lorentz window law, moved-cube control, and positive-count
control; each contains only `propext`, `Classical.choice`, and `Quot.sound`.
This certifies those declarations, not an axiom-free imported environment.

All nine scoped honesty scanners report no findings. The full scanner outputs
retain their heuristic and external-symbol limits in `honesty.json`.
`validation.json` binds the exact final source hash/blob, toolchain, Mathlib
commit, manifest, preserved predecessor hashes, wrapper command and log hashes.
Relevant final output and initial elaboration diagnostics are tracked compactly;
large raw logs remain at the hashed local paths recorded in the receipt.

Four attempts are recorded. The first was stopped on an unexpected dependency
rebuild after `PVMBridge` completed in 40 seconds, before the new source elaborated.
The coordinator then authorized a stable completed physics cache donor at
`5202ce9e2fe6cdf6081acedc9d3977b4845dd7f4`. Toolchain, manifest and lakefile hashes
matched. All 908 common source hashes matched; 7232 corresponding artifacts were
reflinked into this worker's private writable cache, with every copied byte/hash
and distinct inode verified. The donor was not modified. The compact cache
receipt records the hashed external source manifest. The second attempt exposed
elaboration/coercion/instance issues; the third passed after repairing those
proof steps, without changing the agreed statements or assumptions. The fourth
revalidated the final source after the coordinator reviewed it and requested
only the corrected dashboard predecessor id `finite_spatial_poisson_restriction`.

This is an incremental local build using a private cache, not a clean independent
kernel replay. Root imports, full integration validation, canonical lifecycle
and publication belong to the coordinator. Normal hooks and signing are used.
No global reports, attempt catalogues or release source are edited by this worker.

## Read-only audit before scope approval

The actual `Sprinkling`, `FaithfulEmbedding` and `PregeometryTarget` declarations,
the Poisson predecessor sources, existing Lorentz/Fourier sources, architecture,
core instructions and applicable proof/coordination routing were inspected.
The mandatory route was unchanged from the preceding proof leaves.
`attempt-log.py sprinklingExpectedCount --show` reports no recorded attempts;
its registry entry is an opaque-placeholder discharge, not the new stochastic law.
The placeholder axiom has no matching standalone attempt entry. No scan or
catalogue mutation was run. Mathlib searches identified the actual finite-measure
pushforward/Giry measurability, conditional probability on finite-mass events,
restriction-map identity and Lebesgue cube-volume APIs used here.

A later infinite-volume construction will need an actual sigma-finite or locally
finite geometric intensity measure, compatible countably many finite samples,
and an earned local-finiteness/support argument. Sigma-finiteness alone is not
a topological local-finiteness condition. No missing infinite-volume theorem is
assumed in this finite-window result.
