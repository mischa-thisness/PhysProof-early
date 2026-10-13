# Reflection product kernel — session 954

Author: Codex reflection-positivity session coordinator.
Investigation: `reflection-positivity-2026-10-13`.
Registry task: `rp-a2-product-kernel-2026-10-13`.

The exact submitted commit is pinned by the shared coordination registry. This
independent worker branch starts at `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`.
Owned source: `PhysProof/Physics/QFT/Constructive/WilsonReflectionKernel.lean`.
Owned evidence: this directory. No existing theorem or interface is modified.

`integral_pairing_eq` uses Fubini with actual full-product integrability.
`bounded_self_pairing_nonneg` proves nonnegativity from bounded measurable
half-observables and a nonnegative bounded measurable boundary weight, deriving
integrability before using the square identity. This is a supporting theorem,
not reflection positivity of the Wilson measure. A2 must prove the actual
link partition, measure transport, action factorization and observable locality.

The final wrapper build passed 2503 jobs and all four pure-kernel guards;
printed headline closures contain only the standard three axioms. Independent
source review passed. Both finite controls pass. Earlier elaboration and control
failures are retained in complete compressed logs; the final build is decisive.

No root import, whole-library build, environment replay, integration, public CI
or deployment is claimed. The named integrator owns those stages.
