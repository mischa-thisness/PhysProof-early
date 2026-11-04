# The two smallest regions that reveal the cluster phase

For the actual cluster state and its normalized orthogonal partner, the reduced
density matrices on a region A differ exactly when A contains F=(1,2), G=(1,1),
and at least one of H=(0,1) or K=(0,0). All spectator memberships are allowed.
The inclusion-minimal distinguishing regions are exactly FGH and FGK.

The proof uses the actual four basis branches. On the seven-site complement of
H and K, exterior agreement eliminates the cross terms that change the repeated
H/K bit. The remaining two pairs of entries agree and cancel with opposite
coefficients. This proves equality of arbitrary complex local expectations,
which trace duality turns into actual reduced-matrix equality.

For either triple FGH or FGK, the four restricted branch configurations are
distinct. A matrix unit between branches 2 and 0 has actual expectations +1/4
and -1/4. These witnesses establish unequal reduced matrices. Genuine support
extension and local trace duality show that equality on a region implies
equality on each subregion, so either witness also distinguishes every superset.
The existing missing-F/G equality completes the necessary direction.

Minimality quantifies over every strict subset. Every distinguishing region
contains one of the two triples, while each strict subset of a triple has at
most two sites and therefore has equal marginals by the reviewed predecessor.
No entropy monotonicity, desired equality or measurement conclusion is assumed.
This is an exact classification for this fixed pair, without an approximate
state, recovery or general quantum error-correction claim.

## Exports and actual controls

Two public theorems and no public definitions are added:

- `threeBoxCluster_reducedDensity_ne_iff` gives the exact all-region criterion.
- `threeBoxCluster_minimal_distinguishing_iff` characterizes inclusion-minimality
  using equality on every strict subset.

Both exports have exact-name checks, transitive pure-kernel guards and explicit
axiom reports. Four inline controls verify both size-three witnesses, the
seven-site equal-marginal region including F/G and all five spectators, full-grid
distinction and empty-region equality, and the FGK minimality statement with
every strict subset. The finite computations evaluate only branch indices and
the nine vertices; the Lean proofs do not enumerate all global configurations.

## Dependency, reading and ownership

The base is the reviewed submitted Erasure tip
`7314241b386459581d98101d03f9a806fee00a66`, task
`codex-grid-three-box-cluster-erasure-2026-11-04`. The parent observed fresh
origin/main before explicitly choosing this minimal dependency. The leaf imports
`GridThreeBoxClusterErasure` and `GridLocalSupport`. No later Witness, Readout or
CoherentPair package, and no dependency merge, is needed.

Only the new target and this META directory are owned. No predecessor, root
import, catalogue or canonical source was changed. The original GridAreaLaw hash
is recorded unchanged in validation.json. This target can be imported at the
root; it must not be imported back into its ancestors, including GridIsoperimetry.
The parent handles worker mailbox and registry submission. Gemini alone owns
canonical integration and publication.

All twelve routed manuals match the hashes from their earlier full reading in
this continuous worker session; this is hash revalidation, not a claim of a new
complete reread. Eight source dependency hashes are retained. The parent created
the claim and private reflink cache under the completed seed's shared lock.
The separate readback confirms the exact base/branch, nonsymlink cache and a
distinct sampled olean inode, without claiming to have rerun the parent's setup.

## Attempt-specific validation

Every attempt ran:

`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterRegionClassification`

The explicit identity was codex, this task's investigation ID, worker role,
`LAKE_NO_EMIT=1`, with session ID unset. No heartbeat/recursion override,
admission or trust bypass was introduced.

1. Attempt 1 FAILED, actual exit 1. Four triple-subset simplifications did not
   invoke the required finite-set subset equivalences. Both downstream kernel
   guards rejected the resulting `sorryAx`. Printed signatures did not validate
   this failed package.
2. Attempt 2 PASSED, actual exit 0: 18,406 jobs, own leaf 4.1 seconds, both
   checks/guards and two complete axiom reports containing only `propext`,
   `Classical.choice` and `Quot.sound`. There were zero own warnings or errors.
   The entire source delta consists of four explicit `insert_subset_iff` and
   `singleton_subset_iff` normalizations. Both public theorem headers and all
   four control headers are byte-identical; the public proof bodies contain
   those tactic changes. Private proofs and control bodies are unchanged.

Frozen source SHA-256:
`748ada31c0a001f1528b65e39a4a93d41e5e80abaec389d6c9b662dad6ce85ef`.
Final raw log SHA-256:
`a53c3f04cb4d7894b231481f02ffdf343b005d78aca4feceabaf34683aef5997`.

Exact source snapshots, receipts and actual exit sidecars retain both attempt
boundaries. Full raw logs, wrapper streams and the source diff are losslessly
compressed; original/stored hashes, sizes, whitespace statistics and exact
roundtrip checks are recorded. The plain final-target excerpt is a reading aid.
The artifact manifest covers the owned source and every owned META file except
itself. The final log records the actual compiler invocation in this worktree;
replayed dependency diagnostics and paths are retained as historical cache data.

Evidence grade: author targeted incremental compilation with a private seeded
cache, plus parent and two independent complete source/delta reviews and
observation of the retained author build. This is not independent clean replay,
external-kernel acceptance, canonical integration or publication. Signing and
pushing a worker branch do not upgrade that grade. Named review receipts are in
reviews.json; source commit identity and normal-hook results are recorded
separately after the authorized commit.

The normal signed source commit is `86b7601a3f40760eed102ba864db2c264f306fb8`, signature status G.
Secret scanning and bound-widening checks passed. The catalogue guard emitted
an advisory for the new source and explicitly left `.sorry-db` unchanged; no
hook bypass or worker catalogue regeneration was used.
