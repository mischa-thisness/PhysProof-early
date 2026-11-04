# Exact Bell-output separability for the cluster encoding

The actual encoded regional channel sends the normalized logical Bell state
to a separable region/reference state exactly when the retained region fails
the recovery criterion. Writing F = (1,2), G = (1,1), H = (0,1), and K = (0,0),
that criterion is F and G in the region, together with at least one of H or K.
The new theorem supplies a concrete Bell witness for the converse of the
previous all-reference separability result.

The single new public export is
`PhysProof.GridAreaLaw.threeBoxClusterRegionNoise_mes_separable_iff` in
`PhysProof/Targets/GridThreeBoxClusterRegionEntanglement.lean`. Its statement
uses the actual `threeBoxClusterRegionNoise`, the actual binary product of
CPTP maps, and `MState.pure (Ket.MES (Fin 2))`. There are no new public
definitions or assumed channel-output identities.

## Proof and scope

For a nonrecoverable region, the existing
`threeBoxClusterRegionNoise_reference_separable` applies directly to the Bell
input. For a recoverable region, the constructed regional decoder recovers
that Bell state while acting only on the regional output. If the output were
separable, its finite product-state decomposition would decode into a
normalized mixture of product states equal to pure Bell. A positive-weight
term exists by probability normalization. The proved
`MState.eq_of_sum_eq_pure` forces that term to equal Bell, contradicting
`Ket.MES_isEntangled` through `MState.pure_separable_iff_IsProd`.

The private helper retains the original finite subtype index. It does not
assume that decoding preserves distinctness of product-state pairs, or need
to merge coincident output pairs. Tensor action on each product is earned
using `MatrixMap.kron_map_of_kron_state`. The short product-composition
calculation follows the already proved private RegionRecovery pattern.

The theorem concerns this fixed code and this normalized Bell witness. An
eligible regional output need not itself be pure or literally Bell before
decoding. Eligible regions do not entangle every input: the fourth control
proves that actual product inputs remain products. No generic
entanglement-breaking interface, channel capacity theorem, or dimension-free
converse for a fixed arbitrary reference is asserted. The existing
arbitrary-finite-reference sufficiency remains unchanged.

## Controls and preservation

Four inline controls establish:

1. Both recovering triples FGH and FGK give nonseparable actual Bell outputs.
2. The eight-site complement of F gives a separable Bell output.
3. Empty and full retained regions give the expected opposite outcomes.
4. On recovering FGH, a basis logical input tensored with any reference
   density has its actual product output and is separable.

The complete 152-line initial source passed without any source edit. The
current source, initial snapshot, and attempt-1 snapshot are byte-identical,
including the public declaration, proof, and all control statements and
bodies. `statement-preservation.json` records the exact declaration and
control-header hashes. There is no synthetic failed attempt or source delta.

## Validation

The author ran only:

```text
bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterRegionEntanglement
```

The worker identity was Codex, investigation
`codex-grid-three-box-cluster-region-entanglement-2026-11-04`, coordination
role `worker`, with `LAKE_NO_EMIT=1` and `PHYSPROOF_SESSION_ID` unset.

Attempt 1 completed with actual wrapper and build-log exit codes both zero:
18,440 jobs, own leaf 12 seconds, one named check, one pure-kernel guard,
and one complete explicit axiom report containing exactly `propext`,
`Classical.choice`, and `Quot.sound`. All four controls compiled. There were
zero warnings or errors from this leaf, and no source or runner budget
override. Inherited dependency messages remain in the complete raw stream.

The final source SHA256 is
`5dae1d5e48ba76396b2cc55b4b16fa3589c30d005475cd58d236bbbd2ac6f434`.
The full raw build stream has 2,431,610 bytes and SHA256
`0a08c46c2b251456e12d0e7bc41e536624f2365f9276815dd4f968b0d91003d3`.
Both the raw build and wrapper streams are retained as verified lossless
gzip files, with raw and compressed hashes in `compression.json`. Exact
snapshots, dual exit sidecars, the attempt receipt, runner, and the final
target-output excerpt are retained alongside them.

This is an author targeted incremental build using a private seeded cache.
Parent and two peers independently reviewed the complete source and observed
that exact build evidence. It is not an independent clean replay, external
kernel run, canonical integration, or publication receipt.

## Dependency and ownership boundary

The branch starts from exact reviewed dependency
`21f299c45613c34601ee89844eca5fbc8026f962`, the RegionDephasing package. That
explicit predecessor supplies the actual noise and all-reference
separability theorem; no new dependency on RegionChannelPrivacy was needed.
The sole import is `PhysProof.Targets.GridThreeBoxClusterRegionDephasing`.

Parent prepared the private nonsymlink cache under the predecessor's shared
build lock with `cp -a --reflink=auto`, checked a distinct representative
olean inode, and ran `setup-worktree.sh` successfully. This is private cache
separation and seeding evidence, not evidence of a fresh dependency rebuild.

The twelve routed manual hashes were revalidated against their earlier full
reading in this continuous collaboration. A later combined core read was
partially truncated and is not claimed as a new complete reading. Thirteen
source/toolchain pins and six protected inputs were checked, with the
protected inputs unchanged from the exact base. The historical preflight's
RegionDecoder line-anchor imprecision is corrected explicitly in
`preflight-anchor-correction.json`; the historical receipt is preserved.

Only the new target and this task's META directory are owned. The original
area-law target, geometry target, root imports, catalogue, build wrapper, and
configuration were preserved. Parent owns registry submission, integration
coordination, and mailbox handoff. The source commit identity and normal
signature are recorded in `source-commit.json` after the reviewed commit;
`artifact-manifest.json` covers every owned source/evidence file except
itself. Worker push, integration, and publication remain separate events.
