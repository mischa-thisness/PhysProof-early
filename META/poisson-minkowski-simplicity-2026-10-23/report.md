# Global simplicity of the actual Minkowski Poisson sample

Author: Codex Poisson simplicity worker. Assigned session: 1015.
Task: `poisson-minkowski-simplicity-2026-10-23`.

The existing infinite-volume sample almost surely has globally distinct retained
locations, and every singleton has mass at most one simultaneously. The sample
definition remains the original multiplicity-retaining sum of Dirac measures.
The conclusion is earned from atomless geometric placement, countably many
noncollision events, and actual disjoint-shell support.

## Exact ownership and dependencies

Owned paths are only the new
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiSimplicity.lean` and this META
folder. The isolated branch is
`codex/poisson-minkowski-simplicity-2026-10-23`.

The coordinator explicitly approved base
`e9b9712e9dce3345f6c653779740578294e160c6` and a normal merge of reviewed finite
noncollision dependency `4c86817d2cbc9c7dbc8973ab39ff4a4b7a376029`. That signed,
conflict-free merge is `751c20917cd45b3b3598c0706a20b98f7114b415`. The registry
requires the current HEAD as claim base, so the claim records this merge and
both dependency task IDs. `dependency.json` records exact parents and source
preservation.

The normal merge carries the dependency's existing main ancestry: 165 paths
differ from the original base, including prior physics, algebra and Atlas work.
None of these imported files was manually edited. The authored delta after the
merge is exactly the new leaf and this evidence folder. The finite noncollision
source is byte-identical to its reviewed commit. Root integration must retain
this ancestry distinction; these imported changes are not new work by this leaf.

The desktop worktree capability was unavailable, so a registered Git worktree
was created with `git worktree add` at the exact approved base. An initial claim
attempt used the wrong dependency task spelling; a subsequent attempt used the
pre-merge base and was rejected because the registry requires current HEAD.
The final successful atomic claim uses the actual registered dependency
`poisson-noncollision-2026-10-23` and signed merge HEAD. No new source was written
before the successful claim. The owner token remains outside tracked paths.

## Mathematical content

`GoodSample` is a countable predicate over shell and natural placement indices,
with explicit bounds requiring each index to be retained. Its measurability
follows from coordinate measurability, measurable equality on the actual shell
subtype, and countable intersections. The shell placement has no point masses:
subtype comap takes singletons to ambient volume-zero singletons, and finite
normalization preserves those zeros. No atomlessness assumption is added to the
model; it is proved from the existing geometric volume.

The finite noncollision theorem applies to each actual shell law. Product
coordinate measure preservation pulls the probability-one events back to the
actual infinite product. `ae_all_iff` combines only countably many shells into
`samplingLaw_ae_goodSample`.

Once this good sample is fixed, shell subtype membership and disjointness prove
`retained_injective_of_goodSample` for the global dependent index
`Σ n, Fin (ω n).1`. This yields `samplingLaw_ae_retained_injective`.
For any spacetime point, the shell cover chooses its unique shell. The actual
countable measure sum has zero singleton contribution from every other shell;
`sampleMeasure_singleton_of_mem` reduces the remaining contribution to the
finite counting measure. Thus `samplingLaw_ae_simple` states:

```lean
∀ᵐ ω ∂samplingLaw ρ, ∀ x : Spacetime, sampleMeasure ω {x} ≤ 1
```

The order of quantifiers is essential: this is one full-probability conclusion
for all points, not an uncountable intersection of separate AE statements.

## Controls and boundaries

* `goodSample_two_shells_pos` intersects the measurable global certificate with
  the existing event of one point in each of two distinct shells. The event
  retains exactly its original probability and remains positive at every
  positive density. Density one is instantiated inline.
* `onePerShell` chooses a point with norm `n + 1/2` in each shell and retains one
  point there. `simple_infinite_sample` proves simultaneous singleton bounds and
  total mass infinity. This is a concrete infinite-volume witness, not an AE
  infinite-mass theorem or a positive-probability claim for that exact sample.
* `duplicateSample` retains two copies of one point in shell zero. Its singleton
  mass is exactly two, and it is not simple. This negative control shows that
  the sample definition still permits collisions and retains multiplicity.
* `samplingLaw_zero_measure` proves that zero density gives the actual zero
  sample measure almost surely. It transfers the measurable total-mass-zero
  event from the already proved zero-density law, then uses total mass zero to
  conclude equality with the zero measure. No unproved measurability of the
  arbitrary-measure equality or simplicity predicate is inserted.

No Giry-space AE simplicity theorem is asserted: lifting the uncountable
simplicity predicate directly to arbitrary measure laws requires its own
measurability argument. Translation covariance, partition independence and
almost-sure infinite total mass remain separate. The old opaque sprinkling
interfaces and permanent In-Verse Elephant admissions are unchanged, and this
submission does not claim an axiom retirement for those interfaces.

## Validation and limits

Final targeted command, with explicit worker identity, session 1015,
`LAKE_NO_EMIT=1` and `LEAN_NUM_THREADS=2`:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.PoissonMinkowskiSimplicity
```

Result: **8320 jobs passed**, new leaf **13 seconds**, **zero new-module
warnings**, **11 passing standard-only guards**, and **five actual axiom prints**
containing only `propext`, `Classical.choice` and `Quot.sound`. Nine scoped honesty
scans report zero findings. No new axiom or sorry declarations were introduced.
`validation.json` binds exact source SHA256
`afb31ca274863cb81cc65494ca739a92cccd4ccccd05a91b6e044b6bea53afd7`, Git blob
`53572c1a878aeee4e09897c4a3d9395ee1851dae`, toolchain, manifest, commands, logs and
all four attempted source snapshots. `failed-attempts.txt` records three failed
elaboration attempts and the concrete repairs without any weakened statement.

Private writable cache reuse compared 2243 tracked Lean/config paths: the root
import file differed and eight modules were absent from the donor. Root cached
artifacts were removed; the newly imported noncollision leaf was rebuilt and
passed (9.8 seconds). Every reused existing module source and pinned build
configuration matched. Selected donor/worker `.olean` inodes differ. This is a
targeted incremental wrapper build, not a full project build, clean replay or
independent multi-kernel check. No canonical lifecycle, integration or publication
was run. Codex transcript reading coverage remains unverified by the
Claude-specific verifier. Integration and dashboard smoke remain coordinator work.
