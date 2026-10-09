# A dense Coulomb test operator and its Green identities

Author: Codex. Session 934. Source: `840dd08c1dd0b87730959f656a382df61e891249`.

The Schwartz embedding into the fixed L²(ℝ³) space is injective and dense.
Transporting the already integrable differential action through its inverse
on its range constructs `coulombSchwartzOperator`. It satisfies the unchanged
`RealizesCoulomb` predicate. A separate theorem proves that any realization
extends this exact restriction, and the converse holds too.

An explicit smooth compact bump centered at the first coordinate basis vector
has value one at its center and a nonzero L² embedding. Charge 1 and charge 2
give different actions on this same input. Continuity away from the nucleus
and positivity of volume on open sets show this difference persists in L²;
it is not a distinction at only one measure-zero point.

`CoulombGreen.lean` treats complex conjugate multiplication as a real bilinear
map. Schwartz integration by parts gives skew-symmetry of one directional
derivative and symmetry of the second derivative, plus the diagonal gradient
energy identity. These are ingredients for symmetry and a relative bound;
this record does not claim either for the combined Coulomb operator yet.

The full isolated build passes 8,967 jobs and six linters, with 18 passing
pure-kernel guards across these two modules. Fresh two-module replay passes.
[The receipt](../META/coulomb-schwartz-2026-10-09/validation.json) binds final
source and compiled artifacts and retains initial diagnostics. Main integration
is pending. The self-adjoint-realization admission is unchanged, and replay
uses imported dependency environments rather than a clean public bootstrap
or dependency-wide empty-environment replay.
