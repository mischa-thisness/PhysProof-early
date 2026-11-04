# Actual grid entropy submodularity

`PhysProof.GridQuantumState.vonNeumannEntropy_submodular` proves
`S(A ∪ B) + S(A ∩ B) ≤ S(A) + S(B)` for every normalized grid vector and arbitrary
regions A and B. `vonNeumannEntropy_union_le_add_general` drops the nonnegative
intersection entropy to obtain `S(A ∪ B) ≤ S(A) + S(B)` without disjointness.
The earlier disjoint-only export keeps its name and statement unchanged.

The proof partitions the union into A\B, A∩B and B\A. Genuine configuration
gluing identifies the two grouping orders of the actual reduced state, while
finite-sum relabel naturality and the existing partition reductions identify
the four marginals in QuantumInfo's strong-subadditivity theorem. Their
entropies are exactly those of the union, intersection, A and B. No purity,
product, positive-q, nonempty-region, desired marginal or entropy conclusion is
supplied as a premise. The only public assumption is normalization.

Inline controls establish product-state equality, identical-overlap equality,
an empty-region direct instantiation and the disjoint specialization. A genuine
Bell vector also gives the four-entropy conditional-information expression
`-log 2 < 0` when F=G is one endpoint and the conditioner is its complement.
This explicitly distinguishes submodularity from unsupported positivity of
conditional mutual information for arbitrary overlapping regions. No general
CMI positivity, Hamiltonian, spectral-gap or area-law claim is made.

## Source and import scope

The task begins at fresh fetched canonical base
`67e461cf821d89ec78298be9b158051164d16a78`. Owned changes are confined to
`PhysProof/Physics/Quantum/GridEntropySubmodularity.lean` and this META directory.
The sole source import is `GridPureRegion`; its reachable PhysProof/QuantumInfo
dependency graph has no `GridIsoperimetry` import. No three-box target or separate
unpublished disjoint-subadditivity leaf is imported. The latter supplied only
the private reflink cache seed, not a logical dependency.

Both public theorem headers are byte-identical between first and final attempts.
The private helpers earn the transport identities; the final difference is one
explicit rewrite back through `vonNeumannEntropy_eq_library`. Two named
transitive pure-kernel guards, two `#check`s and two explicit axiom reports
cover the public exports. No admissions, trust extensions or local budget
overrides were introduced.

The twelve routed manual hashes match the manuals fully read earlier in this
continuous session. The receipt records unchanged prior reading, not a new full
reread. Source/declaration/attempt searches and exact dependency hashes are in
`imports-and-reading.json`; the bounded import-graph check is in `import-audit.json`.

## Validation and attempt boundaries

Each attempt used
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridEntropySubmodularity`
in the claimed worktree with explicit Codex/task/worker identity, no session ID,
and `LAKE_NO_EMIT=1`. The source snapshots, complete raw logs, actual wrapper
exit sidecars and subprocess receipts are retained.

Attempt 1 failed with actual exit 1 at the final conversion of the proved
library entropy inequality to the grid entropy statement. Its triple-gluing,
actual marginal transport and controls had elaborated, but the complete package
and guards failed; that snapshot is not validated by the later success.

Attempt 2 passed with actual exit 0: 18,342 jobs, new leaf 11 seconds, zero
own-file warnings or errors, both guards, and both reports containing only
`propext`, `Classical.choice`, and `Quot.sound`. The final source matches its
attempt-2 snapshot exactly. No further source edit or budget increase occurred.

Final source SHA-256:
`91e8c554df870d60df4f1527fade08713bcbcf7c80959e986ac9fda10c55cfc9`.
Final complete raw-log SHA-256:
`4b564ae5715f83efc1b374bf39cd0b745864e9d6d906bb5304ae8c805edae4c7`.
Lossless gzip copies preserve each full log, including all trailing whitespace;
`log-manifest.json` records hashes, sizes and roundtrip verification. The raw
logs are stored only as gzip; `gzip -dc build-attempt-N.log.gz` recovers the
original bytes and raw SHA-256, including thirteen trailing-whitespace lines
in each log. The readable
target excerpt is supplemental, not a substitute for the full raw log.

This is author targeted incremental compilation with a private seeded cache.
Historical dependency replay paths and warnings are retained; the actual
new-leaf invocation is in the claimed worktree. Source review and observed
author build evidence remain distinct from independent clean replay,
external-kernel replay, a full integration build and publication.

## Signed source and handoff boundary

Source commit `9dca33e9d48bed4bf59cb3924022a99aa54df41a` has a verified good signature (`G`).
Normal hooks passed secrets and bound checks. The catalogue guard warned that a
fresh catalogue would differ; it explicitly left the working `.sorry-db`
unchanged. No hook was bypassed and no foreign catalogue was staged.

The parent and both independent Codex peers accepted the frozen source and
observed build evidence with no actionable findings; exact bindings are retained
in `reviews.json`. The parent authorized normal signed scoped commits and branch
push. The parent coordinates worker review, mailbox and registry submission. The named
Gemini integrator alone owns canonical integration, lifecycle and publication.
No existing source, root imports, canonical geometry or lifecycle artifacts
were edited, and this worker did not access mailbox or registry operations.
