# An explicit commuting-projector parent for the cluster control

The new leaf constructs a finite parent Hamiltonian for the actual signed
four-branch `threeBoxClusterState`. It uses the already proved physical circuit
order KH Bell, GF Bell, then HG controlled-Z. Its global matrix is
`U = U_CZ * (U_GF * U_KH)`. The exact executor theorem identifies
`unitaryStateEquiv U (productGround 0)` with the existing cluster vector.

For each of the nine grid vertices, `Q_v = U * productOnsite 0 v * Uᴴ` is an
actual matrix, and the Hamiltonian is the sum of all nine terms. Each term is
positive semidefinite, idempotent, bounded by one in the actual operator norm,
and annihilates the cluster vector. All pairs of terms commute. These facts
come from the original diagonal zero/one matrices and the same unitary; they
are not hypotheses restating the desired parent properties.

The support proof follows each term through the actual three gates. Terms
starting on GF are unchanged by KH, remain on GF under the GF gate, then have
support contained in FGH after CZ. Terms starting on KH remain on KH, are
unchanged by GF, then have support contained in GHK. The five remaining
vertices are disjoint from all three gates, so their terms stay exactly the
original onsite projectors. Every named support certificate has at most three
sites. These are containing supports, not minimum-support claims; some active
terms can have smaller supports.

The nine-term sum is proved equal to `U * productHamiltonian 0 * Uᴴ`.
Existing exact unitary-transport theorems then establish Hermiticity,
`UniqueGround H threeBoxClusterState 0`, and
`FullSystemGap H threeBoxClusterState 0 1`. The latter is a gap lower bound;
this leaf does not assert an excited eigenstate or exact gap attainment.
Positive terms with a common zero-energy vector make this an explicit finite
frustration-free construction. It is not an onsite/nearest-neighbor-edge
Hamiltonian decomposition, a generic two-layer locality theorem, or a proof of
the original area-law target.

Four inline controls instantiate a positive active term and its actual
annihilation, exact spectator equality at (2,2), the active/spectator support
cardinalities, and coexistence of the previously earned negative tripartite
information with this same unique-ground/gap model. No amplitudes or entropies
are assumed to derive the parent. Finite `decide` checks concern the nine
vertices and their small support sets, never the 512 global configurations.

## Dependencies and scope

The exact reviewed predecessor is
`5f2e53c7ff3fd289853b833df7eb8cda722e2e75`, registered dependency
`codex-grid-three-box-cluster-circuit-2026-11-03`. Only
`PhysProof/Targets/GridThreeBoxClusterGround.lean` and this META directory are
owned. The single import is the completed cluster circuit leaf; no existing
source, original target, root import, catalogue, registry, mailbox or lifecycle
artifact was edited. The named Gemini integrator retains canonical integration
and publication ownership.

The parent prepared the private reflink cache under the completed circuit
seed's shared build lock, checked a distinct representative olean inode and no
cache symlink, and ran setup successfully. This cache is incremental evidence,
not a clean replay. All twelve routed manuals remain byte-identical to those
fully read earlier in this continuous worker session; the reading receipt
records hash revalidation rather than a new full-reading claim.

The bounded duplicate/attempt-history audit found existing global ground/gap
transport and one-layer onsite/edge dressing, but no cluster projector parent
or public onsite positivity/idempotence package. Mathlib supplies diagonal
positivity/commutation and positive-semidefinite conjugation; public PhysProof
APIs supply support union, disjoint invariance, operator norm and sum transport.
All are pinned in the reading/import receipt.

## Validation and reviews

Both complete attempts used
`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterGround`,
explicit codex/task/worker identity, an unset session ID, and `LAKE_NO_EMIT=1`.
No proof budget override or admission was introduced.

1. Attempt 1 passed the complete package with actual exit 0, 18,396 jobs and a
   13-second own leaf. All nine guards, four controls and three standard-trio
   reports passed. Seven own warning lines concerned six deprecated aliases
   and one unused simp argument. This is a successful run with warnings, not
   a failed or partial package.
2. Attempt 2 passed after only preferred-alias replacement and unused-argument
   removal. Actual exit 0, 18,396 jobs, own leaf 2.8 seconds, zero own
   warnings/errors, nine guards and three standard-trio reports. Every public
   definition, theorem statement and control is unchanged.

The nine guarded exports are four definitions (unitary, term, Hamiltonian,
support certificate) and five theorems (term properties, commutation, support
and cardinality, exact sum, and Hermitian/ground/gap properties). The three
explicit axiom reports contain only `propext`, `Classical.choice`, and
`Quot.sound`.

Final source SHA-256:
`308851e9f75ef9b0fd7e6653e2c22d840ff2bd05a8a030228e0c3fc49045b689`.
Final complete raw log SHA-256:
`be58d8afd8dc82ab38484302760162302ad7e05910467e1568572d8f6d0e0084`.
The source equals the final snapshot exactly. Full raw logs and the complete
initial-to-final diff are retained losslessly as gzip with raw and transport
hashes. The target excerpt is a convenience, not a replacement for the full
log. The artifact manifest covers the source and all owned META files except
itself.

Parent and both peers passed full source/delta and observed-build reviews at
these exact hashes. This is author targeted incremental compilation on a
private seeded cache plus independent source review. Historical dependency
paths and warnings are retained in replayed logs; the own compiler invocation
points to this worker tree. It is not independent clean replay, external-kernel
acceptance, full integration or publication. The parent handles fixed-tip
registry submission and the Gemini mailbox handoff.

## Signed worker handoff

Source commit `47185e52c2da09a95905b31cdf2bc5953eb29ae2` has a verified good Git signature (`G`).
Ordinary secret and bound-widening hooks passed. The catalogue guard warned
that a fresh scan would change `.sorry-db`, and explicitly did not modify it.
The catalogue is outside this worker scope and was not staged or edited. No
hook or signing bypass was used. The separate evidence commit contains this
report and the complete owned artifact manifest. Signing and branch transport
do not establish canonical integration or publication.
