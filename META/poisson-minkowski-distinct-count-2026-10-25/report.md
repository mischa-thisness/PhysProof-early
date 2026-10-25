# Distinct retained-point expected-count bridge

The actual retained-location set now has finite intersection with every bounded
region, pointwise. On the earned full-probability noncollision event, the natural
cardinality of that intersection equals the actual counting-measure mass. Its
real-valued count is integrable in measurable bounded regions, has the established
Poisson distribution and has expectation density times actual four-volume.

Authored by Codex Poisson distinct count worker, assigned session 1015. This is a
next-batch worker submission, not canonical integration or publication.

## Exact ownership and predecessor

The coordinator explicitly approved base
`4da8c893f6e3b4d6bd972000603e192b02237ae3`, the fixed Poincare-law submission with
the reviewed simplicity and bounded-count ancestry. The task and branch are
`poisson-minkowski-distinct-count-2026-10-25` and
`codex/poisson-minkowski-distinct-count-2026-10-25`.

The two owned paths are the new
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiDistinctCount.lean` leaf and
`META/poisson-minkowski-distinct-count-2026-10-25`. The registry dependency is
`poisson-minkowski-poincare-law-2026-10-25`. The minimal mathematical import is
`PoissonMinkowskiSimplicity`, which already supplies the bounded-law chain.
No predecessor source, root import or shared catalogue is edited.

Live seats and registry ownership were inspected before acquiring the exact
atomic claim. The private owner token is outside the checkout; the committed
claim receipt excludes it. The live dashboard DNS lookup remained unavailable.
The attempt-history query returned no recorded `sprinklingExpectedCount` attempts;
`expected_distinctCount` is a new theorem rather than a catalogued old sorry.

## Mathematical content

`retainedLocations` is the range of the actual retained indices in all finite
shell samples. Countability gives a measurable subset of spacetime for each
fixed sample; this does not assert measurability of a set-valued random variable.
`retainedLocations_inter_finite` uses the earned radial cutoff and a finite union
of finite ranges. It requires boundedness, without assuming noncollision.

`sampleMeasure_compl_retainedLocations` proves actual support by evaluating every
retained Dirac mass. Every retained singleton has mass at least one, including
in duplicate samples. On the already proved `GoodSample` event, the independent
noncollision construction gives mass at most one, hence exactly one.
`sampleMeasure_eq_distinctCount` sums those singleton masses over the actual
finite intersection. The equality is in ENNReal and holds for every bounded set
on that same global certificate; it does not confuse infinite mass with real zero.

`samplingLaw_ae_distinctCount` places the universal bounded-region quantifier
inside the almost-sure conclusion. `distinctCount_integrable` transfers the
already earned bounded-count integrability using this AE equality, which also
earns AE strong measurability. `expected_distinctCount` proves

`∫ ω, (distinctCount A ω : ℝ) ∂samplingLaw ρ = (ρ : ℝ) * volume.real A`

for measurable bounded `A` and every nonnegative density. `distinctCount_law`
transfers the actual Poisson distribution by the same AE equality. Neither proof
assumes cardinality measurability on arbitrary Giry space, and neither uses a
nonintegrable Bochner integral's default value.

## Controls and boundary

- The volume-one cube has expected distinct count `ρ`, and positive probability
  of exactly one distinct event for every positive density.
- At zero density, the actual retained-location set is empty almost surely.
  This follows from actual zero measure and the retained singleton lower bound.
- The unchanged explicit duplicate sample has exactly one retained location,
  distinct singleton count one and counting-measure mass two. Thus the equality
  cannot be obtained merely by changing the sample definition to exclude duplicates.
- The existing one-per-shell sample has infinitely many distinct locations and
  infinite total mass, while all bounded intersections are finite with the proved
  exact cardinality/mass equality. Its global `distinctCount univ` is zero solely
  because Mathlib's `Set.ncard` uses zero for infinite sets. The explicit boundary
  theorem demonstrates why the cardinality interpretation is restricted to
  bounded regions; no almost-sure infinite-mass claim is inferred from this witness.

## Validation and limits

The exact source, dependency and toolchain hashes and all wrapper attempts are in
`validation.json`; the final original leaf output is in `validation-output.txt`.
The final build passed 8,321 jobs; the new leaf compiled in 32 seconds with
zero new warnings. All 14 named standard-only guards and five actual axiom prints passed. The nine
one-file heuristic scans report zero findings, with limited external-definition
coverage as stated in `honesty.json`. A first failed elaboration is preserved with
source/log hashes and relevant diagnostics; no theorem statement was weakened.

The completed predecessor's private cache was copied by reflink after matching all
2,245 tracked Lean/configuration paths. Reused olean inodes are distinct. This is
targeted incremental wrapper validation, not an independent clean replay,
full-project build or multi-kernel certification. The same routed proof manuals
apply to this continuous lane; the Claude-specific transcript verifier does not
establish Codex reading coverage. Normal signing and hooks are retained.

The opaque `SprinklingExpectedCountHolds` and its placeholder remain unchanged.
This theorem is a genuine distinct-point expected-count result for the constructed
Minkowski probability model, not a proof of an uninterpreted proposition. The
legacy globally finite configuration and set-function manifold volume still
require separately reviewed semantic alignment. No generic-manifold extension,
causal-order embedding or original axiom retirement is claimed.

The coordinator should add the leaf to the root import and run combined integration
gates. The registry records the fixed submitted commit and tree; submission,
integration and publication remain separate evidence grades.
