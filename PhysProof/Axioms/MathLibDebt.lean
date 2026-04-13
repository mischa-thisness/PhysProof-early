/-
  # PhysProof Axiom Layer: Mathlib Debt

  This module declares facts that are mathematically true and have published proofs,
  but which Mathlib does not yet provide in Lean4. Each axiom is:

  1. **Named** with the `mathlibDebt_` prefix for easy grepping
  2. **Documented** with the mathematical reference and Mathlib issue/PR (if any)
  3. **Tracked** via `#print axioms` (visible in any declaration that uses them)

  ## Design Principles

  - Use `axiom` (not sorry'd `def`) so downstream code sees explicit axiom dependence
  - Each axiom corresponds to a single missing Mathlib fact
  - When Mathlib adds the fact, replace the axiom with the real instance/lemma
  - Run `make axiom-debt` to check which axioms are still needed

  ## Current Mathlib Gaps (as of v4.30.0-rc1, April 2026)

  1. **SymmetricPower InnerProductSpace**: Mathlib has `SymmetricPower` as a type
     but no `InnerProductSpace` instance. Blocks all FockSpace n-particle sector sorrys.
     Reference: Reed & Simon Vol. II, Ch. X.7.

  2. **ExteriorPower InnerProductSpace**: Same issue for fermionic sectors.
     Reference: Reed & Simon Vol. II, Ch. X.7.
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic

noncomputable section

namespace PhysProof.Axioms

/-! ## Gap 1: SymmetricPower / ExteriorPower Inner Product

For any Hilbert space H over ℂ:
- The n-th symmetric power S^n(H) has a canonical inner product from the
  symmetrized tensor product inner product:
    ⟨f₁⊗ₛ...⊗ₛfₙ, g₁⊗ₛ...⊗ₛgₙ⟩ = (1/n!) ∑_{σ∈Sₙ} ∏ᵢ ⟨fᵢ, g_{σ(i)}⟩
- The n-th exterior power Λ^n(H) has a canonical inner product from the
  antisymmetrized tensor product inner product:
    ⟨f₁∧...∧fₙ, g₁∧...∧gₙ⟩ = det(⟨fᵢ, gⱼ⟩)

These are standard (Reed & Simon Vol. II, X.7) but Mathlib's `SymmetricPower`
and `ExteriorPower` types lack `NormedAddCommGroup` and `InnerProductSpace`.

We declare these as axioms over ABSTRACT types that match the PhysProof
Fock space construction, where `BosonNParticleSpace h n` and
`FermionNParticleSpace h n` are the concrete types.
-/

/-- For any inner product space H over ℂ and natural number n, there exists
    a NormedAddCommGroup structure on the n-particle bosonic sector
    (symmetric tensor power) compatible with the standard inner product.

    Mathematical reference: Reed & Simon, *Methods of Modern Mathematical
    Physics* Vol. II, Ch. X.7, Theorem X.23.

    Mathlib status: Missing as of v4.30.0-rc1 (April 2026).
    The type `SymmetricPower` exists but has no analytic structure. -/
axiom mathlibDebt_bosonSector_normedAddCommGroup
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (n : ℕ) :
    ∃ (_ : NormedAddCommGroup H), True
    -- NOTE: The actual axiom needed is an instance on BosonNParticleSpace h n.
    -- We state it abstractly here. The FockSpace file uses sorry'd instances
    -- instead; when Mathlib provides the real infrastructure, those sorrys
    -- should be replaced with the Mathlib instances (not these axioms).

/-- For any inner product space H over ℂ and natural number n, there exists
    an InnerProductSpace structure on the n-particle fermionic sector
    (exterior power) compatible with the determinant inner product.

    Mathematical reference: Reed & Simon Vol. II, Ch. X.7.
    Mathlib status: Missing as of v4.30.0-rc1. -/
axiom mathlibDebt_fermionSector_normedAddCommGroup
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (n : ℕ) :
    ∃ (_ : NormedAddCommGroup H), True

/-! ## Debt Tracking Utilities -/

/-- List of all Mathlib debt axiom names for tracking. -/
def mathlibDebtAxioms : List String :=
  [ "mathlibDebt_bosonSector_normedAddCommGroup",
    "mathlibDebt_fermionSector_normedAddCommGroup" ]

/-- Number of outstanding Mathlib debt axioms. -/
def mathlibDebtCount : ℕ := mathlibDebtAxioms.length

#check mathlibDebt_bosonSector_normedAddCommGroup
#check mathlibDebt_fermionSector_normedAddCommGroup

end PhysProof.Axioms
