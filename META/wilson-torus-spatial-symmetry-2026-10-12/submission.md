# Actual torus spatial symmetry and individual plaquette signs

The actual full periodic Wilson law is invariant under translations and coordinate
permutations for every real coupling, every rank and dimension, and every nonzero
side length. Consequently any two genuine unit plaquettes have equal expectations
under that same law. For SU(2), dimension four and side four, every plaquette
expectation is strictly increasing in beta, positive for beta > 0, negative for
beta < 0, and zero exactly at beta = 0.

The source commit is `a61dda55e90640d480e8cdfad938baa45a05e210`, signed normally by
mischa <github+mischa@thisness.us>. Its exact predecessor is
`bb1167daa860990402218a9ae6890ef711cd80aa`: the reviewed sign integration containing
the earlier full-action aggregate theorem. This deliberate dependency supplies
the actual aggregate response and its Haar baseline. No existing source statement,
root import, global catalogue, journal or lifecycle state was edited.

The only owned paths are `PhysProof/Physics/QFT/Constructive/WilsonTorusSymmetry.lean`
and `META/wilson-torus-spatial-symmetry-2026-10-12`. The source SHA256 is
`6cbdff67893a02ced536987d9947460487750294e6a41b2c97a813e024de0ed1`.
The registry task is `wilson-torus-spatial-symmetry-2026-10-12`, owned by
Codex torus-spatial-symmetry proof worker, explicitly assigned session 952.

## Construction and exact scope

`affineSite`, `affineEdge` and `affinePlaquette` are actual equivalences. Sorting
image direction pairs may reverse a square; `squareHolonomy_swap` proves that its
holonomy is the inverse, and `normalizedTrace_inv` preserves its normalized real
trace. This does not assert matrix equality or equality of the complex trace.
Product Haar is preserved by reindexing identical factors. Full-action preservation
then transports the actual `withDensity` measure and its fixed normalizer.
No invariance or homogeneity premise is supplied to the result.

`measurePreserving_spatialConfig_wilsonGibbs` and `integral_spatialConfig` express
that actual law transport. `integrable_plaqObservable_spatialConfig` separately
establishes genuine integrability of the observables used for the expectation
argument. `exists_affinePlaquette_eq` constructs a direction permutation from two
swaps, followed by a translation. `plaqExpectation_torus_eq` therefore compares
any two plaquettes in the same full-action probability law.

`fullPlaquetteReading_eq` identifies the previously proved aggregate with 1536
times each reading on the fixed SU(2), four-dimensional, side-four torus. The
strict monotonicity and sign theorems use that exact identity and the predecessor's
proved aggregate results. The finite cardinality comes from the cardinality
formula; no enumeration of 1536 tuples or raised elaboration limits is used.

Controls include identity and inverse transformations, a translation that moves
a center-flipped configuration despite preserving its law, and a direction swap
that reverses the origin holonomy. A genuine translated plaquette in plane (2,3)
is compared with the origin plane (0,1), including beta = 1/320, -1/320 and zero.
Side-one symmetry is instantiated separately and makes no side-one sign claim.
All 36 original public declaration signatures and all guard commands are unchanged
from the first compilation snapshot. The private pair-permutation helper dropped
an unnecessary DecidableEq binder in favor of a local classical proof.

This proves individual unit-plaquette signs on the specified finite torus. It does
not prove arbitrary rectangle positivity, the outstanding M1 interface, generic
rank/side sign bounds, volume-uniform estimates, continuum limits or a mass gap.
Gauge invariance is not used as a substitute for spatial symmetry.

## Validation and preserved attempts

All three attempts used the exact command
`bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry`
in this isolated worktree. Each has an exact source snapshot, hash, command and
environment receipt, target and exit sidecars, and complete losslessly compressed
raw and console logs. Every attempt was explicitly assigned 952, with SESSION_ID
unset and LAKE_NO_EMIT=1. Exits were 1, 1, and 0; no failed attempt was discarded.
The first failures were coordinate/projection, lambda/inference and concrete
control elaboration issues. The second isolated an incorrect update lemma name.
The final proof uses the pinned `Function.update_self` API and typed simplification.
No public statement or guard was weakened, and no compiler limit was raised.

The final target actually built this new module in 1.9 seconds and completed
successfully with 3368 jobs. There are no warnings or errors in this module.
Five `assert_no_sorry` and 22 `assert_pure_kernel` guards passed. The three printed
headline axiom closures are exactly `propext`, `Classical.choice`, and `Quot.sound`.
The final raw log SHA256 is
`5d6a97c138fc780f76922d7c85edefb00e42be5da7efcac344ff31a8d77e9265`.
`validation.json` binds the complete receipts and signed source commit.

The authorized cache donor was the stable private sign integration at the exact
predecessor. All 1984 tracked Lean files, including 718 library modules plus the
root module, and six build inputs matched base Git and both live trees before
and after the private reflink copy. All 128143 regular cache files had independent
inodes; key artifact/source byte samples matched. There was no artifact copyback.
Cached dependency log lines retain their old paths; the final new-module build
line and process invocation use this worker's actual directory.

Normal source hooks and signing passed. The source hook emitted its expected
warning that the global sorry catalogue does not yet include the new module;
that catalogue was not modified in this worker. No hook was bypassed. The compiler
lane was returned to the integrator after each attempt and remains released.

## Integration handoff

Request the root import
`import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry` during integration.
The integrator must review the fixed submitted tip and run the full integration
build and normal lifecycle checks. This receipt establishes the private targeted
result and signed source; it does not claim canonical landing or public deployment.
Keep this worktree and all earlier submitted proof trees intact.
