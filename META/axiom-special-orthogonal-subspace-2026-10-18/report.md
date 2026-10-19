# SO subspace transport support

The checked prerequisite defines extension by identity, restriction of a map
fixing the orthogonal complement, and faithful concrete SO(k) embeddings along
any orthonormal basis of a k-dimensional Euclidean subspace. The image is exactly
the pointwise stabilizer of the orthogonal complement. Determinants are preserved.
Equal-dimensional subspaces admit an orientation-preserving ambient transporter.

The generic extension, restriction, conjugation and determinant APIs are complete.
`embed`, `embed_injective`, `isometryHom_embed`, and `mem_range_embed_iff` connect
them to the existing concrete special orthogonal matrix group. The module imports
only SpecialOrthogonalReflections, Mathlib and AssertPureKernel, avoiding an
SOConnectivity import cycle. No existing theorem or axiom statement changes.

The exact dependency is parent reflection checkpoint
044fcb0bd9bdd646e93e469d8bed8af0d9976ff0, merged history-preserving after its targeted
build passed. Our build-07.log passes 8268 jobs and every pure-kernel guard. All
preceding failed logs remain available; failures were local Lean API, coercion
and simplification issues, not changed mathematical premises. The fresh base was
3aecebab5513f1cbebc199eb30ebd2efe37c6e10.

This is a checked dependency checkpoint, not final submission or the sixth axiom
retirement. Concrete range transport, stabilizer controls, final scans and final
evidence are still in progress. Builds use private COW cache, worker identity,
no session ID and LAKE_NO_EMIT=1. No canonical lifecycle/report/publication action
is authorized or performed by this worker.

## Completed followup

The final source adds `fix_orthogonal_conjugate_iff`,
`conjugate_mem_range_embed_iff`, `exists_conjugating_ranges` and
`range_le_of_normal`: a normal subgroup containing one k-plane rotation subgroup
contains every k-plane rotation subgroup. Transporters belong to SO(n), with
orientation corrected inside the source subspace when needed. No assumption of
connectedness or closedness enters these algebraic support results.

`mem_range_embed_orthogonal_singleton_iff` identifies the hyperplane rotation
subgroup with the exact stabilizer of its normal vector. The named control
`exists_nontrivial_stabilizer_three` embeds -I_2 to produce a nonidentity SO(3)
element fixing every specified nonzero vector. An inline example instantiates
the vector with the first standard unit vector. The proof of nonidentity checks
the 00 matrix entry and then uses the faithful embedding.

Final build-10.log passes 8268 jobs and all 19 pure-kernel guards, with no warnings
in this module. Imports retain existing warnings. The four final scoped audits
(conditional form, axiom discharge, exfalso vacuity, unused hypotheses) contain
zero findings in this file. Build logs 01 through 10 are preserved, including
failed iterations. The read-only independent review is recorded in review.md.
The reviewed final source hash is bound in validation.json.

This completes the assigned support module. The full odd/even SO(n) simplicity
assembly remains a different task; no retirement is counted here. The integrator
should merge the fixed submitted SHA, build the consuming cohort, and handle
canonical root imports, reports and publication. The only dependency is the
fixed reflection checkpoint already in history; no new package or toolchain is
needed.

In plain language: rotations restricted to any chosen flat subspace extend to
rotations of the whole space by leaving every perpendicular direction alone.
The proof shows exactly which whole-space rotations arise this way, and how to
move such a rotation subgroup between subspaces. Analogy confidence: 98/100;
all spaces here are finite-dimensional real inner-product spaces.
