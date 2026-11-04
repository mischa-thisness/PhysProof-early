# Two-site marginals hide the cluster phase until a third site

The generic physics theorem identifies the actual expectation of a lifted
complex local matrix with its trace pairing against the grid reduced matrix:
`inner ℂ Ω (asMap (liftLocal A a) Ω) = trace (a * reducedDensity Ω A)`.
It requires neither normalization of the vector nor Hermiticity of the matrix,
and introduces no nonempty-dimension or positive-q premise. A private polarized
coefficient-matrix identity follows by reindexing the finite inner-product sum
through `configurationEquiv`. The existing actual local-action identity then
supplies the result by matrix associativity. No density normalization or
assumed expectation formula substitutes for this bridge.

The target applies that bridge to the already constructed normalized orthogonal
cluster pair. Equality of the complex expectations for every local matrix,
proved in the accepted gap-obstruction predecessor, determines the full reduced
matrix through `Matrix.ext_iff_trace_mul_left`. Thus the two reduced matrices
are exactly equal on every region of cardinality at most two, including
nonadjacent pairs and spectators.

Some region of cardinality exactly three has unequal reduced matrices. If no
such region existed, the new at-most-two theorem would complete equality on
every support certificate of the actual parent, since those certificates have
cardinality at most three. Unpacking each actual `SupportedOn` witness and
using the trace bridge would give equal expectation for every parent term.
Each term annihilates the cluster state, so their actual nine-term sum would
give zero partner energy. The parent's gap lower bound one, applied to the
actual normalized orthogonal partner, contradicts that conclusion.

Together these theorems earn minimum distinguishing region size three for
these two fixed states. The distinguishing triple is existential: the new
export does not select an explicit triple or observable. No minimum support
of each individual parent term, exact spectral-gap attainment, approximate
or asymptotic indistinguishability, reconstruction theorem, or original
general area-law result is asserted.

Six inline controls check the scope: an arbitrary local matrix on the zero
vector; the full complex reduced trace for every unnormalized vector; an
actual non-Hermitian scalar matrix with imaginary expectation on a norm-two
vector; the empty-region marginal; a concrete separated pair; and the actual
normalized orthogonal vectors together with all pair equalities and a
three-site distinction. The last control combines earned results without
adding premises to their proofs.

## Exact dependency and ownership

The reviewed predecessor is `a9970749a25249fbaf92407f886d098ea8580664`, dependency
task `codex-grid-three-box-cluster-gap-obstruction-2026-11-03`. It already
contains the actual partner and accepted three-site parent. The later
Variational and TwoBody extensions are unnecessary and are not imported.
The owned paths are the two new Lean leaves and this META directory only.
The Physics leaf imports `GridLocalAction`; the target imports it through the
new Physics leaf and imports the existing gap obstruction. No existing Lean
source, root import, Geometry module, catalogue, registry, mailbox or lifecycle
record was edited. The original area-law source remains at SHA-256
`2ab5de3e735e390185a159fd5b69c52a1541c9f095eafaecc764e0bcaf8b778f`.

The parent copied a private nonsymlink cache with reflinks from the completed
gap worker under a shared build lock, checked a distinct representative olean
inode and completed `setup-worktree.sh`. This is seeded incremental evidence,
not a clean replay. All twelve routed manuals remain byte-identical to those
fully read earlier in this continuous worker session; the reading receipt
records hash revalidation, not another full reread. The bounded duplicate and
attempt-history search found the necessary coefficient action and supported
expectation APIs but no existing local trace or cluster marginal theorem.

## Validation and retained attempt boundaries

Both attempts ran the normal wrapper for
`PhysProof.Physics.Quantum.GridLocalExpectations` and
`PhysProof.Targets.GridThreeBoxClusterMarginals`, with explicit `codex` agent,
task investigation ID, worker role, unset session ID and `LAKE_NO_EMIT=1`.
The ordinary `lakefile.toml` budget is 500,000 heartbeats; neither source adds
a budget override or admission.

1. Attempt 1 FAILED, actual exit 1. The generic identity and its pure-kernel
   guard/axiom report passed, but two arithmetic steps in the actual
   non-Hermitian control failed. The private helper also had three unused
   simplifier arguments. The target's dependency prevented its validation;
   its scheduler `Ran` line is not a successful source compilation claim.
2. Attempt 2 PASSED, actual exit 0: 18,402 jobs, Physics 4.8 seconds and target
   3.0 seconds. Both own compiler invocations name this private worktree.
   All three public theorems have checks, pure-kernel guards and explicit
   axiom reports containing only `propext`, `Classical.choice` and `Quot.sound`.
   All six controls passed, with zero own warnings or errors.

The three public theorem signatures and proof bodies, and all six typed
control statements, are byte-identical from the first complete draft to the
final sources. The only delta removes unused private-helper simplifier
arguments and makes the non-Hermitian control's imaginary-part contradiction
and scalar commutation explicit. The target source is entirely unchanged.
Complete snapshots, full raw logs, actual wrapper/runner exits and the delta
are retained; compression, if used, is lossless with roundtrip hashes.

Final source hashes are
`010191495c9e4e26d0cb6ee631640088c1b0e3328fc4abb667b7261a64d85738`
for `GridLocalExpectations.lean` and
`52915aa8212bf4ed3087cc456cf6d110267229c69eb6f7e85149ab8517681d53`
for `GridThreeBoxClusterMarginals.lean`. The final full raw log has SHA-256
`26d70d698c1b1a4711f9ba0b0274e07059479fdc47013d36bbc1a2ef81d8c03c`.

Independent reviews are recorded separately in this directory. Their grade
is source review plus observation of the author's targeted incremental build,
not independent compiler replay. Worker submission, canonical integration,
full integration build and public publication are separate later boundaries
owned by the named integrator.

The normally signed source commit is `abdb5aa3c51d66585626379febadc8bc5f8f2cf7` (signature status `G`).
Normal hooks passed; the catalogue guard issued its expected generated-drift
warning and explicitly left `.sorry-db` unchanged. No bypass or unrelated
catalogue edit was used. Both peer reviews and the parent review are retained
verbatim in `reviews.json`, with their evidence grades stated separately.
