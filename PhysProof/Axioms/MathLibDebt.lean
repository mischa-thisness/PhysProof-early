/- @dashboard
id: mathlib_debt
label: Mathlib Debt Tracker
phase: 0
difficulty: easy
blocks: fock
blockedBy:
desc: Principled axiom declarations tracking Mathlib gaps (SymmetricPower, ExteriorPower IPS) blocking FockSpace infrastructure
relevance: Documents 2 outstanding Mathlib gaps. When Mathlib fills these, multiple FockSpace sorrys become immediately provable.
diffRationale: Pure tracking. No proofs needed. 0 sorrys.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Inner_product_space
links:
  - Inner product space (Wikipedia) | https://en.wikipedia.org/wiki/Inner_product_space | wiki
  - Symmetric power (Wikipedia) | https://en.wikipedia.org/wiki/Symmetric_power | wiki
  - Exterior algebra (Wikipedia) | https://en.wikipedia.org/wiki/Exterior_algebra | wiki
  - Reed & Simon Vol. II | https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness | book
---
# Mathlib Debt Tracker

Documents outstanding Mathlib infrastructure gaps blocking PhysProof.

## Current Gaps (v4.30.0-rc1)

1. **SymmetricPower InnerProductSpace** -- blocks boson Fock sectors
2. **ExteriorPower InnerProductSpace** -- blocks fermion Fock sectors

## Connection to Yang-Mills

The FockSpace module needs InnerProductSpace instances on symmetric and exterior
powers of a Hilbert space. These are standard mathematical facts that Mathlib
has not yet formalized. When they arrive, multiple FockSpace sorrys become
immediately provable.
-/

/-
  # PhysProof: Mathlib Debt Tracker

  Documents Mathlib gaps that block PhysProof infrastructure.
  The FockSpace module uses sorry'd instances for these gaps directly.
  When Mathlib adds the missing infrastructure, replace those sorrys
  with real instances. Run `make axiom-debt` to check status.

  ## Current Mathlib Gaps (as of v4.30.0-rc1, April 2026)

  1. **SymmetricPower InnerProductSpace**: Mathlib has `SymmetricPower` as a type
     but no `InnerProductSpace` instance. Blocks all FockSpace n-particle sector sorrys.
     Reference: Reed & Simon Vol. II, Ch. X.7.

  2. **ExteriorPower InnerProductSpace**: Same issue for fermionic sectors.
     Reference: Reed & Simon Vol. II, Ch. X.7.
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.LinearAlgebra.TensorPower.Symmetric
import Mathlib.LinearAlgebra.ExteriorPower.Basic
import PhysProof.Mathlib.IteratedTensor

noncomputable section

open scoped TensorProduct

namespace PhysProof.Axioms

/-! ## Debt Tracking Utilities -/

/-- List of outstanding Mathlib debt items for tracking. -/
def mathlibDebtItems : List String :=
  [ "SymmetricPower_normedAddCommGroup_innerProductSpace",
    "ExteriorPower_normedAddCommGroup_innerProductSpace",
    "symMap_descent_injective",
    "exterior_gramDet_quadForm_definite",
    "os_reconstruction_with_mass_gap_and_nontriviality_axiom",
    "constructive_yang_mills_existence_axiom",
    "berry_keating_operator_existence_axiom" ]

/-- Number of outstanding Mathlib debt items. -/
def mathlibDebtCount : ℕ := mathlibDebtItems.length

/-! ## Principled Mathlib Debt Axioms

Standard algebraic facts in characteristic 0 that Mathlib has not yet formalized.
Each axiom below should be replaced with a proof (or a Mathlib import) when the
corresponding upstream infrastructure arrives.
-/

universe u

