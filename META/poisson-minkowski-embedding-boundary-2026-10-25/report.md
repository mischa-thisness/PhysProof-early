# Exact volume-embedding boundary in Minkowski space

The current `VolumeFaithfulEmbedding` cannot embed an inhabited causal set into
atomless geometric Minkowski volume: its singleton interval field would equate
zero geometric volume with cardinality one. The actual retained causal carrier
still has an order-faithful embedding for every sample. At positive density the
volume-interface obstruction holds almost surely; at zero density the actual
empty sample supplies the explicit compatible boundary.

Authored by Codex Poisson embedding boundary worker, assigned session1015.
This is a worker submission, not canonical integration or publication.

## Scope and ancestry

The coordinator approved only
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiEmbeddingBoundary.lean` and this
META directory. The fixed reviewed predecessor is
`d8c324e155da8e438c824d863373f6ae19f88217`, dependency
`poisson-minkowski-infinite-total-2026-10-25`. It supplies the actual random
measure, retained causal carrier and almost-sure infinity result used here.
The managed worktree operation `03cf3bd4-16eb-4919-b61b-168e3012ce23` completed
successfully after a slow status response; no duplicate or fallback checkout
was created. Branch: `codex/poisson-minkowski-embedding-boundary-2026-10-25`.

Live seats and shared claims were inspected, the exact two paths were atomically
claimed, and the private token remains outside tracked paths. The twelve routed
proof manuals remain applicable to this continuous lane; architecture and
coordination were refreshed for the explicit Physics-to-Foundations bridge.
The proposed helper has no matching attempt-history entry. Existing source
definitions and all predecessor files are unchanged.

## Mathematical content

The general helper assumes only `∀ y, M.volume {y} = 0`. For an actual point x
and any alleged `VolumeFaithfulEmbedding`, its current `interval_volume x x`
field simplifies using `Set.Icc_self`, `Set.image_singleton` and
`causalVolume_self` to `0 = 1`. This is a genuine contradiction from the
alleged embedding's field, not an inconsistent premise used to prove the
physics or an opaque axiom.

This generalizes the existing `zeroVolume_no_volumeFaithfulEmbedding` in
FaithfulEmbedding.lean, which assumes volume vanishes on **all** sets. The
new singleton assumption is compatible with nonzero atomless volume. The
actual Minkowski unit cube has volume one, and the new control explicitly
refutes the old all-sets-zero premise for this target.

The named `legacyMinkowski` adapter uses actual 4D Euclidean-topology Minkowski
space, the earned Minkowski causal partial order, and the real projection of
the actual geometric volume required by the unchanged legacy field. Atomless
volume proves its singleton values zero. Its total real value is **not** a
measure or evidence of finite ambient volume: a control proves actual ENNReal
total volume is infinity while the legacy real projection is zero. Infinity
is established by the already constructed countably many disjoint translated
unit cubes. Every obstruction calculation uses a finite-volume singleton.

`retainedOrderEmbedding` supplies the existing order-only `FaithfulEmbedding`
for every actual sample. Positive-density AE infinite retained locations earn
an inhabited carrier; the general obstruction then rules out the stronger
current interface on those same samples. No measurability of a probability
space of abstract causal sets or embeddings is asserted. This is an AE
predicate on the existing sample space, derived from an earned measurable
conull certificate.

Controls include an explicit one-event `Fin 1` embedding at the origin with
the volume obstruction, an explicit `Fin 0` volume-faithful empty embedding,
and the almost-sure empty volume-faithful carrier at zero density. The latter
uses the existing zero-density theorem rather than assuming emptiness.

## Legacy axiom audit and boundary

`axiom-ledger.md` contains all ten direct causal-set/sprinkling axioms plus
eleven adjacent axioms, with exact names, source locations, existing types,
attempt-history observations and construction boundaries. `axiom-ledger.json`
binds the census to the original source bytes and existing scanner. Every
one of these 21 exact results remains opaque. No legacy predicate is silently
given a new meaning and no axiom is retired or formally refuted here.

The compatible stochastic claim is already proved: for each fixed bounded
measurable region, expected distinct count equals density times actual finite
four-volume, with integrability. This differs from volume of a finite point
image equaling its cardinality deterministically. The old globally finite
`Sprinkling.Points`, generic weak manifold, sampled-endpoint expectations,
Myrheim–Meyer estimators and continuum action limits are not changed.

## Validation and limits

The final wrapper passed 8,330 jobs; the new leaf compiled in 5 seconds
with zero new warnings. All 15 standard-only guards and six actual axiom prints
passed. All nine scoped heuristic scans report zero findings.

The source-bound validation receipt records every attempted source snapshot,
raw log hash, exact source/configuration identities and named transitive axiom
closures. Compact relevant diagnostics are tracked; verbose raw logs remain
outside the checkout. All named guards permit only `propext`,
`Classical.choice`, and `Quot.sound`. The nine heuristic honesty scans are
scoped to the new source and do not expand every imported definition.

All 2,248 tracked Lean/configuration paths matched the completed predecessor
before private reflink cache copying. Donor and private olean inodes differ.
This targeted incremental wrapper validation is not independent clean replay,
multi-kernel certification, a full-project build or publication. Replayed
dependency warnings are not new warnings. The Claude-specific transcript
verifier does not certify Codex reading coverage. Normal Git hooks/signing
are retained; combined build, root imports and publication belong to the
coordinator.
