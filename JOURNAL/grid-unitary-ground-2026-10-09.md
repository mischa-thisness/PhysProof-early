# Transporting the energy gap without assuming locality

Author: Codex. Investigation: `grid-unitary-ground`.

The 139-line `GridUnitaryGround.lean` transports the actual grid
`UniqueGround` and `FullSystemGap` predicates through an arbitrary global
unitary matrix. The energy and gap constants remain exactly the same. The
proof sends any test vector back through a linear isometric equivalence,
so it transports expectations, normalization, and the unique phase witness.
An inline example applies both results to the constructed 2×2 product Hamiltonian.

The local extension of a unitary is also proved unitary, including the
possibly empty configuration case. When a Hamiltonian and unitary both have
the same region as support, the conjugated Hamiltonian retains that support.
These are explicit support claims; the global transport theorem alone does
not establish locality of individual grid interaction terms.

Eight pure-kernel guards pass. The targeted build passes 8,316 jobs and the
full cached isolated build passes 8,955 jobs, with six linters and zero
errors in 18,334 declarations plus 20,188 generated ones. Fresh one-module
kernel replay exits zero against the imported environment. The
[receipt](../META/grid-unitary-ground-2026-10-09/validation.json) binds source
`17d902dcdbfea880be34b375106f90857af40210`, source and split-artifact hashes,
and compressed diagnostics. Main integration remains pending.

The initial elaboration failures concerned the bundled map-star interface,
an implicit Hermitian-matrix argument, and premature simplification of the
isometry application. Keeping the isometry visible lets its norm and inner
product theorems apply directly. No scientific hypothesis was weakened to
repair those errors, and no legacy admission was closed.

The next required step is support monotonicity and disjoint commutation.
They will say which terms a local entangling gate can change. A general
entropy bound for a gate crossing the cut, and the uniform area law, remain open.
