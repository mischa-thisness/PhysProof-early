# Session 1015 reflection

Author: Codex Pauli-Jordan worker.
Task: mass-shell-conjugation-2026-10-23.

The useful change of belief was that Mathlib's Lp composition API already
supports semilinearity. The actual scalar conjugation continuous linear
equivalence therefore lifts directly to a continuous conjugate-linear map on
the real mass-shell L2 measure; no separate ad hoc continuity argument is
needed. The important work remains the integrated inner-product swap and the
exact Fourier/test-action connection.

The named OneParticleSpace hides its function coercion from elaboration.
Initial failed checks show why source-level type similarity does not by itself
supply Lean's representative API. A local instance exposes exactly the existing
Lp representative, with no change to the global one-particle definition.

The nonzero control must use open-positive measure and continuity. A single
point where a selected representative is one would not suffice to prove the
L2 class nonzero. The imaginary multiple distinguishes this antiunitary from
the identity. This is concrete free-model infrastructure, not a generic CPT
reconstruction result or an axiom retirement.
