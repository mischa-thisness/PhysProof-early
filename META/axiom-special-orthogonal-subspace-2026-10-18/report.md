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
