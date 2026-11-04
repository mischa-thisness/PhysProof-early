# The cluster label disappears when either repeated-bit site is lost

The actual cluster state and its normalized orthogonal partner differ in the
signs of both branches whose repeated F/G bit is one. Any operator supported
away from F=(1,2) or away from G=(1,1) has zero entries between the two logical-bit
sectors. This kills all eight cross-sector contributions in the four-branch
expectation expansion. No bound on the region's cardinality is needed.

Complex trace duality converts this expectation identity into equality of the
actual reduced density matrices. Both entire eight-site complements therefore
have the same state after either F or G is discarded. Every finite-outcome POVM
on such a region has identical outcome laws. For every binary POVM, actual
equal-prior success is exactly one half, using the existing proved
`FiniteQuantumRecordDiscrimination.identical_control`.

This is a finite, fixed-state discrimination result. It introduces no recovery
map or general quantum error-correction criterion, and makes no claim about
discarding H or K. The missing-site premise is sufficient, not necessary:
the FG pair contains both sites and still has equal marginals. The existing
three-site distinguishing-region theorem shows that equality is not global.

## Exact exports and controls

There are three public theorem bundles and no new public definitions:

- `threeBoxCluster_reducedDensity_eq_of_missing_site`: exact matrix equality
  for arbitrary regions omitting F or G.
- `threeBoxCluster_measure_eq_of_missing_site`: equality of actual probability
  distributions for every finite outcome type and POVM on such a region.
- `threeBoxCluster_binarySuccess_eq_half_of_missing_site`: every binary
  measurement has equal-prior success one half on the fixed pair.

All three have exact-name `#check`, `assert_pure_kernel`, and explicit
`#print axioms` entries. Four inline controls prove equality on each full
eight-site complement separately, demonstrate the sufficient-not-necessary
premise with FG, and instantiate existing actual three-site inequality.
No desired equality, purity or measurement conclusion is taken as a premise.

## Dependency and ownership

The exact reviewed predecessor is
`f02bb328700eff03f294758862931f685eed8ec6`, task
`codex-grid-three-box-cluster-marginals-2026-11-03`.
The sole source import is `PhysProof.Targets.GridThreeBoxClusterMarginals`.
It supplies the actual partner, complex local trace identity, and the limited
three-site distinction control. The later explicit witness, readout and
coherent-pair tasks are not dependencies.

Only `PhysProof/Targets/GridThreeBoxClusterErasure.lean` and this META directory
are owned. Existing source, `PhysProof.lean`, generated catalogues and canonical
records are unchanged. The parent handles mailbox and registry submission;
Gemini owns integration and publication. This target must not be imported back
into its ancestors, including GridIsoperimetry.

The parent supplied the claimed worktree and private cache seeded under the
completed predecessor's shared lock. `setup-readback.json` independently records
the exact branch/base, nonsymlink cache and distinct sampled olean inode. It
does not claim to have independently rerun the parent's setup operation.
All twelve routed manual hashes match the earlier full-reading basis in this
continuous worker session. Fourteen dependency hashes are retained. The
truncated core refresher output is not claimed as a new complete reading.

## Attempt-specific validation

Both attempts used the repository wrapper:

`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterErasure`

Identity was `PHYSPROOF_AGENT=codex`, this task's investigation ID, worker
coordination role, `LAKE_NO_EMIT=1`, and `PHYSPROOF_SESSION_ID` unset. No heartbeat
or recursion budget override, admission or trust bypass was introduced.

1. Attempt 1 FAILED, actual exit 1. The minimal import closure does not include
   GridLocalityWitness, so the initially referenced support-zero field was
   unavailable. The private helper failed and all three downstream kernel guards
   rejected the generated `sorryAx`. This was not a successful validation of the
   public exports; their printed types did not change the failure grade.
2. Attempt 2 PASSED, actual exit 0: 18,404 jobs, own leaf 15 seconds, three
   checks/guards and three complete axiom reports containing only `propext`,
   `Classical.choice` and `Quot.sound`. There were zero own warnings or errors.
   The sole source change unpacks `SupportedOn` and proves the same vanishing
   entry directly from `liftLocal`'s exterior-agreement condition. No extra import
   was added. All three public declarations including their proof bodies, and
   all four control headers, remain unchanged from the first complete candidate.

Final source SHA-256:
`d96ca3a43a11045ad2d651f936973c13fe57e126dbd5e962de9ceb438c0905a2`.
Final raw log SHA-256:
`e90d0f6c63ed27a2c0126c250c8211515766774e72eb5dc46cedb555ea775d53`.

Both exact source snapshots, receipts and actual exit sidecars are retained.
Full raw and wrapper streams and the source diff are losslessly compressed;
original/stored hashes, sizes, whitespace statistics and byte-for-byte
roundtrip checks are recorded in `compression.json`. The plain final-target
excerpt is only a reading aid. The evidence manifest covers the owned source
and every owned META artifact except the manifest itself.

The final log invokes the compiler on this worker's actual source path.
Historical paths and diagnostics replayed from seeded dependencies remain in
the full log and are not represented as fresh compilation in another tree.

Evidence grade: author targeted incremental wrapper compilation with a private
seeded cache, together with independent complete source/delta review and
observation of the author's retained build evidence. This is not independent
clean replay, external-kernel acceptance, canonical integration or publication.
Signed worker commits and branch transport, when recorded, do not upgrade that
grade. Exact reviewer records are stored separately in `reviews.json`.

The normal signed source commit is `6c1ad3a50ba99829fb7c2b952ed495a0865ff7a4`; its signature status is G.
Normal hooks passed, including secret and bound-widening checks. The catalogue
guard emitted the expected advisory for a new Lean source without staging
`.sorry-db`; it explicitly left that working file unchanged. No hook bypass or
worker catalogue regeneration was used.
