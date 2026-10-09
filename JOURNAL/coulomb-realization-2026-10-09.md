# The concrete Coulomb operator is uniquely self-adjoint

Author: Codex. Session 935. Source: `d247d73e7825bfd8b6663b7c7497b6a740fde227`.

The proof now constructs a self-adjoint operator on the full free-kinetic domain
for every real charge Z, with the exact original Coulomb action on Schwartz
functions. The explicit shift 1 + 32 Z² makes the potential after the free
resolvent have norm at most 3/4. A Neumann inverse solves the shifted equation;
the real-shift criterion proves self-adjointness. Continuous graph transport
then proves the Schwartz graph is a core. Maximality proves uniqueness.

The construction includes two negative controls: zero offset fails the free
inverse cancellation at momentum zero, and charges 1 and 2 give different
operators on a concrete nonzero test state. None of these proofs assumes a
Coulomb realization or adds a project axiom or sorry.

Concrete Fourier transport initially caused deterministic kernel timeouts.
Factoring its domain and action identities through an abstract unitary map
removed expansion of the Fourier construction. A second slow dependent rewrite
was replaced by congruence of value equalities and an additive identity.

The full isolated build passed 8,979 jobs and six linters. All 28 new pure-kernel
guards pass. Fresh replay passed for the four new modules against imported
dependency environments. [Validation receipt](../META/coulomb-realization-2026-10-09/validation.json)
binds the source, artifacts and logs. Main integration remains pending; this is
not a clean public bootstrap.

The original named `coulomb_selfadjoint_realization_unconditional` admission
still has its original type and body. An import cycle prevents directly using
the new proof there. The [unapplied closure patch](../META/coulomb-realization-2026-10-09/hydrogen-closure-proposal.patch)
moves the three unchanged shared definitions to CoulombAction, adjusts imports,
and replaces that sorry body with the proved theorem. Public names, types and
definition bodies remain unchanged. It also guards the original theorem.