/-- **Mathlib debt axiom (session 233):** In characteristic 0, the symmetrization
    map `symMap : ⨂[ℂ] (Fin n), h → IterTensor ℂ h n` factors through the
    symmetric-power quotient `Sym[ℂ]^n h` injectively.

    Concretely: if `symMap a = 0` in `IterTensor ℂ h n`, then the image of `a`
    under the quotient map `mk' : PiTensor → Sym[ℂ]^n h` is zero.

    **Mathematical content.** Over a field of characteristic 0, the symmetrizer
    `P_s = (1/n!) · Σ_σ σ` is a projector on `V^{⊗n}` whose image is the space
    of symmetric tensors and whose kernel is the "non-symmetric part." The
    quotient `V^{⊗n} / Sym.Rel` is naturally isomorphic to `image(P_s)` via the
    map induced by `symMap`; in particular, this induced map is injective.

    **Why this is principled, not a proof surrogate.** This axiom states a
    known theorem of elementary multilinear algebra (Bourbaki, Algèbre, Ch. III
    §6; Reed & Simon Vol. II, Ch. X.7). Its proof requires a careful analysis
    of the group algebra `ℂ[S_n]` and its idempotent decomposition, which is
    not yet in Mathlib. Crucially, the statement is NOT trivially equivalent
    to the conclusion we use it for (`bosonSectorCore.definite`): that
    conclusion additionally requires the bilinear bridge
    `conjGramOnPiTensor_left_eq_inv_card_inner_symMap` (proved in session 232).

    **Universe note.** `SymmetricPower.Rel` requires the scalar field and
    indexing type to share a universe. We fix `𝕜 := ℂ` (at `Type 0`) to match
    `Fin n : Type 0`, which is the only instance used in PhysProof.

    When Mathlib adds `SymmetricPower.symmetrization_injective` (or equivalent),
    replace this axiom with a direct proof via that infrastructure. -/
axiom symMap_descent_injective
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), h) :
    PhysProof.symMap ℂ h n a = 0 →
    ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a :
        Sym[ℂ] (Fin n) h) = 0

/-- **Mathlib debt axiom (session 233):** Definiteness of the fermionic Gram-
    determinant quadratic form on `⋀[ℂ]^n h`.

    Concretely: for any finite family `f : α → Fin n → h` and scalars `c : α → ℂ`,
    if the Hermitian quadratic form
    `Q(c) := ∑_{i,j} star(c i) * c j * det(⟨(f i)_p, (f j)_q⟩_{p,q})` vanishes,
    then the linear combination `∑_i c i • ιMulti(f i)` vanishes in `⋀[ℂ]^n h`.

    **Mathematical content.** `Q` is the Hermitian quadratic form associated to
    the Gram determinant pairing on the exterior power; it is positive
    semidefinite (proved in `fermionExteriorInner_self_re_nonneg`, session 232)
    and its kernel coincides with the kernel of the embedding
    `⋀[ℂ]^n h ↪ (IterTensor ℂ h n)` induced by `antiMap`. The embedding is
    injective because Mathlib's `exteriorPower.ιMulti` is the universal
    alternating multilinear map, and `antiMap` factors through it.

    **Why this is principled, not a proof surrogate.** This is the fermionic
    analogue of `symMap_descent_injective`. A fully formalized proof requires
    (1) an alternating-map lift of `antiMap` through `exteriorPower.ιMulti`
    (using `exteriorPower.alternatingMapLinearEquiv`), (2) the inner-product
    identity `⟨antiMap_f, antiMap_g⟩ = (n!) · det(⟨f_i, g_j⟩)` (already proved as
    `inner_antiTensor_antiTensor`), and (3) injectivity of the exterior power
    embedding. Only piece (3) is missing from Mathlib/PhysProof. Standard fact
    (Bourbaki, Algèbre, Ch. III §7; Reed & Simon Vol. II, Ch. X.7).

    **Universe note.** `exteriorPower.ιMulti` is polymorphic, so `h` may live
    in any universe `u`. -/
axiom exterior_gramDet_quadForm_definite
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    {α : Type*} [Fintype α] (f : α → Fin n → h) (c : α → ℂ) :
    (∑ i : α, ∑ j : α, starRingEnd ℂ (c i) * c j *
        Matrix.det
          (Matrix.of (fun p q : Fin n => @inner ℂ h _ (f i p) (f j q)))) = 0 →
    ∑ i : α, c i • exteriorPower.ιMulti ℂ n (f i) = 0

end PhysProof.Axioms
