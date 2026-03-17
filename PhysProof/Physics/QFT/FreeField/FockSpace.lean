/- @dashboard
id: fock
label: Fock Space
phase: 3
difficulty: hard
blocks: free_field
blockedBy:
desc: Bosonic/fermionic Fock space, creation/annihilation operators, CCR/CAR
relevance: Free QFTs live on Fock space. The free Yang-Mills field (before interaction) is constructed on a Fock space. Creation/annihilation operators build multi-particle states from the vacuum, and the CCR encode quantum mechanics of fields.
diffRationale: Symmetric/antisymmetric tensor products of Hilbert spaces, direct sums, and unbounded creation/annihilation operators. Hard because domain issues are pervasive and the CCR are operator-valued distributions.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Fock_space
links:
  - Fock space (Wikipedia) | https://en.wikipedia.org/wiki/Fock_space | wiki
  - Second quantization (Wikipedia) | https://en.wikipedia.org/wiki/Second_quantization | wiki
  - Creation and annihilation operators (Wikipedia) | https://en.wikipedia.org/wiki/Creation_and_annihilation_operators | wiki
  - Canonical commutation relation (Wikipedia) | https://en.wikipedia.org/wiki/Canonical_commutation_relation | wiki
  - Pauli exclusion principle (Wikipedia) | https://en.wikipedia.org/wiki/Pauli_exclusion_principle | wiki
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Bogolubov et al., General Principles of QFT | https://doi.org/10.1007/978-94-009-0491-0 | paper
  - DirectSum (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/DirectSum/Basic.html | mathlib
  - InnerProductSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
---
# Fock Space

The Fock space is the fundamental Hilbert space of quantum field theory,
describing quantum states with variable particle number. Named after Vladimir
Fock (1932), it replaces the fixed-particle-number Hilbert space of ordinary
quantum mechanics with an infinite direct sum accommodating 0, 1, 2, ...
particles simultaneously.

Given a one-particle Hilbert space h (e.g., L^2 on the mass shell for a
relativistic particle):

- **Bosonic Fock space:** F_+(h) = C + h + h^{tensor_s 2} + h^{tensor_s 3} + ...
  (symmetric tensor powers, completed). Describes particles obeying Bose-Einstein
  statistics -- photons, gluons, W/Z bosons, Higgs.

- **Fermionic Fock space:** F_-(h) = C + h + h^{tensor_a 2} + ...
  (antisymmetric tensor powers, completed). Describes particles obeying
  Fermi-Dirac statistics -- electrons, quarks, neutrinos.

The creation operator a^dagger(f) adds a particle with wavefunction f, while
the annihilation operator a(f) removes one. For bosons, these satisfy the
canonical commutation relations (CCR): [a(f), a^dagger(g)] = <f,g>.
For fermions, the canonical anti-commutation relations (CAR):
{c(f), c^dagger(g)} = <f,g>, which enforce the Pauli exclusion principle.

## Main definitions

- `BoseFockSpace h`            : F_+(h) (bosonic Fock space)
- `FermiFockSpace h`           : F_-(h) (fermionic Fock space)
- `BoseFockSpace.creation`     : creation operator a^dagger(f)
- `BoseFockSpace.annihilation` : annihilation operator a(f)
- `BoseFockSpace.vacuum`       : the Fock vacuum |0>
- `BoseFockSpace.ccr`          : [a(f), a^dagger(g)] = <f,g>
- `FermiFockSpace.car`         : {c(f), c^dagger(g)} = <f,g>
- `FermiFockSpace.pauli_exclusion` : c^dagger(f)^2 = 0

## Sorry status

All are `sorry`-filled stubs -- the Fock space construction is not yet
in Mathlib. We use sorry'd opaque types as placeholders.
-/

import Mathlib

namespace PhysProof

/-! ### Bosonic Fock space -/

/-- The bosonic Fock space over one-particle space h.

    F_+(h) = C + h + h^{tensor_s 2} + h^{tensor_s 3} + ...

    The correct construction would be the
    Hilbert-space direct sum of symmetric tensor powers. -/
@[irreducible] def BoseFockSpace (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] : Type := sorry
  -- SORRY STATUS: Bosonic Fock space as Hilbert direct sum of symmetric tensor powers
  -- DIFFICULTY: unknown
  -- STRATEGY: Construct as Hilbert completion of the algebraic direct sum
  --   of symmetric tensor powers of h
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

namespace BoseFockSpace

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The normed additive commutative group structure on the bosonic Fock space,
inherited from the Hilbert-space direct sum of symmetric tensor powers. -/
noncomputable instance instNormedAddCommGroup :
    NormedAddCommGroup (BoseFockSpace h) := sorry
    -- SORRY STATUS: NormedAddCommGroup instance for BoseFockSpace
    -- DIFFICULTY: unknown
    -- STRATEGY: Inherit from the Hilbert direct sum structure
    -- REFERENCE: Reed & Simon Vol. II, Ch. X.7
/-- The inner product space structure on the bosonic Fock space.

The inner product is the direct sum of inner products on each n-particle
sector: <Psi, Phi> = sum_n <Psi_n, Phi_n>_{h^{tensor_s n}} where the
sum converges by the Hilbert-space direct sum norm condition. -/
noncomputable instance instInnerProductSpace :
    InnerProductSpace ℂ (BoseFockSpace h) := sorry
    -- SORRY STATUS: InnerProductSpace instance for BoseFockSpace
    -- DIFFICULTY: unknown
    -- STRATEGY: Inner product from Hilbert direct sum
    -- REFERENCE: Reed & Simon Vol. II, Ch. X.7
/-- The bosonic Fock space is complete (a Hilbert space).

Completeness follows from the fact that the Hilbert-space direct sum
of complete spaces is complete. -/
noncomputable instance instCompleteSpace :
    CompleteSpace (BoseFockSpace h) := sorry
    -- SORRY STATUS: CompleteSpace instance for BoseFockSpace
    -- DIFFICULTY: unknown
    -- STRATEGY: Completeness from Hilbert direct sum
    -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The Fock vacuum |0>: the unit vector in the n=0 component. -/
noncomputable def vacuum : BoseFockSpace h :=
  sorry
  -- SORRY STATUS: Fock vacuum vector
  -- DIFFICULTY: unknown
  -- STRATEGY: The vector (1, 0, 0, ...) in the direct sum
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The Fock vacuum is a unit vector: ||Omega|| = 1.

The vacuum lives entirely in the n = 0 sector (the scalar component ℂ)
with value 1, so its norm is |1| = 1. -/
theorem vacuum_norm : ‖BoseFockSpace.vacuum h‖ = 1 := by
  sorry
  -- SORRY STATUS: Vacuum is a unit vector
  -- DIFFICULTY: unknown
  -- STRATEGY: Follows from definition of vacuum as unit in n=0 sector
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-! ### Creation and annihilation operators -/

/-- Creation operator a†(f) on F₊(h) for f ∈ h.

    (a†(f)ψ)_n = √(n+1) · S_n(f ⊗ ψ_{n-1})
    where S_n is the symmetrization projection onto the n-particle sector. -/
noncomputable def creation (f : h) : BoseFockSpace h → BoseFockSpace h :=
  sorry
  -- SORRY STATUS: Creation operator on bosonic Fock space
  -- DIFFICULTY: trivial (once Fock space is concrete)
  -- STRATEGY: (a^dag(f) psi)_n = sqrt(n+1) * S_n(f tensor psi_{n-1})
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- Annihilation operator a(f) on F₊(h) for f ∈ h.

    (a(f)ψ)_n = √(n+1) · ⟨f, ψ_{n+1}(·, ...)⟩
    (contraction with f in the first slot of the (n+1)-particle sector). -/
noncomputable def annihilation (f : h) : BoseFockSpace h → BoseFockSpace h :=
  sorry
  -- SORRY STATUS: Annihilation operator on bosonic Fock space
  -- DIFFICULTY: trivial (once Fock space is concrete)
  -- STRATEGY: (a(f) psi)_n = sqrt(n+1) * <f, psi_{n+1}(., ...)>
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

omit [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h] in
/-- The creation operator is the adjoint of the annihilation operator:
    ⟨a†(f)Φ, Ψ⟩ = ⟨Φ, a(f)Ψ⟩ for all Φ, Ψ in appropriate domains.
    TODO: State properly once unbounded operator adjoint interface
    from Analysis.UnboundedOperator.Adjoint is connected. -/
theorem creation_adjoint (_f : h) :
    True := by
  trivial

/-- **Canonical Commutation Relations (CCR):**
    [a(f), a^dag(g)] = <f, g> * I   for f, g in h. -/
theorem ccr (f g : h) (Ψ : BoseFockSpace h) :
    annihilation h f (creation h g Ψ) -
    creation h g (annihilation h f Ψ) =
    (inner (𝕜 := ℂ) f g : ℂ) • Ψ := by
  sorry
  -- SORRY STATUS: Canonical commutation relations
  -- DIFFICULTY: easy (once creation/annihilation are concrete)
  -- STRATEGY: Direct computation from the definitions of a(f) and a^dag(g)
  --   acting on n-particle sectors
  -- REFERENCE: Reed & Simon Vol. I, Section VIII.5

end BoseFockSpace

/-! ### Fermionic Fock space -/

/-- The fermionic Fock space over one-particle space h.

    F_-(h) = C + h + h^{tensor_a 2} + ... + h^{tensor_a n} + ...

    The correct construction would be the
    Hilbert completion of exterior algebra over h. -/
@[irreducible] def FermiFockSpace (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] : Type := sorry
  -- SORRY STATUS: Fermionic Fock space as Hilbert direct sum of antisymmetric tensor powers
  -- DIFFICULTY: unknown
  -- STRATEGY: Construct as Hilbert completion of exterior algebra over h
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

namespace FermiFockSpace

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The normed additive commutative group structure on the fermionic Fock space,
inherited from the Hilbert-space direct sum of antisymmetric tensor powers. -/
noncomputable instance instNormedAddCommGroup :
    NormedAddCommGroup (FermiFockSpace h) := sorry
    -- SORRY STATUS: NormedAddCommGroup instance for FermiFockSpace
    -- DIFFICULTY: unknown
    -- STRATEGY: Inherit from the Hilbert direct sum structure
    -- REFERENCE: Reed & Simon Vol. II, Ch. X.7
/-- The inner product space structure on the fermionic Fock space.

The inner product is the direct sum of inner products on each n-particle
sector: <Psi, Phi> = sum_n <Psi_n, Phi_n>_{h^{tensor_a n}}. -/
noncomputable instance instInnerProductSpace :
    InnerProductSpace ℂ (FermiFockSpace h) := sorry
    -- SORRY STATUS: InnerProductSpace instance for FermiFockSpace
    -- DIFFICULTY: unknown
    -- STRATEGY: Inner product from Hilbert direct sum
    -- REFERENCE: Reed & Simon Vol. II, Ch. X.7
/-- The fermionic Fock space is complete (a Hilbert space). -/
noncomputable instance instCompleteSpace :
    CompleteSpace (FermiFockSpace h) := sorry
    -- SORRY STATUS: CompleteSpace instance for FermiFockSpace
    -- DIFFICULTY: unknown
    -- STRATEGY: Completeness from Hilbert direct sum
    -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- Fermionic creation operator c^dagger(f) on F_-(h) for f in h.

(c^dagger(f) psi)_n = sqrt(n+1) A_n(f tensor psi_{n-1})

where A_n is the antisymmetrization projection onto the n-particle sector.
Unlike the bosonic case, applying c^dagger(f) twice gives zero (Pauli
exclusion): c^dagger(f)^2 = 0. This encodes the fundamental principle
that no two identical fermions can occupy the same quantum state.

Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def creation (f : h) :
    FermiFockSpace h → FermiFockSpace h :=
  sorry
  -- SORRY STATUS: Fermionic creation operator
  -- DIFFICULTY: trivial (once FermiFockSpace is concrete)
  -- STRATEGY: (c^dag(f) psi)_n = sqrt(n+1) * A_n(f tensor psi_{n-1})
  --   where A_n is the antisymmetrization projection
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- Fermionic annihilation operator c(f) on F_-(h) for f in h.

The adjoint of the fermionic creation operator c^dagger(f). Removes a
particle with wavefunction f from the antisymmetric n-particle state by
contraction in the first slot. Satisfies c(f)|0> = 0 (the vacuum contains
no particles to annihilate).

Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def annihilation (f : h) :
    FermiFockSpace h → FermiFockSpace h :=
  sorry
  -- SORRY STATUS: Fermionic annihilation operator
  -- DIFFICULTY: trivial (once FermiFockSpace is concrete)
  -- STRATEGY: Adjoint of fermionic creation operator
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- **Canonical Anti-Commutation Relations (CAR):**
    {c(f), c^dag(g)} = <f, g> * I   for f, g in h. -/
theorem car (f g : h) (Ψ : FermiFockSpace h) :
    annihilation h f (creation h g Ψ) +
    creation h g (annihilation h f Ψ) =
    (inner (𝕜 := ℂ) f g : ℂ) • Ψ := by
  sorry
  -- SORRY STATUS: Canonical anti-commutation relations
  -- DIFFICULTY: unknown
  -- STRATEGY: Direct computation from fermionic creation/annihilation
  --   definitions acting on antisymmetric tensor sectors
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The Pauli exclusion principle: c^dag(f)^2 = 0. -/
theorem pauli_exclusion (f : h) (Ψ : FermiFockSpace h) :
    creation h f (creation h f Ψ) = 0 := by
  sorry
  -- SORRY STATUS: Pauli exclusion principle
  -- DIFFICULTY: unknown
  -- STRATEGY: Follows from antisymmetry: f wedge f = 0
  -- REFERENCE: Folland, Quantum Field Theory, Ch. 4

end FermiFockSpace

end PhysProof
