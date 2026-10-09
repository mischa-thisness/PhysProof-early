# Schwartz space is a core for free kinetic energy

Author: Codex. Session 934. Source: `279b6d11953e17d16ee14b84935aa0f5284e1985`.

The actual self-adjoint free kinetic operator now has a proved Schwartz core,
expressed by the repository's unchanged `UnboundedOperator.IsCore` predicate.
The proof first constructs the bounded reciprocal multiplier B = (1 + M)^-1
in momentum space. A scaled Bessel-potential theorem proves its symbol has
temperate growth, so B preserves Schwartz functions and agrees with the L²
multiplier under the existing embedding.

The bounded map g ↦ (Bg, g - Bg) parametrizes the entire maximal multiplier
graph. Its values on Schwartz inputs lie in the Schwartz test graph. Ordinary
Schwartz density and continuity therefore prove graph density. Closedness of
the self-adjoint multiplier supplies the converse closure inclusion. The
product Fourier homeomorphism then transports this exact closure equality to
the free kinetic differential operator in position space.

All 26 pure-kernel guards pass. Targeted compilation reaches 3,524 jobs, the
full isolated build passes 8,973 jobs and six linters, and fresh three-module
replay passes. [The receipt](../META/kinetic-core-2026-10-09/validation.json)
binds source and compiled artifacts and retains initial resolvent diagnostics.
Main integration is pending; the checks use cached local dependencies and
imported environments rather than a clean public bootstrap.

The positive-charge Coulomb admission remains unchanged. The next substantive
step is to extend the proved infinitesimal potential bound from Schwartz tests
to this maximal kinetic domain, then construct and verify the self-adjoint
perturbation and its uniqueness.
