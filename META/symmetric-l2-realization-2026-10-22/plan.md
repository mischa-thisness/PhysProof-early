# Symmetric L2 realization

Base: `17f197c73417a9710c358e8d4728b5e81f939bfa` (fresh origin/main).
Owned new source: `PhysProof/Physics/QFT/FreeField/SymmetricL2Realization.lean`.

Construct genuine square-integrable product wavefunctions and a normalized symmetric sum. Prove its Gram permanent identity and extend the resulting norm-preserving map to the completed bosonic sector. This is support for future total-momentum spectral projections, not retirement of a current axiom. No Scalar or Validation source is in scope.

Cache source is the completed release worktree `/home/mischa/.codex/worktrees/axiom-main-release/PhysProof/.lake`; copy with `cp -a --reflink=always`, private writable destination. Codex app artifact inventory stalled without output and was terminated; normal git worktree creation was used and waited until clean. No canonical source edits.

Statement verification: full permanent convention requires `(n!)^(-1/2)` normalization, rather than averaging by `n!`. Empty sector uses the empty-product probability measure. Sigma-finite underlying measure suffices. All L2 representative equations will be AE equations, not unconditional pointwise identities.
