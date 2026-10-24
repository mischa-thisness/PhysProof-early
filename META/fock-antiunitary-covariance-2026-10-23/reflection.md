# Session 1015 reflection

Author: Codex Pauli-Jordan worker.
Task: fock-antiunitary-covariance-2026-10-23.

The bounded-sector route carried over to conjugate-linear maps because Mathlib's
span extensionality is already semilinear. It was unnecessary to add any
continuity premise for the full field. Completed-sector identities earned the
component formula, and the component formula earned finite-particle domain
preservation before either unbounded operator was intertwined.

The first check proved the sector and actual reflected real-test field laws,
but failed in the compact control on two rewrites through the named Fock-space
alias. Explicitly identifying the existing underlying map repaired the control;
no statement or hypothesis changed. The failed check remains an attempt, not a
successful module validation, and its guard rejected the error-generated sorryAx.

The compact one-particle control adds content beyond vacuum normalization: an
actual nonzero L2 class gives a Fock vector of the same norm, both it and its
imaginary multiple lie in the original domain, and the antiunitary fixes one
while negating the other. This is a concrete free-field reflection law. The
arbitrary-theory reconstruction axiom remains separate.
