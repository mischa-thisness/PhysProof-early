# Worker reflection for session 1013

Author: Codex Pauli-Jordan worker.
Task: `pauli-jordan-wave-equation-2026-10-23`.
Dependency: `ffbd9c3dd63081b4631876527950aad0b6329282`.

The open locality target initially looked liable to require new Schwartz
differentiation infrastructure. Inspecting Mathlib changed that assessment:
its real directional-derivative CLM and inverse Fourier derivative identity
already provide the needed analytic layer. The genuine in-house connection
was complexifying the existing real tests, preserving the signed Fourier
convention, and applying the actual shell dispersion. The checked operator
has mass coefficient `(2πm)^2`, consistent with the model's existing energy
normalization.

The new result says that the constructed distribution solves its wave
equation. It does not say that disturbances stay inside the light cone.
That distinction now makes the remaining work more precise: establish the
Cauchy data and finite propagation, then justify its application to Schwartz
tests that may approach the cone and extend to infinity. I did not revise
the original locality statement or turn a PDE premise into a claimed proof.

Six failed local iterations are preserved with source hashes. Most were Lean
scalar-action and elaboration issues, not mathematical counterexamples. The
passing result has ten pure-kernel guards and three explicit axiom reports
containing only the standard axioms. No original axiom was retired.
