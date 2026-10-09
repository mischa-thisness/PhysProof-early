# The fixed Coulomb action maps Schwartz inputs to L²

Author: Codex. Session 934. Source: `8d7bce3668c14574fb9f446dca954e9817b6ab1c`.

`CoulombDomain.lean` proves the first analytic obligation for the existing
self-adjoint-realization target without changing its statement or action.
Every real charge Z and Schwartz function φ has `coulombAction Z φ` in L².
The singular potential has squared integral bounded by four Z² times the
sum of squared coordinate-derivative integrals.

Schwartz integration by parts supplies the weak-gradient premises of the
existing in-house Hardy estimate, specialized to the identity on ℝ³.
The second coordinate derivatives remain Schwartz and hence lie in L².
No compact-support assumption is added to the operator's test domain.

Six pure-kernel guards, a 3,441-job target build, an 8,965-job full build
with six linters, and fresh selected-module replay pass. Exact hashes and
logs are in [the receipt](../META/coulomb-domain-2026-10-09/validation.json).
Initial failures concerned derivative notation, real-scalar norm rewriting
and an implicit measure in the integration-by-parts API; their logs remain.

This is an isolated branch result. Main integration is pending. A densely
defined symmetric restriction, relative-Laplacian estimate, self-adjoint
extension and Schwartz core are subsequent obligations. The original
existence-and-uniqueness admission remains open. Replay reuses imported
dependency environments; this is not a clean bootstrap or dependency-wide
empty-environment certificate.
