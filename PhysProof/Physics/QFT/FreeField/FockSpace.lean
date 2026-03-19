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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
  - l2Space (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/l2Space.html | mathlib
  - SymmetricPower (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/TensorPower/Symmetric.html | mathlib
  - ExteriorPower (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorPower/Basic.html | mathlib
---
# Fock Space

The Fock space is the fundamental Hilbert space of quantum field theory,
describing quantum states with variable particle number. Named after Vladimir
Fock (1932), it replaces the fixed-particle-number Hilbert space of ordinary
quantum mechanics with an infinite direct sum accommodating 0, 1, 2, ...
particles simultaneously.

Given a one-particle Hilbert space h (e.g., L^2 on the mass shell for a
relativistic particle):

- **Bosonic Fock space:** F_+(h) = C + h + S^2(h) + S^3(h) + ...
  (symmetric tensor powers, completed). Describes particles obeying Bose-Einstein
  statistics -- photons, gluons, W/Z bosons, Higgs.

- **Fermionic Fock space:** F_-(h) = C + h + Λ^2(h) + Λ^3(h) + ...
  (exterior/antisymmetric powers, completed). Describes particles obeying
  Fermi-Dirac statistics -- electrons, quarks, neutrinos.

The construction uses Mathlib's `lp G 2` (Hilbert direct sum) applied to the
family of n-particle sectors:
- Bosonic: `BosonNParticleSpace h n = Sym[ℂ]^n h` (symmetric tensor power)
- Fermionic: `FermionNParticleSpace h n = ⋀[ℂ]^n h` (exterior power)

The analytic structure (inner product, norm, completeness) on each n-particle
sector is sorry'd, as Mathlib does not yet have normed/inner product structure
on symmetric tensor powers or exterior powers. However, the Fock space TYPE
is now a concrete `lp` space, not `sorry`, which unblocks all of Phase 4.

## Mathlib status (v4.29.0-rc6)

The key Mathlib gap blocking sorry-free n-particle sector instances:

1. **Binary tensor product** `E ⊗[𝕜] F` of inner product spaces HAS:
   - `NormedAddCommGroup` (via `TensorProduct.instNormedAddCommGroup`)
   - `InnerProductSpace 𝕜` (via `TensorProduct.instInnerProductSpace`)
   - Does NOT have `CompleteSpace` (see TODO in Mathlib source)

2. **Pi tensor product** `⨂[𝕜] i, E i` HAS:
   - `SeminormedAddCommGroup` (via injective seminorm)
   - Does NOT have `NormedAddCommGroup` (the seminorm is not proven to be a norm)
   - Does NOT have `InnerProductSpace`

3. **SymmetricPower** `Sym[R]^n M` HAS:
   - `AddCommGroup`, `Module R`
   - Does NOT have any normed or inner product structure

4. **ExteriorAlgebra** / **exteriorPower** `⋀[R]^n M` HAS:
   - Algebraic structure as a submodule of `ExteriorAlgebra R M`
   - Does NOT have any normed or inner product structure

We provide `TensorPowerHilbert` (iterated binary tensor product) as an
auxiliary construction with proven `NormedAddCommGroup` and `InnerProductSpace`.
This establishes the analytic backbone; connecting it to `SymmetricPower` /
`exteriorPower` via symmetrization/antisymmetrization projectors is future work.

## Main definitions

- `BosonNParticleSpace h n`    : S^n(h), the n-particle bosonic Hilbert space
- `FermionNParticleSpace h n`  : Λ^n(h), the n-particle fermionic Hilbert space
- `TensorPowerHilbert h n`    : h^⊗n with NormedAddCommGroup and InnerProductSpace
- `BoseFockSpace h`            : F_+(h) = lp (BosonNParticleSpace h) 2
- `FermiFockSpace h`           : F_-(h) = lp (FermionNParticleSpace h) 2
- `BoseFockSpace.creation`     : creation operator a^dagger(f)
- `BoseFockSpace.annihilation` : annihilation operator a(f)
- `BoseFockSpace.vacuum`       : the Fock vacuum |0>
- `BoseFockSpace.ccr`          : [a(f), a^dagger(g)] = <f,g>
- `FermiFockSpace.car`         : {c(f), c^dagger(g)} = <f,g>
- `FermiFockSpace.pauli_exclusion` : c^dagger(f)^2 = 0

## Sorry status

The Fock space types are now REAL (backed by `lp` over symmetric/exterior powers),
not `sorry`. The n-particle sector analytic instances (NormedAddCommGroup,
InnerProductSpace, CompleteSpace) are sorry'd because Mathlib lacks these for
symmetric tensor powers and exterior powers. The Fock space instances
(NormedAddCommGroup, InnerProductSpace, CompleteSpace) are PROVED, derived from
`lp`'s instances. Creation, annihilation, vacuum, CCR, CAR remain sorry'd.
-/

import Mathlib
import Mathlib.Util.AssertNoSorry

open TensorProduct

universe u

namespace PhysProof

/-! ### Iterated binary tensor product with Hilbert space structure

Mathlib provides `InnerProductSpace` on binary tensor products `E ⊗[𝕜] F`
(in `Mathlib.Analysis.InnerProductSpace.TensorProduct`), but NOT on:
- `PiTensorProduct` (only `SeminormedAddCommGroup` via injective seminorm)
- `SymmetricPower` (only `AddCommGroup` and `Module`)
- `ExteriorAlgebra` / `exteriorPower` (only algebraic structure)

We define an iterated binary tensor product with verified inner product
structure, using a recursive bundled construction. This serves as the
analytic backbone for the n-particle sectors.

The type `TensorPowerHilbert h n` is:
- n = 0: ℂ
- n = 1: h ⊗[ℂ] ℂ  (linearly isomorphic to h via `TensorProduct.rid`)
- n = 2: h ⊗[ℂ] (h ⊗[ℂ] ℂ)
- n = k: h ⊗[ℂ] (h ⊗[ℂ] (... ⊗[ℂ] ℂ))

Each level inherits `NormedAddCommGroup` and `InnerProductSpace ℂ` from
Mathlib's binary tensor product instances (`TensorProduct.instNormedAddCommGroup`
and `TensorProduct.instInnerProductSpace`).

**Connection to symmetric/exterior powers (future work):**
The n-fold symmetric power `Sym[ℂ]^n h` is a quotient of the n-fold tensor
power, and the n-fold exterior power `⋀[ℂ]^n h` is a submodule of the
exterior algebra. Both should inherit inner product structure:
- Symmetric: the symmetrization projector P_S on h^⊗n has range isomorphic
  to Sym^n(h). The inner product on Sym^n(h) is induced by identifying it
  with this range (a subspace of h^⊗n). On pure symmetric tensors:
  ⟨f₁ ⊗ₛ ... ⊗ₛ fₙ, g₁ ⊗ₛ ... ⊗ₛ gₙ⟩ = perm(⟨fᵢ, gⱼ⟩)
  where perm denotes the matrix permanent (Mathlib: `Matrix.permanent`).
- Exterior: restriction of inner product to a submodule. On pure tensors:
  ⟨f₁ ∧ ... ∧ fₙ, g₁ ∧ ... ∧ gₙ⟩ = det(⟨fᵢ, gⱼ⟩)
  where det is the matrix determinant (Mathlib: `Matrix.det`).

**CompleteSpace status:**
`CompleteSpace` for the algebraic binary tensor product `E ⊗[ℂ] F` of
infinite-dimensional inner product spaces is NOT available in Mathlib and is
mathematically false: the algebraic tensor product is dense in but not equal
to the Hilbert space tensor product (the completion). This is noted as a TODO
in Mathlib's `Analysis.InnerProductSpace.TensorProduct`. For finite-dimensional
spaces, all subspaces are closed and completeness holds.
-/

/-- A type bundled with `NormedAddCommGroup` and `InnerProductSpace ℂ` instances.
Used internally to propagate instances through the recursive construction
of iterated tensor products. The bundling is necessary because Lean's typeclass
resolution cannot follow recursive definitions to find instances on
`h ⊗[ℂ] (h ⊗[ℂ] (... ⊗[ℂ] ℂ))`. -/
structure HilbertBundle where
  /-- The carrier type -/
  carrier : Type
  /-- NormedAddCommGroup instance on the carrier -/
  instNACG : NormedAddCommGroup carrier
  /-- InnerProductSpace ℂ instance on the carrier -/
  instIPS : @InnerProductSpace ℂ carrier _ instNACG.toSeminormedAddCommGroup

/-- The scalar field ℂ as a HilbertBundle.
This is the base case of the tensor power recursion, representing the
0-particle (vacuum) sector. -/
noncomputable def HilbertBundle.scalarField : HilbertBundle where
  carrier := ℂ
  instNACG := inferInstance
  instIPS := inferInstance

/-- Given a one-particle Hilbert space h and an existing HilbertBundle B,
form the tensor product `h ⊗[ℂ] B.carrier` with inherited inner product
structure. Uses Mathlib's `TensorProduct.instNormedAddCommGroup` and
`TensorProduct.instInnerProductSpace` from
`Mathlib.Analysis.InnerProductSpace.TensorProduct`. -/
noncomputable def HilbertBundle.tensorLeft (h : Type) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (B : HilbertBundle) : HilbertBundle where
  carrier := by
    letI := B.instNACG; letI := B.instIPS
    exact h ⊗[ℂ] B.carrier
  instNACG := by
    letI := B.instNACG; letI := B.instIPS; exact inferInstance
  instIPS := by
    letI := B.instNACG; letI := B.instIPS; exact inferInstance

/-- The n-fold iterated binary tensor product of h over ℂ, bundled with
inner product structure.
- `tensorPowerBundle h 0` has carrier `ℂ`
- `tensorPowerBundle h (n+1)` has carrier `h ⊗[ℂ] (tensorPowerBundle h n).carrier` -/
noncomputable def tensorPowerBundle (h : Type) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] : ℕ → HilbertBundle
  | 0 => HilbertBundle.scalarField
  | n + 1 => (tensorPowerBundle h n).tensorLeft h

/-- The n-fold iterated binary tensor product of a Hilbert space h over ℂ,
as a type with `NormedAddCommGroup` and `InnerProductSpace ℂ` instances.

This is `ℂ` for n = 0, `h ⊗[ℂ] ℂ` for n = 1, `h ⊗[ℂ] (h ⊗[ℂ] ℂ)` for n = 2, etc.
The inner product on pure tensors satisfies:
  ⟨x₁ ⊗ ... ⊗ xₙ, y₁ ⊗ ... ⊗ yₙ⟩ = ∏ᵢ ⟨xᵢ, yᵢ⟩

This is the FULL tensor power (not symmetrized or antisymmetrized).
The symmetric and antisymmetric subspaces are subspaces of this type
that inherit the inner product structure. -/
noncomputable def TensorPowerHilbert (h : Type) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (n : ℕ) : Type :=
  (tensorPowerBundle h n).carrier

/-- The n-fold tensor power of an inner product space is a normed additive
commutative group, with norm induced from the inner product.
Proved by induction using Mathlib's `TensorProduct.instNormedAddCommGroup`. -/
noncomputable instance TensorPowerHilbert.instNormedAddCommGroup
    (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (TensorPowerHilbert h n) :=
  (tensorPowerBundle h n).instNACG

/-- The n-fold tensor power of an inner product space is an inner product
space over ℂ, with inner product ⟨⊗ᵢ xᵢ, ⊗ᵢ yᵢ⟩ = ∏ᵢ ⟨xᵢ, yᵢ⟩.
Proved by induction using Mathlib's `TensorProduct.instInnerProductSpace`. -/
noncomputable instance TensorPowerHilbert.instInnerProductSpace
    (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (TensorPowerHilbert h n) :=
  (tensorPowerBundle h n).instIPS

/-! ### Verification that TensorPowerHilbert works with lp -/

noncomputable section tph_verify
variable (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h]

/-- The lp space over TensorPowerHilbert fibers inherits NormedAddCommGroup. -/
example : NormedAddCommGroup ↥(lp (fun n : ℕ => TensorPowerHilbert h n) 2) := inferInstance

/-- The lp space over TensorPowerHilbert fibers inherits InnerProductSpace. -/
example : InnerProductSpace ℂ ↥(lp (fun n : ℕ => TensorPowerHilbert h n) 2) :=
  lp.instInnerProductSpace

end tph_verify

/-! ### N-particle sectors -/

/-- The n-particle bosonic Hilbert space: the n-fold symmetric tensor power of h.

    S^n(h) = (h ⊗ ... ⊗ h) / ~  where ~ identifies permutations of factors.

    This is Mathlib's `SymmetricPower ℂ (Fin n) h`, the quotient of the
    `n`-fold tensor product `⨂[ℂ] (Fin n), h` by the symmetric group action.

    Key special cases:
    - S^0(h) ≅ ℂ  (the scalar field -- the vacuum sector)
    - S^1(h) ≅ h  (the one-particle space)
    - S^2(h) = symmetrized 2-particle space, etc.

    The inner product on S^n(h) is induced from h:
    ⟨f₁ ⊗ₛ ... ⊗ₛ fₙ, g₁ ⊗ₛ ... ⊗ₛ gₙ⟩ = (1/n!) ∑_{σ ∈ Sₙ} ∏ᵢ ⟨fᵢ, g_{σ(i)}⟩

    Reference: Reed & Simon Vol. II, Ch. X.7. -/
def BosonNParticleSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : Type u :=
  Sym[ℂ]^n h

/-- The n-particle bosonic space inherits a norm from the inner product on h.

    The norm ‖x‖ = √⟨x,x⟩ on S^n(h) is induced from the inner product
    ⟨f₁⊗ₛ...⊗ₛfₙ, g₁⊗ₛ...⊗ₛgₙ⟩ = (1/n!) ∑_{σ∈Sₙ} ∏ᵢ ⟨fᵢ,g_{σ(i)}⟩. -/
noncomputable instance BosonNParticleSpace.instNormedAddCommGroup
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (BosonNParticleSpace h n) := sorry
  -- SORRY STATUS: Norm on symmetric tensor power from induced inner product
  -- DIFFICULTY: hard
  -- MATHLIB BLOCKER (v4.29.0-rc6): Mathlib has no NormedAddCommGroup on SymmetricPower.
  --   SymmetricPower is a quotient of PiTensorProduct, which only has
  --   SeminormedAddCommGroup (via injective seminorm), not NormedAddCommGroup.
  --   The quotient would inherit at best SeminormedAddCommGroup.
  -- STRATEGY: Two approaches are viable:
  --   (A) Build InnerProductSpace.Core on SymmetricPower directly:
  --       Define inner(⨂ₛ i, f i, ⨂ₛ i, g i) = permanent(Gram matrix ⟨f i, g j⟩).
  --       Permanent is invariant under row/column permutations, so the inner
  --       product descends to the quotient. Use InnerProductSpace.Core.toNormedAddCommGroup.
  --       Requires: defining sesquilinear extension, proving positive-definiteness.
  --       Estimated: 200-400 lines.
  --   (B) Define as a subspace of TensorPowerHilbert via symmetrization projector:
  --       P_S = (1/n!) ∑_{σ ∈ Sₙ} U_σ where U_σ permutes tensor factors.
  --       The range of P_S is a closed subspace of TensorPowerHilbert h n,
  --       inheriting NormedAddCommGroup from Submodule.normedAddCommGroup.
  --       Requires: defining the symmetric group action on iterated binary
  --       tensor products, constructing P_S, showing P_S is a projection.
  --       Estimated: 150-300 lines.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The inner product on the n-particle bosonic space, induced from h.

    ⟨f₁ ⊗ₛ ... ⊗ₛ fₙ, g₁ ⊗ₛ ... ⊗ₛ gₙ⟩ = (1/n!) ∑_{σ ∈ Sₙ} ∏ᵢ ⟨fᵢ, g_{σ(i)}⟩

    This is positive-definite, conjugate-symmetric, and sesquilinear. -/
noncomputable instance BosonNParticleSpace.instInnerProductSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (BosonNParticleSpace h n) := sorry
  -- SORRY STATUS: Inner product on symmetric tensor power
  -- DIFFICULTY: hard
  -- MATHLIB BLOCKER (v4.29.0-rc6): Same as instNormedAddCommGroup above.
  --   Mathlib has no inner product on SymmetricPower or PiTensorProduct.
  --   Binary TensorProduct has InnerProductSpace (Mathlib.Analysis.InnerProductSpace.TensorProduct)
  --   but PiTensorProduct does not.
  -- STRATEGY: Use InnerProductSpace.Core approach (A) above, followed by
  --   InnerProductSpace.ofCore. The inner product on pure symmetric tensors is
  --   the permanent of the Gram matrix (Mathlib has Matrix.permanent).
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The n-particle bosonic space is complete (a Hilbert space).

    Completeness follows because S^n(h) with the induced inner product is a
    closed subspace of the completed n-fold tensor product of h. -/
noncomputable instance BosonNParticleSpace.instCompleteSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h] (n : ℕ) :
    CompleteSpace (BosonNParticleSpace h n) := sorry
  -- SORRY STATUS: Completeness of symmetric tensor power with induced norm
  -- DIFFICULTY: hard
  -- MATHLIB BLOCKER (v4.29.0-rc6): Even the binary tensor product E ⊗[ℂ] F
  --   does not have CompleteSpace in Mathlib (noted as TODO in the source).
  --   The algebraic tensor product is NOT complete for infinite-dimensional spaces;
  --   one needs the Hilbert space tensor product (completion of the algebraic one).
  --   For finite-dimensional h, the tensor product is finite-dimensional hence complete.
  -- STRATEGY: For infinite-dimensional h, this requires working with the completed
  --   tensor product (Hilbert space tensor product), which Mathlib does not yet have.
  --   For finite-dimensional h, use FiniteDimensional.complete.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The n-particle fermionic Hilbert space: the n-fold exterior
    (antisymmetric tensor) power of h.

    Λ^n(h) is the submodule of the exterior algebra consisting of elements
    of degree n. This is Mathlib's `⋀[ℂ]^n h`.

    Key special cases:
    - Λ^0(h) ≅ ℂ  (the scalar field -- the vacuum sector)
    - Λ^1(h) ≅ h  (the one-particle space)
    - Λ^n(h) = 0 for n > dim(h) (Pauli exclusion: can't have more fermions than states)

    The inner product on Λ^n(h) is induced from h:
    ⟨f₁ ∧ ... ∧ fₙ, g₁ ∧ ... ∧ gₙ⟩ = det(⟨fᵢ, gⱼ⟩)

    Reference: Reed & Simon Vol. II, Ch. X.7. -/
def FermionNParticleSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : Type u :=
  ↥(⋀[ℂ]^n h)

/-- Norm on the n-particle fermionic space, induced from h. -/
noncomputable instance FermionNParticleSpace.instNormedAddCommGroup
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (FermionNParticleSpace h n) := sorry
  -- SORRY STATUS: Norm on exterior power from induced inner product
  -- DIFFICULTY: hard
  -- MATHLIB BLOCKER (v4.29.0-rc6): Mathlib has no NormedAddCommGroup on
  --   ExteriorAlgebra or exteriorPower. The exteriorPower is a Submodule
  --   of ExteriorAlgebra, which is a CliffordAlgebra (with zero quadratic form).
  --   Neither has normed structure.
  -- STRATEGY: Two approaches:
  --   (A) Build InnerProductSpace.Core on ↥(⋀[ℂ]^n h) directly:
  --       Define inner(f₁∧...∧fₙ, g₁∧...∧gₙ) = det(⟨fᵢ, gⱼ⟩).
  --       The determinant is alternating in both arguments, so it's well-defined
  --       on the exterior power. Use InnerProductSpace.Core.toNormedAddCommGroup.
  --       Requires: defining the inner product on generators via AlternatingMap,
  --       extending by sesquilinearity, proving positive-definiteness.
  --   (B) Define as a subspace of TensorPowerHilbert via antisymmetrization projector:
  --       P_A = (1/n!) ∑_{σ ∈ Sₙ} sign(σ) · U_σ.
  --       The range is a closed subspace inheriting NormedAddCommGroup.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- Inner product on the n-particle fermionic space. -/
noncomputable instance FermionNParticleSpace.instInnerProductSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (FermionNParticleSpace h n) := sorry
  -- SORRY STATUS: Inner product on exterior power
  -- DIFFICULTY: hard
  -- MATHLIB BLOCKER (v4.29.0-rc6): Same as instNormedAddCommGroup above.
  -- STRATEGY: ⟨f₁∧...∧fₙ, g₁∧...∧gₙ⟩ = det(⟨fᵢ,gⱼ⟩) (Matrix.det in Mathlib).
  --   Use InnerProductSpace.ofCore.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The n-particle fermionic space is complete. -/
noncomputable instance FermionNParticleSpace.instCompleteSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h] (n : ℕ) :
    CompleteSpace (FermionNParticleSpace h n) := sorry
  -- SORRY STATUS: Completeness of exterior power with induced norm
  -- DIFFICULTY: hard
  -- MATHLIB BLOCKER (v4.29.0-rc6): Same as BosonNParticleSpace.instCompleteSpace.
  --   Binary tensor product lacks CompleteSpace. The algebraic tensor product
  --   is not complete for infinite-dimensional spaces.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-! ### Bosonic Fock space -/

/-- The bosonic Fock space over one-particle space h.

    F_+(h) = ⊕_{n=0}^∞ S^n(h) = ℂ ⊕ h ⊕ S²(h) ⊕ S³(h) ⊕ ...

    Defined as the Hilbert-space direct sum (l² direct sum) of symmetric tensor
    powers of h. An element Ψ ∈ F_+(h) is a sequence (Ψ₀, Ψ₁, Ψ₂, ...) where
    Ψₙ ∈ S^n(h) and ∑ₙ ‖Ψₙ‖² < ∞.

    This is realized as `lp (fun n => BosonNParticleSpace h n) 2`, the Hilbert
    direct sum construction from Mathlib (`Analysis.InnerProductSpace.l2Space`),
    which gives a complete inner product space (Hilbert space) with inner product
    ⟨Ψ, Φ⟩ = ∑'ₙ ⟨Ψₙ, Φₙ⟩.

    The n-particle sector analytic instances (norm, inner product, completeness)
    are sorry'd because Mathlib does not yet have these for symmetric tensor powers.
    However, the Fock space instances are PROVED -- they follow from `lp`'s instances
    given the n-particle sector instances (even sorry'd ones).

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def BoseFockSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] : Type u :=
  ↥(lp (fun n : ℕ => BosonNParticleSpace h n) 2)

namespace BoseFockSpace

variable (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The normed additive commutative group structure on the bosonic Fock space,
inherited from the l² direct sum of n-particle sectors.

The norm is ‖Ψ‖ = √(∑ₙ ‖Ψₙ‖²), the l² norm of the sequence of sector norms. -/
noncomputable instance instNormedAddCommGroup :
    NormedAddCommGroup (BoseFockSpace h) := by
  delta BoseFockSpace; infer_instance

/-- The inner product space structure on the bosonic Fock space.

The inner product is the direct sum of inner products on each n-particle
sector: ⟨Ψ, Φ⟩ = ∑'ₙ ⟨Ψₙ, Φₙ⟩_{S^n(h)} where the sum converges by
the Cauchy-Schwarz inequality and the l² norm condition. -/
noncomputable instance instInnerProductSpace :
    InnerProductSpace ℂ (BoseFockSpace h) := by
  delta BoseFockSpace; exact lp.instInnerProductSpace

/-- The bosonic Fock space is complete (a Hilbert space).

Completeness follows from the fact that the l² direct sum of complete
spaces is complete (Mathlib's `lp.completeSpace`). -/
noncomputable instance instCompleteSpace :
    CompleteSpace (BoseFockSpace h) := by
  delta BoseFockSpace; exact lp.completeSpace

/-- The Fock vacuum |0⟩: the state with zero particles in every sector.

    Ω = (1, 0, 0, ...) where the n=0 component is 1 ∈ ℂ ≅ S⁰(h)
    and all higher components are 0 ∈ S^n(h).

    The vacuum is the unique (up to phase) unit vector in F_+(h) that is
    annihilated by all annihilation operators: a(f)|0⟩ = 0 for all f ∈ h. -/
noncomputable def vacuum : BoseFockSpace h :=
  -- The n=0 sector element: the symmetric tensor of the empty family.
  -- SymmetricPower.tprod ℂ Fin.elim0 : Sym[ℂ]^0 h is the unique element of the
  -- 0-particle sector corresponding to 1 ∈ ℂ under the canonical isomorphism
  -- S⁰(h) ≅ ℂ (via PiTensorProduct.isEmptyEquiv).
  -- We embed it into the Fock space at index 0, with all other sectors being 0,
  -- using lp.single (the Hilbert-space direct-sum inclusion map).
  lp.single 2 0 (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0)

/-- The Fock vacuum is a unit vector: ‖Ω‖ = 1.

The vacuum lives entirely in the n = 0 sector (the scalar component ℂ ≅ S⁰(h))
with value 1, so its norm is |1| = 1. -/
theorem vacuum_norm : ‖BoseFockSpace.vacuum h‖ = 1 := by
  sorry
  -- SORRY STATUS: Vacuum is a unit vector
  -- DIFFICULTY: medium (blocked by same Mathlib gap as instNormedAddCommGroup)
  -- VERIFIED (session 064): Step 1 works — after `unfold vacuum` then
  --   `change ‖(lp.single 2 0 ... : ↥(lp ... 2))‖ = 1`,
  --   `rw [lp.norm_single (by norm_num : (0 : ℝ≥0∞) < 2)]` succeeds,
  --   reducing the goal to `‖(SymmetricPower.tprod ℂ Fin.elim0 : BosonNParticleSpace h 0)‖ = 1`.
  --   Step 2 is blocked: the norm on BosonNParticleSpace h 0 is sorry'd.
  -- STRATEGY (once instNormedAddCommGroup is resolved):
  --   unfold vacuum
  --   change ‖(lp.single 2 0 ((SymmetricPower.tprod ℂ) Fin.elim0) :
  --     ↥(lp (fun n : ℕ => BosonNParticleSpace h n) 2))‖ = 1
  --   rw [lp.norm_single (by norm_num : (0 : ℝ≥0∞) < 2)]
  --   -- Then prove ‖SymmetricPower.tprod ℂ Fin.elim0‖ = 1 in Sym[ℂ]^0 h ≅ ℂ.
  --   -- For n=0: Sym[ℂ]^0 h is the quotient of ⨂[ℂ] (Fin 0), h by trivial relation.
  --   -- PiTensorProduct.isEmptyEquiv maps tprod Fin.elim0 ↦ 1 ∈ ℂ.
  --   -- The induced norm should satisfy ‖tprod Fin.elim0‖ = ‖(1 : ℂ)‖ = 1.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-! ### Sector maps for creation and annihilation -/

/-- The creation component map on sector n: given f ∈ h and ψ ∈ S^n(h),
    produces √(n+1) · Sym(f ⊗ ψ) ∈ S^(n+1)(h).

    This is the linear map that inserts a particle with wavefunction f into
    the n-particle state ψ, symmetrizes, and scales by the combinatorial
    factor √(n+1).

    Mathematically: for ψ = ψ₁ ⊗ₛ ... ⊗ₛ ψₙ,
      creationComponent f ψ = √(n+1) · (f ⊗ₛ ψ₁ ⊗ₛ ... ⊗ₛ ψₙ)

    This map is well-defined on the symmetric power quotient because
    inserting f and then symmetrizing is invariant under permutations
    of the original factors. -/
noncomputable def creationComponent (f : h) (n : ℕ) :
    BosonNParticleSpace h n →ₗ[ℂ] BosonNParticleSpace h (n + 1) :=
  sorry
  -- SORRY STATUS: Sector-to-sector creation map
  -- DIFFICULTY: hard
  -- STRATEGY: Build the map in stages:
  --   (1) Lift ψ ∈ Sym[ℂ]^n h to a representative in ⨂[ℂ]^n h
  --       (via the universal property / induction on generators)
  --   (2) Form f ⊗ ψ ∈ ⨂[ℂ]^(n+1) h using Fin.cons or PiTensorProduct
  --   (3) Apply SymmetricPower.mk to project to Sym[ℂ]^(n+1) h
  --   (4) Scale by √(n+1) : ℂ
  --   (5) Show well-definedness on the symmetric quotient
  -- BLOCKER: Need to construct a map ⨂[ℂ]^n h → ⨂[ℂ]^(n+1) h that inserts
  --   f as the 0th factor. This requires PiTensorProduct.tmulEquiv or similar.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The annihilation component map on sector n+1: given f ∈ h and ψ ∈ S^(n+1)(h),
    produces √(n+1) · ⟨f| ψ⟩ ∈ S^n(h), where ⟨f| contracts with one slot.

    Mathematically: for ψ = ψ₀ ⊗ₛ ψ₁ ⊗ₛ ... ⊗ₛ ψₙ,
      annihilationComponent f ψ = √(n+1) · ∑_{j=0}^{n} ⟨f, ψⱼ⟩ · (⊗ₛ_{i≠j} ψᵢ) / (n+1)
                                 = (1/√(n+1)) · ∑_{j=0}^{n} ⟨f, ψⱼ⟩ · (⊗ₛ_{i≠j} ψᵢ)

    Equivalently, this is the adjoint of creationComponent f n with respect
    to the inner products on S^n(h) and S^(n+1)(h). -/
noncomputable def annihilationComponent (f : h) (n : ℕ) :
    BosonNParticleSpace h (n + 1) →ₗ[ℂ] BosonNParticleSpace h n :=
  sorry
  -- SORRY STATUS: Sector-to-sector annihilation (contraction) map
  -- DIFFICULTY: hard
  -- STRATEGY: Define via the universal property of the symmetric power:
  --   On generators ψ₀ ⊗ₛ ... ⊗ₛ ψₙ ∈ Sym[ℂ]^(n+1) h, contract f with
  --   each factor using the inner product ⟨f, ψⱼ⟩ₕ and return the
  --   symmetrized remaining (n-1) factors, scaled by √(n+1).
  -- BLOCKER: Requires inner product on h to define contraction, and
  --   well-definedness on the symmetric quotient.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The annihilation component is the adjoint of the creation component:
    ⟨creationComponent f n ψ, φ⟩_{S^(n+1)} = ⟨ψ, annihilationComponent f n φ⟩_{S^n}

    This is the fundamental adjointness relation between creation and annihilation
    on each sector. It is the sector-level version of a†(f)* = a(f). -/
theorem annihilationComponent_adjoint (f : h) (n : ℕ)
    (ψ : BosonNParticleSpace h n) (φ : BosonNParticleSpace h (n + 1)) :
    @inner ℂ _ (BosonNParticleSpace.instInnerProductSpace h (n + 1)).toInner
      (creationComponent h f n ψ) φ =
    @inner ℂ _ (BosonNParticleSpace.instInnerProductSpace h n).toInner
      ψ (annihilationComponent h f n φ) := by
  sorry
  -- SORRY STATUS: Adjointness of creation/annihilation sector maps
  -- DIFFICULTY: medium (once sector maps are concrete)
  -- STRATEGY: Direct computation using the inner product formulas on
  --   symmetric tensor powers.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-! ### Creation and annihilation operators -/

/-- Creation operator a†(f) on F₊(h) for f ∈ h.

    (a†(f)Ψ)ₙ₊₁ = creationComponent f n (Ψₙ)

    The creation operator maps each n-particle component of Ψ to the
    (n+1)-particle sector via the creation component map. It adds a
    particle with wavefunction f to the state.

    Note: a†(f) is an unbounded operator defined on finite-particle states
    (states with Ψₙ = 0 for n sufficiently large). Its domain is dense in F_+(h).

    The operator is defined component-wise using `creationComponent`, with
    the lp membership (square-summability of the output) sorry'd. -/
noncomputable def creation (f : h) : BoseFockSpace h → BoseFockSpace h :=
  fun Ψ =>
    let component : (n : ℕ) → BosonNParticleSpace h n := fun n =>
      match n with
      | 0     => 0  -- a†(f) contributes nothing to the 0-particle sector
      | n + 1 => creationComponent h f n (Ψ.1 n)
    ⟨component, sorry⟩
  -- SORRY STATUS: Memℓp proof for creation operator output
  -- DIFFICULTY: hard (requires domain restriction for honest treatment)
  -- STRATEGY: Need to show ∑ₙ ‖(a†(f)Ψ)ₙ‖² < ∞. This requires
  --   ‖creationComponent f n ψₙ‖ ≤ √(n+1)·‖f‖·‖ψₙ‖ and the bound
  --   ∑ₙ (n+1)·‖f‖²·‖Ψₙ‖² < ∞ for suitable Ψ.
  --   For generic Ψ ∈ lp this may diverge — a†(f) is unbounded.
  --   The correct domain is finite-particle states (Ψₙ = 0 for n ≫ 0).
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- Annihilation operator a(f) on F₊(h) for f ∈ h.

    (a(f)Ψ)ₙ = annihilationComponent f n (Ψₙ₊₁)

    The annihilation operator maps each (n+1)-particle component of Ψ to the
    n-particle sector via the annihilation component map (contraction with f).
    It removes a particle with wavefunction f from the state.

    Note: Like creation, a(f) is unbounded. It is defined on finite-particle
    states and extended by closure. -/
noncomputable def annihilation (f : h) : BoseFockSpace h → BoseFockSpace h :=
  fun Ψ =>
    let component : (n : ℕ) → BosonNParticleSpace h n := fun n =>
      annihilationComponent h f n (Ψ.1 (n + 1))
    ⟨component, sorry⟩
  -- SORRY STATUS: Memℓp proof for annihilation operator output
  -- DIFFICULTY: hard (requires domain restriction for honest treatment)
  -- STRATEGY: Need ∑ₙ ‖(a(f)Ψ)ₙ‖² < ∞. Requires
  --   ‖annihilationComponent f n ψₙ₊₁‖ ≤ √(n+1)·‖f‖·‖ψₙ₊₁‖.
  --   Like creation, a(f) is unbounded; honest treatment needs domain restriction.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The creation operator is the adjoint of the annihilation operator:
    ⟨a†(f)Φ, Ψ⟩ = ⟨Φ, a(f)Ψ⟩ for all Φ, Ψ in appropriate domains.

    This follows from the sector-level adjointness `annihilationComponent_adjoint`
    and the definition of the inner product on lp as ∑'ₙ ⟨Φₙ, Ψₙ⟩.

    TODO: State properly once unbounded operator adjoint interface
    from Analysis.UnboundedOperator.Adjoint is connected. The current
    statement uses the Fock space inner product directly. -/
theorem creation_adjoint (f : h) (Φ Ψ : BoseFockSpace h) :
    @inner ℂ _ (instInnerProductSpace h).toInner (creation h f Φ) Ψ =
    @inner ℂ _ (instInnerProductSpace h).toInner Φ (annihilation h f Ψ) := by
  sorry
  -- SORRY STATUS: Creation/annihilation adjointness on Fock space
  -- DIFFICULTY: medium (once sector adjointness is proved)
  -- STRATEGY: Unfold inner product as ∑'ₙ ⟨(a†(f)Φ)ₙ, Ψₙ⟩, rearrange using
  --   annihilationComponent_adjoint, re-index the sum.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- **Canonical Commutation Relations (CCR):**
    [a(f), a†(g)] = ⟨f, g⟩ · I   for f, g ∈ h.

    This is the fundamental algebraic relation of bosonic quantum field theory.
    It encodes the Heisenberg uncertainty principle and Bose-Einstein statistics.

    The proof proceeds sector by sector: on the n-particle sector,
    (a(f)a†(g) - a†(g)a(f))Ψₙ = ⟨f,g⟩ Ψₙ, which follows from the
    definition of the creation/annihilation component maps and the
    inner product on h. -/
theorem ccr (f g : h) (Ψ : BoseFockSpace h) :
    annihilation h f (creation h g Ψ) -
    creation h g (annihilation h f Ψ) =
    (inner (𝕜 := ℂ) f g : ℂ) • Ψ := by
  sorry
  -- SORRY STATUS: Canonical commutation relations
  -- DIFFICULTY: medium (once creation/annihilation sector maps are concrete)
  -- STRATEGY: Show equality component-wise in each sector. On sector n:
  --   (a(f)a†(g))ₙ Ψ = annihilationComponent f n (creationComponent g n Ψₙ)
  --   (a†(g)a(f))ₙ Ψ = creationComponent g (n-1) (annihilationComponent f (n-1) Ψₙ)
  --   Their difference is ⟨f,g⟩ · Ψₙ by the symmetric power identity.
  -- REFERENCE: Reed & Simon Vol. I, Section VIII.5

end BoseFockSpace

/-! ### Fermionic Fock space -/

/-- The fermionic Fock space over one-particle space h.

    F_-(h) = ⊕_{n=0}^∞ Λ^n(h) = ℂ ⊕ h ⊕ Λ²(h) ⊕ Λ³(h) ⊕ ...

    Defined as the Hilbert-space direct sum (l² direct sum) of exterior
    (antisymmetric tensor) powers of h. An element Ψ ∈ F_-(h) is a sequence
    (Ψ₀, Ψ₁, Ψ₂, ...) where Ψₙ ∈ Λ^n(h) and ∑ₙ ‖Ψₙ‖² < ∞.

    Unlike the bosonic case, Λ^n(h) = 0 for n > dim(h), so for
    finite-dimensional h the sum is finite and the Fock space is
    isomorphic to the exterior algebra.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def FermiFockSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] : Type u :=
  ↥(lp (fun n : ℕ => FermionNParticleSpace h n) 2)

namespace FermiFockSpace

variable (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The normed additive commutative group structure on the fermionic Fock space,
inherited from the l² direct sum of antisymmetric n-particle sectors. -/
noncomputable instance instNormedAddCommGroup :
    NormedAddCommGroup (FermiFockSpace h) := by
  delta FermiFockSpace; infer_instance

/-- The inner product space structure on the fermionic Fock space.

The inner product is the direct sum of inner products on each n-particle
sector: ⟨Ψ, Φ⟩ = ∑'ₙ ⟨Ψₙ, Φₙ⟩_{Λ^n(h)}. -/
noncomputable instance instInnerProductSpace :
    InnerProductSpace ℂ (FermiFockSpace h) := by
  delta FermiFockSpace; exact lp.instInnerProductSpace

/-- The fermionic Fock space is complete (a Hilbert space). -/
noncomputable instance instCompleteSpace :
    CompleteSpace (FermiFockSpace h) := by
  delta FermiFockSpace; exact lp.completeSpace

/-- Fermionic creation operator c†(f) on F_-(h) for f ∈ h.

    (c†(f)Ψ)ₙ = √(n+1) · Aₙ(f ⊗ Ψₙ₋₁)

    where Aₙ is the antisymmetrization projection onto Λ^n(h).
    Unlike the bosonic case, applying c†(f) twice gives zero (Pauli
    exclusion): c†(f)² = 0. This encodes the fundamental principle
    that no two identical fermions can occupy the same quantum state.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def creation (f : h) :
    FermiFockSpace h → FermiFockSpace h :=
  sorry
  -- SORRY STATUS: Fermionic creation operator
  -- DIFFICULTY: medium (now that FermiFockSpace is concrete)
  -- STRATEGY: (c†(f)Ψ)ₙ = √(n+1) · Aₙ(f ⊗ Ψₙ₋₁)
  --   where Aₙ is the antisymmetrization projection.
  --   Uses exterior algebra wedge product structure.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- Fermionic annihilation operator c(f) on F_-(h) for f ∈ h.

The adjoint of the fermionic creation operator c†(f). Removes a
particle with wavefunction f from the antisymmetric n-particle state by
contraction in the first slot. Satisfies c(f)|0⟩ = 0 (the vacuum contains
no particles to annihilate).

Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def annihilation (f : h) :
    FermiFockSpace h → FermiFockSpace h :=
  sorry
  -- SORRY STATUS: Fermionic annihilation operator
  -- DIFFICULTY: medium (now that FermiFockSpace is concrete)
  -- STRATEGY: Adjoint of fermionic creation operator, defined via
  --   contraction with f in the first slot of Λ^(n+1)(h).
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- **Canonical Anti-Commutation Relations (CAR):**
    {c(f), c†(g)} = ⟨f, g⟩ · I   for f, g ∈ h.

    This is the fundamental algebraic relation of fermionic quantum field theory.
    It encodes the Pauli exclusion principle and Fermi-Dirac statistics. -/
theorem car (f g : h) (Ψ : FermiFockSpace h) :
    annihilation h f (creation h g Ψ) +
    creation h g (annihilation h f Ψ) =
    (inner (𝕜 := ℂ) f g : ℂ) • Ψ := by
  sorry
  -- SORRY STATUS: Canonical anti-commutation relations
  -- DIFFICULTY: medium (once creation/annihilation are concrete)
  -- STRATEGY: Direct computation from fermionic creation/annihilation
  --   definitions acting on antisymmetric tensor sectors.
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The Pauli exclusion principle: c†(f)² = 0.

    Applying the fermionic creation operator twice with the same
    wavefunction gives zero, because f ∧ f = 0 in the exterior algebra.
    This is the mathematical expression of the physical principle that
    no two identical fermions can occupy the same quantum state. -/
theorem pauli_exclusion (f : h) (Ψ : FermiFockSpace h) :
    creation h f (creation h f Ψ) = 0 := by
  sorry
  -- SORRY STATUS: Pauli exclusion principle
  -- DIFFICULTY: easy (once creation is concrete)
  -- STRATEGY: Follows from antisymmetry: f ∧ f = 0 in exterior algebra.
  --   The creation operator inserts f via the wedge product, and
  --   f ∧ f = 0 is built into Mathlib's exterior algebra.
  -- REFERENCE: Folland, Quantum Field Theory, Ch. 4

end FermiFockSpace

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- BoseFockSpace.vacuum transitively depends on sorry'd BosonNParticleSpace.instNormedAddCommGroup
-- BoseFockSpace.vacuum also transitively depends on sorry'd infrastructure
end PhysProof
-- ============================================================
