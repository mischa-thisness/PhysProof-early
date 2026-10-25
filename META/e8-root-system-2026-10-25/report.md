# The actual E8 root system

The new construction turns the 240 previously realized real vectors into a Mathlib RootPairing using their actual Euclidean dot pairing. It proves closure under reflection in every root, full span of real eight-space, integer Cartan pairings, reducedness and irreducibility. These properties are derived from the coordinates, with no abstract E8 structure assumed.

A finite orbit certificate contains all 240 roots. Descending parent indices give a terminating induction from one actual simple root, and kernel-checked injectivity plus the existing root count proves the orbit exhausts the set. Orthogonal conjugation transports the already proved simple reflections to every root. Integral pairings propagate through the same orbit. The invariant-subspace proof extracts a simple root from any nonzero vector, then propagates to all roots and uses full span.

The 98-line certificate passes 2,016 jobs in 62.468 seconds with four strict guards and two standard-only axiom reports. The 315-line construction passes 2,432 jobs in 7.597 seconds with 21 strict guards and six standard-only reports. The certificate retains 15 generated-table long-line warnings; the construction has no own warnings. All 2,301 previously tracked Lean files and configuration are unchanged. Four exact-scope scans have no findings. An independent reader checked all source and final raw logs, and additionally verified the finite orbit and all 57,600 reflection cases computationally.

Six build attempts are preserved with exact source snapshots and compressed complete logs. Two system attempts failed on ordinary API/coercion errors and were repaired; their failing strict guards remain visible in the raw history. Only the final complete successful source is submitted.

This establishes a crystallographic, reduced, irreducible root system. It does not yet construct a Lie algebra of dimension 248, a compact real form or a compact E8 group. No original axiom is removed. Local wrapper validation, integration, kernel replay and public verification remain distinct.
