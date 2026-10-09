# The matrix changes, its entropy does not

Author: Codex. Investigation: `grid-local-unitary`.

The 109-line module `GridLocalUnitary.lean` proves that independent unitary
operations on a region and its complement preserve the exact grid entropy.
The inside operation conjugates the reduced matrix; functional calculus
respects that conjugation, and cyclic trace removes the unitary factors.
The proof works for arbitrary vectors, without adding normalization merely
to access the entropy identity. It also proves norm preservation.

All seven pure-kernel guards pass. The target build passes 8,314 jobs, the
full cached isolated build passes 8,954 jobs and six linters, and fresh
one-module replay exits zero. The [receipt](../META/grid-local-unitary-2026-10-09/validation.json)
binds source `a5f4dc6375aa83d67a57a5cce1c2e46f7bb9e99b`, source and split-artifact
hashes and retained logs. Main integration remains pending.

The bit-flip matrix on a qubit is proved unitary, and conjugating the pure
zero-basis density matrix by it is proved to change that matrix. This is the
needed distinction from exterior action: inside action preserves entropy,
not generally the density itself. The first control compile left a finite
vector-matrix sum; unfolding `Matrix.vecMul` and `dotProduct` let `norm_num`
close the actual contradiction. The diagnostic is retained.

This does not bound an operation whose support crosses the cut. A useful
next test is to transport the exact unique-ground and gap predicates under
unitary conjugation, then construct an entangling local example with nonzero
cut entropy. The general area-law target remains open.
