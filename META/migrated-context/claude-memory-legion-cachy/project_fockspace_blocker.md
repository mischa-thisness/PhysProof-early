---
name: FockSpace closed via in-house Hilbert completion (s328-329)
description: The FockSpace "Mathlib blocker" was always an in-house refactor target, not a Mathlib wait. Sessions 328-329 closed it via UniformSpace.Completion + lp; both fatigued sorrys deleted. Charter Layer 8 substantially shipped.
type: project
originSessionId: 73cddfd0-01af-4c23-96ff-d370bc822fcf
---
The FockSpace `instCompleteSpace` open sorrys (BosonNParticleSpace and
FermionNParticleSpace) were never genuinely Mathlib-blocked — they
needed an **in-house** PhysProof refactor to use
`UniformSpace.Completion`-based n-particle spaces (Reed-Simon Vol. II
Ch. X.7).

**Resolution (sessions 328-329, prop-2026-04-25-003):**
- Commit 1 (s328): wrapped `BosonNParticleSpace` /
  `FermionNParticleSpace` as `HilbertSymmetricPower (BosonNParticleSpaceAlg h n)`
  / `HilbertExteriorPower (FermionNParticleSpaceAlg h n)` via 4
  `inferInstance`-backed instances each (+2 genuine).
- Commit 2 (s329): migrated `BoseFockSpace` to `lp` over the
  completion-typed public space, defining `creationH` / `annihilationH`
  via `ContinuousLinearMap.completion`.
- Commit 3 (s329): mirrored on the Fermion side via `FermiFockSpace`,
  density-extended `pauli_exclusion` / `annihilation_sq` via
  `Completion.induction_on`, deleted the 2 orphan
  `*Alg.instCompleteSpace` false-statement sorrys.

**Net cost:** 2 new mathlib-debt axioms for Fermion boundedness
(`fermionicCreationComponent_bounded_axiom`,
`fermionicAnnihilationComponent_bounded_axiom`) parallel to the existing
CCR/CAR pattern. Both are now charter Layer 8 build-queue items
(`docs/YANG-MILLS-CONSTRUCTION.md`).

**Why this matters as a precedent:** the FockSpace arc is the canonical
example of "in-house refactor closes a sorry that scanners had labeled
Mathlib-blocked." 60 consecutive sessions deferred this work waiting
for upstream IPS instances on `SymmetricPower` / `ExteriorPower`. They
never came; the in-house Hilbert-completion path was the right answer
all along. Charter v1.0 (s397) generalises this lesson: any "Mathlib
blocker" deserves an in-house plan with a named target file before
being treated as fatigued.

**How to apply:** when a future agent searches for Mathlib instances
on `SymmetricPower` / `ExteriorPower` and comes back BLOCKED, reroute
through `PhysProof/Mathlib/HilbertTensorProduct.lean` rather than
re-verifying the Mathlib state.
