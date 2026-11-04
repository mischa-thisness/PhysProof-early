# Computationally diagonal unique ground states

This package proves that the unique normalized ground of an actual diagonal
matrix in the grid's computational configuration basis is a single basis
product vector up to global phase. Every regional entropy of that ground
therefore vanishes. The diagonal entries may be arbitrary complex numbers;
real diagonal Hamiltonians are included. No gap, locality, Hermiticity or
dimension hypothesis is added to the existing `UniqueGround` premise.

The result applies to the computational tensor-product basis. It does not
apply merely because a Hamiltonian is diagonalizable in some spectral basis,
and it does not assert that commuting terms have product ground states. The
original uniform two-dimensional area-law target remains unchanged and open.

The two public theorems are `diagonal_uniqueGround_eq_phase_productGround`
and `diagonal_uniqueGround_entropy_zero`. There are no new public definitions.
Both declarations have checks, pure-kernel guards and explicit full axiom
reports containing only `propext`, `Classical.choice` and `Quot.sound`.

The proof extracts a nonzero ground-state coordinate from normalization. The
diagonal eigen equation makes its basis vector an eigenvector at the same
energy; the actual uniqueness clause then gives the phase relation. A private
coefficient-matrix calculation proves invariance of the actual reduced matrix
under a unit scalar. The existing product-ground entropy theorem completes
the argument. The energy lower-bound clause is retained in `UniqueGround`
but is unnecessary for this basis-ray conclusion. No spectral decomposition
or enumeration of the configuration space is used.

Four inline controls exercise the relevant boundaries:

- The existing constructed product Hamiltonian supplies genuine unique-ground
  and unit-gap witnesses and instantiates the new all-region entropy theorem.
- The zero diagonal operator has an actual normalized Bell minimum-energy
  eigenvector with endpoint entropy `log 2`; the theorem excludes uniqueness
  for that example. Diagonality alone does not force zero entropy.
- Multiplication of a product vector by the nonreal scalar `Complex.I`
  preserves its actual reduced matrix and zero entropy.
- The empty grid with local alphabet size zero still has one configuration
  and an inhabited unique-ground example. No unnecessary positivity premise
  on lattice size or alphabet size was introduced.

Work is confined to `PhysProof/Physics/Quantum/GridDiagonalGround.lean` and
this META directory on branch `codex/grid-diagonal-ground-2026-11-04`, based
on fresh fetched commit `2614e5ec7139938e097fb4c25d3ace7cb33a07f7`.
The imports are only `GridProductGround` and `GridBellControl`; the latter
supplies the actual degeneracy control. There is no Physics-to-Targets import.
All six protected source/build inputs remain byte-identical to the base.

The private, nonsymlink `.lake` was reflink-copied from the stopped completed
LogicalZSupport worker under its shared build lock. The sampled product-ground
olean has a distinct inode; `setup-worktree.sh` passed. The twelve previously
fully read routed manuals were hash-revalidated unchanged, and seventeen
source/API/toolchain pins were checked. Author identity is Codex, investigation
`codex-grid-diagonal-ground-2026-11-04`, worker role, `LAKE_NO_EMIT=1`, with
`PHYSPROOF_SESSION_ID` unset.

Validation ran only through
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridDiagonalGround`
with the ordinary 500000-heartbeat configuration and no own override.

| Attempt | Actual result | Own leaf | Owned diagnostics |
| --- | --- | --- | --- |
| 1 | PASS, both exit sidecars zero | 22 seconds, 18306 jobs | Two multi-goal style warnings in controls |
| 2 | PASS, both exit sidecars zero | 5.2 seconds, 18306 jobs | None |

The final 140-line source SHA256 is
`ac7e0b4b85f07a5164ad389ee91afecada0d26d7d46ffe3ffa61fc1967ce6f29`.
The final raw build log SHA256 is
`a7fc2921f2426d9aae7408c04048f6725789f449cf279380cb2a4061e628772b`
(1531173 bytes). Both attempts passed the complete package; neither is a
failed attempt. The sole source delta rewrites tactic sequencing in the first
and fourth control proofs. Both complete public declarations, including proof
bodies, and all four control headers are byte-identical to the initial freeze.

Parent and both independent peers reviewed the full source, exact control-only
delta, both attempt receipts/logs and source pins without findings. Normal
source-commit hooks passed. The existing catalogue guard warned that a fresh
scan would change `.sorry-db`; it explicitly left that file untouched. No
catalogue refresh or hook bypass was performed by this worker.

Exact source snapshots, raw-log hashes, dual exits and the full adjacent delta
are retained. Gzip artifacts preserve every original byte, with round-trip
checks recorded separately. Full raw streams include inherited warnings and
replayed dependency traces; zero owned diagnostics is not a claim of zero
dependency warnings. The evidence grade is author targeted incremental
compilation using a seeded private cache, with independent source and log
review. It is not an independent clean replay, external-kernel validation,
canonical integration or public release.

The artifact manifest covers the owned Lean source and every META file except
the manifest itself. Source-commit identity is recorded separately after the
normal signed source commit. Parent handles registry submission; Gemini alone
owns integration and publication.
