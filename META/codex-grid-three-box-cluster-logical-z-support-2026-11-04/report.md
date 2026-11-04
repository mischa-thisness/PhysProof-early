# A logical phase needs one copy bit or the intact Bell pair

For the actual coherent cluster columns p and m, a supported complex operator
with distinct eigenvalues on p and m requires a region containing F, G, or
both H and K. Conversely, every such region contains a full local unitary
acting as p ↦ p and m ↦ −m. Here F = (1,2), G = (1,1), H = (0,1), and
K = (0,0), on the fixed 3×3 grid with qubit local dimension.

The two new public theorems in
`PhysProof/Targets/GridThreeBoxClusterLogicalZSupport.lean` are:

- `PhysProof.GridAreaLaw.threeBoxCluster_supported_distinct_eigenvalues_eligible`:
  any actual complex operator supported on A with eigenvalues α ≠ β on the
  two actual normalized columns forces F ∈ A or G ∈ A or (H ∈ A and K ∈ A).
- `PhysProof.GridAreaLaw.threeBoxClusterLogicalZGate_exists_iff`:
  existence of an actual `LocalGate` with support contained in A and the two
  logical Z actions is equivalent to that criterion.

There are no new public definitions. The stronger necessity theorem assumes
neither Hermiticity nor unitarity nor real eigenvalues. Both eigen-actions
and their distinctness matter: a scalar identity with equal eigenvalues can
have empty support, and one fixing action alone does not force distinction.
These last observations are mathematical preflight checks, not additional
exported or inline Lean controls.

## Mathematical mechanism

Actual equality of reduced matrices makes every complex local trace pairing
equal. Applying this to the supported operator and the two norm-one code
columns would equate its distinct eigenvalues. The existing exact coherent
regional classification therefore supplies the necessary condition.

Sufficiency constructs the representatives on all three minimal supports:
existing Z_F, a genuine diagonal Z_G, and the full four-dimensional tensor
unitary X_H ⊗ X_K. The latter exchanges the occupied branch pairs 0↔1 and
2↔3, with unchanged exterior coordinates. The coherent columns are the
actual normalized combinations r(b0+b1) and r(b2−b3), so this exchange fixes
the first and negates the second. Its full-space unitarity is earned from
the tensor product of Pauli X matrices; it also exchanges the unused HK
patterns 01 and 10. It is not the earlier sparse two-pattern observable.

The private diagonal and finite-column/gluing arguments adapt the reviewed
CoherentPair and LogicalPauli methods. The separate LogicalSupport file was
read as an external proof-pattern reference and is pinned explicitly; it is
not imported or required by this package. The sole import is
`PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification`.

This classifies an exact action on this fixed two-dimensional code. It does
not assert a generic code distance, elementary gate arity, circuit depth,
or a recovery channel. Spectator amplitudes remain those of the fixed code;
the retained region may include spectator sites.

## Four compiled controls

1. Source line 218 constructs actual full local gates with exact supports
   {F}, {G}, and {H,K}, each with the two stated actions.
2. Line 227 treats both complements of {F,G,H} and {F,G,K}: each has six
   sites, and every complex operator supported there fails the two Z±1
   actions. This control does not itself quantify over arbitrary distinct
   eigenvalues, although the first public theorem does.
3. Line 240 similarly excludes the Z±1 actions on H alone and K alone.
4. Line 251 proves the actual HK gate acts on every complex superposition
   αp+βm as αp−βm. This includes nonreal coefficients; it is not an explicit
   numerical non-Hermitian-operator example.

## Exact validation and preservation

Only one build attempt was made:

```text
bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterLogicalZSupport
```

It used the Codex worker investigation
`codex-grid-three-box-cluster-logical-z-support-2026-11-04`,
`LAKE_NO_EMIT=1`, and an unset `PHYSPROOF_SESSION_ID`. Both actual exit
sidecars are zero. The wrapper reported 18,418 jobs, own leaf 13 seconds,
and elapsed wall time 18.591 seconds. Both exact-name checks and both
`assert_pure_kernel` guards passed. Both complete explicit axiom reports
contain exactly `propext`, `Classical.choice`, and `Quot.sound`. All four
controls compiled. There are zero diagnostics from this leaf and no source
or runner budget override. Inherited dependency diagnostics and replayed
seed-path traces remain in the full raw stream; the new leaf's compiler
invocation uses this worktree's own source path.

Initial source, current source, and attempt-1 snapshot are byte-identical:
264 lines, SHA256
`1761cdb023fc5a2db41340bf06b55f4b29ed7800e7330331b257bd58c3f8f98f`.
Thus both complete public declarations/proofs and all four control blocks
are unchanged. There is no failed attempt or source delta to reconstruct.
Full header strings and hashes are recorded with a balanced top-level body
delimiter parser in `statement-preservation.json`.

The raw build stream is 2,405,891 bytes, SHA256
`ddd6887b24323ecd279af4e5203edf7131ea091a42e79a52a02cb831cef61264`.
The raw and wrapper streams are retained as lossless gzip files. Their exact
raw/compressed hashes, byte counts, and verified round trips are in
`compression.json`; snapshots, receipts, dual exit sidecars, target identity,
runner, and the complete own-target output excerpt are also retained.

Parent and two peers independently read the complete source and verified
this exact author build evidence. The grade is targeted incremental wrapper
compilation with a private seeded cache plus independent source/evidence
review. It is not a reviewer build, independent clean replay, external
kernel check, canonical integration, or publication.

## Inputs and ownership

The branch starts from fresh fetched origin/main
`094a695cf55c48b0b5a582d1a1460cef85bc9189`. No pending worker dependency was
needed. Parent acquired the exact path claim and prepared the private cache
under the stopped predecessor's shared `.lake-build.lock` with
`cp -a --reflink=auto`. The cache is not a symlink, a representative olean
has a distinct inode, and `setup-worktree.sh` exited zero. This is cache
separation evidence, not a clean dependency rebuild.

The twelve routed manual hashes match their earlier full reading in this
continuous collaboration. A current combined reread was partly truncated;
it is not represented as new complete reading evidence. Sixteen local
source/toolchain pins, one external read-only pattern, and six protected
inputs were rehashed. Protected inputs remain byte-identical to the exact
fresh base: original area law, geometry target, root imports, catalogue,
lake configuration, and build wrapper.

Only the new target and its own META directory are owned. Parent handles
registry submission and mailbox handoff; Gemini remains the integrator.
Normal signed commits and their exact source identity are recorded after
review. The artifact manifest includes every owned source/evidence file
except itself. A worker push is distinct from canonical integration and
publication.
