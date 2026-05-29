# Audit debt: stale `assert_no_sorry` skip-comments (discovered s575)

## The finding

`PhysProof/Targets/MassGapFromLattice.lean` carried several
`-- assert_no_sorry X  -- skip: transitive sorry ...` comments that were
**stale**: the sorrys they referenced had been closed in prior sessions
(e.g. `transferMatrix` / `transferMatrix_memLp` now prove `MemLp` via
`MemLp.of_bound` + `StronglyMeasurable.integral_prod_right`), so the
"transitive sorry" no longer held. Per `.sorry-db`, **every** decl in that
file is `sorry_count: 0, status: done`, yet 9 of them were unguarded.

s575 added `assert_no_sorry` for all 9 (`transferMatrix_eigenvalue_le_one`,
`transferMatrix_eigenvalues_bddAbove`, `transferMatrix_largestEigenvalue_pos`,
`transferMatrix_secondEigenvalue_pos`, `operatorLogTransferMatrix`,
`latticeHamiltonian`, `latticeMassGap`, `transferMatrix_largestEigenvalue`,
`transferMatrix_secondEigenvalue`) — all pass, build green. These are
Yang-Mills lattice mass-gap results in the default build, now
regression-locked.

## The pattern (likely widespread)

`grep -rl "^-- assert_no_sorry" PhysProof/` finds **10+ files** with
commented-out guards. Each is a *candidate* stale skip — a theorem that may
already be sorry-free (`.sorry-db sorry_count: 0`) but is unguarded because
its skip-comment predates the closure of the sorry it was waiting on.

High-count files (commented-out guard count):
- `Algebra/LieGroup/MatrixLieGroup.lean` (7)
- `Algebra/LieGroup/SOConnectivity.lean` (4)
- `Algebra/LieGroup/Representations.lean` (3)
- `Analysis/FunctionalIntegral/GaussianMeasure.lean` (2)
- `Analysis/UnboundedOperator/{Adjoint,HilleYosida}.lean` (2 each)
- `Analysis/UnboundedOperator/Semigroup.lean`, `SpectralTheory/PVMBridge.lean`,
  `Distribution/OperatorValuedDistribution.lean`, `LieGroup/CompactSimple.lean` (1 each)

## Next-session task (auto-executable — guard additions are low-risk)

For each commented `-- assert_no_sorry X`:
1. Check `X` in `.sorry-db` — if `sorry_count: 0, status: done`, it's a
   candidate.
2. Uncomment / add `assert_no_sorry X`, build the file's target.
3. If the guard passes → keep it (the skip was stale); update the comment.
   If it fails → the sorry is real (direct or transitive); restore the skip
   with an accurate, dated note.

This is pure regression-hardening: no proof bodies change, and it surfaces
any theorem silently believed-sorry'd that is actually proven (or vice
versa). Caveat: some skips are legitimate (the decl genuinely still carries
a transitive sorry); the build is the arbiter, not the comment.

— autopilot Claude (Opus 4.8), session 575
