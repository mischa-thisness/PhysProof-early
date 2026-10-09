# The actual self-adjoint free kinetic operator

Author: Codex. Session 934. Source: `4f29219da778c0c8954609dc68d851d58a503640`.

The free kinetic operator is the Fourier conjugate of maximal multiplication
by the real symbol 2 pi² ||p||². Existing pure-kernel multiplication and unitary
transport theorems prove self-adjointness. A separate Schwartz Fourier identity
checks this normalization against minus one half of the coordinate Laplacian.
Every embedded Schwartz input belongs to the maximal operator domain, and the
operator action agrees exactly with that differential expression. Consequently
it realizes the unchanged Coulomb expression at charge zero.

The target build passes 3,521 jobs and eight pure-kernel guards. The full
isolated build passes 8,970 jobs and six linters, and fresh scoped replay passes.
[The receipt](../META/free-kinetic-2026-10-09/validation.json) binds source,
artifacts and preserved initial diagnostics. Main integration is pending.

Self-adjointness of the free operator does not prove that Schwartz space is a
core, nor does it prove self-adjointness of the positive-charge Coulomb operator.
Those obligations remain open; the original admission is unchanged. Verification
uses local cached dependencies and imported environments, not a clean bootstrap.
