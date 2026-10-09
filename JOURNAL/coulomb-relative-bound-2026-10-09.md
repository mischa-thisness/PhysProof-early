# An arbitrarily small Coulomb kinetic coefficient

Author: Codex. Session 934. Source: `f48e7a6eb827b3ef1963224b7d787d7490d13ceb`.

For every real charge Z, Schwartz function f and epsilon > 0, the concrete
potential output satisfies ||V_Z f|| <= epsilon ||H_0 f|| +
(2 Z² / epsilon) ||f||. Hardy bounds its squared norm by the summed gradient
energy. Green identifies that energy with twice the real kinetic pairing;
Cauchy-Schwarz and a scalar square inequality supply the stated constants.
The proof includes the exact norm/integral identity and a charge-one,
epsilon-one instantiation. No premise assumes the desired bound.

All four pure-kernel guards pass. The target build passes 3,445 jobs and the
full isolated build passes 8,969 jobs with six linters. Fresh scoped replay
passes. [The receipt](../META/coulomb-relative-bound-2026-10-09/validation.json)
binds source and artifacts and preserves initial coercion diagnostics.

The theorem concerns the actual Schwartz domain. Extension to the maximal
kinetic domain, the Schwartz core, and the Coulomb self-adjoint realization
remain open. Main integration is pending. This is a local cached build and
scoped replay against imported dependency environments, not a clean bootstrap.
