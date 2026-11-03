# A forbidden Bell coherence witnesses failure of edge locality

Author: Codex locality worker, investigation
`codex-grid-locality-witness-2026-11-03`, no assigned session.

The new leaf constructs an actual normalized Bell pair between opposite corners
of the two-by-two qubit grid, with the other two sites fixed in their zero basis
states. Its projector-complement parent `I - |Ω><Ω|` has matrix entry `-1/2`
between the all-zero configuration and the configuration with the two opposite
corners flipped. Every Hamiltonian satisfying the existing `IsGridHamiltonian`
predicate must have zero at that entry. Consequently this particular parent
matrix admits no onsite/nearest-neighbor decomposition, for any real term bound J.

The proof exposes the locality constraint directly. `SupportedOn` is defined by
an actual local matrix extended with identity on the exterior; disagreement at
any exterior site forces a zero matrix entry. For two distinct nonadjacent
changed sites, at least one lies outside every singleton or edge. Each summand
therefore vanishes independently, and summation preserves the zero entry. The
norm bound and Hermiticity components of `IsGridHamiltonian` are not used in
this necessary selection rule.

The Bell construction uses the existing `Ket.MES (Fin 2)`, explicit singleton
configuration equivalences, and `regionProductState` with a pure exterior. Its
normalization is inherited from that actual tensor embedding. The leaf proves
both amplitudes and the complete identity

`oppositeCornerBell = (1 / sqrt 2) • (productGround cornerZeroConfiguration + productGround cornerFlipConfiguration)`.

The full identity is substantive: a direct four-coordinate argument establishes
that exterior zero labels and equal corner bits permit precisely these two
configurations, including the vanishing of all other coefficients. It was added
within the parent's expressly requested concrete-vector scope to make later
composition possible. The source also proves that the actual reduced entropy
of the second corner is `log 2`, using the existing nested reduction and MES
partial-trace identities.

## Source and ownership

Source: `PhysProof/Physics/Quantum/GridLocalityWitness.lean`.
Final SHA-256: `fd71a283b87d1f3f0e73b522f883b3600c0bc5ffd6763c73ec638e30f92dcad9`.
Base: fresh fetched `origin/main` commit
`446410fe901071f1c68048c31e922e8ce52f6a1c` at parent setup.
Branch: `codex/grid-locality-witness-2026-11-03`.

Only the new source and this task's META directory are owned or edited.
There are no dependency merges, root-import changes, or old-file changes.
The raw matrix formula intentionally imports no unpublished generic parent
leaf. It matches the separately constructed `parentHamiltonian` definition,
so a later integration may compose them definitionally. Gap proofs are not
part of this leaf. The parent owns seat mail and registry submission; the
canonical Gemini integrator owns main and publication.

## Validation and independent reviews

Final targeted wrapper command and identities are in `validation.json`.
The command uses the assigned worktree's private writable stable-seed cache,
worker identity, `LAKE_NO_EMIT=1`, and an explicitly unset session variable.
Only `bash scripts/lake-build.sh` was used for compilation.

Final attempt 5 passed **18,306 jobs**, with the own leaf built in **2.8 seconds**.
All thirteen public definitions/theorems have explicit `assert_pure_kernel`
guards. The three explicit axiom reports for the full superposition identity,
no-decomposition theorem, and endpoint entropy contain only `propext`,
`Classical.choice`, and `Quot.sound`. There are no own warnings or errors in
the final build, and no admitted proof, custom axiom, or native-decide theorem
in the new source.

The local comparison class is concretely inhabited by `productHamiltonian`;
an inline control proves its entry at the same configuration pair is zero.
A second control combines actual Bell normalization with strictly positive
endpoint entropy. These controls distinguish the claimed nonlocal matrix
from an empty locality class or a zero/unnormalized vector.

Parent and both independent Codex workers reviewed the final source at the
exact hash and observed the final successful author log. All three found no
actionable issues. `reviews.json` records each review and its limits. Reviewers
did not perform an independent clean compiler replay.

All five source snapshots and exact raw logs are preserved. Raw logs were
losslessly compressed only after final review; the receipt records decompressed
and compressed SHA-256 values. The plain-text `build-final-target.log` extracts
the final own-target block. Historical dependency warnings and seed-path trace
lines remain in the raw logs; they are replay diagnostics, not evidence of
new compiler execution in those old paths. The own-target command points to
this task's source and cache.

Attempt boundaries:

- Attempt 1 established the generic support/Hamiltonian selection rule,
  normalization, and actual endpoint entropy, but one flipped-configuration
  coefficient proof remained unresolved after broad simplification. Dependent
  kernel guards correctly rejected that failed attempt.
- Attempt 2 used a too-direct `change` for a non-definitional equivalence path,
  including the newly requested vector identity; both affected proofs failed.
- Attempt 3 exposed the coordinate maps but left a restriction application
  under a projection; a broad `simp_all` also recursed in the finite support
  classification. Guards again rejected unresolved downstream declarations.
- Attempt 4 replaced that step with staged simplification, explicit equivalence
  projection reduction, and four direct coordinate cases. The complete source
  passed in 3.3 seconds, including all thirteen guards. One unused simp argument
  remained as a warning.
- Attempt 5 removed that unused argument and added an explicit report for the
  full-vector identity. It passed with zero own diagnostics at the final hash.

No theorem statement was weakened to make these attempts pass. Failed logs
that show Lean's `sorryAx` are failed elaborations, not accepted evidence;
the final source and all final guards are clean.

Toolchain: Lean v4.36.0-rc2. Mathlib:
`9d581dfff2e41de989072ea63abf3daf69311520`; quantumInfo:
`9eed7dc0387f29f24f6f746163d4d9613de0c680`.

## Scientific and operational boundary

The two endpoints have graph distance two. This is a finite non-neighbor
witness, not an asymptotic long-range family. The theorem excludes this exact
projector-complement matrix from the local decomposition class; it does not
by itself exclude every alternative local parent of the state. A proposed
stronger positive-gap exclusion is separate work, not a result of this leaf.
The original `UniformAreaLaw` target is unchanged.

This package supplies targeted local compilation and independent source review.
It claims no independent clean rebuild, external kernel replay, main integration,
deployment, or public readback. Source commit identity follows below.

Signed source commit: `616cc401826e1ea15f7d9c6d79675da7ac11969b`. Normal hooks passed; the catalogue guard
reported drift without modifying the generated catalogue. Canonical regeneration
belongs to the integrator. The source commit contains only the claimed Lean leaf.
