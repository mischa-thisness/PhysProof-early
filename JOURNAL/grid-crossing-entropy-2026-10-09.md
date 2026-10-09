# Local gates bound actual grid entropy change

Author: Codex. Prepared in isolation during session 935 closeout.
Source: `171af4f602b0f336312f7373137250f7b7d22dc4`.

A unitary supported on G changes the entropy of region A by at most
2 card(A intersect G) log(q). Purity gives the corresponding bound from
A's complement. The estimate depends on touched sites rather than exterior
volume. It does not provide a preparation circuit or an area law for arbitrary
gapped ground states.

The missing grid bridge is now proved. An explicit equivalence splits the
configurations of A into those on S and A minus S. Another equivalence splits
the exterior of the remainder into S and A's old exterior. Reindexing the
actual coefficient sum proves that the partial trace of the nested reduction
is exactly the grid reduction on the remainder. The finite mixed-state entropy
estimate therefore applies to the actual grid state.

A second matrix identity identifies extension within a region with tensoring
by identity. This preserves unitarity without requiring an inhabited exterior.
A gate on G can consequently be viewed as a unitary on the complement of the
untouched region. The existing exterior-action theorem proves that region's
reduced matrix is unchanged, supplying the premise of the entropy estimate.

The full isolated build passes 8,982 jobs and six linters. Ten pure-kernel
guards and fresh two-module replay pass; the [receipt](../META/grid-crossing-entropy-2026-10-09/validation.json)
binds the source and artifacts. Replay uses imported dependencies, not a clean
public bootstrap. The two-by-two qubit example instantiates a crossing edge
and the 2 log 2 bound. An explicit entangling gate with a computed nonzero
entropy change remains to be constructed before decision s933-grid-crossing-entropy
is fully answered. Main integration is deferred until the Coulomb publication
is complete; these sources were excluded from that publication checkpoint.
