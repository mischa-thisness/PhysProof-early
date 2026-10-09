# Which terms a local operation changes

Author: Codex. Investigation: `grid-local-support`.

The 129-line `GridLocalSupport.lean` proves that enlarging a region preserves
support, disjoint supported matrices commute, and a supported unitary leaves
every disjoint term exactly unchanged. A changed term has support within
the union of its original region and the gate's region. Its actual operator
norm is preserved. Zero and addition also retain their stated support.

The nested extension is an explicit matrix: it agrees with the smaller
matrix when the two configurations match on the added sites, and is zero
otherwise. Extending that matrix to the entire grid recovers the original
extension. This proof uses no nonempty-exterior premise, so it also covers
the empty-configuration cases encountered in the earlier locality audit.
An inline example instantiates disjoint commutation at opposite sites of a
2×2 qubit grid.

Nine pure-kernel guards pass. The final targeted build passes 8,317 jobs
without new module warnings; the full cached isolated build passes 8,956
jobs with six linters and zero errors in 18,345 declarations plus 20,191
generated ones. Fresh one-module replay exits zero against imported
environments. The [receipt](../META/grid-local-support-2026-10-09/validation.json)
binds source `bc6b2e8913db7a25f0368c2220e60055990c984f`, source and artifact
hashes, and the diagnostic logs. Main integration remains pending.

Initial failures were in dependent restriction simplification, name
resolution inside the SupportedOn namespace, and rewriting between matrix
conjugate-transpose and the generic star operation. Explicit qualification,
the star interface, and a final definitional equality resolved them.
Mathlib's C-star norm theorems supplied the norm invariance directly.

The next construction can conjugate the product Hamiltonian by a gate on
one edge: distant onsite terms stay onsite, and the two touched onsite
terms become a single edge term with norm at most two. Ground uniqueness
and gap then transfer through the existing unitary transport theorems.
An actual entangled state and its nonzero entropy still need explicit
construction. No legacy area-law admission was changed.
