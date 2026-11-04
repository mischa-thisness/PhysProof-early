# Every distinguishing cluster region supports a perfect binary readout

The actual cluster state and its normalized orthogonal partner admit a perfect
binary readout on a region A exactly when A contains F=(1,2), G=(1,1), and at
least one of H=(0,1) or K=(0,0). This strengthens the reviewed reduced-matrix
classification for this particular pair. Inequality of arbitrary density
matrices is not treated as sufficient for perfect discrimination.

The construction restricts the four occupied branch configurations to A. F and
H-or-K make those restrictions injective; containing both F and G makes the
four required coherence transitions agree on the exterior. The sparse local
matrix exchanges restricted branches 0/2 positively and 1/3 negatively. Its
actual lifted expectations are +1 and -1 on the two fixed vectors.

The effects (I+Q)/2 and (I-Q)/2 are positive on the entire local configuration
space. Their proof decomposes I+Q and I-Q into two rank-one Gram matrices and
a positive diagonal on unused configurations. The complementary effects sum
to identity, giving an actual POVM. Local trace duality and normalization earn
all four deterministic Born probabilities and equal-prior binary success one.

For necessity, the existing region classification supplies equal reduced
matrices when the site criterion fails. The proved identical-state control
then gives success one half for every binary measurement. This excludes a
perfect readout without assuming the desired conclusion.

This is classical discrimination of two fixed states. It makes no coherent
recovery, general error-correction, Hamiltonian or approximation claim. The
sparse construction gives half effects on unused configurations, so no globally
projective-measurement claim is made.

## Exact API and controls

One public definition and two public theorem bundles are added:

- `threeBoxClusterRegionReadout A hA`: the actual parameterized binary POVM.
- `threeBoxClusterRegionReadout_perfect`: all four Born laws and success one.
- `threeBoxCluster_perfect_region_readout_iff`: existence of an actual perfect
  binary readout exactly under the site criterion, for every region A.

Every public export has its own exact-name check, transitive kernel guard and
explicit axiom report. Five actual controls instantiate success one on FGH,
success one on the other minimal region FGK, success one on the full grid,
success one half for every binary POVM on the seven-site complement of H/K,
and both half probabilities on the unused FGK pattern 010. The two minimal
region controls also verify cardinality three. No global configuration
enumeration is used in the proofs.

## Dependency, attribution and ownership

The exact reviewed submitted base is classification tip
`7deaabb0a33095b9288d7f2c8367413131af2c2f`, task
`codex-grid-three-box-cluster-region-classification-2026-11-04`. The sole
source import is GridThreeBoxClusterRegionClassification. No dependency merge
is needed.

Private Gram/remainder positivity and Born algebra adapt the reviewed FGH
Readout proof, with explicit source attribution: tip
`86f1ed573749ea3f0a8ded5d323768211d0ae0c7`, source SHA-256
`3c28580fcad58d9cfd945bd581113c3ca5978f489d1989942c99c2aca097a4fd`.
This external source is a read-only proof template, not an imported logical
dependency. The new arbitrary-region restriction and exterior-agreement facts
are earned within this leaf.

Only the new target and this META directory are owned. Root imports,
predecessors, catalogues and canonical sources remain unchanged. This target
can be imported at the root but must not be imported back into its ancestors,
including GridIsoperimetry. The parent handles worker mailbox and registry
submission; Gemini alone owns canonical integration and publication.

All twelve routed manuals match their earlier full-reading hashes in this
continuous worker session; this is revalidation, not a new complete-reread
claim. Thirteen dependency/toolchain hashes and the external proof-template
hash are pinned. The parent supplied the claimed isolated worktree and private
reflink cache under the completed seed's shared lock. Readback independently
checks the exact base/branch, nonsymlink cache and distinct sampled olean inode,
without claiming to rerun setup.

## Attempt boundaries and evidence

All three attempts used the normal wrapper:

`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterRegionReadout`

Identity was codex, this task's investigation ID, worker role, no emission,
and session ID unset. The default 500,000-heartbeat budget was retained; no
admission, native decision bypass or budget override was introduced.

1. Attempt 1 FAILED, actual exit 1. Four private exterior-agreement goals
   remained after simplification expanded a vertex into two coordinates.
   The actual POVM definition passed its kernel guard, but both theorem guards
   rejected the propagated `sorryAx`. This does not validate the whole package.
2. Attempt 2 PASSED, actual exit 0: 18,408 jobs, own leaf 4.6 seconds, three
   checks/guards and three complete reports containing only `propext`,
   `Classical.choice` and `Quot.sound`. There were zero own warnings or errors.
   The only change adds four explicit applications of the already-proved
   exterior equalities to coordinate pairs. All three public declarations,
   including their bodies, and all five complete controls are byte-identical
   to the initial draft.

3. Attempt 3 PASSED, actual exit 0: 18,408 jobs, own leaf 4.0 seconds, all
   three checks/guards/standard-trio reports, zero own diagnostics. The normal
   pre-commit whitespace check had found one extra empty line at EOF before
   any commit or commit-hook execution. Removing exactly that trailing LF
   prompted this final exact-source build. Attempt 2 remains a successful
   historical build; all declarations and controls remain byte-identical.

Frozen source SHA-256:
`7a4af9bbe677b4067564741701efa58b0df8f826f2ce1ec1012363f78bb3c4dc`.
Final raw log SHA-256:
`3acab90d84f9166190cdd9200c007ede79cd897610864911bb89bcbeabe10ec5`.

All three exact source snapshots, raw and wrapper streams, actual exit sidecars,
receipts and full source delta are retained. Lossless compression records
original/stored hashes, sizes, trailing whitespace and exact roundtrips. The
plain final-target excerpt is only a reading aid. The complete artifact
manifest covers every owned source and META file except itself. Historical
dependency paths and diagnostics remain in the logs as replayed cache evidence;
the final leaf invocation is in this worker's actual source tree.

Evidence grade is targeted author incremental compilation with a private seeded
cache, plus parent and two independent source/delta reviews and observation of
the retained author logs. It is not independent clean replay, external-kernel
acceptance, canonical integration or publication. Worker signing and transport
do not upgrade that grade. Reviewer receipts and source commit/hook identity
are retained separately.

The normal signed source commit is `76ada137882d019cd10fff16a6ea7b274ad9fc00`, signature
status G. Secret scanning and bound-widening checks passed. The catalogue
guard emitted its advisory for the new source and explicitly left `.sorry-db`
unchanged. No hook bypass or worker catalogue regeneration was used.

The first two source snapshots also retain their original extra EOF blank
line. They are stored as lossless `.lean.txt.gz` files with original/stored
hashes in compression.json so the normal whitespace check accepts the evidence
without changing any historical source bytes. The final snapshot remains plain.
