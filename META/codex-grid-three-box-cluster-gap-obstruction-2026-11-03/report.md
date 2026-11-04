# An actual cluster partner obstructs two-site unique ground models

The new leaf constructs the actual vector
`threeBoxClusterPartner = (0000 + 0011 - 1100 + 1111)/2`, in the accepted
F,G,H,K order at sites (1,2),(1,1),(0,1),(0,0), with zero spectators. The
previously proved cluster is `(0000 + 0011 + 1100 - 1111)/2`. Four distinct
computational basis vectors establish the partner's normalization and genuine
orthogonality to the existing cluster vector.

The central theorem proves equal **complex** energy expectation for any actual
operator supported on a set of cardinality at most two. It assumes neither
Hermiticity nor a norm bound on that operator. Expanding only the four-by-four
branch entries, the phase difference affects eight ordered cross-logical-bit
entries. If the support misses F or G, every affected entry vanishes because
those configurations differ outside the support. If both F and G are present,
the cardinality premise proves the support is exactly {F,G}; the four entries
changing the other logical bit vanish, and the remaining two ordered pairs
cancel by the actual local matrix's independence of the exterior bit. This
last cancellation does not require a conjugacy or Hermiticity assumption.

The resulting grid theorem sums these identities for onsite and nearest-neighbor
edge terms. For an actual cluster eigenvector, applying `FullSystemGap` to the
normalized orthogonal partner gives `Δ ≤ 0`. This conclusion assumes the actual
eigenvector equation and the existing all-vector gap predicate; it does not
assert that the cluster is an eigenvector of every local Hamiltonian.

A stronger theorem excludes bare `UniqueGround` for every `IsGridHamiltonian`,
without a separate positive-gap premise. Its private general helper takes a
Hermitian matrix and a genuine all-vector lower energy bound, and proves that
any vector attaining that bound is an eigenvector. The shifted matrix
`K = H - E I` is Hermitian and positive semidefinite by its actual quadratic
form. The attained real energy and vanishing imaginary part yield a zero
complex quadratic form. Mathlib's `PosSemidef.dotProduct_mulVec_zero_iff`
then gives `K ψ = 0`. Applying this to the partner, phase uniqueness contradicts
its normalization and orthogonality. Hermiticity comes from `IsGridHamiltonian`,
not from an unstated field of `UniqueGround`.

The broader arbitrary-two-site assertion is the single-operator expectation
theorem. The exported no-unique-ground theorem is specialized to the actual
onsite/nearest-neighbor grid Hamiltonian sum. No general reduced-density-matrix
identity, arbitrary two-body-sum uniqueness theorem, asymptotic or approximate
obstruction, or original area-law result is claimed.

Three inline controls establish: zero local Hamiltonian with the actual cluster
eigenvector and gap zero; the accepted three-site parent with unique ground and
gap lower bound one; and the resulting impossibility of an onsite/edge
decomposition for that same parent. The third is a concrete consequence of the
new obstruction, not a premise in its proof. These controls separate the
at-most-two-site restriction from the existing three-site containing-support
certificates. No minimum-support or exact-gap-attainment assertion is added.

## Dependency and ownership

The exact reviewed predecessor is
`00012666089832a1e3256a490a46a849e9c591ef`, dependency task
`codex-grid-three-box-cluster-ground-2026-11-03`. The only owned paths are
`PhysProof/Targets/GridThreeBoxClusterGapObstruction.lean` and this META
directory. The new leaf imports the accepted cluster parent. No existing Lean
source, root import, original target, catalogue, registry, mailbox or lifecycle
artifact was edited. Gemini remains the named integrator.

The parent prepared a private reflink cache from the completed ground worker
under its shared build lock, checked distinct representative olean inodes and
ran setup successfully. Worker readback confirms no .lake symlink and distinct
representative inodes. This is seeded incremental evidence, not clean replay.
The twelve routed manuals were previously fully read in this continuous
session; their current hashes all match the earlier reading. The reading
receipt explicitly records revalidation rather than claiming another full read.

The bounded duplicate/history search found the existing opposite-corner Bell
positive-gap obstruction and global unitary ground transport, but no cluster
two-site energy or bare-unique-ground obstruction. Mathlib supplies the genuine
PSD kernel lemma and Hermitian quadratic-form facts. Small private basis-energy
and actual amplitude bridges repeat necessary private interfaces from existing
leaves, with no enumeration of the 512-configuration space.

## Attempt boundaries and validation

Every attempt used the exact command
`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterGapObstruction`
with explicit codex/task/worker identity, unset session ID, `LAKE_NO_EMIT=1`,
and the ordinary 500,000-heartbeat budget. No source budget override or new
admission was introduced. All attempts retained the complete intended source.

1. Attempt 1 FAILED with actual exit 1. Ordinary elaboration failed in the
   vector expansion, broad-simplifier self-inner handling, scalar/real casts,
   matrix notation and cardinality API; a local energy proof also shadowed the
   edge-family binder. The guards correctly rejected dependent failed proofs.
2. Attempt 2 FAILED with actual exit 1. The actual support/cancellation argument
   elaborated, but scalar/cast and pair-cardinality normalization still failed.
   Neither failed package is treated as validated by partial elaboration.
3. Attempt 3 PASSED the complete package, actual exit 0, 18,398 jobs, all six
   guards and three standard-trio reports. One own line-length warning remained.
4. Attempt 4 PASSED after wrapping that one line, actual exit 0, 18,398 jobs,
   own leaf 3.8 seconds, zero own warnings/errors, six guards and three reports
   containing only `propext`, `Classical.choice`, and `Quot.sound`.

The six guarded exports are one definition and five theorems. All public
headers and all three control statements are byte-identical to the first
candidate; the partner definition body is unchanged. The complete initial-to-final
diff and all three adjacent attempt diffs are retained. Exact source snapshots,
full raw logs, actual exits, wrapper output and receipts preserve every boundary.
Compression is lossless and verified by decompression/hash equality, with no
whitespace normalization. The artifact manifest covers the owned source and all
owned META artifacts except itself.

Final source SHA-256:
`fb7425d475fa3567cc5d02a21462f7ed1351c9dc1a9fcca87c49665095c33a6d`.
Final raw log SHA-256:
`5b9af6c1441f60810003bc62b0c7a96e622bba687e87eb8e60b0dde1988ea757`.
Source and final attempt snapshot match exactly. Historical dependency paths
and diagnostics remain visible in the seeded log; the actual own-leaf compiler
invocation is in this worktree. The target excerpt is only a convenience.

Evidence grade: author targeted seeded compilation plus independent complete
source/delta and observed-author-log review. This does not establish independent
clean replay, external-kernel acceptance, canonical integration or publication.
The parent handles registry submission and the Gemini handoff after fixed-tip
verification.

## Signed worker handoff

Source commit `255e7a31c0077811f5145a55ecb5fc79ac715d37` has good signature `G`.
Normal secret-scan and bound-widening hooks passed. The catalogue guard warned
that a fresh scan would change `.sorry-db`, explicitly leaving it unmodified.
The catalogue is outside this claim and was neither edited nor staged. No
hook or signing bypass was used. The separate evidence commit carries this
report and the complete owned artifact manifest. Branch signing and transport
do not establish canonical integration or publication.
