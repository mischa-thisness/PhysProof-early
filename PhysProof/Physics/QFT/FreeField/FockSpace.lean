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
- Bosonic: `BosonNParticleSpaceAlg h n = Sym[ℂ]^n h` (symmetric tensor power)
- Fermionic: `FermionNParticleSpaceAlg h n = ⋀[ℂ]^n h` (exterior power)

The analytic structure (inner product, norm) on each n-particle sector is
BUILT IN-HOUSE (prose corrected s797 — 2026-08-06 audit: code had outrun the
documentation; this paragraph previously said the sector structure was
sorry'd): the algebraic sectors carry fully proved `InnerProductSpace.Core`s
(Gram permanent for bosons, Gram determinant for fermions), completeness lives
on the completion-typed public sectors, and the Fock space TYPE is a concrete
`lp` space. The file contains zero `sorry` tokens and, since session 919, zero
`axiom` declarations: its last two private axiom families
(`bosonGramPerm_cons_laplace` and the `fermionDualMapExt` extension family) were
retired by proof under their own names and statements. Every declaration in the
file now rests on `propext`, `Classical.choice` and `Quot.sound` alone (measured
s919 over every constant the module adds; before the retirement 236 of them
carried at least one of the five axioms).

## Mathlib status (v4.29.0-rc6 — historical)

The Mathlib gaps below motivated the in-house construction; the sector
instances no longer wait on them (prose corrected s797):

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

- `BosonNParticleSpaceAlg h n`    : S^n(h), the n-particle bosonic Hilbert space
- `FermionNParticleSpaceAlg h n`  : Λ^n(h), the n-particle fermionic Hilbert space
- `TensorPowerHilbert h n`    : h^⊗n with NormedAddCommGroup and InnerProductSpace
- `BoseFockSpace h`            : F_+(h) = lp (BosonNParticleSpace h) 2  (s329 Commit 2: completion-typed)
- `FermiFockSpace h`           : F_-(h) = lp (FermionNParticleSpace h) 2  (s329 Commit 3: completion-typed)
- `BoseFockSpace.creation`     : creation operator a^dagger(f)
- `BoseFockSpace.annihilation` : annihilation operator a(f)
- `BoseFockSpace.vacuum`       : the Fock vacuum |0>
- `BoseFockSpace.ccr`          : [a(f), a^dagger(g)] = <f,g>
- `FermiFockSpace.car`         : {c(f), c^dagger(g)} = <f,g>
- `FermiFockSpace.pauli_exclusion` : c^dagger(f)^2 = 0

## Sorry status

(Prose corrected s797 — 2026-08-06 audit: code had outrun the documentation.
This section previously said the sector instances were sorry'd and that the
vacuum/CCR/CAR theorems "remain sorry'd"; none of that has been true since
the s328-329 completion refactor and the s653/s654 discharges.)

The file contains ZERO `sorry` tokens. The Fock space types are REAL (backed
by `lp` over the completed sector spaces). The n-particle sector analytic
instances (NormedAddCommGroup, InnerProductSpace) are PROVED on the algebraic
sectors via in-house `InnerProductSpace.Core`s; `CompleteSpace` lives on the
completion-typed public sectors (`UniformSpace.Completion`). The Fock space
instances are PROVED, derived from `lp`'s instances. Creation and annihilation
definitions are sorry-free (using Classical.dec on Memℓp for totality).
`BoseFockSpace.ccr` is a genuine theorem since s653 (finite-particle domain —
the unrestricted form is refutable, see its docstring), and
`FermiFockSpace.car` is a genuine theorem since s654 (all of `lp²`, no domain
restriction). There is no remaining non-kernel trust: the named private axioms
(`bosonGramPerm_cons_laplace`, the `fermionDualMapExt` extension family) were
retired by proof in session 919, and `#print axioms` on `BoseFockSpace.ccr`,
`FermiFockSpace.car` and `FermiFockSpace.pauli_exclusion` shows only `propext`,
`Classical.choice` and `Quot.sound`.
-/

/- NARRATIVE
Fock space is the Hilbert space of quantum field theory, describing states with
variable particle number. The bosonic Fock space F_+(h) is an infinite direct sum
of symmetrized tensor powers of the one-particle space h, while the fermionic
F_-(h) uses antisymmetric (exterior) powers. Creation operators a^dagger(f) add
a particle in state f, annihilation operators a(f) remove one, and their commutation
relations -- [a(f), a^dagger(g)] = <f,g> for bosons, {c(f), c^dagger(g)} = <f,g>
for fermions -- encode the quantum statistics. The free Yang-Mills field (before
interactions) lives on a bosonic Fock space built from the one-particle space of
transverse gluon modes. Mathlib still lacks inner product structure on symmetric
tensor powers, so the sector inner products are built in-house (Gram permanent and
Gram determinant Cores, completed to Hilbert sectors); the file is sorry-free and
the Fock space type is concrete, backed by Mathlib's lp spaces. (Prose corrected
s797 -- 2026-08-06 audit: code had outrun the documentation.)
-/

/- PLAIN
Picture a tower where floor n has rooms for exactly n identical tenants, sitting on an empty ground floor (the **vacuum**): stacked together they hold any number of occupants at once. A 'creation' move (the arrow up) checks one tenant in and bumps the whole arrangement up a floor; an 'annihilation' move (the arrow down) checks one out and down a floor. Boson tenants may crowd into a single room while fermion tenants can never share (the Pauli rule, c-dagger(f) squared = 0). This file assembles the whole tower as one tidy address and proves the exact bookkeeping for how 'check in then out' differs from 'check out then in.'
confidence: 70
breaks: Tenants in rooms are discrete occupants, but the real floors are symmetric/exterior tensor powers of superposed amplitudes, and the in-then-out bookkeeping is proved exactly only on finite-particle states, not all of Fock space.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="28" y="56" width="24" height="12" stroke="var(--text2)"/>
  <rect x="28" y="42" width="24" height="12" stroke="var(--text2)"/>
  <rect x="28" y="28" width="24" height="12" stroke="var(--text2)"/>
  <circle cx="40" cy="48" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="37" cy="34" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="43" cy="34" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="18" y1="66" x2="18" y2="24" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="14,29 18,24 22,29" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="62" y1="28" x2="62" y2="66" stroke="var(--text2)"/>
  <polyline points="58,61 62,66 66,61" stroke="var(--text2)"/>
  <line x1="32" y1="22" x2="38" y2="22" stroke="var(--amber)"/>
  <line x1="42" y1="22" x2="48" y2="22" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon Vol. II, Ch. X.7
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1016/B978-0-12-585002-5.X5001-8

PAPER: [Reed & Simon Vol. II: Fourier Analysis, Self-Adjointness](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/B978-0-12-585002-5.X5001-8

PAPER: [Reed & Simon Vol. I, §VIII.5](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.4324/9781315124551-45

PAPER: Mathlib.LinearAlgebra.ExteriorAlgebra.Grading

PAPER: Bourbaki, Algebra IX
  url: https://doi.org/10.1007/978-3-031-19293-7
  doi: 10.1007/978-3-031-19293-7
  cited_by: 5

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149
-/

import Mathlib
import Mathlib.Util.AssertNoSorry
import PhysProof.Mathlib.PermanentPosSemidef
import PhysProof.Mathlib.IteratedTensor
import PhysProof.Mathlib.HilbertTensorProduct
import PhysProof.Mathlib.SymMapDescent
import PhysProof.Mathlib.LpSeparable
import PhysProof.Axioms.MathLibDebt
import PhysProof.Util.AssertPureKernel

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
def BosonNParticleSpaceAlg (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : Type u :=
  Sym[ℂ]^n h

-- gemini-suggest (historical; this file now contains no sorry): To resolve the 17 open
-- sorrys in this file, particularly the typeclass
-- conflict between `NormedAddCommGroup` and `Submodule.add`, utilize
-- `InnerProductSpace.Core.toNormedAddCommGroup` as implemented. To move beyond placeholders,
-- define the inner product on `Sym[ℂ]^n h` by lifting the inner product from
-- `TensorPowerHilbert h n` using the symmetrization projector $P_S = \frac{1}{n!} \sum_{\sigma \in S_n} \sigma$.
-- The inner product on pure tensors satisfies $\langle f_1 \otimes_s \dots \otimes_s f_n, g_1 \otimes_s \dots \otimes_s g_n \rangle = \frac{1}{n!} \text{perm}(\langle f_i, g_j \rangle)$.
-- For the direct sum of Hilbert spaces, continue using `Mathlib.Analysis.InnerProductSpace.PiLp`
-- (as `lp` with $p=2$) which provides the necessary `CompleteSpace` and `InnerProductSpace`
-- instances once the sector-wise analytic structures are established.
-- STATUS: ACCEPTED — Correct diagnosis. The key is concrete algebraic construction of BosonNParticleSpaceAlg.

/-! ### Concrete inner product for the 0-particle sector

The 0-particle sector `Sym[ℂ]^0 h` is one-dimensional, isomorphic to ℂ via
`PiTensorProduct.isEmptyEquiv`. For n=0, the inner product is concrete:
`⟨x, y⟩ = conj(φ(x)) · φ(y)` where `φ : Sym[ℂ]^0 h → ℂ`.
For n ≥ 1, the inner product is defined via the Gram permanent formula (sorry-free).
The concrete n=0 case enables the proof of `vacuum_norm`. -/

/-- Map from `⨂[ℂ] (Fin 0), h` to ℂ via `PiTensorProduct.isEmptyEquiv`. -/
private noncomputable def bosonZeroPiTensorToℂ (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] : (⨂[ℂ] (_ : Fin 0), h) →+ ℂ :=
  (PiTensorProduct.isEmptyEquiv (Fin 0) (R := ℂ) (s := fun _ => h)).toAddMonoidHom

/-- The pi tensor product map respects the symmetric power relation for `Fin 0`. -/
private lemma bosonZeroPiTensorToℂ_respects (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] :
    addConGen (SymmetricPower.Rel ℂ (Fin 0) h) ≤ AddCon.ker (bosonZeroPiTensorToℂ h) := by
  apply AddCon.addConGen_le.mpr; intro a b hab
  cases hab with | perm σ g =>
    change bosonZeroPiTensorToℂ h (⨂ₜ[ℂ] i, g i) = bosonZeroPiTensorToℂ h (⨂ₜ[ℂ] i, g (σ i))
    simp [bosonZeroPiTensorToℂ, PiTensorProduct.isEmptyEquiv_apply_tprod]

/-- The additive map `Sym[ℂ]^0 h → ℂ` lifted from `isEmptyEquiv` through the
    symmetric power quotient. Sends `tprod ℂ Fin.elim0 ↦ 1`. -/
private noncomputable def symZeroToℂ (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] : BosonNParticleSpaceAlg h 0 → ℂ :=
  AddCon.lift _ (bosonZeroPiTensorToℂ h) (bosonZeroPiTensorToℂ_respects h)

private lemma symZeroToℂ_smul (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (c : ℂ) (x : Sym[ℂ]^0 h) :
    symZeroToℂ h (c • x) = c * symZeroToℂ h x := by
  induction x using AddCon.induction_on with
  | H a =>
    change symZeroToℂ h ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' (c • a)) =
         c * symZeroToℂ h ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' a)
    unfold symZeroToℂ; simp only [AddCon.lift_mk']
    change (PiTensorProduct.isEmptyEquiv _) (c • a) = c * (PiTensorProduct.isEmptyEquiv _) a
    rw [map_smul, smul_eq_mul]

private lemma symZeroToℂ_injective (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] :
    Function.Injective (symZeroToℂ h) := by
  intro x y hxy
  induction x using AddCon.induction_on with
  | H a =>
    induction y using AddCon.induction_on with
    | H b =>
      unfold symZeroToℂ at hxy
      change (addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' a =
             (addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' b
      congr 1
      change bosonZeroPiTensorToℂ h a = bosonZeroPiTensorToℂ h b at hxy
      exact (PiTensorProduct.isEmptyEquiv (Fin 0) (R := ℂ) (s := fun _ => h)).injective hxy

private lemma symZeroToℂ_tprod (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] :
    symZeroToℂ h (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0) = 1 := by
  unfold symZeroToℂ
  change (addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).lift (bosonZeroPiTensorToℂ h)
    (bosonZeroPiTensorToℂ_respects h)
    ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' (PiTensorProduct.tprod ℂ Fin.elim0)) = 1
  rw [AddCon.lift_mk']
  simp [bosonZeroPiTensorToℂ, PiTensorProduct.isEmptyEquiv_apply_tprod]

/-- The concrete inner product on `Sym[ℂ]^0 h ≅ ℂ`:
    `⟨x, y⟩ = conj(φ(x)) · φ(y)` where `φ = symZeroToℂ`. -/
private noncomputable def bosonZeroInner (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (x y : Sym[ℂ]^0 h) : ℂ :=
  starRingEnd ℂ (symZeroToℂ h x) * symZeroToℂ h y

/-! ### Gram permanent inner product on SymmetricPower

The inner product on the n-particle bosonic sector `Sym[ℂ]^n h` is defined via
the **permanent** of the Gram matrix:

  ⟨⨂ₛ f, ⨂ₛ g⟩ = perm(G)  where G_{ij} = ⟨f_i, g_j⟩_h

This is `∑_{σ ∈ Sₙ} ∏_i ⟨f_i, g_{σ(i)}⟩`. The permanent is symmetric under
permutations of both rows and columns, which ensures the inner product is well-defined
on the SymmetricPower quotient.

The construction proceeds in layers:
1. `bosonGramPerm`: permanent of the Gram matrix on pure tensors
2. `bosonGramPerm_perm_left/right`: permutation invariance
3. `bosonGramMultilinear_right`: for fixed f, multilinear in g
4. `bosonGramOnPiTensor_right`: lifted to PiTensorProduct via universal property
5. `bosonGramSym_right_of_tprod`: lifted to Sym quotient (second argument)
6. `bosonSymInner`: full inner product on `Sym[ℂ]^n h`, via double quotient lift

**Convention:** We do NOT include the 1/n! normalization factor. Our inner product is
the full permanent ∑_{σ} ∏_i ⟨f_i, g_{σ(i)}⟩. This is still positive-definite and gives
a valid Hilbert space structure. Some physics references (Reed & Simon) include 1/n!;
the difference is a multiplicative constant per sector that can be absorbed into the
normalization of creation/annihilation operators. -/

/-- The Gram permanent: `∑_{σ ∈ Sₙ} ∏_i ⟨f_i, g_{σ(i)}⟩` for `f g : Fin n → h`.
    This is `Matrix.permanent` of the Gram matrix `G_{ij} = ⟨f_i, g_j⟩_h`. -/
private noncomputable def bosonGramPerm (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) : ℂ :=
  ∑ σ : Equiv.Perm (Fin n), ∏ i, @inner ℂ h _ (f i) (g (σ i))

/-- The Gram permanent is invariant under permutations of the first argument:
    `bosonGramPerm (f ∘ τ) g = bosonGramPerm f g`.
    Proof: reindex i ↦ τ⁻¹ i in the product, then σ ↦ σ ∘ τ⁻¹ in the sum. -/
private lemma bosonGramPerm_perm_left (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (τ : Equiv.Perm (Fin n)) (f g : Fin n → h) :
    bosonGramPerm h (f ∘ τ) g = bosonGramPerm h f g := by
  simp only [bosonGramPerm, Function.comp_apply]
  -- LHS: ∑ σ, ∏ i, ⟨f(τ i), g(σ i)⟩
  -- Reindex the product: ∏ i, ⟨f(τ i), g(σ i)⟩ = ∏ j, ⟨f j, g(σ(τ⁻¹ j))⟩
  have key : ∀ σ : Equiv.Perm (Fin n),
      (∏ i : Fin n, @inner ℂ h _ (f (τ i)) (g (σ i))) =
      ∏ j : Fin n, @inner ℂ h _ (f j) (g (σ (τ⁻¹ j))) := by
    intro σ; apply Fintype.prod_equiv τ; intro i; simp
  simp_rw [key]
  -- Now: LHS = ∑ σ, ∏ j, ⟨f j, g(σ(τ⁻¹ j))⟩
  -- Note: σ(τ⁻¹ j) = (σ * τ⁻¹) j (by Perm.mul_apply)
  -- So LHS = ∑ σ, (fun σ' => ∏ j, ⟨f j, g(σ' j)⟩) (σ * τ⁻¹)
  --        = ∑ σ, (fun σ' => ∏ j, ⟨f j, g(σ' j)⟩) ((Equiv.mulRight τ⁻¹) σ)
  --        = ∑ σ', (fun σ' => ∏ j, ⟨f j, g(σ' j)⟩) σ'  (by Equiv.sum_comp)
  --        = RHS
  conv_lhs => arg 2; ext σ; arg 2; ext j
              rw [show σ (τ⁻¹ j) = (σ * τ⁻¹) j from (Equiv.Perm.mul_apply σ τ⁻¹ j).symm]
  exact Equiv.sum_comp (Equiv.mulRight τ⁻¹)
    (fun σ' => ∏ j : Fin n, @inner ℂ h _ (f j) (g (σ' j)))

/-- The Gram permanent is invariant under permutations of the second argument:
    `bosonGramPerm f (g ∘ τ) = bosonGramPerm f g`.
    Proof: reindex σ ↦ τ⁻¹ ∘ σ in the sum. -/
private lemma bosonGramPerm_perm_right (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (τ : Equiv.Perm (Fin n)) (f g : Fin n → h) :
    bosonGramPerm h f (g ∘ τ) = bosonGramPerm h f g := by
  simp only [bosonGramPerm, Function.comp_apply]
  -- LHS: ∑ σ, ∏ i, ⟨f i, g(τ(σ i))⟩
  -- Note: τ(σ i) = (τ * σ) i
  conv_lhs => arg 2; ext σ; arg 2; ext i
              rw [show τ (σ i) = (τ * σ) i from (Equiv.Perm.mul_apply τ σ i).symm]
  -- Now: ∑ σ, ∏ i, ⟨f i, g((τ * σ) i)⟩ = ∑ σ, F(τ * σ) where F(σ) = ∏ i, ⟨f i, g(σ i)⟩
  -- (mulLeft τ) σ = τ * σ, so by Equiv.sum_comp: ∑ σ, F((mulLeft τ) σ) = ∑ σ, F σ
  exact Equiv.sum_comp (Equiv.mulLeft τ)
    (fun σ' => ∏ i : Fin n, @inner ℂ h _ (f i) (g (σ' i)))

/-- Absolute-value bound on the Gram permanent: `bosonGramPerm` is bounded by `n!`
    times the product of norms of its two factor sequences.

    Proof: triangle inequality on the `n!` permutation summands, then Cauchy-Schwarz
    (`norm_inner_le_norm`) on each of the `n` inner-product factors inside a summand,
    then reindexing `∏ i, ‖g (σ i)‖ = ∏ i, ‖g i‖` via the permutation.

    This is the first step on the Reed-Simon Gram-permanent ladder toward
    `creationComponent_bounded` / `annihilationComponent_bounded`. The shape parallels
    Mathlib's `Matrix.permanent` (no absolute-value bound proved upstream as of
    Lean v4.30.0-rc1; see `.planning/fockspace-mathlib-scope-317.md`).

    Reference: Reed & Simon, *Methods of Modern Mathematical Physics II: Fourier Analysis,
    Self-Adjointness*, §X.7 (Bosonic Fock Space). -/
private lemma bosonGramPerm_abs_le (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    ‖bosonGramPerm h f g‖ ≤ (n.factorial : ℝ) * (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
  -- Each summand `∏ i, ⟨f i, g (σ i)⟩` is bounded by `(∏ ‖f‖) * (∏ ‖g‖)` via
  -- Cauchy-Schwarz per factor + permutation-invariance of the second product.
  have hSummand : ∀ σ : Equiv.Perm (Fin n),
      ‖∏ i, @inner ℂ h _ (f i) (g (σ i))‖ ≤ (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
    intro σ
    calc ‖∏ i, @inner ℂ h _ (f i) (g (σ i))‖
        = ∏ i, ‖@inner ℂ h _ (f i) (g (σ i))‖ := norm_prod _ _
      _ ≤ ∏ i, ‖f i‖ * ‖g (σ i)‖ :=
          Finset.prod_le_prod₀ (fun _ _ => norm_nonneg _)
            (fun _ _ => norm_inner_le_norm _ _)
      _ = (∏ i, ‖f i‖) * (∏ i, ‖g (σ i)‖) := Finset.prod_mul_distrib
      _ = (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
          congr 1
          exact Fintype.prod_equiv σ (fun i => ‖g (σ i)‖) (fun i => ‖g i‖)
            (fun _ => rfl)
  -- Triangle inequality on the sum + constant-bound + n! count.
  calc ‖bosonGramPerm h f g‖
      = ‖∑ σ : Equiv.Perm (Fin n), ∏ i, @inner ℂ h _ (f i) (g (σ i))‖ := rfl
    _ ≤ ∑ σ : Equiv.Perm (Fin n), ‖∏ i, @inner ℂ h _ (f i) (g (σ i))‖ :=
        norm_sum_le _ _
    _ ≤ ∑ _σ : Equiv.Perm (Fin n), (∏ i, ‖f i‖) * (∏ i, ‖g i‖) :=
        Finset.sum_le_sum (fun σ _ => hSummand σ)
    _ = (n.factorial : ℝ) * (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_perm, Fintype.card_fin,
            nsmul_eq_mul]
        ring

/-- For fixed `f : Fin n → h`, the map `g ↦ bosonGramPerm f g` is multilinear.
    This is the key step that allows lifting through PiTensorProduct.lift. -/
private noncomputable def bosonGramMultilinear_right (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    MultilinearMap ℂ (fun _ : Fin n => h) ℂ where
  toFun g := bosonGramPerm h f g
  map_update_add' g k x y := by
    simp only [bosonGramPerm]
    -- For each σ, split the product at position σ⁻¹ k where g(k) appears
    -- ∏ i, ⟨f i, g'(σ i)⟩ where g' = update g k (x+y)
    -- The factor at i with σ i = k (i.e. i = σ⁻¹ k) uses ⟨f i, x+y⟩ = ⟨f i, x⟩ + ⟨f i, y⟩
    -- Other factors don't involve position k.
    simp_rw [Finset.sum_add_distrib.symm]
    congr 1; ext σ
    -- For position i: if σ i = k, update changes the argument; otherwise it doesn't
    have key : ∀ v, (∏ i, @inner ℂ h _ (f i) (Function.update g k v (σ i))) =
        @inner ℂ h _ (f (σ⁻¹ k)) v *
        ∏ i ∈ Finset.univ.erase (σ⁻¹ k),
          @inner ℂ h _ (f i) (g (σ i)) := by
      intro v
      rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ (σ⁻¹ k))]
      congr 1
      · simp [Function.update_apply, Equiv.Perm.inv_def, Equiv.apply_symm_apply]
      · apply Finset.prod_congr rfl; intro i hi
        simp only [Finset.mem_erase] at hi
        have : σ i ≠ k := by
          intro heq; exact hi.1 (σ.injective (by
            rw [heq]; simp [Equiv.Perm.inv_def]))
        simp [Function.update_apply, this]
    rw [key (x + y), key x, key y]
    rw [inner_add_right, add_mul]
  map_update_smul' g k c x := by
    simp only [bosonGramPerm]
    simp_rw [Finset.smul_sum]
    congr 1; ext σ
    have key : ∀ v, (∏ i, @inner ℂ h _ (f i) (Function.update g k v (σ i))) =
        @inner ℂ h _ (f (σ⁻¹ k)) v *
        ∏ i ∈ Finset.univ.erase (σ⁻¹ k),
          @inner ℂ h _ (f i) (g (σ i)) := by
      intro v
      rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ (σ⁻¹ k))]
      congr 1
      · simp [Function.update_apply, Equiv.Perm.inv_def, Equiv.apply_symm_apply]
      · apply Finset.prod_congr rfl; intro i hi
        simp only [Finset.mem_erase] at hi
        have : σ i ≠ k := by
          intro heq; exact hi.1 (σ.injective (by
            rw [heq]; simp [Equiv.Perm.inv_def]))
        simp [Function.update_apply, this]
    rw [key (c • x), key x]
    rw [inner_smul_right, smul_eq_mul, mul_assoc]

/-- Lift `bosonGramPerm f •` from multilinear to linear on PiTensorProduct (second arg). -/
private noncomputable def bosonGramOnPiTensor_right (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    (⨂[ℂ] (_ : Fin n), h) →ₗ[ℂ] ℂ :=
  PiTensorProduct.lift (bosonGramMultilinear_right h f)

/-- The lifted Gram permanent respects the symmetric power relation in the second argument. -/
private lemma bosonGramOnPiTensor_right_respects_sym (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    addConGen (SymmetricPower.Rel ℂ (Fin n) h) ≤
    AddCon.ker (bosonGramOnPiTensor_right h f).toAddMonoidHom := by
  apply AddCon.addConGen_le.mpr
  intro a b hab
  cases hab with
  | perm σ g =>
    show (bosonGramOnPiTensor_right h f) (⨂ₜ[ℂ] i, g i) =
         (bosonGramOnPiTensor_right h f) (⨂ₜ[ℂ] i, g (σ i))
    simp only [bosonGramOnPiTensor_right, PiTensorProduct.lift.tprod,
               bosonGramMultilinear_right, MultilinearMap.coe_mk]
    exact (bosonGramPerm_perm_right h σ f g).symm

/-- For fixed `f : Fin n → h` (a pure tensor representative), the inner product
    `⟨⨂ₛ f, •⟩` on the symmetric power quotient, lifted from PiTensorProduct. -/
private noncomputable def bosonGramSym_right_of_tprod (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    Sym[ℂ]^n h →+ ℂ :=
  AddCon.lift _ (bosonGramOnPiTensor_right h f).toAddMonoidHom
    (bosonGramOnPiTensor_right_respects_sym h f)

/-- Evaluating the lifted inner product on a generator gives the Gram permanent. -/
private lemma bosonGramSym_right_of_tprod_apply (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    bosonGramSym_right_of_tprod h f (SymmetricPower.tprod ℂ g) = bosonGramPerm h f g := by
  -- tprod ℂ g = mk ℂ (PiTensorProduct.tprod ℂ g) = (addConGen Rel).mk' (tprod ℂ g)
  -- bosonGramSym_right_of_tprod f = AddCon.lift _ (bosonGramOnPiTensor_right h f).toAddMonoidHom _
  -- AddCon.lift applied to mk' gives the underlying map applied to the representative
  change (AddCon.lift _ (bosonGramOnPiTensor_right h f).toAddMonoidHom
    (bosonGramOnPiTensor_right_respects_sym h f))
    ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (PiTensorProduct.tprod ℂ g)) =
    bosonGramPerm h f g
  rw [AddCon.lift_mk']
  simp only [LinearMap.toAddMonoidHom_coe, bosonGramOnPiTensor_right,
             PiTensorProduct.lift.tprod, bosonGramMultilinear_right, MultilinearMap.coe_mk]

/-- The Gram permanent is conjugation-symmetric:
    `conj(gramPerm f g) = gramPerm g f`. This follows from conjugate symmetry of the
    inner product: `conj(⟨f_i, g_{σ(i)}⟩) = ⟨g_{σ(i)}, f_i⟩` and reindexing σ ↦ σ⁻¹.

    This is the key identity that enables the first-argument lift of the inner product
    through the symmetric power quotient: since `conj(gramPerm f g) = gramPerm g f` is
    MULTILINEAR in `f` (unlike `gramPerm f g` which is CONJUGATE-multilinear in `f`),
    the conjugated version can be lifted through `PiTensorProduct.lift`. -/
private lemma bosonGramPerm_conj (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    starRingEnd ℂ (bosonGramPerm h f g) = bosonGramPerm h g f := by
  simp only [bosonGramPerm, map_sum, map_prod]
  simp_rw [inner_conj_symm]
  -- LHS: ∑ σ, ∏ i, ⟨g (σ i), f i⟩
  -- Reindex product: ∏ i, ⟨g (σ i), f i⟩ = ∏ j, ⟨g j, f (σ⁻¹ j)⟩
  conv_lhs => arg 2; ext σ; rw [Fintype.prod_equiv σ (fun i => @inner ℂ h _ (g (σ i)) (f i))
    (fun j => @inner ℂ h _ (g j) (f (σ⁻¹ j))) (fun i => by simp)]
  -- LHS: ∑ σ, ∏ j, ⟨g j, f (σ⁻¹ j)⟩. RHS: ∑ σ, ∏ j, ⟨g j, f (σ j)⟩
  -- Reindex sum: σ ↦ σ⁻¹ via inv_bijective (inversion is an involution on Perm)
  exact Fintype.sum_bijective Inv.inv inv_bijective _ _ (fun σ => by simp)

/-- Auxiliary: product factorization at position `i` for the first argument of gramPerm.
    For any `v : h`, `∏_j ⟨(update f i v)_j, g_{σ j}⟩ = ⟨v, g_{σ i}⟩ * ∏_{j ≠ i} ⟨f_j, g_{σ j}⟩`.
    Unlike the second-argument factorization (which factors at `σ⁻¹ k`), the first-argument
    factorization is cleanly at position `i` because the update IS at position `i` in `f`. -/
private lemma gramPerm_first_arg_factor (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) (g : Fin n → h) (i : Fin n) (v : h)
    (σ : Equiv.Perm (Fin n)) :
    (∏ j, @inner ℂ h _ (Function.update f i v j) (g (σ j))) =
    @inner ℂ h _ v (g (σ i)) *
    ∏ j ∈ Finset.univ.erase i, @inner ℂ h _ (f j) (g (σ j)) := by
  rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
  congr 1
  · simp [Function.update_apply]
  · apply Finset.prod_congr rfl; intro j hj
    have hji : j ≠ i := (Finset.mem_erase.mp hj).1
    simp [Function.update_apply, hji]

/-- The Gram permanent `gramPerm(f, g)` is additive in the i-th slot of `f`:
    `gramPerm(update f i (m₁+m₂), g) = gramPerm(update f i m₁, g) + gramPerm(update f i m₂, g)`.
    This is the first-argument analogue of `bosonGramMultilinear_right.map_update_add'`. -/
private lemma bosonGramPerm_first_arg_add (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) (i : Fin n) (m₁ m₂ : h) :
    bosonGramPerm h (Function.update f i (m₁ + m₂)) g =
    bosonGramPerm h (Function.update f i m₁) g +
    bosonGramPerm h (Function.update f i m₂) g := by
  simp only [bosonGramPerm, ← Finset.sum_add_distrib]
  congr 1; ext σ
  rw [gramPerm_first_arg_factor h f g i (m₁ + m₂) σ,
      gramPerm_first_arg_factor h f g i m₁ σ,
      gramPerm_first_arg_factor h f g i m₂ σ,
      inner_add_left, add_mul]

/-- The Gram permanent `gramPerm(f, g)` satisfies `inner_smul_left` in the i-th slot of `f`:
    `gramPerm(update f i (r•v), g) = star(r) * gramPerm(update f i v, g)`. -/
private lemma bosonGramPerm_first_arg_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) (i : Fin n) (r : ℂ) (v : h) :
    bosonGramPerm h (Function.update f i (r • v)) g =
    starRingEnd ℂ r * bosonGramPerm h (Function.update f i v) g := by
  simp only [bosonGramPerm, Finset.mul_sum]
  congr 1; ext σ
  rw [gramPerm_first_arg_factor h f g i (r • v) σ,
      gramPerm_first_arg_factor h f g i v σ,
      inner_smul_left, mul_assoc]

/-- The multilinear map `bosonGramMultilinear_right h (update f i (m₁+m₂))` equals the sum
    of the multilinear maps for `m₁` and `m₂` separately. This lifts `bosonGramPerm_first_arg_add`
    from pointwise equality to MultilinearMap equality. -/
private lemma bosonGramMultilinear_right_first_arg_add (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) (i : Fin n) (m₁ m₂ : h) :
    bosonGramMultilinear_right h (Function.update f i (m₁ + m₂)) =
    bosonGramMultilinear_right h (Function.update f i m₁) +
    bosonGramMultilinear_right h (Function.update f i m₂) := by
  ext g
  simp only [bosonGramMultilinear_right, MultilinearMap.coe_mk, MultilinearMap.add_apply]
  exact bosonGramPerm_first_arg_add h f g i m₁ m₂

/-- The multilinear map `bosonGramMultilinear_right h (update f i (r•v))` equals
    `star(r) • bosonGramMultilinear_right h (update f i v)`. -/
private lemma bosonGramMultilinear_right_first_arg_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) (i : Fin n) (r : ℂ) (v : h) :
    bosonGramMultilinear_right h (Function.update f i (r • v)) =
    starRingEnd ℂ r • bosonGramMultilinear_right h (Function.update f i v) := by
  ext g
  simp only [bosonGramMultilinear_right, MultilinearMap.coe_mk, MultilinearMap.smul_apply,
             smul_eq_mul]
  exact bosonGramPerm_first_arg_smul h f g i r v

/-- The multilinear map `bosonGramMultilinear_right h (update f i 0)` is zero.
    Consequence: `gramPerm(update f i 0, g) = 0` because `⟨0, g_{σ i}⟩ = 0`. -/
private lemma bosonGramMultilinear_right_first_arg_zero (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) (i : Fin n) :
    bosonGramMultilinear_right h (Function.update f i 0) = 0 := by
  ext g
  simp only [bosonGramMultilinear_right, MultilinearMap.coe_mk, MultilinearMap.zero_apply,
             bosonGramPerm]
  apply Finset.sum_eq_zero; intro σ _
  apply Finset.prod_eq_zero (Finset.mem_univ i)
  simp [Function.update_apply, inner_zero_left]

/-- **First-row Laplace expansion of the unsigned permutation sum** (session 919):
    `∑ σ, ∏ i, A i (σ i) = ∑ j, A 0 j * ∑ τ, ∏ i, A i.succ (j.succAbove (τ i))`,
    over any commutative semiring. This is the permanent analogue of Mathlib's
    `Matrix.det_succ_column_zero`, without the sign; the pinned Mathlib has
    `Matrix.permanent` but no Laplace expansion for it.

    Proof: split `Perm (Fin (n+1))` as `Fin (n+1) × Perm (Fin n)` by
    `Equiv.Perm.decomposeFin` (`Finset.univ_perm_fin_succ`), peel row `0` off the
    product (`Fin.prod_univ_succ`), then case on the column `j`: for `j = 0` the
    swap is trivial, and for `j = j'.succ`, `Fin.succAbove_cycleRange` rewrites the
    column and `Equiv.mulLeft (Fin.cycleRange j')` reindexes the inner sum. -/
theorem permSum_cons_laplace {R : Type*} [CommSemiring R] {n : ℕ}
    (A : Fin (n + 1) → Fin (n + 1) → R) :
    ∑ σ : Equiv.Perm (Fin (n + 1)), ∏ i, A i (σ i) =
      ∑ j : Fin (n + 1), A 0 j *
        ∑ τ : Equiv.Perm (Fin n), ∏ i : Fin n, A i.succ (j.succAbove (τ i)) := by
  rw [Finset.univ_perm_fin_succ, Finset.sum_map, ← Finset.univ_product_univ,
    Finset.sum_product]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [Equiv.toEmbedding_apply, Fin.prod_univ_succ,
    Equiv.Perm.decomposeFin_symm_apply_zero, Equiv.Perm.decomposeFin_symm_apply_succ,
    Finset.mul_sum]
  rcases Fin.eq_zero_or_eq_succ j with rfl | ⟨j', rfl⟩
  · simp
  · simp only [← Fin.succAbove_cycleRange]
    exact Equiv.sum_comp (Equiv.mulLeft (Fin.cycleRange j'))
      (fun τ : Equiv.Perm (Fin n) =>
        A 0 j'.succ * ∏ i : Fin n, A i.succ (j'.succ.succAbove (τ i)))

/-- **Permanent Laplace expansion along the first row for the bosonic Gram
    permanent** (a theorem since session 919; from session 235 until then it was
    a private Mathlib-debt axiom with this exact name and statement).

    `perm(G)[f₀,...,fₙ][k] = ∑_j ⟨f₀, k_j⟩ * perm(G without row 0, col j)`

    Where we have prepended `f` to `g : Fin n → h` via `Fin.cons`, this reads:
    `bosonGramPerm h (Fin.cons f g) k
      = ∑_j ⟨f, k j⟩ * bosonGramPerm h g (fun i => k (j.succAbove i))`

    **Mathematical content.** This is the standard Laplace-expansion identity
    for the matrix permanent (the unsigned analog of det), partitioning
    permutations of `Fin (n+1)` by their value at 0:
    `∑_{σ : Perm (Fin (n+1))} ∏_i ⟨(Fin.cons f g) i, k (σ i)⟩
      = ∑_{j : Fin (n+1)} ∑_{τ : Perm (Fin n)} ⟨f, k j⟩
          * ∏_i ⟨g i, k (j.succAbove (τ i))⟩`.
    It is proved in any textbook on matrix theory
    (Marcus-Minc, Permanents, §II.2; Bapat-Raghavan, Nonnegative Matrices and
    Applications, Ch. 7).

    **What it supplies.** The Laplace expansion is NOT trivially equivalent
    to the adjointness theorem we use it for. The adjointness additionally uses
    (a) conjugate-linearity of the inner product, (b) linearity of creation and
    annihilation, (c) the reduction of the Sym-level inner product to the
    pure-tensor permanent. This lemma supplies ONLY the combinatorial permanent
    identity; the Sym-quotient, sesquilinearity, and operator-level structure all
    come from proved lemmas.

    **Proof (s919).** Unfold `bosonGramPerm` and apply the generic
    `permSum_cons_laplace` to the Gram matrix `A i j = ⟨(Fin.cons f g) i, k j⟩`;
    `Fin.cons_zero` / `Fin.cons_succ` then read row `0` as `f` and row `i.succ` as
    `g i`. The generic lemma is the permanent Laplace expansion whose absence from
    Mathlib was the reason for the axiom; built in-house, it makes this a
    three-line consequence.

    Reference: Marcus & Minc, *A Survey of Matrix Theory and Matrix Inequalities*,
    §II.2 (Permanents); Bapat & Raghavan, *Nonnegative Matrices and Applications*,
    Ch. 7 (Permanents). -/
private theorem bosonGramPerm_cons_laplace (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h) :
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k (j.succAbove i)) := by
  unfold bosonGramPerm
  rw [permSum_cons_laplace
    (fun i j => @inner ℂ h _ ((Fin.cons f g : Fin (n + 1) → h) i) (k j))]
  simp only [Fin.cons_zero, Fin.cons_succ]

/-- For fixed `y : Sym[ℂ]^n h`, lift the first-argument evaluation of the Gram permanent
    from tuples `f : Fin n → h` to `PiTensorProduct` elements, using
    `PiTensorProduct.liftAddHom` with conjugate-scalar rule `(r, f) ↦ star(r) * gramSym(f, y)`.

    This gives `conjGramOnPiTensor_left h y (tprod f) = gramPerm(f, y_rep)` and
    `conjGramOnPiTensor_left h y (r • tprod f) = star(r) * gramPerm(f, y_rep)`,
    i.e., the map is conjugate-linear (additive + star-scalar) in the PiTensorProduct argument. -/
private noncomputable def conjGramOnPiTensor_left (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y : Sym[ℂ]^n h) :
    (⨂[ℂ] (_ : Fin n), h) →+ ℂ :=
  PiTensorProduct.liftAddHom
    (fun p => starRingEnd ℂ p.1 * bosonGramSym_right_of_tprod h p.2 y)
    -- C0: if f_i = 0, gramPerm has a zero inner product factor
    (fun r f i hi => by
      simp only
      have hupd : f = Function.update f i 0 := by
        rw [Function.update_eq_self_iff.mpr hi.symm]
      rw [hupd]
      suffices hzero : bosonGramSym_right_of_tprod h (Function.update f i 0) y = 0 by
        rw [hzero, mul_zero]
      refine AddCon.induction_on y (fun a => ?_)
      change (bosonGramOnPiTensor_right h (Function.update f i 0)) a = 0
      rw [bosonGramOnPiTensor_right, bosonGramMultilinear_right_first_arg_zero,
          map_zero, LinearMap.zero_apply])
    -- C0': star(0) * ... = 0
    (fun f => by simp [map_zero])
    -- C_add: update slot additivity via bosonGramPerm_first_arg_add
    -- Goal: φ(r, update f i m₁) + φ(r, update f i m₂) = φ(r, update f i (m₁+m₂))
    -- i.e. star(r)*gramSym(upd m₁, y) + star(r)*gramSym(upd m₂, y) = star(r)*gramSym(upd(m₁+m₂), y)
    (fun r f i m₁ m₂ => by
      simp only
      rw [← mul_add]
      congr 1
      symm
      refine AddCon.induction_on y (fun a => ?_)
      -- Goal: gramSym(update(m₁+m₂), mk' a) = gramSym(update m₁, mk' a) + gramSym(update m₂, mk' a)
      -- Reduce gramSym to gramOnPiTensor via AddCon.lift_mk'
      change (bosonGramOnPiTensor_right h (Function.update f i (m₁ + m₂))) a =
          (bosonGramOnPiTensor_right h (Function.update f i m₁)) a +
          (bosonGramOnPiTensor_right h (Function.update f i m₂)) a
      -- Prove pointwise via PiTensorProduct.induction_on
      refine a.induction_on (fun c g => ?_) (fun x₁ x₂ ih₁ ih₂ => ?_)
      · -- Case: a = c • tprod g
        simp only [bosonGramOnPiTensor_right, PiTensorProduct.lift.tprod,
                    bosonGramMultilinear_right, MultilinearMap.coe_mk,
                    map_smul, LinearMap.smul_apply, smul_eq_mul, ← mul_add]
        congr 1
        -- gramPerm(update(m₁+m₂), g) = gramPerm(update m₁, g) + gramPerm(update m₂, g)
        simp only [bosonGramPerm, ← Finset.sum_add_distrib]
        congr 1; ext σ
        conv_lhs => rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
        conv_rhs =>
          rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
          arg 2; rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
        simp only [Function.update_self]
        have hprod : ∀ v, ∏ j ∈ Finset.univ.erase i,
            @inner ℂ h _ (Function.update f i v j) (g (σ j)) =
            ∏ j ∈ Finset.univ.erase i, @inner ℂ h _ (f j) (g (σ j)) := by
          intro v; apply Finset.prod_congr rfl; intro j hj
          rw [Function.update_of_ne (Finset.ne_of_mem_erase hj)]
        rw [hprod, hprod, hprod, inner_add_left, add_mul]
      · -- Case: a = x₁ + x₂
        simp only [map_add, LinearMap.add_apply] at ih₁ ih₂ ⊢
        rw [ih₁, ih₂]; ring)
    -- C_add_scalar: star(r)*gramSym + star(r')*gramSym = star(r+r')*gramSym
    (fun r r' f => by simp [map_add, add_mul])
    -- C_smul: φ(r, update f i (r'•f_i)) = φ(r'*r, f)
    -- i.e. star(r)*gramSym(update f i (r'•f_i), y) = star(r'*r)*gramSym(f, y)
    (fun r f i r' => by
      simp only
      suffices hsmul : bosonGramSym_right_of_tprod h (Function.update f i (r' • f i)) y =
          starRingEnd ℂ r' * bosonGramSym_right_of_tprod h f y by
        rw [hsmul, map_mul]; ring
      refine AddCon.induction_on y (fun a => ?_)
      change (bosonGramOnPiTensor_right h (Function.update f i (r' • f i))) a =
          starRingEnd ℂ r' * (bosonGramOnPiTensor_right h f) a
      refine a.induction_on (fun c g => ?_) (fun x₁ x₂ ih₁ ih₂ => ?_)
      · simp only [bosonGramOnPiTensor_right, PiTensorProduct.lift.tprod,
                    bosonGramMultilinear_right, MultilinearMap.coe_mk,
                    map_smul, LinearMap.smul_apply, smul_eq_mul]
        rw [← mul_assoc, mul_comm (starRingEnd ℂ r') c, mul_assoc]
        congr 1
        simp only [bosonGramPerm, Finset.mul_sum]
        congr 1; ext σ
        conv_lhs => rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
        conv_rhs => rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
        simp only [Function.update_self]
        -- LHS: inner(r'•f_i, g(σ i)) * ∏_{j≠i} inner(f j, g(σ j))
        -- RHS: star(r') * (inner(f_i, g(σ i)) * ∏_{j≠i} inner(f j, g(σ j)))
        -- But remaining products still have Function.update. Clean them up:
        have hprod : ∀ v, ∏ j ∈ Finset.univ.erase i,
            @inner ℂ h _ (Function.update f i v j) (g (σ j)) =
            ∏ j ∈ Finset.univ.erase i, @inner ℂ h _ (f j) (g (σ j)) := by
          intro v; apply Finset.prod_congr rfl; intro j hj
          rw [Function.update_of_ne (Finset.ne_of_mem_erase hj)]
        simp only [hprod]
        rw [inner_smul_left, mul_assoc]
      · simp only [map_add, LinearMap.smul_apply, smul_eq_mul, LinearMap.add_apply] at ih₁ ih₂ ⊢
        rw [mul_add]; congr 1 <;> assumption)

/-- Evaluation of `conjGramOnPiTensor_left` on a pure tensor `tprod f`:
    `conjGramOnPiTensor_left h y (tprod f) = bosonGramSym_right_of_tprod h f y`.
    This is because `liftAddHom φ (tprodCoeff 1 f) = φ(1, f) = star(1) * gramSym(f, y)
    = 1 * gramSym(f, y) = gramSym(f, y)`. -/
private lemma conjGramOnPiTensor_left_tprod (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y : Sym[ℂ]^n h) (f : Fin n → h) :
    conjGramOnPiTensor_left h y (PiTensorProduct.tprod ℂ f) =
    bosonGramSym_right_of_tprod h f y := by
  -- liftAddHom φ (tprodCoeff 1 f) = φ(1, f) = star(1) * gramSym(f, y) = gramSym(f, y)
  -- This chain is definitional: tprodCoeff = mk' ∘ of, liftAddHom = lift ∘ FreeAddMonoid.lift,
  -- and both lift_mk' and lift_eval_of are rfl.
  change starRingEnd ℂ 1 * bosonGramSym_right_of_tprod h f y =
    bosonGramSym_right_of_tprod h f y
  simp [map_one]

/-- `conjGramOnPiTensor_left h y` respects the symmetric power relation in the first argument:
    if `Rel a b` (i.e. `a = tprod g`, `b = tprod (g ∘ σ)`), then
    `conjGramOnPiTensor_left h y a = conjGramOnPiTensor_left h y b`.
    This follows from `bosonGramPerm_perm_left`. -/
private lemma conjGramOnPiTensor_left_respects_sym (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y : Sym[ℂ]^n h) :
    addConGen (SymmetricPower.Rel ℂ (Fin n) h) ≤
    AddCon.ker (conjGramOnPiTensor_left h y) := by
  apply AddCon.addConGen_le.mpr
  intro a b hab
  cases hab with
  | perm σ g =>
    show conjGramOnPiTensor_left h y (⨂ₜ[ℂ] j, g j) =
         conjGramOnPiTensor_left h y (⨂ₜ[ℂ] j, g (σ j))
    rw [conjGramOnPiTensor_left_tprod, conjGramOnPiTensor_left_tprod]
    -- Goal: bosonGramSym_right_of_tprod h g y = bosonGramSym_right_of_tprod h (g ∘ σ) y
    -- (where g ∘ σ = fun j => g (σ j))
    refine AddCon.induction_on y (fun a => ?_)
    simp only [bosonGramSym_right_of_tprod, AddCon.lift_mk', LinearMap.toAddMonoidHom_coe,
               Function.comp_def]
    -- Goal: bosonGramOnPiTensor_right h g a = bosonGramOnPiTensor_right h (fun j => g (σ j)) a
    have hmulti : bosonGramMultilinear_right h (fun j => g (σ j)) =
        bosonGramMultilinear_right h g := by
      ext p
      simp only [bosonGramMultilinear_right, MultilinearMap.coe_mk]
      exact bosonGramPerm_perm_left h σ g p
    simp only [bosonGramOnPiTensor_right, hmulti]

/-- Lift `conjGramOnPiTensor_left h y` to the Sym quotient: for fixed `y`, this gives
    an `AddMonoidHom` from `Sym[ℂ]^n h` to `ℂ` that maps `tprod f ↦ gramPerm(f, y_rep)`. -/
private noncomputable def conjGramOnSym_left (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y : Sym[ℂ]^n h) :
    Sym[ℂ]^n h →+ ℂ :=
  AddCon.lift _ (conjGramOnPiTensor_left h y)
    (conjGramOnPiTensor_left_respects_sym h y)

/-- Evaluating `bosonGramSym_right_of_tprod` on the quotient image of a scaled pure tensor:
    `gramSym(f, mk'(c • tprod g)) = c * bosonGramPerm h f g`.
    This extends `bosonGramSym_right_of_tprod_apply` by pulling out the scalar via
    the linearity of the underlying PiTensorProduct lift. -/
private lemma bosonGramSym_right_of_tprod_mk_smul_tprod (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) (c : ℂ) :
    bosonGramSym_right_of_tprod h f
      ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (c • PiTensorProduct.tprod ℂ g)) =
    c * bosonGramPerm h f g := by
  change (AddCon.lift _ (bosonGramOnPiTensor_right h f).toAddMonoidHom
    (bosonGramOnPiTensor_right_respects_sym h f))
    ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (c • PiTensorProduct.tprod ℂ g)) =
    c * bosonGramPerm h f g
  rw [AddCon.lift_mk']
  simp only [LinearMap.toAddMonoidHom_coe, map_smul, LinearMap.smul_apply, smul_eq_mul,
             bosonGramOnPiTensor_right, PiTensorProduct.lift.tprod,
             bosonGramMultilinear_right, MultilinearMap.coe_mk]

/-- `conjGramOnPiTensor_left` is conjugate-linear in its PiTensorProduct argument:
    `φ(r • a) = star(r) * φ(a)` for `a : ⨂[ℂ] _, h`. -/
private lemma conjGramOnPiTensor_left_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y : Sym[ℂ]^n h) (r : ℂ)
    (a : ⨂[ℂ] (_ : Fin n), h) :
    conjGramOnPiTensor_left h y (r • a) =
    starRingEnd ℂ r * conjGramOnPiTensor_left h y a := by
  refine a.induction_on' (fun {c f} => ?_) (fun {x₁ x₂} ih₁ ih₂ => ?_)
  · -- Case: a = tprodCoeff c f
    -- r • tprodCoeff c f = tprodCoeff (r • c) f = tprodCoeff (r * c) f
    -- LHS: conjGramOnPiTensor_left h y (tprodCoeff (r * c) f) = star(r*c) * gramSym(f,y)
    -- RHS: star(r) * (star(c) * gramSym(f,y))
    -- These are equal by map_mul and mul_assoc.
    -- The key: liftAddHom φ (tprodCoeff c f) = φ(c, f) definitionally,
    -- and smul_tprodCoeff' says r • tprodCoeff c f = tprodCoeff (r • c) f = tprodCoeff (r*c) f.
    change starRingEnd ℂ (r * c) * bosonGramSym_right_of_tprod h f y =
      starRingEnd ℂ r * (starRingEnd ℂ c * bosonGramSym_right_of_tprod h f y)
    rw [map_mul, mul_assoc]
  · -- Case: a = x₁ + x₂
    simp only [smul_add, map_add, ih₁, ih₂, mul_add]

/-- `conjGramOnSym_left` is conjugate-linear in the Sym argument:
    `φ(r • x) = star(r) * φ(x)` for `x : Sym[ℂ]^n h`. -/
private lemma conjGramOnSym_left_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y : Sym[ℂ]^n h) (r : ℂ)
    (x : Sym[ℂ]^n h) :
    conjGramOnSym_left h y (r • x) =
    starRingEnd ℂ r * conjGramOnSym_left h y x := by
  induction x using AddCon.induction_on with
  | H a =>
    -- x = ↑a (= mk' a). SymmetricPower.mk.map_smul' is rfl, so
    -- r • ↑a = ↑(r • a) definitionally. Then lift_mk' reduces both sides.
    change conjGramOnPiTensor_left h y (r • a) =
      starRingEnd ℂ r * conjGramOnPiTensor_left h y a
    exact conjGramOnPiTensor_left_smul h y r a

/-- The map `y ↦ conjGramOnPiTensor_left h y a` is additive in `y`.
    For generators `a = tprodCoeff c f`, this follows from `bosonGramSym_right_of_tprod h f`
    being an AddMonoidHom. The sum case follows by `map_add`. -/
private lemma conjGramOnPiTensor_left_add_right (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (y₁ y₂ : Sym[ℂ]^n h) (a : ⨂[ℂ] (_ : Fin n), h) :
    conjGramOnPiTensor_left h (y₁ + y₂) a =
    conjGramOnPiTensor_left h y₁ a + conjGramOnPiTensor_left h y₂ a := by
  refine a.induction_on' (fun {c f} => ?_) (fun {x₁ x₂} ih₁ ih₂ => ?_)
  · -- a = tprodCoeff c f: φ_{y₁+y₂}(tprodCoeff c f) = star(c) * gramSym(f, y₁+y₂)
    change starRingEnd ℂ c * bosonGramSym_right_of_tprod h f (y₁ + y₂) =
      starRingEnd ℂ c * bosonGramSym_right_of_tprod h f y₁ +
      starRingEnd ℂ c * bosonGramSym_right_of_tprod h f y₂
    rw [map_add (bosonGramSym_right_of_tprod h f), mul_add]
  · -- a = x₁ + x₂
    rw [map_add, map_add, map_add, ih₁, ih₂, add_add_add_comm]

set_option backward.isDefEq.respectTransparency false in
/-- Conjugate symmetry of the bosonic inner product:
    `star(conjGramOnSym_left h x y) = conjGramOnSym_left h y x`.
    Proof by double quotient induction, then double PiTensorProduct induction.
    On generators: reduces to `bosonGramPerm_conj`. -/
private lemma conjGramOnSym_left_conj_symm (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x y : Sym[ℂ]^n h) :
    starRingEnd ℂ (conjGramOnSym_left h x y) = conjGramOnSym_left h y x := by
  -- Double quotient induction: x = mk' a, y = mk' b
  induction x using AddCon.induction_on with
  | H a =>
    induction y using AddCon.induction_on with
    | H b =>
      -- Goal: star(conjGramOnPiTensor_left h (mk' a) b) = conjGramOnPiTensor_left h (mk' b) a
      change starRingEnd ℂ (conjGramOnPiTensor_left h ((addConGen _).mk' a) b) =
        conjGramOnPiTensor_left h ((addConGen _).mk' b) a
      -- Induction on b, then a
      refine b.induction_on' (fun {d g} => ?_) (fun {b₁ b₂} ihb₁ ihb₂ => ?_)
      · -- Case b = tprodCoeff d g. Induct on a.
        refine a.induction_on' (fun {c f} => ?_) (fun {a₁ a₂} iha₁ iha₂ => ?_)
        · -- Generator-generator: a = tprodCoeff c f, b = tprodCoeff d g
          -- Reduce tprodCoeff to smul of tprod
          rw [PiTensorProduct.tprodCoeff_eq_smul_tprod,
              PiTensorProduct.tprodCoeff_eq_smul_tprod]
          -- Use conjugate-scalar lemma: φ(d • tprod g) = star(d) * φ(tprod g)
          rw [conjGramOnPiTensor_left_smul, conjGramOnPiTensor_left_tprod]
          rw [conjGramOnPiTensor_left_smul, conjGramOnPiTensor_left_tprod]
          -- Goal: star(star(d) * gramSym(g, mk'(c•tprod f)))
          --      = star(c) * gramSym(f, mk'(d•tprod g))
          -- Evaluate gramSym on mk'(c•tprod f) and mk'(d•tprod g)
          rw [bosonGramSym_right_of_tprod_mk_smul_tprod h g f c]
          rw [bosonGramSym_right_of_tprod_mk_smul_tprod h f g d]
          rw [map_mul, map_mul, RCLike.conj_conj, bosonGramPerm_conj h g f]
          ring
        · -- a = a₁ + a₂ (b still tprodCoeff d g)
          -- LHS: star(φ_{mk'(a₁+a₂)}(b)). y-argument mk'(a₁+a₂) = mk'a₁+mk'a₂.
          -- φ_{mk'a₁+mk'a₂}(b) = φ_{mk'a₁}(b) + φ_{mk'a₂}(b) by add_right
          -- RHS: φ_{mk'b}(a₁+a₂) = φ(a₁)+φ(a₂) by map_add
          have lhs_eq : conjGramOnPiTensor_left h
              (((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' : _ →+ _) (a₁ + a₂))
              (PiTensorProduct.tprodCoeff ℂ d g) =
              conjGramOnPiTensor_left h ((addConGen _).mk' a₁) (PiTensorProduct.tprodCoeff ℂ d g) +
              conjGramOnPiTensor_left h ((addConGen _).mk' a₂) (PiTensorProduct.tprodCoeff ℂ d g) := by
            rw [map_add ((addConGen _).mk' : _ →+ _)]
            exact conjGramOnPiTensor_left_add_right h _ _ _
          rw [lhs_eq, map_add (starRingEnd ℂ), iha₁, iha₂]
          exact (map_add (conjGramOnPiTensor_left h _) a₁ a₂).symm
      · -- Case b = b₁ + b₂ (general a)
        -- LHS: star(φ_{mk'a}(b₁+b₂)) = star(φ(b₁)+φ(b₂))
        -- RHS: φ_{mk'(b₁+b₂)}(a). Need y-additivity.
        have rhs_eq : conjGramOnPiTensor_left h
            (((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' : _ →+ _) (b₁ + b₂)) a =
            conjGramOnPiTensor_left h ((addConGen _).mk' b₁) a +
            conjGramOnPiTensor_left h ((addConGen _).mk' b₂) a := by
          rw [map_add ((addConGen _).mk' : _ →+ _)]
          exact conjGramOnPiTensor_left_add_right h _ _ _
        rw [map_add (conjGramOnPiTensor_left h ((addConGen _).mk' a)),
            map_add (starRingEnd ℂ), ihb₁, ihb₂, rhs_eq]

/-- The full inner product on `Sym[ℂ]^n h` for n ≥ 1, defined via the Gram permanent.
    On generators: `⟨⨂ₛ f, ⨂ₛ g⟩ = ∑_{σ ∈ Sₙ} ∏_i ⟨f_i, g_{σ(i)}⟩`.

    Construction uses the two-stage quotient lift:
    1. For fixed `y`, `conjGramOnPiTensor_left h y` lifts `f ↦ gramPerm(f, y_rep)` to
       PiTensorProduct via `liftAddHom` with conjugate-scalar rule.
    2. `conjGramOnSym_left h y` lifts through the Sym quotient using `bosonGramPerm_perm_left`.
    3. `bosonSymInner x y := conjGramOnSym_left h y x`. -/
private noncomputable def bosonSymInner (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} : Sym[ℂ]^n h → Sym[ℂ]^n h → ℂ :=
  fun x y => conjGramOnSym_left h y x

/-- The inner product on the n-particle bosonic sector.
    For n = 0: concrete via `bosonZeroInner` (the standard ℂ inner product on `Sym[ℂ]^0 h ≅ ℂ`).
    For n ≥ 1: defined via the Gram permanent formula
      `⟨⨂ₛ f, ⨂ₛ g⟩ = ∑_{σ ∈ Sₙ} ∏_i ⟨f_i, g_{σ(i)}⟩`
    lifted through the symmetric power quotient.
    Using `Nat.rec` keeps the definition as a single term (not a function pattern match),
    so instance synthesis works for general `n`. -/
private noncomputable def bosonSectorInner (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (n : ℕ) :
    BosonNParticleSpaceAlg h n → BosonNParticleSpaceAlg h n → ℂ :=
  Nat.rec (motive := fun k => BosonNParticleSpaceAlg h k → BosonNParticleSpaceAlg h k → ℂ)
    (bosonZeroInner h)
    (fun k _ => bosonSymInner h)
    n

/-- The `InnerProductSpace.Core` for the 0-particle sector `Sym[ℂ]^0 h ≅ ℂ`.
    All five fields (conj_inner_symm, re_inner_nonneg, definite, add_left, smul_left) are
    PROVED using the concrete inner product `bosonZeroInner h`, which is
    `⟨x, y⟩ = conj(φ(x)) · φ(y)` where `φ = symZeroToℂ h`.

    This makes `BosonNParticleSpaceAlg.instNormedAddCommGroup h 0` sorry-free in the kernel,
    which is needed by `vacuum_norm` and unblocks `assert_no_sorry BoseFockSpace.vacuum_norm`. -/
private noncomputable def bosonZeroCore (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] :
    @InnerProductSpace.Core ℂ (BosonNParticleSpaceAlg h 0) _
      (AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin 0) h)))
      (@SymmetricPower.module ℂ (Fin 0) _ h _ _) := by
  letI : AddCommGroup (BosonNParticleSpaceAlg h 0) :=
    AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin 0) h))
  letI : Module ℂ (BosonNParticleSpaceAlg h 0) :=
    @SymmetricPower.module ℂ (Fin 0) _ h _ _
  exact {
    inner := bosonZeroInner h
    conj_inner_symm := fun x y => by
      change starRingEnd ℂ (bosonZeroInner h y x) = bosonZeroInner h x y
      unfold bosonZeroInner; simp [map_mul, mul_comm]
    re_inner_nonneg := fun x => by
      change 0 ≤ RCLike.re (bosonZeroInner h x x)
      unfold bosonZeroInner; rw [mul_comm, RCLike.mul_conj]
      exact_mod_cast sq_nonneg ‖symZeroToℂ h x‖
    definite := fun x hx => by
      change bosonZeroInner h x x = 0 at hx
      unfold bosonZeroInner at hx
      rw [mul_comm] at hx; rw [RCLike.mul_conj] at hx
      -- hx : (↑‖φ x‖) ^ 2 = 0 where ↑ : ℝ → ℂ
      -- Extract ‖φ x‖ = 0 from the cast
      have h_norm : ‖symZeroToℂ h x‖ = 0 := by
        have h_cast : (‖symZeroToℂ h x‖ : ℂ) ^ 2 = 0 := hx
        -- (↑r)^2 = 0 → r^2 = 0 → r = 0
        rw [← Complex.ofReal_pow] at h_cast
        have h_real := Complex.ofReal_eq_zero.mp h_cast
        exact pow_eq_zero_iff (n := 2) (by omega) |>.mp h_real
      have h_zero : symZeroToℂ h x = 0 := norm_eq_zero.mp h_norm
      exact symZeroToℂ_injective h (by rw [h_zero]; exact (map_zero _).symm)
    add_left := fun x y z => by
      change bosonZeroInner h (x + y) z = bosonZeroInner h x z + bosonZeroInner h y z
      unfold bosonZeroInner
      have : symZeroToℂ h (x + y) = symZeroToℂ h x + symZeroToℂ h y := map_add _ x y
      rw [this, map_add, add_mul]
    smul_left := fun x y r => by
      change bosonZeroInner h (r • x) y = starRingEnd ℂ r * bosonZeroInner h x y
      unfold bosonZeroInner
      -- symZeroToℂ h (r • x) = r * symZeroToℂ h x (via symZeroToℂ_smul)
      -- But • might be from different SMul instances; use change to align
      conv_lhs => rw [show symZeroToℂ h (r • x) = r * symZeroToℂ h x from symZeroToℂ_smul h r x]
      rw [map_mul, mul_assoc]
  }

/-! ### Positivity of the Gram permanent inner product

To prove `re_inner_nonneg` for the bosonic sector (n >= 1), we need to show that
the sesquilinear form `conjGramOnSym_left h x x` has nonneg real part for all x.

The proof strategy: show that the permanent kernel matrix is positive semidefinite
by constructing an explicit embedding into a universe-polymorphic iterated tensor
product with inner product structure.

The key identity: `gramPerm(f, g) = (1/n!) * ⟨S(f), S(g)⟩` where S(f) is the
symmetrized tensor `∑_σ f_{σ(1)} ⊗ ... ⊗ f_{σ(n)}` in the iterated tensor power h^⊗n.
Since inner products are nonneg on self-pairs, this implies the permanent form is nonneg.

**Universe polymorphism:** We need `h : Type u` (not just `Type`), so we build a
universe-polymorphic iterated tensor product directly, without `HilbertBundle`. -/

open scoped ComplexOrder in
/-- **Generator-case positivity** (session 219, partial result for `bosonSym_re_inner_nonneg`):
    For any tuple `f : Fin n → h`, the self-Gram-permanent
    `bosonGramPerm h f f = ∑_σ ∏_i ⟨f_i, f_{σ i}⟩ = permanent(Gram(f, f))`
    has non-negative real part.

    This uses the new `Matrix.permanent_nonneg_of_posSemidef` infrastructure
    from `PhysProof/Mathlib/PermanentPosSemidef.lean` (session 219, NEW result
    not in Mathlib): the permanent of a complex PSD matrix is non-negative in
    the `ComplexOrder` partial order. The Gram matrix of f is PSD by
    `Matrix.posSemidef_gram` (Mathlib).

    The full `bosonSym_re_inner_nonneg` for general `x ∈ Sym^(k+1) h` requires
    extending from generators to sums, which involves PSD-ness of the
    "meta-Gram" matrix `M_{ij} = bosonGramPerm h f_i f_j` for collections
    `(f_i)`. That requires either symmetrization into `h^{⊗(k+1)}` (Mathlib
    universe-polymorphic IPS gap) or further infrastructure. -/
private lemma bosonGramPerm_self_re_nonneg (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    0 ≤ Complex.re (bosonGramPerm h f f) := by
  -- Step 1: bosonGramPerm h f f = permanent (gram ℂ f)
  -- bosonGramPerm = ∑_σ ∏_i ⟨f i, f (σ i)⟩
  -- permanent (gram ℂ f) = ∑_σ ∏_i ⟨f (σ i), f i⟩ (Matrix.permanent uses M (σ i) i)
  -- These differ by transpose; use permanent_transpose.
  have hgram : bosonGramPerm h f f = Matrix.permanent (Matrix.gram ℂ f) := by
    rw [← Matrix.permanent_transpose]
    simp only [bosonGramPerm, Matrix.permanent, Matrix.transpose_apply,
      Matrix.gram_apply]
  rw [hgram]
  -- Step 2: Matrix.gram ℂ f is PosSemidef
  have hPSD : (Matrix.gram ℂ f).PosSemidef := Matrix.posSemidef_gram ℂ f
  -- Step 3: permanent of PSD ≥ 0 (in ComplexOrder)
  have hperm : 0 ≤ Matrix.permanent (Matrix.gram ℂ f) :=
    Matrix.permanent_nonneg_of_posSemidef hPSD
  -- Step 4: 0 ≤ z (in ComplexOrder) implies 0 ≤ Re z
  exact (Complex.le_def.mp hperm).1

/-- The permanent Gram form is non-negative: for any element `x` of the
    symmetric power `Sym[ℂ]^(k+1) h`, the self-inner-product `⟨x, x⟩`
    (defined via the Gram permanent) has non-negative real part.

    **Mathematical proof:** The permanent kernel matrix `K_{ij} = gramPerm(f_i, f_j)`
    is positive semidefinite because it equals `(1/(k+1)!) * Gram(S(f_i))` where
    `S(f) = ∑_σ f_{σ(1)} ⊗ ... ⊗ f_{σ(k+1)}` is the symmetrized tensor in
    `h^{⊗(k+1)}`. The Gram matrix of any set of vectors in a Hilbert space is PSD.

    **Formalization status (before session 232):** The mathematical argument requires constructing a
    universe-polymorphic `(k+1)`-fold iterated tensor product `h^{⊗(k+1)} : Type u`
    with `InnerProductSpace ℂ`, embedding generators via symmetrization, and
    proving the bilinear form identity. Mathlib lacks `InnerProductSpace` on
    `ULift.{u} ℂ` needed for the scalar base case, and instance synthesis
    struggles with recursively-defined types. These are engineering obstacles,
    not mathematical ones. The statement is mathematically correct and will be
    provable once Mathlib gains IPS on symmetric tensor powers.

    NOTE (historical, before session 232): the former sorry here was NOT a weakened
    statement. The type signature is the exact
    mathematical claim. The proof strategy (symmetrization into tensor product)
    is validated by the fully-compiled infrastructure above.

    UPDATE (session 232): Universe barrier lifted via ULiftInnerProduct +
    2-universe refactor of IteratedTensor. `symMap ℂ h n` now typechecks at
    ℂ : Type 0 and h : Type u. The bridge theorem below closes the positivity. -/
private example (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), h) :
    0 ≤ RCLike.re (inner ℂ (PhysProof.symMap ℂ h n a) (PhysProof.symMap ℂ h n a)) :=
  inner_self_nonneg

set_option backward.isDefEq.respectTransparency false in
/-- **Bilinear bridge (session 232)**: for any `a, b : ⨂[ℂ] Fin n, h`, the
    lift of the Gram permanent pairing through the symmetric quotient equals
    `1/n!` times the inner product of the symmetrized tensors in `IterTensor`.

    Concretely:
    `conjGramOnPiTensor_left h ((mk' a)) b = (n!)⁻¹ * ⟨symMap b, symMap a⟩`

    This is the key identity that connects the abstract `bosonGramPerm` form
    (defined via permanents over ℂ on `Fin n → h` tuples) to a true Hilbert
    space inner product on `IterTensor ℂ h n`. Once established, the diagonal
    `a = b` case immediately gives `re_inner_nonneg`.

    Proof: double induction on `(a, b)` via `PiTensorProduct.induction_on'`.
    Generator pair `(tprodCoeff c f, tprodCoeff d g)` reduces both sides to
    `star(d) * c * bosonGramPerm h g f`. Bilinear extensions use
    `map_add` on `symMap`, `inner_add_*`, and `conjGramOnPiTensor_left_add_right`. -/
private theorem conjGramOnPiTensor_left_eq_inv_card_inner_symMap
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (a b : ⨂[ℂ] (_ : Fin n), h) :
    conjGramOnPiTensor_left h ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a) b
    = (Fintype.card (Equiv.Perm (Fin n)) : ℂ)⁻¹ *
      inner ℂ (PhysProof.symMap ℂ h n b) (PhysProof.symMap ℂ h n a) := by
  refine a.induction_on' (fun {c f} => ?_) (fun {a1 a2} iha1 iha2 => ?_)
  · -- Generator case in a: a = tprodCoeff c f
    refine b.induction_on' (fun {d g} => ?_) (fun {b1 b2} ihb1 ihb2 => ?_)
    · -- Generator case in b: b = tprodCoeff d g
      -- LHS reduces via liftAddHom: conjGramOnPiTensor_left h Y (tprodCoeff d g)
      --     = star(d) * bosonGramSym_right_of_tprod h g Y.
      -- Use tprodCoeff_eq_smul_tprod to rewrite the inner arg in mk' + symMap.
      -- Rewrite tprodCoeff → c • tprod (propositional equality via tprodCoeff_eq_smul_tprod)
      rw [show (PiTensorProduct.tprodCoeff ℂ c f : ⨂[ℂ] (_ : Fin n), h) =
            c • PiTensorProduct.tprod ℂ f from
            PiTensorProduct.tprodCoeff_eq_smul_tprod c f,
          show (PiTensorProduct.tprodCoeff ℂ d g : ⨂[ℂ] (_ : Fin n), h) =
            d • PiTensorProduct.tprod ℂ g from
            PiTensorProduct.tprodCoeff_eq_smul_tprod d g]
      -- Now LHS is conjGramOnPiTensor_left h (mk' (c • tprod f)) (d • tprod g);
      -- this reduces via conjGramOnPiTensor_left_tprod + conjGramOnPiTensor_left_smul then mk_smul_tprod.
      rw [conjGramOnPiTensor_left_smul, conjGramOnPiTensor_left_tprod,
          bosonGramSym_right_of_tprod_mk_smul_tprod]
      rw [map_smul, map_smul, PhysProof.symMap_tprod, PhysProof.symMap_tprod]
      rw [inner_smul_left, inner_smul_right, PhysProof.inner_symTensor_symTensor]
      simp only [starRingEnd_apply, bosonGramPerm]
      have hN : (Fintype.card (Equiv.Perm (Fin n)) : ℂ) ≠ 0 := by
        exact_mod_cast Nat.pos_iff_ne_zero.mp Fintype.card_pos
      field_simp
    · -- b = b1 + b2: additive in 2nd arg (AddMonoidHom) and linear in symMap.
      rw [map_add, ihb1, ihb2, ← mul_add, ← inner_add_left, ← map_add]
  · -- a = a1 + a2: mk' is additive + conjGramOnPiTensor_left_add_right + symMap_add.
    have hmk : ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (a1 + a2) : Sym[ℂ]^n h) =
         ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a1) +
         ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a2) :=
         (addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk'.map_add a1 a2
    have hsplit : conjGramOnPiTensor_left h
          ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a1 +
           (addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a2) b =
        conjGramOnPiTensor_left h ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a1) b +
        conjGramOnPiTensor_left h ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a2) b :=
      conjGramOnPiTensor_left_add_right h _ _ b
    -- Build equality via calc.
    calc conjGramOnPiTensor_left h
           ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (a1 + a2)) b
        = conjGramOnPiTensor_left h
             ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a1 +
              (addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a2) b := by rw [hmk]
      _ = conjGramOnPiTensor_left h ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a1) b +
          conjGramOnPiTensor_left h ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a2) b :=
            hsplit
      _ = (Fintype.card (Equiv.Perm (Fin n)) : ℂ)⁻¹ *
            inner ℂ (PhysProof.symMap ℂ h n b) (PhysProof.symMap ℂ h n a1) +
          (Fintype.card (Equiv.Perm (Fin n)) : ℂ)⁻¹ *
            inner ℂ (PhysProof.symMap ℂ h n b) (PhysProof.symMap ℂ h n a2) := by
            rw [iha1, iha2]
      _ = (Fintype.card (Equiv.Perm (Fin n)) : ℂ)⁻¹ *
            inner ℂ (PhysProof.symMap ℂ h n b)
              (PhysProof.symMap ℂ h n a1 + PhysProof.symMap ℂ h n a2) := by
            rw [← mul_add, ← inner_add_right]
      _ = (Fintype.card (Equiv.Perm (Fin n)) : ℂ)⁻¹ *
            inner ℂ (PhysProof.symMap ℂ h n b) (PhysProof.symMap ℂ h n (a1 + a2)) := by
            rw [← map_add]

private lemma bosonSym_re_inner_nonneg (h : Type u)
    [NormedAddCommGroup h] [InnerProductSpace ℂ h] {k : ℕ}
    (x : Sym[ℂ]^(k + 1) h) :
    0 ≤ RCLike.re (conjGramOnSym_left h x x) := by
  -- Reduce to PiTensor representative via AddCon.induction_on.
  refine AddCon.induction_on x (fun a => ?_)
  -- conjGramOnSym_left h (mk' a) (mk' a) = conjGramOnPiTensor_left h (mk' a) a (AddCon.lift_mk').
  change 0 ≤ RCLike.re (conjGramOnPiTensor_left h
    ((addConGen (SymmetricPower.Rel ℂ (Fin (k + 1)) h)).mk' a) a)
  -- Apply the bilinear bridge and use inner_self_nonneg.
  rw [conjGramOnPiTensor_left_eq_inv_card_inner_symMap]
  set N : ℕ := Fintype.card (Equiv.Perm (Fin (k + 1)))
  have hN_pos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast Fintype.card_pos
  -- N : ℕ cast to ℂ, take inverse. Multiply by inner = real + imag.
  -- (↑N : ℂ)⁻¹ = ((↑N : ℝ)⁻¹ : ℂ) = ((↑N : ℝ)⁻¹ : ℝ) • (1 : ℂ)
  set Z : ℂ := inner ℂ (PhysProof.symMap ℂ h (k + 1) a) (PhysProof.symMap ℂ h (k + 1) a)
  have hZ_nonneg : 0 ≤ RCLike.re Z := inner_self_nonneg
  -- Use RCLike.re distributivity over multiplication with a real scalar.
  -- Here (↑N : ℂ)⁻¹ has re = (↑N)⁻¹ and im = 0, so re(x⁻¹*Z) = (↑N)⁻¹ * re(Z).
  have hN_re : RCLike.re (((N : ℂ))⁻¹ * Z) = (N : ℝ)⁻¹ * RCLike.re Z := by
    have hinvN_im : (((N : ℂ))⁻¹).im = 0 := by
      rw [show ((N : ℂ))⁻¹ = ((N : ℝ) : ℂ)⁻¹ from by push_cast; rfl]
      rw [show (((N : ℝ) : ℂ))⁻¹ = (((N : ℝ)⁻¹ : ℝ) : ℂ) from by push_cast; ring]
      exact Complex.ofReal_im _
    have hinvN_re : (((N : ℂ))⁻¹).re = (N : ℝ)⁻¹ := by
      rw [show ((N : ℂ))⁻¹ = ((N : ℝ) : ℂ)⁻¹ from by push_cast; rfl]
      rw [show (((N : ℝ) : ℂ))⁻¹ = (((N : ℝ)⁻¹ : ℝ) : ℂ) from by push_cast; ring]
      exact Complex.ofReal_re _
    simp [Complex.mul_re, hinvN_re, hinvN_im]
  rw [hN_re]
  exact mul_nonneg (inv_nonneg.mpr hN_pos.le) hZ_nonneg

/-- **Definiteness of the Gram-permanent inner product on `Sym[ℂ]^(k+1) h`
    (session 233):**

    If `conjGramOnSym_left h x x = 0` then `x = 0`. Combines the bilinear
    bridge `conjGramOnPiTensor_left_eq_inv_card_inner_symMap` (session 232)
    with `symMap_descent_injective`: `ker(symMap)` equals the Sym-quotient kernel
    in characteristic 0. That fact was a Mathlib-debt axiom when this lemma was
    written (session 233); since session 333 it is a theorem, and the proof below
    calls `PhysProof.symMap_descent_injective_addCon` directly. -/
private lemma bosonSym_definite (h : Type u)
    [NormedAddCommGroup h] [InnerProductSpace ℂ h] {k : ℕ}
    (x : Sym[ℂ]^(k + 1) h) :
    conjGramOnSym_left h x x = 0 → x = 0 := by
  refine AddCon.induction_on x (fun a => ?_)
  intro hx
  -- hx : conjGramOnSym_left h (mk' a) (mk' a) = 0
  -- Goal: ((addConGen (SymmetricPower.Rel ℂ (Fin (k+1)) h)).mk' a : Sym) = 0
  change conjGramOnPiTensor_left h
    ((addConGen (SymmetricPower.Rel ℂ (Fin (k + 1)) h)).mk' a) a = 0 at hx
  rw [conjGramOnPiTensor_left_eq_inv_card_inner_symMap] at hx
  -- hx : (N!)⁻¹ * inner ℂ (symMap a) (symMap a) = 0
  have hN_ne : (Fintype.card (Equiv.Perm (Fin (k + 1))) : ℂ) ≠ 0 := by
    exact_mod_cast Nat.pos_iff_ne_zero.mp Fintype.card_pos
  have h_inv_ne : ((Fintype.card (Equiv.Perm (Fin (k + 1))) : ℂ))⁻¹ ≠ 0 :=
    inv_ne_zero hN_ne
  have h_inner : inner ℂ
      (PhysProof.symMap ℂ h (k + 1) a)
      (PhysProof.symMap ℂ h (k + 1) a) = 0 := by
    rcases mul_eq_zero.mp hx with h | h
    · exact absurd h h_inv_ne
    · exact h
  have h_symMap : PhysProof.symMap ℂ h (k + 1) a = 0 :=
    inner_self_eq_zero.mp h_inner
  -- Session 333: retired the axiom `PhysProof.Axioms.symMap_descent_injective`
  -- in favour of the theorem `PhysProof.symMap_descent_injective_addCon`,
  -- which discharges via `elemMap_injective` + `mk_avg_complex` + `(n!) ≠ 0`.
  exact PhysProof.symMap_descent_injective_addCon h (k + 1) a h_symMap

/-- The `InnerProductSpace.Core` for the n-particle bosonic sector.
    Built via `Nat.rec` so that:
    - `bosonSectorCore h 0` is `bosonZeroCore h` (SORRY-FREE)
    - `bosonSectorCore h (k+1)`: `re_inner_nonneg` PROVED via
      symmetrization into iterated tensor product;
      `definite` PROVED (session 233) via
      `symMap_descent_injective` (a Mathlib-debt axiom then, a theorem since s333).
    The `Nat.rec` structure ensures that specializing to `n = 0`
    eliminates axiom dependencies from the kernel proof term. -/
private noncomputable def bosonSectorCore (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (n : ℕ) :
    @InnerProductSpace.Core ℂ (BosonNParticleSpaceAlg h n) _
      (AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin n) h)))
      (@SymmetricPower.module ℂ (Fin n) _ h _ _) :=
  Nat.rec
    (motive := fun k =>
      @InnerProductSpace.Core ℂ (BosonNParticleSpaceAlg h k) _
        (AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin k) h)))
        (@SymmetricPower.module ℂ (Fin k) _ h _ _))
    (bosonZeroCore h)
    (fun k _ =>
      letI : AddCommGroup (BosonNParticleSpaceAlg h (k + 1)) :=
        AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin (k + 1)) h))
      letI : Module ℂ (BosonNParticleSpaceAlg h (k + 1)) :=
        @SymmetricPower.module ℂ (Fin (k + 1)) _ h _ _
      {
        inner := bosonSectorInner h (k + 1)
        conj_inner_symm := fun x y =>
          -- Goal: star(bosonSectorInner h (k+1) y x) = bosonSectorInner h (k+1) x y
          -- i.e.: star(conjGramOnSym_left h x y) = conjGramOnSym_left h y x
          conjGramOnSym_left_conj_symm h x y
        re_inner_nonneg := fun x => bosonSym_re_inner_nonneg h x
        definite := fun x => bosonSym_definite h x
        -- PROVED (session 233): via `bosonSym_definite` +
        -- `symMap_descent_injective` (a Mathlib-debt axiom then, a theorem since s333).
        add_left := fun x y z =>
          -- bosonSectorInner h (k+1) (x+y) z = bosonSymInner h (x+y) z
          -- = conjGramOnSym_left h z (x+y) = conjGramOnSym_left h z x + conjGramOnSym_left h z y
          -- = bosonSectorInner h (k+1) x z + bosonSectorInner h (k+1) y z
          (conjGramOnSym_left h z).map_add x y
        smul_left := fun x y r =>
          -- Goal: bosonSectorInner h (k+1) (r • x) y = star(r) * bosonSectorInner h (k+1) x y
          -- i.e.: conjGramOnSym_left h y (r • x) = star(r) * conjGramOnSym_left h y x
          conjGramOnSym_left_smul h y r x
      })
    n

/-- The n-particle bosonic space inherits a norm from the inner product on h.

    The norm ‖x‖ = √⟨x,x⟩ on S^n(h) is induced from the inner product
    ⟨f₁⊗ₛ...⊗ₛfₙ, g₁⊗ₛ...⊗ₛgₙ⟩ = (1/n!) ∑_{σ∈Sₙ} ∏ᵢ ⟨fᵢ,g_{σ(i)}⟩.

    For n = 0: ALL Core fields are proved (via `bosonZeroCore`).
    For n ≥ 1: ALL Core fields are proved as well (`bosonSectorCore` —
    conj-symmetry, positivity via `bosonSym_re_inner_nonneg`, definiteness via
    `bosonSym_definite`). (Prose corrected s797 — 2026-08-06 audit: this line
    previously called the Core properties sorry'd.) -/
noncomputable instance BosonNParticleSpaceAlg.instNormedAddCommGroup
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (BosonNParticleSpaceAlg h n) :=
  -- Use InnerProductSpace.Core.toNormedAddCommGroup so that the underlying AddCommGroup
  -- and Module are definitionally equal to SymmetricPower's concrete algebraic instances.
  -- This resolves the instance diamond that previously blocked creationComponent.map_add'
  -- and map_smul'. For n = 0 the inner product is concrete (via bosonZeroInner);
  -- for n ≥ 1 the inner product def AND all Core properties are proved
  -- (bosonSectorCore; prose corrected s797 — this line said "sorry'd").
  let _acg : AddCommGroup (BosonNParticleSpaceAlg h n) :=
    AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin n) h))
  let _mod : @Module ℂ (BosonNParticleSpaceAlg h n) Complex.instSemiring _acg.toAddCommMonoid :=
    @SymmetricPower.module ℂ (Fin n) _ h _ _
  @InnerProductSpace.Core.toNormedAddCommGroup ℂ (BosonNParticleSpaceAlg h n) _ _acg _mod
    (bosonSectorCore h n)

/-- The inner product on the n-particle bosonic space, induced from h.

    ⟨f₁ ⊗ₛ ... ⊗ₛ fₙ, g₁ ⊗ₛ ... ⊗ₛ gₙ⟩ = (1/n!) ∑_{σ ∈ Sₙ} ∏ᵢ ⟨fᵢ, g_{σ(i)}⟩

    This is positive-definite, conjugate-symmetric, and sesquilinear. -/
noncomputable instance BosonNParticleSpaceAlg.instInnerProductSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (BosonNParticleSpaceAlg h n) :=
  -- Build InnerProductSpace from the SAME Core used for instNormedAddCommGroup.
  -- InnerProductSpace.ofCore internally uses Core.toNormedAddCommGroup (which is
  -- definitionally our instNormedAddCommGroup), so all fields are consistent.
  -- For n = 0: all Core fields are sorry-free (bosonZeroCore).
  -- For n ≥ 1: all Core fields are proved (bosonSectorCore — prose corrected
  -- s797; this comment previously said the properties were unproved and that
  -- bosonSectorCore carried a sorry. It carries none).
  let _acg : AddCommGroup (BosonNParticleSpaceAlg h n) :=
    AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin n) h))
  let _mod : @Module ℂ (BosonNParticleSpaceAlg h n) Complex.instSemiring _acg.toAddCommMonoid :=
    @SymmetricPower.module ℂ (Fin n) _ h _ _
  @InnerProductSpace.ofCore ℂ (BosonNParticleSpaceAlg h n) _ _acg _mod
    (bosonSectorCore h n).toCore

/-- Reduction lemma: the inner product on `BosonNParticleSpaceAlg h (n + 1)` unfolds to
    `bosonSymInner h` (equivalently `bosonSectorInner h (n+1)`). This breaks the instance
    diamond between `inner ℂ x y` (via `InnerProductSpace.ofCore`) and the concrete
    `bosonSectorInner h (n+1) x y`, enabling explicit proofs on the symmetric sector.

    Construction-tautology disclosure: holds by definition — the instance a few
    lines up is built by `InnerProductSpace.ofCore` over `bosonSectorCore`,
    whose inner field IS `bosonSectorInner`, so this `rfl` unfolds our own
    construction. It is deliberate interface plumbing (diamond-breaking), not
    a result about inner products. -/
private lemma BosonNParticleSpaceAlg.inner_succ_eq
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ)
    (x y : BosonNParticleSpaceAlg h (n + 1)) :
    @inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner x y =
    bosonSectorInner h (n + 1) x y := rfl

/-- Reduction lemma for the 0-particle sector.

    Construction-tautology disclosure: as `inner_succ_eq` — a definitional
    (`rfl`) unfolding of the instance we build above, kept as deliberate
    diamond-breaking interface plumbing. -/
private lemma BosonNParticleSpaceAlg.inner_zero_eq
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (x y : BosonNParticleSpaceAlg h 0) :
    @inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h 0).toInner x y =
    bosonSectorInner h 0 x y := rfl

/-- Generic reduction lemma (by case split on `n`): the inner product on
    `BosonNParticleSpaceAlg h n` unfolds to `bosonSectorInner h n`. -/
private lemma BosonNParticleSpaceAlg.inner_eq
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ)
    (x y : BosonNParticleSpaceAlg h n) :
    @inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner x y =
    bosonSectorInner h n x y := by
  cases n with
  | zero => exact BosonNParticleSpaceAlg.inner_zero_eq h x y
  | succ k => exact BosonNParticleSpaceAlg.inner_succ_eq h k x y

-- Session 329 Commit 3: the orphan `BosonNParticleSpaceAlg.instCompleteSpace`
-- false-statement sorry was deleted along with its session-268/269 planning
-- block. The completion-typed public `BosonNParticleSpace` defined just below
-- carries a genuine `CompleteSpace` instance via `UniformSpace.Completion`.

/-! ### Public bosonic n-particle space (Hilbert completion, session 328 Commit 1)

The session-269/325 cascade pinned the structural difficulty: the algebraic
`Sym[ℂ]^n h` is genuinely incomplete (`BosonNParticleSpaceAlg.instCompleteSpace`
was a false-statement sorry, deleted in session 329 Commit 3), so the *true*
Reed-Simon n-particle bosonic Hilbert space is the **Hilbert-space completion**
of the algebraic symmetric power.

`BosonNParticleSpace h n := HilbertSymmetricPower (BosonNParticleSpaceAlg h n)`
is the completion of `Sym[ℂ]^n h` under its inner-product norm. By Mathlib's
`UniformSpace.Completion`, all four analytic instances follow via
`inferInstance` from the wrapper in `PhysProof/Mathlib/HilbertTensorProduct.lean`.

**Commit-3 status (session 329).** The full migration of
`prop-2026-04-25-003` is complete. `BoseFockSpace` and `FermiFockSpace` both
use the completion-typed public sectors (Commit 2 + Commit 3). The two false
`*Alg.instCompleteSpace` orphan sorrys have been deleted; the genuine
`CompleteSpace` instance lives on `BosonNParticleSpace` /
`FermionNParticleSpace` via `inferInstance` over `UniformSpace.Completion`. -/

/-- The n-particle bosonic Hilbert space, defined as the **Hilbert-space
    completion** of the algebraic symmetric power. This is the Reed-Simon
    Vol. II Ch. X.7 definition.

    Concretely:
    `BosonNParticleSpace h n := HilbertSymmetricPower (BosonNParticleSpaceAlg h n)`
    which unfolds to `UniformSpace.Completion (Sym[ℂ]^n h)`.

    All four analytic instances (`UniformSpace`, `NormedAddCommGroup`,
    `InnerProductSpace ℂ`, `CompleteSpace`) derive via `inferInstance` from
    the wrapper in `PhysProof/Mathlib/HilbertTensorProduct.lean`. No sorrys,
    no axioms.

    Reference: Reed & Simon Vol. II, Ch. X.7 (Fock spaces as Hilbert
    completions of algebraic symmetric tensor algebra). -/
def BosonNParticleSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : Type u :=
  PhysProof.Mathlib.HilbertSymmetricPower (BosonNParticleSpaceAlg h n)

noncomputable instance BosonNParticleSpace.instUniformSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    UniformSpace (BosonNParticleSpace h n) :=
  inferInstanceAs (UniformSpace (PhysProof.Mathlib.HilbertSymmetricPower _))

noncomputable instance BosonNParticleSpace.instNormedAddCommGroup
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (BosonNParticleSpace h n) :=
  inferInstanceAs (NormedAddCommGroup (PhysProof.Mathlib.HilbertSymmetricPower _))

noncomputable instance BosonNParticleSpace.instInnerProductSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (BosonNParticleSpace h n) :=
  inferInstanceAs (InnerProductSpace ℂ (PhysProof.Mathlib.HilbertSymmetricPower _))

noncomputable instance BosonNParticleSpace.instCompleteSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    CompleteSpace (BosonNParticleSpace h n) :=
  inferInstanceAs (CompleteSpace (PhysProof.Mathlib.HilbertSymmetricPower _))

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
def FermionNParticleSpaceAlg (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : Type u :=
  ↥(⋀[ℂ]^n h)

/-! ### Fermion inner product construction

The inner product on `⋀[ℂ]^n h` is:
  ⟨f₁ ∧ ... ∧ fₙ, g₁ ∧ ... ∧ gₙ⟩ = det(⟨fᵢ, gⱼ⟩)

Construction strategy:
1. `fermionGramDet h f g` = det of Gram matrix (raw function on tuples)
2. `fermionGramAlt h f` = alternating map `g ↦ gramDet(f, g)` (linear+alternating in g)
3. `fermionGramLin h f` = lift to `⋀[ℂ]^n h →ₗ[ℂ] ℂ` via `alternatingMapLinearEquiv`
4. `fermionDualMapAlt` = conjugate-linear map from `h` to `Dual ℂ h` composed into exterior
   power, defined by sending tuples `g` to `ιMulti(innerₛₗ ℂ ∘ g)` in `⋀[ℂ]^n (Dual ℂ h)`
5. `fermionExteriorInner x y = conj(pairingDual ℂ h n (fermionDualMapExt y) x)`
   where `fermionDualMapExt` maps `⋀[ℂ]^n h → ⋀[ℂ]^n (Dual ℂ h)` conjugate-linearly.
   It was briefly a sorry'd def, then axiomatized the same day (2026-04-16), and it
   stayed an axiom until session 919 for want of semilinear exterior-power maps; it
   is now constructed from step 4 through the conjugate module (see the section
   below).

Properties:
- `add_left` and `smul_left` follow from linearity of `pairingDual ... (•) x` + conj algebra
- `conj_inner_symm` follows from `det_conjTranspose` + `linearMap_ext`
- `re_inner_nonneg` (s232) and `definite` (s233) are proved via Gram-matrix PSD
  theory (prose corrected s919; this line had said they were sorry'd)
-/

/-- The Gram determinant: `det(⟨f_i, g_j⟩)` for `f g : Fin n → h`.
    This is `Matrix.det` of the Gram matrix `G_{ij} = ⟨f_i, g_j⟩_h`. -/
private noncomputable def fermionGramDet (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) : ℂ :=
  Matrix.det (Matrix.of (fun i j => @inner ℂ h _ (f i) (g j)))

/-- For fixed `f : Fin n → h`, the map `g ↦ fermionGramDet h f g` is alternating.
    This is `detRowAlternating` composed with the linear map that sends each `g_j ∈ h` to
    the vector `(⟨f_0, g_j⟩, ⟨f_1, g_j⟩, ..., ⟨f_{n-1}, g_j⟩)` via `innerₛₗ`.
    The composition uses `det_transpose` implicitly: `det(G) = det(Gᵀ)` where
    `Gᵀ` has rows `j ↦ (i ↦ ⟨f_i, g_j⟩)`. -/
private noncomputable def fermionGramAlt (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    h [⋀^Fin n]→ₗ[ℂ] ℂ :=
  (Matrix.detRowAlternating).compLinearMap
    (LinearMap.pi (fun i => innerₛₗ ℂ (f i)))

/-- `fermionGramAlt` applied to tuples equals the Gram determinant (up to transpose).
    Specifically: `fermionGramAlt h f g = det(Gᵀ)` where `Gᵀ_{ji} = ⟨f_i, g_j⟩`,
    which equals `det(G) = fermionGramDet h f g` by `Matrix.det_transpose`. -/
private lemma fermionGramAlt_apply (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    fermionGramAlt h f g = fermionGramDet h f g := by
  simp only [fermionGramAlt, fermionGramDet, AlternatingMap.compLinearMap_apply,
             innerₛₗ_apply_apply]
  -- LHS: detRowAlternating (fun j => (fun i => ⟨f i, g j⟩))
  --     = det(Matrix.of (fun j i => ⟨f i, g j⟩))
  -- RHS: det(Matrix.of (fun i j => ⟨f i, g j⟩))
  -- These are transposes. Use det_transpose.
  rw [← Matrix.det_transpose]
  rfl

/-- Lift `fermionGramAlt h f` to a linear map on `⋀[ℂ]^n h` via the universal property
    of the exterior power (`alternatingMapLinearEquiv`).
    For `y = ιMulti g`: `fermionGramLin h f y = fermionGramDet h f g`. -/
private noncomputable def fermionGramLin (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    ⋀[ℂ]^n h →ₗ[ℂ] ℂ :=
  exteriorPower.alternatingMapLinearEquiv (fermionGramAlt h f)

/-- `fermionGramLin h f` on generators gives the Gram determinant. -/
private lemma fermionGramLin_ιMulti (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    fermionGramLin h f (exteriorPower.ιMulti ℂ n g) = fermionGramDet h f g := by
  simp only [fermionGramLin, exteriorPower.alternatingMapLinearEquiv_apply_ιMulti]
  exact fermionGramAlt_apply h f g

/-- Conjugation symmetry of the Gram determinant:
    `conj(fermionGramDet h f g) = fermionGramDet h g f`.
    This follows from `Matrix.det_conjTranspose`: `det(Aᴴ) = star(det(A))`. -/
private lemma fermionGramDet_conj (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    starRingEnd ℂ (fermionGramDet h f g) = fermionGramDet h g f := by
  simp only [fermionGramDet]
  -- star(det(G)) = det(G^H) where G_{ij} = ⟨f_i, g_j⟩, G^H_{ij} = conj(G_{ji}) = ⟨g_i, f_j⟩
  change star (Matrix.det _) = Matrix.det _
  rw [← Matrix.det_conjTranspose]
  congr 1
  ext i j
  simp [Matrix.conjTranspose_apply, Matrix.of_apply, inner_conj_symm]

/-! ### The conjugate-linear exterior-power dual lift (constructed, session 919).

    The map `fermionDualMapExt : ⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h)` is the unique
    conjugate-linear lift of the map `v ↦ innerₛₗ ℂ v` through the `n`-fold exterior
    power.

    **History: private axioms until session 919.** The map and its three
    characterizing properties (generator action `fermionDualMapExt_ιMulti`,
    additivity `fermionDualMapExt_add`, conjugate-scalar homogeneity
    `fermionDualMapExt_smul`) were private axioms. The stated reason was a Mathlib
    gap: every exterior-power universal property (`alternatingMapLinearEquiv`,
    `linearMap_ext`) is stated for `ℂ`-linear maps, not semilinear ones, and a
    direct construction was priced at several hundred lines (a semilinear
    `AlternatingMap` universal property) or 600–800 lines (symmetric-group
    averaging on `PiTensorProduct`).

    **Construction (s919, about forty lines, no new infrastructure).** No semilinear
    universal property is needed. A conjugate-linear map into `W` is the same thing
    as a `ℂ`-linear map into the conjugate module `FermionConjTarget W` (`W` with
    `Module.compHom W (starRingEnd ℂ)`). Into that module, `g ↦ ιMulti (innerₛₗ ℂ ∘ g)`
    is an ordinary `ℂ`-alternating map (`fermionDualMapAlt`: `innerₛₗ` pulls a scalar
    out as `conj c`, which is exactly the twisted action), so the ordinary linear
    universal property `exteriorPower.alternatingMapLinearEquiv` lifts it. The three
    characterizing statements are now theorems with unchanged names and statements,
    and no consumer changed. The s919 sweep also proved that the three properties
    determine the map uniquely (`eq_fermionDualMapExt'_of_spec` in
    `META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualConstruct.lean`), so
    replacing the opaque constant by the construction is invisible downstream.
    Downstream proofs (`conj_inner_symm`, `re_inner_nonneg`, `definite` fields of
    `fermionSectorCore`) still use only the three characterizing theorems.

    **Physical content.** This map realizes the Riesz duality between
    `⋀^n h` and `(⋀^n h)^*` at the n-particle level, matching the
    standard Reed & Simon construction of the Slater-determinant inner product.

    Reference: Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II,
    §X.7 (Fock spaces), Prop. X.26 (inner product on antisymmetric tensor power).

    **Audited s803 — clean, and recorded because a clean result is a result.**
    (Historical record from when the family was axiomatized; the s919 construction
    below is the witness this audit argued must exist.)
    `#axiom_carriers_matching` (session 803, **corrected to 74 later the same
    session**) measures this family at **74**
    reportable carriers: essentially all of `FermiFockSpace` — the space and its
    instances, `creation`, `annihilation`, `car`, `vacuum`, `pauli_exclusion`.
    That made it the heaviest cluster in the corrected retirement-priority
    census after `weighted_stepFun_L2_convergence`, so the sessions 801–802
    false-axiom sweep looked here next.

    It is not of that class. The three characterizing axioms are jointly
    satisfiable, and the clause that decides it is right: `_smul` conjugates
    (`(starRingEnd ℂ c) • …`), which is what the mathematics requires — for
    conjugate-linear `φ`, `ιMulti (φ ∘ (c • g)) = conj c • ιMulti (φ ∘ g)`, so a
    plain-linear `_smul` would have contradicted `_ιMulti` at once. Generators
    plus additivity plus conjugate-homogeneity determine the map, and the
    exterior-power relations are respected, so a witness exists. Honest Mathlib
    debt with an accurate citation, weighing 74 declarations. (s919: the witness
    is now the definition below, and those carriers no longer rest on any of the
    four.)

    Worth stating explicitly: the two false axioms found in s801 and the one in
    s802 all failed at exactly this kind of clause, and finding them made
    "audit the heaviest, expect falsity" tempting. This one is fine. -/

/-- `W` with complex scalars acting through complex conjugation (the conjugate
    module `W̄`, via `Module.compHom W (starRingEnd ℂ)`). A conjugate-linear map into
    `W` is exactly a ℂ-linear map into `FermionConjTarget W`. -/
private def FermionConjTarget (W : Type*) : Type _ := W

private instance (W : Type*) [AddCommGroup W] : AddCommGroup (FermionConjTarget W) :=
  inferInstanceAs (AddCommGroup W)

private noncomputable instance (W : Type*) [AddCommGroup W] [Module ℂ W] :
    Module ℂ (FermionConjTarget W) :=
  (Module.compHom W (starRingEnd ℂ) : Module ℂ W)

/-- The alternating map `g ↦ ιMulti (innerₛₗ ℂ ∘ g)`, which is ℂ-multilinear INTO the
    conjugate module: `innerₛₗ` pulls `c` out as `conj c`, which is the twisted action. -/
private noncomputable def fermionDualMapAlt (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (n : ℕ) :
    h [⋀^Fin n]→ₗ[ℂ] FermionConjTarget (⋀[ℂ]^n (Module.Dual ℂ h)) where
  toFun g := (exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) : ⋀[ℂ]^n (Module.Dual ℂ h))
  map_update_add' g i x y := by
    have e : ∀ v : h, (fun k => innerₛₗ ℂ (Function.update g i v k)) =
        Function.update (fun k => innerₛₗ ℂ (g k)) i (innerₛₗ ℂ v) :=
      fun v => funext fun k => Function.apply_update (fun _ => innerₛₗ ℂ) g i v k
    simp only [e, map_add]
    exact (exteriorPower.ιMulti ℂ n).map_update_add _ i _ _
  map_update_smul' g i c x := by
    have e : ∀ v : h, (fun k => innerₛₗ ℂ (Function.update g i v k)) =
        Function.update (fun k => innerₛₗ ℂ (g k)) i (innerₛₗ ℂ v) :=
      fun v => funext fun k => Function.apply_update (fun _ => innerₛₗ ℂ) g i v k
    simp only [e, LinearMap.map_smulₛₗ]
    exact (exteriorPower.ιMulti ℂ n).map_update_smul _ i _ _
  map_eq_zero_of_eq' g i j hij hne :=
    (exteriorPower.ιMulti ℂ n).map_eq_zero_of_eq _ (by simp only [hij]) hne

/-- The conjugate-linear exterior-power dual lift. A private axiom until session 919;
    now CONSTRUCTED: the ordinary linear universal property
    `exteriorPower.alternatingMapLinearEquiv` applied to `fermionDualMapAlt`, read back
    through the conjugate module. -/
private noncomputable def fermionDualMapExt (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} :
    ⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h) :=
  fun x => (exteriorPower.alternatingMapLinearEquiv (fermionDualMapAlt h n) x :
    FermionConjTarget (⋀[ℂ]^n (Module.Dual ℂ h)))

/-- On generators `ιMulti g`, `fermionDualMapExt` sends `g` pointwise through `innerₛₗ ℂ`.
    An axiom until session 919; now `alternatingMapLinearEquiv_apply_ιMulti` for the
    lifted map. -/
private theorem fermionDualMapExt_ιMulti (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (g : Fin n → h) :
    fermionDualMapExt h (exteriorPower.ιMulti ℂ n g) =
    exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) := by
  simp only [fermionDualMapExt, exteriorPower.alternatingMapLinearEquiv_apply_ιMulti]
  rfl

/-- `fermionDualMapExt` is additive. An axiom until session 919; now `map_add` of the
    lifted `ℂ`-linear map (addition on the conjugate module is that of `W`). -/
private theorem fermionDualMapExt_add (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x y : ⋀[ℂ]^n h) :
    fermionDualMapExt h (x + y) = fermionDualMapExt h x + fermionDualMapExt h y := by
  simp only [fermionDualMapExt, map_add]
  rfl

/-- `fermionDualMapExt` is conjugate-linear (scalar pulls out with complex conjugation).
    An axiom until session 919; now `map_smul` of the lifted map, read through the
    conjugate module's twisted action `c • w = conj c • w`. -/
private theorem fermionDualMapExt_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (c : ℂ) (x : ⋀[ℂ]^n h) :
    fermionDualMapExt h (c • x) = (starRingEnd ℂ c) • fermionDualMapExt h x := by
  simp only [fermionDualMapExt, map_smul]
  rfl

/-- The inner product on `⋀[ℂ]^n h`, defined as:
    `fermionExteriorInner x y = conj(pairingDual ℂ h n (fermionDualMapExt y) x)`.
    On generators `x = ιMulti f`, `y = ιMulti g`:
    = conj(det(⟨g_j, f_i⟩)) = conj(gramDet(g, f)) = gramDet(f, g). -/
private noncomputable def fermionExteriorInner (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} :
    ⋀[ℂ]^n h → ⋀[ℂ]^n h → ℂ :=
  fun x y => starRingEnd ℂ (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y) x)

/-- Helper: `Matrix.of (fun i j => ⟨f j, g i⟩)` has the same determinant as
    `fermionGramDet h f g = det(⟨f i, g j⟩)`, via `det_transpose`. -/
private lemma fermionGramDet_transpose_eq (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    Matrix.det (n := Fin n) (Matrix.of (fun i j => @inner ℂ h _ (f j) (g i))) =
    fermionGramDet h f g := by
  simp only [fermionGramDet]
  rw [← Matrix.det_transpose]
  rfl

/-- Generator-generator evaluation of the fermion inner product:
    `⟨ιMulti f, ιMulti g⟩ = det(⟨f_i, g_j⟩) = fermionGramDet h f g`.
    This follows from the action of `fermionDualMapExt` on generators
    (`fermionDualMapExt_ιMulti`) and `pairingDual_ιMulti_ιMulti` together with
    `fermionGramDet_conj`. -/
private lemma fermionExteriorInner_ιMulti (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    fermionExteriorInner h (exteriorPower.ιMulti ℂ n f) (exteriorPower.ιMulti ℂ n g) =
    fermionGramDet h f g := by
  -- Unfold: fermionExteriorInner (ιMulti f) (ιMulti g)
  --       = star(pairingDual ℂ h n (fermionDualMapExt (ιMulti g)) (ιMulti f))
  --       = star(pairingDual ℂ h n (ιMulti (innerₛₗ ℂ ∘ g)) (ιMulti f))  [_ιMulti]
  --       = star(det(⟨g_j, f_i⟩)) = star(fermionGramDet h g f) = fermionGramDet h f g
  simp only [fermionExteriorInner, fermionDualMapExt_ιMulti,
             exteriorPower.pairingDual_ιMulti_ιMulti, innerₛₗ_apply_apply]
  -- Goal: star(det(⟨g_j, f_i⟩)) = fermionGramDet h f g
  rw [fermionGramDet_transpose_eq, fermionGramDet_conj]

open scoped ComplexOrder in
/-- **Partial result** (PART C generator case, needed for full `re_inner_nonneg`):
    On a generator `x = ιMulti f`, the fermion self-inner product has
    non-negative real part: `0 ≤ Re ⟨ιMulti f, ιMulti f⟩`.

    Proof: `⟨ιMulti f, ιMulti f⟩ = fermionGramDet h f f = det(gram ℂ f)`, and the
    Gram matrix is positive semi-definite with real non-negative determinant. -/
private lemma fermion_re_inner_nonneg_ιMulti (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : Fin n → h) :
    0 ≤ Complex.re (fermionExteriorInner h (exteriorPower.ιMulti ℂ n f)
        (exteriorPower.ιMulti ℂ n f)) := by
  -- Rewrite inner product as fermionGramDet h f f = det(gram ℂ f)
  rw [fermionExteriorInner_ιMulti]
  -- fermionGramDet h f f = det(Matrix.of (fun i j => ⟨f_i, f_j⟩)) = det(Matrix.gram ℂ f)
  have hgram : fermionGramDet h f f = Matrix.det (Matrix.gram ℂ f) := by
    simp only [fermionGramDet, Matrix.gram]
  rw [hgram]
  -- Matrix.gram ℂ f is PosSemidef → det is ≥ 0 (in ℂ with ComplexOrder).
  -- det : ℂ and we need Re(det) ≥ 0. PosSemidef.det_nonneg gives det ≥ 0 in ℂ with
  -- ComplexOrder, which entails Re ≥ 0.
  have hPSD : (Matrix.gram ℂ f).PosSemidef := Matrix.posSemidef_gram ℂ f
  have hdet : 0 ≤ (Matrix.gram ℂ f).det := hPSD.det_nonneg
  -- hdet : (0 : ℂ) ≤ det, which in ComplexOrder means Re ≥ 0 and Im = 0.
  exact (Complex.le_def.mp hdet).1

/-- Derived: `fermionDualMapExt h 0 = 0`, from additivity (`fermionDualMapExt_add`). -/
private lemma fermionDualMapExt_zero (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} :
    fermionDualMapExt h (0 : ⋀[ℂ]^n h) = 0 := by
  have hadd := fermionDualMapExt_add h (0 : ⋀[ℂ]^n h) 0
  -- hadd: FDME(0+0) = FDME 0 + FDME 0
  rw [zero_add] at hadd
  -- hadd: FDME 0 = FDME 0 + FDME 0
  -- So: FDME 0 = 0 by subtracting from both sides
  have h1 : fermionDualMapExt h (0 : ⋀[ℂ]^n h) +
            (- fermionDualMapExt h (0 : ⋀[ℂ]^n h)) =
            (fermionDualMapExt h (0 : ⋀[ℂ]^n h) +
             fermionDualMapExt h (0 : ⋀[ℂ]^n h)) +
            (- fermionDualMapExt h (0 : ⋀[ℂ]^n h)) := by
    rw [← hadd]
  rw [add_neg_cancel, add_assoc, add_neg_cancel, add_zero] at h1
  exact h1.symm

/-- Helper lemma: the "inner-equation" at the core of `conj_inner_symm` holds for
    all x, y in the exterior power. This says
    `star(pairingDual(fermionDualMapExt x) y) = pairingDual(fermionDualMapExt y) x`
    for all x, y ∈ ⋀^n h.
    Proof by double span-induction on x and y, reducing to generators where it
    follows from `fermionGramDet_conj`. -/
private lemma fermion_pairingDual_conj (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x y : ⋀[ℂ]^n h) :
    starRingEnd ℂ
        (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x) y) =
    exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y) x := by
  -- Goal shape: star(pairingDual(FDME x) y) = pairingDual(FDME y) x
  -- Use span_induction₂ over ⋀^n h = span {ιMulti f : f : Fin n → h}
  have hx_mem : x ∈ Submodule.span ℂ (Set.range (exteriorPower.ιMulti ℂ n (M := h))) := by
    rw [exteriorPower.ιMulti_span]
    trivial
  have hy_mem : y ∈ Submodule.span ℂ (Set.range (exteriorPower.ιMulti ℂ n (M := h))) := by
    rw [exteriorPower.ιMulti_span]
    trivial
  -- Define the binary predicate
  refine Submodule.span_induction₂
    (p := fun x y _ _ =>
      starRingEnd ℂ
          (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x) y) =
      exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y) x)
    ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx_mem hy_mem
  · -- mem_mem: x = ιMulti f, y = ιMulti g
    rintro _ _ ⟨f, rfl⟩ ⟨g, rfl⟩
    -- Goal: star(pairingDual(FDME(ιMulti f)) (ιMulti g)) = pairingDual(FDME(ιMulti g)) (ιMulti f)
    rw [fermionDualMapExt_ιMulti, fermionDualMapExt_ιMulti]
    rw [exteriorPower.pairingDual_ιMulti_ιMulti,
        exteriorPower.pairingDual_ιMulti_ιMulti]
    -- Goal: star(det(⟨f_j, g_i⟩)) = det(⟨g_j, f_i⟩) (via innerₛₗ_apply_apply simp)
    simp only [innerₛₗ_apply_apply]
    -- Rewrite both dets in terms of fermionGramDet
    rw [fermionGramDet_transpose_eq, fermionGramDet_transpose_eq, fermionGramDet_conj]
  · -- zero_left: x = 0
    intro y _
    simp [fermionDualMapExt_zero]
  · -- zero_right: y = 0
    intro x _
    simp [fermionDualMapExt_zero]
  · -- add_left: (x₁ + x₂) case
    -- Goal: star(pairingDual(FDME(x₁+x₂)) y) = pairingDual(FDME y) (x₁+x₂)
    intro x₁ x₂ y _ _ _ ih₁ ih₂
    -- RHS: pairingDual(FDME y) (x₁ + x₂) = pairingDual(FDME y) x₁ + pairingDual(FDME y) x₂
    -- LHS: pairingDual(FDME(x₁+x₂)) y = pairingDual(FDME x₁ + FDME x₂) y
    --    = pairingDual(FDME x₁) y + pairingDual(FDME x₂) y
    rw [fermionDualMapExt_add]
    rw [show exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x₁ + fermionDualMapExt h x₂)
          = exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x₁) +
            exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x₂)
        from map_add _ _ _]
    rw [LinearMap.add_apply]
    rw [map_add (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y)) x₁ x₂]
    rw [map_add (starRingEnd ℂ), ih₁, ih₂]
  · -- add_right: (y₁ + y₂) case
    intro x y₁ y₂ _ _ _ ih₁ ih₂
    -- LHS: star(pairingDual(FDME x)(y₁+y₂)) = star(p(FDME x)y₁ + p(FDME x)y₂)
    -- RHS: pairingDual(FDME(y₁+y₂)) x = pairingDual(FDME y₁ + FDME y₂) x
    --    = pairingDual(FDME y₁) x + pairingDual(FDME y₂) x
    rw [map_add (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x)) y₁ y₂]
    rw [map_add (starRingEnd ℂ), ih₁, ih₂]
    rw [fermionDualMapExt_add]
    rw [show exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y₁ + fermionDualMapExt h y₂)
          = exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y₁) +
            exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y₂)
        from map_add _ _ _]
    rw [LinearMap.add_apply]
  · -- smul_left: (r • x) case
    intro r x y _ _ ih
    rw [fermionDualMapExt_smul]
    -- LHS: star(pairingDual(star(r) • FDME x) y) = star(star(r) * pairingDual(FDME x) y)
    --    = r * star(pairingDual(FDME x) y)
    -- RHS: pairingDual(FDME y)(r • x) = r * pairingDual(FDME y) x
    rw [show exteriorPower.pairingDual ℂ h n (starRingEnd ℂ r • fermionDualMapExt h x)
          = starRingEnd ℂ r • exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x)
        from map_smul _ _ _]
    rw [LinearMap.smul_apply, smul_eq_mul, map_mul, RCLike.conj_conj]
    rw [map_smul (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y)) r x, smul_eq_mul, ih]
  · -- smul_right: (r • y) case
    intro r x y _ _ ih
    -- LHS: star(pairingDual(FDME x) (r • y)) = star(r * pairingDual(FDME x) y)
    --    = star(r) * star(pairingDual(FDME x) y)
    -- RHS: pairingDual(FDME(r • y)) x = pairingDual(star(r) • FDME y) x
    --    = star(r) * pairingDual(FDME y) x
    rw [map_smul (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h x)) r y, smul_eq_mul, map_mul]
    rw [fermionDualMapExt_smul]
    rw [show exteriorPower.pairingDual ℂ h n (starRingEnd ℂ r • fermionDualMapExt h y)
          = starRingEnd ℂ r • exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y)
        from map_smul _ _ _]
    rw [LinearMap.smul_apply, smul_eq_mul, ih]

/-! ### Sesquilinearity of `fermionExteriorInner` (session 232)

Standalone lemmas for the sesquilinear structure of `fermionExteriorInner`, so
we can invoke them before `fermionSectorCore` is constructed. These are exactly
the same facts that appear as fields of `fermionSectorCore` but stated as
separate lemmas to avoid circular dependencies. -/

/-- `fermionExteriorInner` is additive in the first argument. -/
private lemma fermionExteriorInner_add_left
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (x y z : ⋀[ℂ]^n h) :
    fermionExteriorInner h (x + y) z =
      fermionExteriorInner h x z + fermionExteriorInner h y z := by
  simp only [fermionExteriorInner]
  rw [map_add (exteriorPower.pairingDual ℂ h n (fermionDualMapExt h z)) x y,
      map_add (starRingEnd ℂ)]

/-- `fermionExteriorInner` is conjugate-linear in the first argument. -/
private lemma fermionExteriorInner_smul_left
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (c : ℂ) (x y : ⋀[ℂ]^n h) :
    fermionExteriorInner h (c • x) y =
      starRingEnd ℂ c * fermionExteriorInner h x y := by
  simp only [fermionExteriorInner]
  rw [(exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y)).map_smul c x,
      smul_eq_mul, map_mul]

/-- `fermionExteriorInner` is additive in the second argument. -/
private lemma fermionExteriorInner_add_right
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (x y z : ⋀[ℂ]^n h) :
    fermionExteriorInner h x (y + z) =
      fermionExteriorInner h x y + fermionExteriorInner h x z := by
  simp only [fermionExteriorInner]
  rw [fermionDualMapExt_add,
      show exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y + fermionDualMapExt h z)
          = exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y) +
            exteriorPower.pairingDual ℂ h n (fermionDualMapExt h z)
        from map_add _ _ _,
      LinearMap.add_apply, map_add (starRingEnd ℂ)]

/-- `fermionExteriorInner` is linear in the second argument. -/
private lemma fermionExteriorInner_smul_right
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (c : ℂ) (x y : ⋀[ℂ]^n h) :
    fermionExteriorInner h x (c • y) = c * fermionExteriorInner h x y := by
  simp only [fermionExteriorInner]
  rw [fermionDualMapExt_smul,
      show exteriorPower.pairingDual ℂ h n (starRingEnd ℂ c • fermionDualMapExt h y)
          = starRingEnd ℂ c • exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y)
        from map_smul _ _ _,
      LinearMap.smul_apply, smul_eq_mul, map_mul, RCLike.conj_conj]

/-- `fermionExteriorInner` distributes over Finset sums in the first argument. -/
private lemma fermionExteriorInner_sum_left
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    {ι : Type*} [DecidableEq ι] (s : Finset ι) (f : ι → ⋀[ℂ]^n h) (z : ⋀[ℂ]^n h) :
    fermionExteriorInner h (∑ i ∈ s, f i) z =
      ∑ i ∈ s, fermionExteriorInner h (f i) z := by
  induction s using Finset.induction_on with
  | empty =>
    simp only [Finset.sum_empty]
    show fermionExteriorInner h (0 : ⋀[ℂ]^n h) z = 0
    simp only [fermionExteriorInner, fermionDualMapExt_zero, map_zero,
               LinearMap.zero_apply]
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, fermionExteriorInner_add_left, ih, Finset.sum_insert ha]

/-- `fermionExteriorInner` distributes over Finset sums in the second argument. -/
private lemma fermionExteriorInner_sum_right
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    {ι : Type*} [DecidableEq ι] (s : Finset ι) (x : ⋀[ℂ]^n h) (f : ι → ⋀[ℂ]^n h) :
    fermionExteriorInner h x (∑ i ∈ s, f i) =
      ∑ i ∈ s, fermionExteriorInner h x (f i) := by
  induction s using Finset.induction_on with
  | empty =>
    simp only [Finset.sum_empty]
    show fermionExteriorInner h x (0 : ⋀[ℂ]^n h) = 0
    simp only [fermionExteriorInner, fermionDualMapExt_zero, map_zero,
               LinearMap.zero_apply]
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, fermionExteriorInner_add_right, ih, Finset.sum_insert ha]

/-- `fermionGramDet h f g = ∑_ρ sign(ρ) * ∏_k ⟨f k, g (ρ k)⟩`. This is the
    "quadForm-aligned" form, equivalent to `det(M)` via the σ ↔ σ⁻¹ reindex. -/
private lemma fermionGramDet_eq_sum_sign_prod
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    {n : ℕ} (f g : Fin n → h) :
    fermionGramDet h f g = ∑ ρ : Equiv.Perm (Fin n),
      ((Equiv.Perm.sign ρ : ℤ) : ℂ) * ∏ k : Fin n, @inner ℂ h _ (f k) (g (ρ k)) := by
  -- det(M) = ∑_σ sign(σ) * ∏_i M (σ i) i where M i j = ⟨f i, g j⟩.
  -- So det = ∑_σ sign(σ) * ∏_i ⟨f (σ i), g i⟩.
  -- Reindex σ ↦ σ⁻¹ via Equiv.inv, using sign(σ⁻¹) = sign(σ).
  simp only [fermionGramDet, Matrix.det_apply', Matrix.of_apply]
  rw [← Equiv.sum_comp (Equiv.inv (Equiv.Perm (Fin n)))]
  refine Finset.sum_congr rfl fun σ _ => ?_
  simp only [Equiv.inv_apply, Equiv.Perm.sign_inv]
  -- Goal: sign(σ) * ∏ i, ⟨f (σ⁻¹ i), g i⟩ = sign(σ) * ∏ k, ⟨f k, g (σ k)⟩.
  -- The product reindexes via i = σ k (so k = σ⁻¹ i).
  congr 1
  -- Goal: ∏ i, ⟨f (σ⁻¹ i), g i⟩ = ∏ k, ⟨f k, g (σ k)⟩.
  rw [← Equiv.prod_comp σ]
  -- After reindex i = σ k: ∏ k, ⟨f (σ⁻¹ (σ k)), g (σ k)⟩ = ∏ k, ⟨f k, g (σ k)⟩.
  refine Finset.prod_congr rfl fun k _ => ?_
  congr 1
  exact congr_arg f (Equiv.symm_apply_apply σ k)

/-- Absolute-value bound on the Gram determinant: `fermionGramDet` is bounded by `n!`
    times the product of norms of its two factor sequences.

    Proof: triangle inequality on the `n!` permutation summands (the signs `±1` from
    `Equiv.Perm.sign` cancel out under `‖·‖`), then Cauchy-Schwarz
    (`norm_inner_le_norm`) on each of the `n` inner-product factors inside a summand,
    then reindexing `∏ i, ‖g (ρ i)‖ = ∏ i, ‖g i‖` via the permutation.

    This is the fermionic analogue of `bosonGramPerm_abs_le` (session 318) and
    is the Rung 1 step toward retiring `fermionicCreationComponent_bounded_axiom`
    (session 331 hand-prove ladder, mirroring session 322 for the Boson side).
    The constant `n!` is loose by a factor of `n!` versus the optimal Hadamard
    bound `∏ ‖f_i‖ · ∏ ‖g_i‖`, but sufficient for boundedness once lifted to
    general elements.

    Reference: Reed & Simon, *Methods of Modern Mathematical Physics II:
    Fourier Analysis, Self-Adjointness*, §X.7 (Antisymmetric Fock Space). -/
private lemma fermionGramDet_abs_le (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f g : Fin n → h) :
    ‖fermionGramDet h f g‖ ≤ (n.factorial : ℝ) * (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
  -- Each summand `sign(ρ) * ∏ i, ⟨f i, g (ρ i)⟩` is bounded by `(∏ ‖f‖) * (∏ ‖g‖)`
  -- via Cauchy-Schwarz per factor + permutation-invariance of the second product +
  -- the sign having absolute value 1.
  have hSummand : ∀ ρ : Equiv.Perm (Fin n),
      ‖((Equiv.Perm.sign ρ : ℤ) : ℂ) * ∏ i, @inner ℂ h _ (f i) (g (ρ i))‖ ≤
        (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
    intro ρ
    -- ‖sign(ρ) * ∏‖ = ‖sign(ρ)‖ * ‖∏‖ = 1 * ‖∏‖ since sign(ρ) ∈ {±1}.
    rw [norm_mul]
    have hsign : ‖((Equiv.Perm.sign ρ : ℤ) : ℂ)‖ = 1 := by
      rcases Int.units_eq_one_or (Equiv.Perm.sign ρ) with hs | hs
      · simp [hs]
      · simp [hs]
    rw [hsign, one_mul]
    calc ‖∏ i, @inner ℂ h _ (f i) (g (ρ i))‖
        = ∏ i, ‖@inner ℂ h _ (f i) (g (ρ i))‖ := norm_prod _ _
      _ ≤ ∏ i, ‖f i‖ * ‖g (ρ i)‖ :=
          Finset.prod_le_prod₀ (fun _ _ => norm_nonneg _)
            (fun _ _ => norm_inner_le_norm _ _)
      _ = (∏ i, ‖f i‖) * (∏ i, ‖g (ρ i)‖) := Finset.prod_mul_distrib
      _ = (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
          congr 1
          exact Fintype.prod_equiv ρ (fun i => ‖g (ρ i)‖) (fun i => ‖g i‖)
            (fun _ => rfl)
  -- Triangle inequality on the sum + constant-bound + n! count.
  calc ‖fermionGramDet h f g‖
      = ‖∑ ρ : Equiv.Perm (Fin n),
          ((Equiv.Perm.sign ρ : ℤ) : ℂ) * ∏ i, @inner ℂ h _ (f i) (g (ρ i))‖ := by
            rw [fermionGramDet_eq_sum_sign_prod]
    _ ≤ ∑ ρ : Equiv.Perm (Fin n),
          ‖((Equiv.Perm.sign ρ : ℤ) : ℂ) * ∏ i, @inner ℂ h _ (f i) (g (ρ i))‖ :=
          norm_sum_le _ _
    _ ≤ ∑ _ρ : Equiv.Perm (Fin n), (∏ i, ‖f i‖) * (∏ i, ‖g i‖) :=
          Finset.sum_le_sum (fun ρ _ => hSummand ρ)
    _ = (n.factorial : ℝ) * (∏ i, ‖f i‖) * (∏ i, ‖g i‖) := by
          rw [Finset.sum_const, Finset.card_univ, Fintype.card_perm, Fintype.card_fin,
              nsmul_eq_mul]
          ring

/-- Helper: the self-inner-product `fermionExteriorInner h x x`, when `x` is
    expanded via sesquilinearity over a Finsupp representation
    `x = ∑_{f ∈ S} c f • ιMulti f`, equals the explicit quadratic form
    `∑_{i,j ∈ S} star(c i) * c j * fermionGramDet h i j`.

    Used in the main `fermionExteriorInner_self_re_nonneg` proof. -/
private lemma fermionExteriorInner_self_expand
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (c : (Fin n → h) →₀ ℂ) :
    fermionExteriorInner h (c.sum (fun f a => a • exteriorPower.ιMulti ℂ n f))
        (c.sum (fun f a => a • exteriorPower.ιMulti ℂ n f)) =
      ∑ i ∈ c.support, ∑ j ∈ c.support,
        starRingEnd ℂ (c i) * c j * fermionGramDet h i j := by
  classical
  set S := c.support
  rw [Finsupp.sum]
  rw [fermionExteriorInner_sum_left]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [fermionExteriorInner_sum_right]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [fermionExteriorInner_smul_left, fermionExteriorInner_smul_right,
      fermionExteriorInner_ιMulti]
  ring

/-- **Fermion positivity (session 232)**: for any `x : ⋀[ℂ]^n h`,
    `0 ≤ Re(fermionExteriorInner h x x)`.

    Proof: express `x = Σ_{f ∈ c.support} c(f) • ιMulti f` via
    `Finsupp.mem_span_range_iff_exists_finsupp` + `ιMulti_span`. Expand
    `⟨x,x⟩` via sesquilinearity helpers to a double sum involving
    `fermionGramDet h fᵢ fⱼ`. Apply the Fintype-indexed quadratic form
    theorem from `PhysProof.Mathlib.IteratedTensor`. -/
private lemma fermionExteriorInner_self_re_nonneg
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (x : ⋀[ℂ]^n h) :
    0 ≤ Complex.re (fermionExteriorInner h x x) := by
  classical
  -- Step 1: Get Finsupp representation x = Σ_{f ∈ c.support} c(f) • ιMulti f
  have hmem : x ∈ Submodule.span ℂ (Set.range (exteriorPower.ιMulti ℂ n (M := h))) := by
    rw [exteriorPower.ιMulti_span]; exact Submodule.mem_top
  obtain ⟨c, hc⟩ := Finsupp.mem_span_range_iff_exists_finsupp.mp hmem
  -- Step 2: Rewrite + expand via sesquilinearity.
  rw [← hc, fermionExteriorInner_self_expand]
  set S := c.support
  -- Goal: 0 ≤ Re(∑ i ∈ S, ∑ j ∈ S, star(c i) * c j * fermionGramDet h i j)
  -- Step 3: Convert to Fintype-indexed sum over subtype ↥S.
  rw [show ∑ i ∈ S, ∑ j ∈ S,
        starRingEnd ℂ (c i) * c j * fermionGramDet h i j =
      ∑ i : S, ∑ j : S,
        starRingEnd ℂ (c i.val) * c j.val * fermionGramDet h i.val j.val from by
    rw [← Finset.sum_attach S (fun i =>
          ∑ j ∈ S, starRingEnd ℂ (c i) * c j * fermionGramDet h i j)]
    refine Finset.sum_congr rfl fun i _ => ?_
    exact (Finset.sum_attach S (fun j =>
      starRingEnd ℂ (c i.val) * c j * fermionGramDet h i.val j)).symm]
  -- Step 4: Substitute fermionGramDet with its quadForm-aligned form.
  simp_rw [fermionGramDet_eq_sum_sign_prod]
  -- Step 5: Apply fermionGramDet_quadForm_fintype_re_nonneg (has N factor).
  set N : ℕ := Fintype.card (Equiv.Perm (Fin n))
  have hN_pos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast Fintype.card_pos
  have h_fintype := PhysProof.fermionGramDet_quadForm_fintype_re_nonneg ℂ h
    (α := S) (n := n)
    (f := fun i => (i.val : Fin n → h))
    (c := fun i => c i.val)
  -- h_fintype has: 0 ≤ Re(N * ∑ i j, (star (c i.val) * c j.val) * inner-prod).
  -- Our goal (after simp_rw): 0 ≤ Re(∑ i j, starRingEnd(c i.val) * c j.val * inner-prod).
  -- starRingEnd ℂ = star for ℂ. Match by reassoc, then use hN to divide.
  have h_Q_eq :
      ∑ i : S, ∑ j : S, starRingEnd ℂ (c i.val) * c j.val *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : ℂ) *
            ∏ k : Fin n, @inner ℂ h _ (i.val k) (j.val (ρ k)) =
      ∑ i : S, ∑ j : S, (star (c i.val) * c j.val) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : ℂ) *
            ∏ k : Fin n, @inner ℂ h _ (i.val k) (j.val (ρ k)) := by
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [starRingEnd_apply, mul_assoc]
  rw [h_Q_eq]
  -- h_fintype's Re(N * Y) where Y matches our goal's content.
  set Y : ℂ := ∑ i : S, ∑ j : S, (star (c i.val) * c j.val) *
      ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : ℂ) *
        ∏ k : Fin n, @inner ℂ h _ (i.val k) (j.val (ρ k))
  -- h_fintype : 0 ≤ Re((N : ℂ) * Y). Re is real-linear: Re(N * Y) = N * Re(Y).
  -- Goal after set Y: 0 ≤ Re(Y).
  have h_mulRe : RCLike.re ((N : ℂ) * Y) = (N : ℝ) * Complex.re Y := by
    show Complex.re ((N : ℂ) * Y) = _
    rw [Complex.mul_re]; simp
  rw [h_mulRe] at h_fintype
  -- h_fintype : 0 ≤ N * Re Y. Divide by N > 0.
  exact nonneg_of_mul_nonneg_right h_fintype hN_pos

/-- **Definiteness of the Gram-determinant inner product on `⋀[ℂ]^n h`
    (session 233):**

    If `fermionExteriorInner h x x = 0` then `x = 0`. Combines the Finsupp
    expansion `fermionExteriorInner_self_expand` (session 232) with
    `exterior_gramDet_quadForm_definite`: the Gram-determinant quadratic form
    has trivial kernel in the exterior power. That fact was a Mathlib-debt axiom
    when this lemma was written (session 233); it has been a theorem in
    `PhysProof/Axioms/MathLibDebt.lean` since session 253, resting on a helper
    axiom (`antiExtLift_injective`) until that was proved in session 333. -/
private lemma fermion_definite (h : Type u)
    [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (x : ⋀[ℂ]^n h) :
    fermionExteriorInner h x x = 0 → x = 0 := by
  classical
  intro hx
  -- Step 1: Get Finsupp representation x = Σ_{f ∈ c.support} c(f) • ιMulti f
  have hmem : x ∈ Submodule.span ℂ
      (Set.range (exteriorPower.ιMulti ℂ n (M := h))) := by
    rw [exteriorPower.ιMulti_span]; exact Submodule.mem_top
  obtain ⟨c, hc⟩ := Finsupp.mem_span_range_iff_exists_finsupp.mp hmem
  -- Step 2: Rewrite goal and hypothesis using the Finsupp representation.
  rw [← hc]
  rw [← hc] at hx
  rw [fermionExteriorInner_self_expand] at hx
  -- hx : ∑ i ∈ S, ∑ j ∈ S, star(c i) * c j * fermionGramDet h i j = 0
  set S := c.support with hS
  -- Unfold fermionGramDet into Matrix.det form (matching the theorem statement).
  have h_fg_unfold :
      ∀ f g : Fin n → h, fermionGramDet h f g =
        Matrix.det (Matrix.of (fun p q : Fin n => @inner ℂ h _ (f p) (g q))) :=
    fun _ _ => rfl
  simp_rw [h_fg_unfold] at hx
  -- Step 3: Convert Finset.sum over S to Fintype.sum over ↥S.
  rw [Finsupp.sum]
  rw [show (∑ f ∈ S, c f • exteriorPower.ιMulti ℂ n f) =
      ∑ i : S, c i.val • exteriorPower.ιMulti ℂ n i.val from
    (Finset.sum_attach S
      (fun f => c f • exteriorPower.ιMulti ℂ n f)).symm]
  -- Step 4: Refactor hx similarly.
  have h_refactor :
      (∑ i ∈ S, ∑ j ∈ S, starRingEnd ℂ (c i) * c j *
          Matrix.det (Matrix.of
            (fun p q : Fin n => @inner ℂ h _ (i p) (j q)))) =
      (∑ i : S, ∑ j : S, starRingEnd ℂ (c i.val) * c j.val *
          Matrix.det (Matrix.of
            (fun p q : Fin n => @inner ℂ h _ (i.val p) (j.val q)))) := by
    rw [← Finset.sum_attach S
      (fun i => ∑ j ∈ S, starRingEnd ℂ (c i) * c j *
        Matrix.det (Matrix.of
          (fun p q : Fin n => @inner ℂ h _ (i p) (j q))))]
    refine Finset.sum_congr rfl fun i _ => ?_
    exact (Finset.sum_attach S
      (fun j => starRingEnd ℂ (c i.val) * c j *
        Matrix.det (Matrix.of
          (fun p q : Fin n => @inner ℂ h _ (i.val p) (j q))))).symm
  rw [h_refactor] at hx
  -- Step 5: Apply `exterior_gramDet_quadForm_definite` with α = ↥S.
  exact PhysProof.Axioms.exterior_gramDet_quadForm_definite h
    (f := fun i : S => (i.val : Fin n → h))
    (c := fun i : S => c i.val) hx

/-- The `InnerProductSpace.Core` for the n-particle fermionic sector `Λ^n h`.
    Inner product: `⟨f₁∧...∧fₙ, g₁∧...∧gₙ⟩ = det(⟨fᵢ,gⱼ⟩)` (Gram determinant).
    `inner`, `add_left`, `smul_left` are sorry-free and, since session 919, axiom-free
    (`fermionDualMapExt` is constructed, no longer axiomatized).
    `conj_inner_symm` uses `det_conjTranspose`.
    `re_inner_nonneg` follows from `fermionExteriorInner_self_re_nonneg` (session 232).
    `definite` PROVED (session 233) via `fermion_definite` +
    `exterior_gramDet_quadForm_definite` (a Mathlib-debt axiom in session 233; a theorem
    since session 253, free of its last helper axiom since session 333). -/
private noncomputable def fermionSectorCore (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] (n : ℕ) :
    let _acg : AddCommGroup (FermionNParticleSpaceAlg h n) :=
      show AddCommGroup ↥(⋀[ℂ]^n h) from inferInstance
    let _mod : @Module ℂ (FermionNParticleSpaceAlg h n) Complex.instSemiring _acg.toAddCommMonoid :=
      show @Module ℂ ↥(⋀[ℂ]^n h) Complex.instSemiring _acg.toAddCommMonoid from Submodule.module _
    @InnerProductSpace.Core ℂ (FermionNParticleSpaceAlg h n) _ _acg _mod :=
  let _acg : AddCommGroup (FermionNParticleSpaceAlg h n) :=
    show AddCommGroup ↥(⋀[ℂ]^n h) from inferInstance
  let _mod : @Module ℂ (FermionNParticleSpaceAlg h n) Complex.instSemiring _acg.toAddCommMonoid :=
    show @Module ℂ ↥(⋀[ℂ]^n h) Complex.instSemiring _acg.toAddCommMonoid from Submodule.module _
  {
  inner := fermionExteriorInner h
  conj_inner_symm := fun x y => by
    -- Goal: star(fermionExteriorInner h y x) = fermionExteriorInner h x y
    -- Unfold: star(star(pairingDual(FDME x) y)) = star(pairingDual(FDME y) x)
    -- After RCLike.conj_conj: pairingDual(FDME x) y = star(pairingDual(FDME y) x)
    -- Which is the starred form of fermion_pairingDual_conj y x.
    show starRingEnd ℂ (fermionExteriorInner h y x) = fermionExteriorInner h x y
    simp only [fermionExteriorInner]
    rw [RCLike.conj_conj]
    -- Goal: pairingDual(FDME x) y = star(pairingDual(FDME y) x)
    exact (fermion_pairingDual_conj h y x).symm
  re_inner_nonneg := fermionExteriorInner_self_re_nonneg h
  -- PROVED (session 232): via Finsupp expansion + fermionGramDet_quadForm_fintype_re_nonneg.
  -- Bridge: fermionGramDet_eq_sum_sign_prod (σ ↔ σ⁻¹ reindex of det_apply).
  definite := fun x => fermion_definite h x
  -- PROVED (session 233): via `fermion_definite` +
  -- `exterior_gramDet_quadForm_definite` (a Mathlib-debt axiom then, a theorem since s253).
  add_left := fun x y z =>
    -- fermionExteriorInner (x + y) z = conj(L(x+y)) = conj(L(x) + L(y))
    -- = conj(L(x)) + conj(L(y)) = inner x z + inner y z
    -- where L = pairingDual(Θ z). Linearity of L + additivity of conj.
    map_add (starRingEnd ℂ) _ _ ▸
      congr_arg (starRingEnd ℂ)
        ((exteriorPower.pairingDual ℂ h n (fermionDualMapExt h z)).map_add x y)
  smul_left := fun x y r =>
    -- fermionExteriorInner (r • x) y = conj(L(r•x)) = conj(r * L(x))
    -- = conj(r) * conj(L(x)) = conj(r) * inner x y
    map_mul (starRingEnd ℂ) _ _ ▸
      congr_arg (starRingEnd ℂ)
        (((exteriorPower.pairingDual ℂ h n (fermionDualMapExt h y)).map_smul r x).trans
          (smul_eq_mul r _))
  }

/-- Norm on the n-particle fermionic space, induced from h. -/
noncomputable instance FermionNParticleSpaceAlg.instNormedAddCommGroup
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (FermionNParticleSpaceAlg h n) :=
  -- Use InnerProductSpace.Core.toNormedAddCommGroup so that the underlying AddCommGroup
  -- and Module are definitionally equal to the Submodule's concrete algebraic instances.
  -- This resolves the instance diamond that previously blocked fermionicCreationComponent
  -- map_add' and map_smul'. The inner product Core is fully proved
  -- (fermionSectorCore; prose corrected s797 — this line said "sorry'd").
  let _acg : AddCommGroup (FermionNParticleSpaceAlg h n) :=
    show AddCommGroup ↥(⋀[ℂ]^n h) from inferInstance
  let _mod : @Module ℂ (FermionNParticleSpaceAlg h n) Complex.instSemiring _acg.toAddCommMonoid :=
    show @Module ℂ ↥(⋀[ℂ]^n h) Complex.instSemiring _acg.toAddCommMonoid from Submodule.module _
  @InnerProductSpace.Core.toNormedAddCommGroup ℂ (FermionNParticleSpaceAlg h n) _ _acg _mod
    (fermionSectorCore h n)

/-- Inner product on the n-particle fermionic space.
    Built from the SAME Core as instNormedAddCommGroup using InnerProductSpace.ofCore.
    This eliminates 6 redundant sorrys: all fields come from the single fermionSectorCore. -/
noncomputable instance FermionNParticleSpaceAlg.instInnerProductSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (FermionNParticleSpaceAlg h n) :=
  let _acg : AddCommGroup (FermionNParticleSpaceAlg h n) :=
    show AddCommGroup ↥(⋀[ℂ]^n h) from inferInstance
  let _mod : @Module ℂ (FermionNParticleSpaceAlg h n) Complex.instSemiring _acg.toAddCommMonoid :=
    show @Module ℂ ↥(⋀[ℂ]^n h) Complex.instSemiring _acg.toAddCommMonoid from Submodule.module _
  @InnerProductSpace.ofCore ℂ (FermionNParticleSpaceAlg h n) _ _acg _mod
    (fermionSectorCore h n).toCore

-- Session 329 Commit 3: the orphan `FermionNParticleSpaceAlg.instCompleteSpace`
-- false-statement sorry was deleted along with its session-268/269 planning
-- block. The completion-typed public `FermionNParticleSpace` defined just below
-- carries a genuine `CompleteSpace` instance via `UniformSpace.Completion`.

/-! ### Public fermionic n-particle space (Hilbert completion, session 328 Commit 1)

Fermionic analogue of the Boson case above. The algebraic `⋀[ℂ]^n h` is
genuinely incomplete (its `CompleteSpace` is provably false for infinite-dim `h`
— Cauchy sequence `xₖ = Σ_{0 ≤ n < m ≤ k} (1/(n+m)!) · eₙ ∧ eₘ ∈ ⋀[ℂ]^2 h` has
unbounded exterior-tensor rank in the limit). The *true* Reed-Simon n-particle
fermionic Hilbert space is the **Hilbert-space completion** of the algebraic
exterior power.

`FermionNParticleSpace h n := HilbertExteriorPower (FermionNParticleSpaceAlg h n)`
is the completion of `⋀[ℂ]^n h` under its inner-product norm. All four
analytic instances follow via `inferInstance` from
`PhysProof/Mathlib/HilbertTensorProduct.lean`. -/

/-- The n-particle fermionic Hilbert space, defined as the **Hilbert-space
    completion** of the algebraic exterior power.

    Concretely:
    `FermionNParticleSpace h n := HilbertExteriorPower (FermionNParticleSpaceAlg h n)`
    which unfolds to `UniformSpace.Completion ↥(⋀[ℂ]^n h)`.

    All four analytic instances (`UniformSpace`, `NormedAddCommGroup`,
    `InnerProductSpace ℂ`, `CompleteSpace`) derive via `inferInstance` from
    the wrapper. No sorrys, no axioms.

    Reference: Reed & Simon Vol. II, Ch. X.7 (antisymmetric Fock space). -/
def FermionNParticleSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : Type u :=
  PhysProof.Mathlib.HilbertExteriorPower (FermionNParticleSpaceAlg h n)

noncomputable instance FermionNParticleSpace.instUniformSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    UniformSpace (FermionNParticleSpace h n) :=
  inferInstanceAs (UniformSpace (PhysProof.Mathlib.HilbertExteriorPower _))

noncomputable instance FermionNParticleSpace.instNormedAddCommGroup
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    NormedAddCommGroup (FermionNParticleSpace h n) :=
  inferInstanceAs (NormedAddCommGroup (PhysProof.Mathlib.HilbertExteriorPower _))

noncomputable instance FermionNParticleSpace.instInnerProductSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    InnerProductSpace ℂ (FermionNParticleSpace h n) :=
  inferInstanceAs (InnerProductSpace ℂ (PhysProof.Mathlib.HilbertExteriorPower _))

noncomputable instance FermionNParticleSpace.instCompleteSpace
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] (n : ℕ) :
    CompleteSpace (FermionNParticleSpace h n) :=
  inferInstanceAs (CompleteSpace (PhysProof.Mathlib.HilbertExteriorPower _))

/-! ### Bosonic Fock space -/

/-- The bosonic Fock space over one-particle space h.

    F_+(h) = ⊕_{n=0}^∞ S^n(h) = ℂ ⊕ h ⊕ S²(h) ⊕ S³(h) ⊕ ...

    Defined as the Hilbert-space direct sum (l² direct sum) of symmetric tensor
    powers of h. An element Ψ ∈ F_+(h) is a sequence (Ψ₀, Ψ₁, Ψ₂, ...) where
    Ψₙ ∈ S^n(h) and ∑ₙ ‖Ψₙ‖² < ∞.

    This is realized as `lp (fun n => BosonNParticleSpaceAlg h n) 2`, the Hilbert
    direct sum construction from Mathlib (`Analysis.InnerProductSpace.l2Space`),
    which gives a complete inner product space (Hilbert space) with inner product
    ⟨Ψ, Φ⟩ = ∑'ₙ ⟨Ψₙ, Φₙ⟩.

    The n-particle sector analytic instances (norm, inner product, completeness)
    are PROVED for the public completion type `BosonNParticleSpace` (genuine
    via `inferInstance` over `UniformSpace.Completion`, session 328).
    The Fock space instances follow from `lp`'s instances on this Hilbert-completion
    sequence.

    **Session 329 (Commit 2 of prop-2026-04-25-003).** `BoseFockSpace` now wraps
    `lp` over the **completion** type `BosonNParticleSpace h n` rather than the
    algebraic `BosonNParticleSpaceAlg h n`. Per `docs/FOCKSPACE-BLUEPRINT.md`
    this is the Reed-Simon Vol. II Ch. X.7 Hilbert direct sum.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def BoseFockSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] : Type u :=
  ↥(lp (fun n : ℕ => BosonNParticleSpace h n) 2)

namespace BoseFockSpace

-- Classical decidability is needed only for `creation` and `annihilation` below
-- (they use `dite` on `Memℓp component 2`, which is not decidable constructively).
-- All other definitions in this namespace are constructive.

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

/-- The 0-particle vacuum element of the algebraic symmetric power
    `Sym[ℂ]^0 h = BosonNParticleSpaceAlg h 0`. This is the symmetric tensor
    of the empty family, corresponding to `1 ∈ ℂ` under the canonical
    `S⁰(h) ≅ ℂ` isomorphism. -/
noncomputable def vacuumAlg : BosonNParticleSpaceAlg h 0 :=
  SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0

/-- The Fock vacuum |0⟩: the state with zero particles in every sector.

    Ω = (1, 0, 0, ...) where the n=0 component is 1 ∈ ℂ ≅ S⁰(h)
    embedded into the **completion** `BosonNParticleSpace h 0` via
    `UniformSpace.Completion.toComplL`, and all higher components are 0.

    The vacuum is the unique (up to phase) unit vector in F_+(h) that is
    annihilated by all annihilation operators: a(f)|0⟩ = 0 for all f ∈ h.

    **Session 329** (Commit 2 of `prop-2026-04-25-003`). The completion
    coercion `(↑) : Sym[ℂ]^0 h → Completion (Sym[ℂ]^0 h)` is the
    `UniformSpace.Completion.toComplL` isometric inclusion, which preserves
    norms. -/
noncomputable def vacuum : BoseFockSpace h :=
  -- Inject vacuumAlg into the Hilbert completion `BosonNParticleSpace h 0`
  -- via the canonical Completion coercion (an isometric embedding), then
  -- embed at index 0 of the lp direct sum.
  lp.single 2 0
    ((UniformSpace.Completion.toComplL :
        BosonNParticleSpaceAlg h 0 →L[ℂ] BosonNParticleSpace h 0) (vacuumAlg h))

/-- The norm of `vacuumAlg h` in the algebraic Sym⁰(h) is 1.
    This is the n=0 base computation. -/
private theorem vacuumAlg_norm : ‖vacuumAlg h‖ = 1 := by
  simp only [vacuumAlg]
  change Real.sqrt (RCLike.re (bosonSectorInner h 0
    (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0)
    (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0))) = 1
  change Real.sqrt (RCLike.re (bosonZeroInner h
    (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0)
    (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0))) = 1
  unfold bosonZeroInner
  rw [symZeroToℂ_tprod]
  simp [map_one, one_mul, RCLike.one_re, Real.sqrt_one]

/-- The Fock vacuum is a unit vector: ‖Ω‖ = 1.

The vacuum lives entirely in the n = 0 sector (the scalar component ℂ ≅ S⁰(h))
with value 1, so its norm is |1| = 1.

**Session 329** (Commit 2): the vacuum embeds via `Completion.toComplL`,
which is an isometric inclusion (`Completion.norm_coe`/`norm_toCompl`),
so the norm reduces to the algebraic `‖vacuumAlg h‖`. -/
theorem vacuum_norm : ‖BoseFockSpace.vacuum h‖ = 1 := by
  -- Step 1: Reduce Fock space norm to component norm via lp.single
  simp only [BoseFockSpace.vacuum]
  erw [lp.norm_single (show (0 : ENNReal) < 2 from by positivity)]
  -- Goal: ‖toComplL (vacuumAlg h)‖ = 1.
  -- toComplL is an isometric inclusion. Since it factors through the canonical
  -- coercion `(↑) : E → Completion E` (Completion.coe_toComplL), and
  -- Completion.norm_coe gives ‖↑x‖ = ‖x‖, we have ‖toComplL x‖ = ‖x‖.
  -- Reduce by direct simp on the components:
  rw [show ((UniformSpace.Completion.toComplL : BosonNParticleSpaceAlg h 0 →L[ℂ]
          BosonNParticleSpace h 0) (vacuumAlg h)) =
      ((vacuumAlg h : BosonNParticleSpaceAlg h 0) :
        UniformSpace.Completion (BosonNParticleSpaceAlg h 0)) from rfl]
  -- Now goal: ‖↑(vacuumAlg h)‖ = 1, with ↑ = UniformSpace.Completion.coe'
  exact (UniformSpace.Completion.norm_coe (vacuumAlg h)).trans (vacuumAlg_norm h)

/-! ### Helpers for creation/annihilation on symmetric powers -/

/-- Composing a function with a permutation σ on the tail of `Fin.cons f g` equals
composing `Fin.cons f g` with the lifted permutation `decomposeFin.symm (0, σ)` that
fixes 0 and permutes the tail. This is the key lemma for well-definedness of the
creation component map on the symmetric power quotient. -/
private lemma fin_cons_comp_perm {h : Type u} (f : h) {n : ℕ}
    (σ : Equiv.Perm (Fin n)) (g : Fin n → h) :
    Fin.cons f (g ∘ ⇑σ) = (Fin.cons f g) ∘ ⇑(Equiv.Perm.decomposeFin.symm (0, σ)) := by
  ext j; refine Fin.cases ?_ ?_ j
  · simp [Fin.cons_zero, Equiv.Perm.decomposeFin_symm_apply_zero]
  · intro i; simp [Fin.cons_succ, Equiv.Perm.decomposeFin_symm_apply_succ, Equiv.swap_self]

/-- The multilinear map underlying the creation component: given f ∈ h, maps
a family g : Fin n → h to the symmetric tensor ⨂ₛ j, Fin.cons f g j ∈ Sym[ℂ]^(n+1) h.
This is `SymmetricPower.tprod ℂ` curried at f: it inserts f at position 0 and
symmetrizes the result. -/
private noncomputable def creationMultilinear (f : h) (n : ℕ) :
    MultilinearMap ℂ (fun _ : Fin n => h) (Sym[ℂ]^(n+1) h) :=
  (SymmetricPower.tprod ℂ (ι := Fin (n + 1)) (M := h)).curryLeft f

/-- The creation map lifted from the multilinear map to PiTensorProduct via
the universal property. Maps ⨂[ℂ] (Fin n), h to Sym[ℂ]^(n+1) h. -/
private noncomputable def creationOnPiTensor (f : h) (n : ℕ) :
    (⨂[ℂ] (_ : Fin n), h) →ₗ[ℂ] Sym[ℂ]^(n+1) h :=
  PiTensorProduct.lift (creationMultilinear h f n)

/-- The creation map on PiTensorProduct respects the SymmetricPower relation:
if x ~ y (differ by a permutation of tensor factors), then creationOnPiTensor
maps them to the same element. This is because inserting f at position 0 and
then permuting the remaining n positions is equivalent to permuting all n+1
positions (with 0 fixed), and the symmetric power quotient identifies all
permutations.

The key identity used is: `Fin.cons f (g ∘ σ) = (Fin.cons f g) ∘ σ'`
where `σ' = decomposeFin.symm (0, σ)` fixes 0 and acts as σ on the tail. -/
private lemma creationOnPiTensor_respects (f : h) (n : ℕ) :
    addConGen (SymmetricPower.Rel ℂ (Fin n) h) ≤
    AddCon.ker (creationOnPiTensor h f n).toAddMonoidHom := by
  apply AddCon.addConGen_le.mpr
  intro a b hab
  cases hab with
  | perm σ g =>
    -- Rel gives a = ⨂ₜ i, g i, b = ⨂ₜ i, g (σ i)
    -- Need: creationOnPiTensor maps both to the same element
    show (creationOnPiTensor h f n) (⨂ₜ[ℂ] i, g i) =
         (creationOnPiTensor h f n) (⨂ₜ[ℂ] i, g (σ i))
    -- Reduce using PiTensorProduct.lift.tprod
    have lhs : (creationOnPiTensor h f n) (⨂ₜ[ℂ] i, g i) =
        (creationMultilinear h f n) g := by
      simp [creationOnPiTensor, PiTensorProduct.lift.tprod]
    have rhs : (creationOnPiTensor h f n) (⨂ₜ[ℂ] i, g (σ i)) =
        (creationMultilinear h f n) (fun i => g (σ i)) := by
      simp [creationOnPiTensor, PiTensorProduct.lift.tprod]
    rw [lhs, rhs]
    simp only [creationMultilinear, MultilinearMap.curryLeft_apply]
    -- Goal: tprod ℂ (Fin.cons f g) = tprod ℂ (Fin.cons f (g ∘ σ))
    -- Use fin_cons_comp_perm + tprod_equiv
    conv_rhs => rw [show (fun i => g (σ i)) = g ∘ ⇑σ from rfl,
                     fin_cons_comp_perm f σ g]
    exact (SymmetricPower.tprod_equiv _ _).symm

/-- The underlying function of the creation component, defined on the SymmetricPower
quotient via `AddCon.lift`. Maps Sym[ℂ]^n h → Sym[ℂ]^(n+1) h by inserting f at
position 0 and re-symmetrizing. On pure tensors:
  creationFun f n (⨂ₛ i, g i) = ⨂ₛ j, Fin.cons f g j -/
private noncomputable def creationFun (f : h) (n : ℕ) : Sym[ℂ]^n h → Sym[ℂ]^(n+1) h :=
  AddCon.lift (addConGen (SymmetricPower.Rel ℂ (Fin n) h))
    (creationOnPiTensor h f n).toAddMonoidHom
    (creationOnPiTensor_respects h f n)

/-! ### Sector maps for creation and annihilation -/

/-- The creation component map on sector n: given f ∈ h and ψ ∈ S^n(h),
    produces Sym(f ⊗ ψ) ∈ S^(n+1)(h).

    This is the map that inserts a particle with wavefunction f into
    the n-particle state ψ and symmetrizes. It is well-defined on the
    symmetric power quotient because inserting f at position 0 and then
    permuting the remaining n factors is equivalent to permuting all n+1
    factors with 0 fixed (see `creationOnPiTensor_respects`).

    On pure tensors: creationComponent f n (⨂ₛ i, g i) = ⨂ₛ j, Fin.cons f g j

    Note: The √(n+1) combinatorial factor from the physics convention (Reed & Simon)
    is NOT included in this definition. It can be multiplied in at the full creation
    operator level. The convention here follows the algebraic definition where
    creation is the symmetrized tensor insertion without normalization constants.

    **Implementation note:** The underlying function is concrete (defined via
    `AddCon.lift` on the `SymmetricPower` quotient). The `map_add'` proof uses
    `map_add` on the `AddCon.lift` (which is an `AddMonoidHom`). The `map_smul'`
    proof uses quotient induction: `r • mk' a = mk' (r • a)` (by `SymmetricPower.module`
    definition), then `AddCon.lift_mk'`, then `map_smul` of the underlying `LinearMap`.
    Both proofs require that the algebraic operations (+, •) from the NormedAddCommGroup
    and InnerProductSpace instances agree with SymmetricPower's concrete operations,
    which holds because the instances are built via `InnerProductSpace.Core`.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def creationComponent (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h n →ₗ[ℂ] BosonNParticleSpaceAlg h (n + 1) where
  toFun := creationFun h f n
  map_add' x y := by
    -- creationFun is defined via AddCon.lift, which is an AddMonoidHom.
    -- The + on BosonNParticleSpaceAlg is from InnerProductSpace.Core.toNormedAddCommGroup,
    -- which uses the same AddCommGroup as SymmetricPower (definitionally equal).
    exact map_add _ x y
  map_smul' r x := by
    -- Induct on x in the SymmetricPower quotient.
    -- r • mk' a = mk' (r • a) definitionally (SymmetricPower.module).
    -- Then creationFun (mk' (r • a)) = creationOnPiTensor (r • a) by AddCon.lift_mk'.
    -- And r • creationFun (mk' a) = r • creationOnPiTensor a by AddCon.lift_mk'.
    -- Finally: creationOnPiTensor (r • a) = r • creationOnPiTensor a by map_smul.
    induction x using AddCon.induction_on with
    | H a =>
      simp only [RingHom.id_apply]
      -- The goal: creationFun h f n (r • ↑a) = r • creationFun h f n ↑a
      -- Unfold creationFun on both sides using AddCon.lift_coe (= lift_mk')
      -- But use show/change to convert r • ↑a to ↑(r • a) first (definitional)
      show creationFun h f n ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (r • a)) =
           r • creationFun h f n ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a)
      simp only [creationFun, AddCon.lift_mk']
      exact (creationOnPiTensor h f n).map_smul r a

/-- For fixed f ∈ h and j : Fin (n+1), the multilinear contraction map at slot j:
    g ↦ ⟨f, g j⟩ • (⨂ₛ[ℂ] i, g (j.succAbove i))
    This takes the inner product with f at position j and forms the symmetric tensor
    product of the remaining n positions.

    This map is multilinear in all (n+1) arguments because:
    - In coordinate j: ⟨f, •⟩ is linear, and the tprod doesn't depend on g j
    - In coordinate k ≠ j: ⟨f, g j⟩ is a scalar, and the tprod is multilinear -/
private noncomputable def contractionAtJ (f : h) (n : ℕ) (j : Fin (n + 1)) :
    MultilinearMap ℂ (fun _ : Fin (n + 1) => h) (Sym[ℂ]^n h) where
  toFun g := @inner ℂ h _ f (g j) •
    SymmetricPower.tprod ℂ (ι := Fin n) (M := h) (fun i => g (j.succAbove i))
  map_update_add' g k x y := by
    by_cases hjk : j = k
    · -- k = j: inner product is additive, tprod doesn't depend on position j
      subst hjk
      simp only [Function.update_self]
      have htprod : ∀ v, (fun i => Function.update g j v (j.succAbove i)) =
          fun i => g (j.succAbove i) := by
        intro v; ext i
        have : j.succAbove i ≠ j := Fin.succAbove_ne j i
        simp [this]
      rw [htprod, htprod, htprod, inner_add_right, add_smul]
    · -- k ≠ j: inner product unchanged, tprod is additive at the preimage of k
      have hj : ∀ v, Function.update g k v j = g j := by
        intro v; simp [hjk]
      rw [hj, hj, hj]
      -- k ≠ j implies k is in the range of succAbove j
      have hk_range : k ∈ Set.range (j.succAbove) := by
        rwa [Fin.range_succAbove, Set.mem_compl_iff, Set.mem_singleton_iff, eq_comm, ← ne_eq]
      obtain ⟨i₀, hi₀⟩ := hk_range
      -- Updating g at k then composing with succAbove j = updating (g ∘ succAbove j) at i₀
      have h_eq : ∀ v, (fun i => Function.update g k v (j.succAbove i)) =
          Function.update (fun i => g (j.succAbove i)) i₀ v := by
        intro v; ext i
        simp only [Function.update_apply]
        by_cases hi : i = i₀
        · simp [hi, ← hi₀]
        · have : j.succAbove i ≠ k := by
            rw [← hi₀]; exact fun heq => hi (Fin.succAbove_right_injective heq)
          simp [hi, this]
      rw [h_eq, h_eq, h_eq, ← smul_add,
          (SymmetricPower.tprod ℂ (ι := Fin n) (M := h)).map_update_add]
  map_update_smul' g k c x := by
    by_cases hjk : j = k
    · -- k = j: inner product scaled, tprod unchanged
      subst hjk
      simp only [Function.update_self]
      have htprod : ∀ v, (fun i => Function.update g j v (j.succAbove i)) =
          fun i => g (j.succAbove i) := by
        intro v; ext i
        have : j.succAbove i ≠ j := Fin.succAbove_ne j i
        simp [this]
      rw [htprod, htprod, inner_smul_right, mul_comm, mul_smul, smul_comm]
    · -- k ≠ j: inner product unchanged, tprod scaled at preimage
      have hj : ∀ v, Function.update g k v j = g j := by
        intro v; simp [hjk]
      rw [hj, hj]
      have hk_range : k ∈ Set.range (j.succAbove) := by
        rwa [Fin.range_succAbove, Set.mem_compl_iff, Set.mem_singleton_iff, eq_comm, ← ne_eq]
      obtain ⟨i₀, hi₀⟩ := hk_range
      have h_eq : ∀ v, (fun i => Function.update g k v (j.succAbove i)) =
          Function.update (fun i => g (j.succAbove i)) i₀ v := by
        intro v; ext i
        simp only [Function.update_apply]
        by_cases hi : i = i₀
        · simp [hi, ← hi₀]
        · have : j.succAbove i ≠ k := by
            rw [← hi₀]; exact fun heq => hi (Fin.succAbove_right_injective heq)
          simp [hi, this]
      rw [h_eq, h_eq, smul_comm,
          (SymmetricPower.tprod ℂ (ι := Fin n) (M := h)).map_update_smul]

/-- The total annihilation multilinear map: sum of contractions at all positions j.
    On generators: g ↦ ∑_{j : Fin(n+1)} ⟨f, g j⟩ • ⨂ₛ i, g(succAbove j i)
    This sums the inner-product contraction over all (n+1) particle positions. -/
private noncomputable def annihilationMultilinear (f : h) (n : ℕ) :
    MultilinearMap ℂ (fun _ : Fin (n + 1) => h) (Sym[ℂ]^n h) :=
  ∑ j : Fin (n + 1), contractionAtJ h f n j

/-- The annihilation map lifted from the multilinear map to PiTensorProduct via
    the universal property. Maps ⨂[ℂ] (Fin (n+1)), h to Sym[ℂ]^n h. -/
private noncomputable def annihilationOnPiTensor (f : h) (n : ℕ) :
    (⨂[ℂ] (_ : Fin (n + 1)), h) →ₗ[ℂ] Sym[ℂ]^n h :=
  PiTensorProduct.lift (annihilationMultilinear h f n)

/-- The annihilation map on PiTensorProduct respects the SymmetricPower relation:
    if x ~ y (differ by a permutation of tensor factors), then annihilationOnPiTensor
    maps them to the same element. This is because the sum ∑_j ⟨f, g j⟩ • ⨂ₛ ... is
    invariant under permutation of g: reindexing the sum by σ and using the symmetric
    power's identification of permuted tensors gives the same result. -/
private lemma annihilationOnPiTensor_respects (f : h) (n : ℕ) :
    addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h) ≤
    AddCon.ker (annihilationOnPiTensor h f n).toAddMonoidHom := by
  apply AddCon.addConGen_le.mpr
  intro a b hab
  cases hab with
  | perm σ g =>
    show (annihilationOnPiTensor h f n) (⨂ₜ[ℂ] i, g i) =
         (annihilationOnPiTensor h f n) (⨂ₜ[ℂ] i, g (σ i))
    simp only [annihilationOnPiTensor, PiTensorProduct.lift.tprod,
               annihilationMultilinear, MultilinearMap.sum_apply]
    -- LHS: ∑ j, ⟨f, g j⟩ • ⨂ₛ i, g(succAbove j i)
    -- RHS: ∑ j, ⟨f, g(σ j)⟩ • ⨂ₛ i, g(σ(succAbove j i))
    -- Key insight: annihilationOnPiTensor is defined via PiTensorProduct.lift of
    -- annihilationMultilinear. On tprod, lift just applies the multilinear map.
    -- We use domDomCongr: the multilinear map composed with σ gives the same result
    -- when evaluated on g ∘ σ as the original on g.
    -- The result is: ∑ j, ⟨f, g j⟩ • tprod(g ∘ succAbove j)
    --             = ∑ j, ⟨f, g(σ j)⟩ • tprod(g ∘ σ ∘ succAbove j)
    -- This follows from Equiv.sum_comp and tprod_equiv.
    -- Reindex RHS sum by σ⁻¹
    rw [← Equiv.sum_comp σ]
    congr 1; ext j
    simp only [contractionAtJ, MultilinearMap.coe_mk]
    -- Goal: inner ℂ f (g (σ j)) • ⨂ₛ (i : Fin n), g ((σ j).succAbove i) =
    --       inner ℂ f (g (σ j)) • ⨂ₛ (i : Fin n), g (σ (j.succAbove i))
    -- The inner products match, so use congr 1 to reduce to tprod equality.
    congr 1
    -- Goal: ⨂ₛ i, g ((σ j).succAbove i) = ⨂ₛ i, g (σ (j.succAbove i))
    -- σ ∘ succAbove j maps Fin n injectively into {σ j}ᶜ (since succAbove j misses j,
    -- and σ is injective). succAbove(σ j) also maps Fin n bijectively to {σ j}ᶜ.
    -- So τ = (succAbove(σ j))⁻¹ ∘ σ ∘ (succAbove j) is a permutation of Fin n.
    have hφ_ne : ∀ i, σ (j.succAbove i) ≠ σ j := by
      intro i hc
      exact Fin.succAbove_ne j i (σ.injective hc)
    have hφ_inj : Function.Injective (fun i => σ (j.succAbove i)) := by
      intro a b hab
      exact Fin.succAbove_right_injective (σ.injective hab)
    choose τ_fun hτ_spec using fun i => Fin.exists_succAbove_eq (hφ_ne i)
    have hτ_inj : Function.Injective τ_fun := by
      intro a b hab
      have : (σ j).succAbove (τ_fun a) = (σ j).succAbove (τ_fun b) := by rw [hab]
      rw [hτ_spec, hτ_spec] at this
      exact hφ_inj this
    set τ : Equiv.Perm (Fin n) := Equiv.ofBijective τ_fun
      (Finite.injective_iff_bijective.mp hτ_inj)
    have hτ_apply : ∀ i, τ i = τ_fun i := by
      intro i; rfl
    conv_rhs => rw [show (fun i => g (σ (j.succAbove i))) =
      (fun i => g ((σ j).succAbove (τ i))) from by
        ext i; rw [hτ_apply, ← hτ_spec i]]
    exact (SymmetricPower.tprod_equiv τ (fun i => g ((σ j).succAbove i))).symm

/-- The underlying function of the annihilation component, defined on the SymmetricPower
    quotient via `AddCon.lift`. Maps Sym[ℂ]^(n+1) h → Sym[ℂ]^n h by contracting with f.
    On pure tensors:
      annihilationFun f n (⨂ₛ j, g j) = ∑_j ⟨f, g j⟩ • (⨂ₛ i, g (succAbove j i)) -/
private noncomputable def annihilationFun (f : h) (n : ℕ) :
    Sym[ℂ]^(n + 1) h → Sym[ℂ]^n h :=
  AddCon.lift (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h))
    (annihilationOnPiTensor h f n).toAddMonoidHom
    (annihilationOnPiTensor_respects h f n)

/-- The annihilation component map on sector n+1: given f ∈ h and ψ ∈ S^(n+1)(h),
    contracts ψ with f across all particle slots.

    On generators ⨂ₛ j, g j ∈ Sym[ℂ]^(n+1) h:
      annihilationComponent f n (⨂ₛ j, g j) =
        ∑_{j : Fin (n+1)} ⟨f, g j⟩_h · ⨂ₛ_{i : Fin n} g (Fin.succAbove j i)

    This is well-defined on the symmetric quotient because the sum over all
    contraction positions is invariant under permutations of the tensor factors.

    The √(n+1) combinatorial factor from the physics convention (Reed & Simon)
    is NOT included, matching the convention for creationComponent.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def annihilationComponent (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h (n + 1) →ₗ[ℂ] BosonNParticleSpaceAlg h n where
  toFun := annihilationFun h f n
  map_add' x y := by
    -- annihilationFun is defined via AddCon.lift, which is an AddMonoidHom.
    exact map_add _ x y
  map_smul' r x := by
    induction x using AddCon.induction_on with
    | H a =>
      simp only [RingHom.id_apply]
      show annihilationFun h f n ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' (r • a)) =
           r • annihilationFun h f n ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' a)
      simp only [annihilationFun, AddCon.lift_mk']
      exact (annihilationOnPiTensor h f n).map_smul r a

/-! ### Helpers for the adjointness proof

The adjointness `a†(f)* = a(f)` reduces to three identities on pure tensors:
1. `creationFun_tprod`: creation on a pure tensor prepends f.
2. `annihilationFun_tprod`: annihilation on a pure tensor contracts with f at each position.
3. `bosonSectorInner_tprod_tprod`: the inner product on pure tensors is the Gram permanent.

Together with the permanent Laplace expansion (`bosonGramPerm_cons_laplace`), these
reduce the adjointness to a tautological equality. -/

/-- Action of `creationFun` on a pure tensor: prepend `f` to `g`. -/
private lemma creationFun_tprod (f : h) (n : ℕ) (g : Fin n → h) :
    creationFun h f n (SymmetricPower.tprod ℂ g) =
    SymmetricPower.tprod ℂ (Fin.cons f g) := by
  -- tprod ℂ g = mk'(PiTensorProduct.tprod ℂ g).
  -- creationFun = AddCon.lift (creationOnPiTensor ...).
  -- Push through lift_mk' + PiTensorProduct.lift.tprod.
  change AddCon.lift _
      (creationOnPiTensor h f n).toAddMonoidHom
      (creationOnPiTensor_respects h f n)
      ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk'
        (PiTensorProduct.tprod ℂ g)) =
      (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
        (PiTensorProduct.tprod ℂ (Fin.cons f g))
  rw [AddCon.lift_mk']
  change (creationOnPiTensor h f n) (PiTensorProduct.tprod ℂ g) =
      (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
        (PiTensorProduct.tprod ℂ (Fin.cons f g))
  simp only [creationOnPiTensor, PiTensorProduct.lift.tprod,
      creationMultilinear, MultilinearMap.curryLeft_apply]
  rfl

/-- Action of `annihilationFun` on a pure tensor: contract with `f` at each position,
    summing over all `(n+1)` positions. -/
private lemma annihilationFun_tprod (f : h) (n : ℕ) (k : Fin (n + 1) → h) :
    annihilationFun h f n (SymmetricPower.tprod ℂ k) =
    ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
      SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)) := by
  -- tprod ℂ k = mk'(PiTensorProduct.tprod ℂ k).
  -- annihilationFun = AddCon.lift (annihilationOnPiTensor ...).
  -- Push through lift_mk' + PiTensorProduct.lift.tprod, then unfold
  -- annihilationMultilinear = ∑ j, contractionAtJ.
  change AddCon.lift _
      (annihilationOnPiTensor h f n).toAddMonoidHom
      (annihilationOnPiTensor_respects h f n)
      ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
        (PiTensorProduct.tprod ℂ k)) = _
  rw [AddCon.lift_mk']
  change (annihilationOnPiTensor h f n) (PiTensorProduct.tprod ℂ k) = _
  simp only [annihilationOnPiTensor, PiTensorProduct.lift.tprod,
      annihilationMultilinear, MultilinearMap.sum_apply,
      contractionAtJ, MultilinearMap.coe_mk]

/-- For the n-particle bosonic inner product, the value on a pair of pure tensors
    is the Gram permanent of their inner products.

    For `n = 0`: both `tprod g` and `tprod k` reduce to `tprod Fin.elim0`
      (by `Subsingleton` of `Fin 0 → h`), and `bosonGramPerm` over `Fin 0` is
      the empty sum of empty products, which equals `1`. Meanwhile
      `bosonZeroInner` on `tprod Fin.elim0` is `conj(1) * 1 = 1`.

    For `n ≥ 1`: reduces through `bosonSymInner → conjGramOnSym_left`, which
      is defined by `conjGramOnPiTensor_left` on generators, which itself
      reduces to `bosonGramSym_right_of_tprod` on pure tensors, which
      evaluates to `bosonGramPerm`. -/
private lemma bosonSectorInner_tprod_tprod_zero (g k : Fin 0 → h) :
    bosonSectorInner h 0 (SymmetricPower.tprod ℂ g) (SymmetricPower.tprod ℂ k) =
    bosonGramPerm h g k := by
  -- bosonSectorInner h 0 = bosonZeroInner h (definitionally).
  change bosonZeroInner h _ _ = _
  -- Fin 0 is empty; any two Fin 0 → h are funext-equal.
  have hg : g = Fin.elim0 := by funext i; exact i.elim0
  have hk : k = Fin.elim0 := by funext i; exact i.elim0
  rw [hg, hk]
  unfold bosonZeroInner
  rw [symZeroToℂ_tprod, map_one, one_mul]
  -- Goal: 1 = bosonGramPerm h (Fin.elim0) (Fin.elim0)
  -- bosonGramPerm = ∑ σ : Perm (Fin 0), ∏ i : Fin 0, ⟨…⟩.
  -- Perm (Fin 0) is a singleton (all σ are Equiv.refl). Use sum_congr + sum_singleton.
  symm
  simp only [bosonGramPerm]
  -- ∑ σ, ∏ i : Fin 0, ... = ∑ σ, 1 = card (Perm (Fin 0)) • 1 = 1
  have hprod_one : ∀ σ : Equiv.Perm (Fin 0),
      (∏ i : Fin 0, @inner ℂ h _ (Fin.elim0 i) (Fin.elim0 (σ i))) = 1 := by
    intro σ
    exact Fin.prod_univ_zero _
  simp_rw [hprod_one]
  -- Goal: ∑ σ : Perm (Fin 0), 1 = 1
  -- Fin 0 has exactly one permutation (the identity).
  rw [Finset.sum_const]
  -- Goal: Finset.univ.card • (1 : ℂ) = 1
  -- Fintype.card (Perm (Fin 0)) = 0! = 1.
  have hcard : (Finset.univ : Finset (Equiv.Perm (Fin 0))).card = 1 := by
    change Fintype.card (Equiv.Perm (Fin 0)) = 1
    rw [Fintype.card_perm, Fintype.card_fin, Nat.factorial_zero]
  rw [hcard, one_smul]

private lemma bosonSectorInner_tprod_tprod_succ (m : ℕ) (g k : Fin (m + 1) → h) :
    bosonSectorInner h (m + 1) (SymmetricPower.tprod ℂ g) (SymmetricPower.tprod ℂ k) =
    bosonGramPerm h g k := by
  -- bosonSectorInner h (m+1) = bosonSymInner h (definitionally via Nat.rec step).
  change bosonSymInner h _ _ = _
  -- bosonSymInner x y = conjGramOnSym_left h y x.
  change conjGramOnSym_left h (SymmetricPower.tprod ℂ k) (SymmetricPower.tprod ℂ g) = _
  -- conjGramOnSym_left = AddCon.lift _ (conjGramOnPiTensor_left h y).
  change AddCon.lift _ (conjGramOnPiTensor_left h (SymmetricPower.tprod ℂ k))
      (conjGramOnPiTensor_left_respects_sym h _)
      ((addConGen (SymmetricPower.Rel ℂ (Fin (m + 1)) h)).mk'
        (PiTensorProduct.tprod ℂ g)) = _
  rw [AddCon.lift_mk']
  -- Goal: conjGramOnPiTensor_left h (tprod k) (tprod g) = bosonGramPerm h g k
  rw [conjGramOnPiTensor_left_tprod]
  -- Goal: bosonGramSym_right_of_tprod h g (tprod k) = bosonGramPerm h g k
  exact bosonGramSym_right_of_tprod_apply h g k

private lemma bosonSectorInner_tprod_tprod (n : ℕ) (g k : Fin n → h) :
    bosonSectorInner h n (SymmetricPower.tprod ℂ g) (SymmetricPower.tprod ℂ k) =
    bosonGramPerm h g k := by
  cases n with
  | zero => exact bosonSectorInner_tprod_tprod_zero h g k
  | succ m => exact bosonSectorInner_tprod_tprod_succ h m g k

/-! ### Separability of the bosonic sectors and of the Fock space
(claude-lp-separable-stage2-2026-10-16, free-field separability stage 2)

Chain: the pure symmetric tensors `tprod g` are bounded by `n! * ∏ ‖g i‖` in
the sector norm (`norm_tprodAlg_le`, from the Gram-permanent bound
`bosonGramPerm_abs_le`), so `tprod` is a continuous multilinear map
(`continuous_tprodAlg`); the range of a continuous map out of a separable
space is separable, the `ℂ`-span of a separable set is separable, and the span
of the pure tensors is everything (`SymmetricPower.span_tprod_eq_top`), so the
algebraic sector `BosonNParticleSpaceAlg h n` is separable
(`BosonNParticleSpaceAlg.separableSpace`); its completion
`BosonNParticleSpace h n` is separable (`BosonNParticleSpace.instSeparableSpace`,
through `UniformSpace.Completion.separableSpace_completion`); and the `l²`
direct sum over `ℕ` of separable sectors is separable
(`BoseFockSpace.instSeparableSpace`, through the stage-1 theorem
`PhysProof.lp.separableSpace_of_countable`).

Binder note (honesty): every declaration in this block carries
`[CompleteSpace h]`. It is inherited from the `variable` line of
`namespace BoseFockSpace`, through the private pure-tensor inner-product lemma
`bosonSectorInner_tprod_tprod` that `norm_tprodAlg_le` consumes; it is not used
mathematically for the sector results. Every consumer in this project
(`BoseFockSpace`, `OneParticleSpace`) is complete, so nothing is blocked.

Not claimed here: an orthonormal basis, a dimension count, or any sharper
constant than `n!` (the operator norm of `tprod` is `√(n!)`; `n!` is a crude
upper bound that suffices for continuity). `SecondCountableTopology` of the
sectors and of the Fock space follows automatically from these instances through
Mathlib's `UniformSpace.secondCountable_of_separable` and is not declared
again here. -/

/-- The symmetric-tensor map `SymmetricPower.tprod ℂ`, typed as a multilinear map
    into the sector type `BosonNParticleSpaceAlg h n` (so its codomain carries the
    sector's `NormedAddCommGroup` / `NormedSpace ℂ` instances, which are
    definitionally the `AddCon` / `SymmetricPower.module` instances of the
    symmetric power — see the two `rfl` controls below). Interface plumbing only. -/
private noncomputable def tprodAlg (n : ℕ) :
    MultilinearMap ℂ (fun _ : Fin n => h) (BosonNParticleSpaceAlg h n) :=
  SymmetricPower.tprod ℂ

-- Controls (claude-lp-separable-stage2-2026-10-16, hazard H1): the sector's
-- normed instances unfold to the symmetric power's algebraic instances, so
-- `tprodAlg` is `SymmetricPower.tprod ℂ` on the nose.
example (n : ℕ) : (BosonNParticleSpaceAlg.instNormedAddCommGroup h n).toAddCommGroup =
    AddCon.addCommGroup (addConGen (SymmetricPower.Rel ℂ (Fin n) h)) := rfl
example (n : ℕ) : (BosonNParticleSpaceAlg.instInnerProductSpace h n).toNormedSpace.toModule =
    SymmetricPower.module ℂ (Fin n) h := rfl
example (n : ℕ) (g : Fin n → h) :
    tprodAlg h n g = (SymmetricPower.tprod ℂ g : Sym[ℂ]^n h) := rfl

/-- Norm bound on pure symmetric tensors: `‖tprod g‖ ≤ n! * ∏ i, ‖g i‖`.

    Proof: `‖x‖² = re ⟪x, x⟫` (`inner_self_eq_norm_sq`), the sector inner product
    on pure tensors is the Gram permanent (`bosonSectorInner_tprod_tprod`), and
    `‖bosonGramPerm g g‖ ≤ n! * (∏ ‖g i‖)²` (`bosonGramPerm_abs_le`); since
    `1 ≤ n!` this is `≤ (n! * ∏ ‖g i‖)²`, and taking square roots gives the
    bound. The constant `n!` is NOT the operator norm of `tprod` (that is
    `√(n!)`); it is a crude bound sufficient for continuity. -/
private lemma norm_tprodAlg_le (n : ℕ) (g : Fin n → h) :
    ‖tprodAlg h n g‖ ≤ (n.factorial : ℝ) * ∏ i, ‖g i‖ := by
  have hP : 0 ≤ ∏ i, ‖g i‖ := Finset.prod_nonneg (fun _ _ => norm_nonneg _)
  have hfac : (1 : ℝ) ≤ n.factorial := Nat.one_le_cast.2 (Nat.factorial_pos n)
  have hre : RCLike.re (@inner ℂ (BosonNParticleSpaceAlg h n) _ (tprodAlg h n g) (tprodAlg h n g))
      ≤ (n.factorial : ℝ) * (∏ i, ‖g i‖) * (∏ i, ‖g i‖) := by
    rw [BosonNParticleSpaceAlg.inner_eq h n]
    change RCLike.re (bosonSectorInner h n (SymmetricPower.tprod ℂ g)
      (SymmetricPower.tprod ℂ g)) ≤ _
    rw [bosonSectorInner_tprod_tprod h n g g]
    exact (RCLike.re_le_norm _).trans (bosonGramPerm_abs_le h g g)
  have h1 : ‖tprodAlg h n g‖ ^ 2 ≤ ((n.factorial : ℝ) * ∏ i, ‖g i‖) ^ 2 := by
    rw [← inner_self_eq_norm_sq (𝕜 := ℂ)]
    calc _ ≤ (n.factorial : ℝ) * (∏ i, ‖g i‖) * (∏ i, ‖g i‖) := hre
      _ ≤ ((n.factorial : ℝ) * ∏ i, ‖g i‖) ^ 2 := by nlinarith
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).1 h1

/-- The symmetric-tensor map `(g₁, …, gₙ) ↦ g₁ ⊗ₛ ⋯ ⊗ₛ gₙ` is continuous into the
    algebraic sector: a multilinear map with a norm bound `C * ∏ ‖g i‖` is
    continuous (`MultilinearMap.continuous_of_bound`, with `C = n!` from
    `norm_tprodAlg_le`). -/
private lemma continuous_tprodAlg (n : ℕ) : Continuous (tprodAlg h n) :=
  MultilinearMap.continuous_of_bound (tprodAlg h n) (n.factorial : ℝ) (norm_tprodAlg_le h n)

/-- **Separability of the algebraic bosonic sector.** If the one-particle space
    `h` is separable then the `n`-fold symmetric tensor power
    `BosonNParticleSpaceAlg h n = Sym[ℂ]^n h`, with the norm induced by the
    sector inner product, is separable.

    Proof: `Fin n → h` is separable (countable product of separable spaces), so
    the range of the continuous map `tprodAlg` is separable
    (`TopologicalSpace.isSeparable_range`); the `ℂ`-span of a separable set is
    separable (`TopologicalSpace.IsSeparable.span`, `ℂ` being separable); and
    that span is the whole sector (`SymmetricPower.span_tprod_eq_top`).

    Binder note: `[CompleteSpace h]` is inherited from the section variable of
    `namespace BoseFockSpace` through the private pure-tensor inner-product lemma
    `bosonSectorInner_tprod_tprod` consumed by `norm_tprodAlg_le`; it is not used
    mathematically. Not claimed: an orthonormal basis or a dimension count.
    `SecondCountableTopology` follows from this instance through Mathlib's
    `UniformSpace.secondCountable_of_separable` and is not restated here.
    (claude-lp-separable-stage2-2026-10-16.) -/
theorem _root_.PhysProof.BosonNParticleSpaceAlg.separableSpace
    [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    TopologicalSpace.SeparableSpace (BosonNParticleSpaceAlg h n) := by
  have hr : TopologicalSpace.IsSeparable (Set.range (tprodAlg h n)) :=
    TopologicalSpace.isSeparable_range (continuous_tprodAlg h n)
  have hs : TopologicalSpace.IsSeparable ((Submodule.span ℂ (Set.range (tprodAlg h n)) :
        Submodule ℂ (BosonNParticleSpaceAlg h n)) : Set (BosonNParticleSpaceAlg h n)) :=
    hr.span
  -- Term-mode on purpose (hazard H2): `span_tprod_eq_top` is stated with the
  -- `SymmetricPower.module` instance, the goal with the sector's TC-found
  -- `Module` instance; they are defeq (control above) but not syntactic, so
  -- `rw [SymmetricPower.span_tprod_eq_top]` would fail where `have := ...` unifies.
  have htop : (Submodule.span ℂ (Set.range (tprodAlg h n)) :
        Submodule ℂ (BosonNParticleSpaceAlg h n)) = ⊤ :=
    SymmetricPower.span_tprod_eq_top ℂ (Fin n) h
  rw [htop, Submodule.top_coe] at hs
  exact TopologicalSpace.isSeparable_univ_iff.1 hs

/-- **Separability of the bosonic `n`-particle Hilbert sector.** The completion
    `BosonNParticleSpace h n` of a separable algebraic sector is separable
    (`UniformSpace.Completion.separableSpace_completion`), for separable `h`.

    Binder note: `[CompleteSpace h]` is inherited through
    `BosonNParticleSpaceAlg.separableSpace` (see its docstring); it is not used
    mathematically. `SecondCountableTopology` follows automatically through
    `UniformSpace.secondCountable_of_separable` and is not restated.
    (claude-lp-separable-stage2-2026-10-16.) -/
instance _root_.PhysProof.BosonNParticleSpace.instSeparableSpace
    [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    TopologicalSpace.SeparableSpace (BosonNParticleSpace h n) :=
  haveI := BosonNParticleSpaceAlg.separableSpace h n
  inferInstanceAs (TopologicalSpace.SeparableSpace
    (UniformSpace.Completion (BosonNParticleSpaceAlg h n)))

/-- Named theorem alias of `BosonNParticleSpace.instSeparableSpace` (for the
    `assert_no_sorry` / `assert_pure_kernel` pins and `#print axioms`). -/
theorem _root_.PhysProof.BosonNParticleSpace.separableSpace
    [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    TopologicalSpace.SeparableSpace (BosonNParticleSpace h n) :=
  BosonNParticleSpace.instSeparableSpace h n

/-- **Separability of the bosonic Fock space.** For a separable one-particle
    Hilbert space `h`, the Fock space `F₊(h) = l²(ℕ, n ↦ BosonNParticleSpace h n)`
    is separable: every sector is separable
    (`BosonNParticleSpace.instSeparableSpace`) and an `l²` direct sum over the
    countable index `ℕ` of separable spaces is separable
    (`PhysProof.lp.separableSpace_of_countable`, stage 1; the hypothesis
    `2 ≠ ∞` is supplied explicitly, there being no global
    `Fact ((2 : ℝ≥0∞) ≠ ∞)` instance at this Mathlib pin).

    Not claimed: an orthonormal basis of the Fock space. `SecondCountableTopology`
    follows automatically through `UniformSpace.secondCountable_of_separable`.
    (claude-lp-separable-stage2-2026-10-16.) -/
instance instSeparableSpace [TopologicalSpace.SeparableSpace h] :
    TopologicalSpace.SeparableSpace (BoseFockSpace h) := by
  delta BoseFockSpace
  exact PhysProof.lp.separableSpace_of_countable ENNReal.ofNat_ne_top

/-- Named theorem alias of `BoseFockSpace.instSeparableSpace` (for the pins and
    `#print axioms`). -/
theorem separableSpace [TopologicalSpace.SeparableSpace h] :
    TopologicalSpace.SeparableSpace (BoseFockSpace h) :=
  instSeparableSpace h

-- Controls (claude-lp-separable-stage2-2026-10-16). Hazard H3: the
-- `SeparableSpace` instance on the completion sector is found by resolution
-- along BOTH topology paths (the metric one through
-- `BosonNParticleSpace.instNormedAddCommGroup` and the uniform one through
-- `BosonNParticleSpace.instUniformSpace`), i.e. there is no topology diamond.
example [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    TopologicalSpace.SeparableSpace (BosonNParticleSpaceAlg h n) :=
  BosonNParticleSpaceAlg.separableSpace h n
example [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    TopologicalSpace.SeparableSpace (BosonNParticleSpace h n) := inferInstance
example [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    @TopologicalSpace.SeparableSpace (BosonNParticleSpace h n)
      (@UniformSpace.toTopologicalSpace _ (@PseudoMetricSpace.toUniformSpace _
        (@SeminormedAddCommGroup.toPseudoMetricSpace _
          (@NormedAddCommGroup.toSeminormedAddCommGroup _
            (BosonNParticleSpace.instNormedAddCommGroup h n))))) :=
  inferInstance
example [TopologicalSpace.SeparableSpace h] (n : ℕ) :
    @TopologicalSpace.SeparableSpace (BosonNParticleSpace h n)
      (BosonNParticleSpace.instUniformSpace h n).toTopologicalSpace :=
  inferInstance
example [TopologicalSpace.SeparableSpace h] :
    TopologicalSpace.SeparableSpace (BoseFockSpace h) := inferInstance
example [TopologicalSpace.SeparableSpace h] :
    SecondCountableTopology (BoseFockSpace h) := inferInstance

-- Receipt for the binder note: the private pure-tensor lemma carries
-- `[CompleteSpace h]` (section variable), which is why the block above does.
#check @bosonSectorInner_tprod_tprod
#check @PhysProof.BosonNParticleSpaceAlg.separableSpace
#check @PhysProof.BosonNParticleSpace.instSeparableSpace
#check @PhysProof.BoseFockSpace.instSeparableSpace

#print axioms PhysProof.BosonNParticleSpaceAlg.separableSpace
#print axioms PhysProof.BosonNParticleSpace.separableSpace
#print axioms PhysProof.BoseFockSpace.separableSpace
assert_no_sorry PhysProof.BosonNParticleSpaceAlg.separableSpace
assert_no_sorry PhysProof.BosonNParticleSpace.separableSpace
assert_no_sorry PhysProof.BoseFockSpace.separableSpace
assert_pure_kernel PhysProof.BosonNParticleSpaceAlg.separableSpace
assert_pure_kernel PhysProof.BosonNParticleSpace.separableSpace
assert_pure_kernel PhysProof.BoseFockSpace.separableSpace

/-- Sesquilinearity: `bosonSectorInner` is additive in its first argument.
    For n = 0: directly from `bosonZeroCore`. For n = k+1: from `conjGramOnSym_left.map_add`. -/
private lemma bosonSectorInner_add_left (n : ℕ)
    (x y z : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n (x + y) z =
    bosonSectorInner h n x z + bosonSectorInner h n y z := by
  cases n with
  | zero =>
    -- bosonSectorInner h 0 = bosonZeroInner h definitionally.
    change bosonZeroInner h (x + y) z = bosonZeroInner h x z + bosonZeroInner h y z
    unfold bosonZeroInner
    have hadd : symZeroToℂ h (x + y) = symZeroToℂ h x + symZeroToℂ h y := map_add _ x y
    rw [hadd, map_add, add_mul]
  | succ k =>
    -- bosonSectorInner h (k+1) = bosonSymInner h = conjGramOnSym_left h · · (flipped).
    change bosonSymInner h (x + y) z = bosonSymInner h x z + bosonSymInner h y z
    -- bosonSymInner h x y = conjGramOnSym_left h y x, so add in first arg = map_add.
    change conjGramOnSym_left h z (x + y) = conjGramOnSym_left h z x + conjGramOnSym_left h z y
    exact (conjGramOnSym_left h z).map_add x y

/-- Sesquilinearity: `bosonSectorInner` is conjugate-linear in its first argument. -/
private lemma bosonSectorInner_smul_left (n : ℕ) (r : ℂ)
    (x y : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n (r • x) y =
    starRingEnd ℂ r * bosonSectorInner h n x y := by
  cases n with
  | zero =>
    change bosonZeroInner h (r • x) y = starRingEnd ℂ r * bosonZeroInner h x y
    unfold bosonZeroInner
    conv_lhs => rw [show symZeroToℂ h (r • x) = r * symZeroToℂ h x from symZeroToℂ_smul h r x]
    rw [map_mul, mul_assoc]
  | succ k =>
    change bosonSymInner h (r • x) y = starRingEnd ℂ r * bosonSymInner h x y
    change conjGramOnSym_left h y (r • x) = starRingEnd ℂ r * conjGramOnSym_left h y x
    exact conjGramOnSym_left_smul h y r x

/-- Conjugate symmetry: `star (bosonSectorInner h n y x) = bosonSectorInner h n x y`. -/
private lemma bosonSectorInner_conj_symm (n : ℕ)
    (x y : BosonNParticleSpaceAlg h n) :
    starRingEnd ℂ (bosonSectorInner h n y x) = bosonSectorInner h n x y := by
  cases n with
  | zero =>
    change starRingEnd ℂ (bosonZeroInner h y x) = bosonZeroInner h x y
    unfold bosonZeroInner
    simp [map_mul, mul_comm]
  | succ k =>
    change starRingEnd ℂ (bosonSymInner h y x) = bosonSymInner h x y
    change starRingEnd ℂ (conjGramOnSym_left h x y) = conjGramOnSym_left h y x
    exact conjGramOnSym_left_conj_symm h x y

/-- Sesquilinearity: `bosonSectorInner` is additive in its second argument.
    Derived from `add_left` + `conj_inner_symm`. -/
private lemma bosonSectorInner_add_right (n : ℕ)
    (x y z : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n x (y + z) =
    bosonSectorInner h n x y + bosonSectorInner h n x z := by
  -- star (inner (y+z) x) = inner x (y+z)
  -- inner (y+z) x = inner y x + inner z x (add_left)
  -- star of each gives inner x y, inner x z (conj_symm)
  have h1 := bosonSectorInner_conj_symm h n x (y + z)
  have h2 := bosonSectorInner_add_left h n y z x
  have h3 := bosonSectorInner_conj_symm h n x y
  have h4 := bosonSectorInner_conj_symm h n x z
  rw [← h1, h2, map_add, h3, h4]

/-- Sesquilinearity: `bosonSectorInner` is ℂ-linear in its second argument.
    Derived from `smul_left` + `conj_inner_symm`. -/
private lemma bosonSectorInner_smul_right (n : ℕ) (r : ℂ)
    (x y : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n x (r • y) =
    r * bosonSectorInner h n x y := by
  have h1 := bosonSectorInner_conj_symm h n x (r • y)
  have h2 := bosonSectorInner_smul_left h n r y x
  have h3 := bosonSectorInner_conj_symm h n x y
  -- h1: star(inner (r•y) x) = inner x (r•y)  [equivalently: inner x (r•y) = star(inner (r•y) x)]
  -- h2: inner (r•y) x = star(r) * inner y x
  -- h3: star(inner y x) = inner x y
  rw [← h1, h2, map_mul, Complex.conj_conj, h3]

set_option backward.isDefEq.respectTransparency false in
/-- The annihilation component is the adjoint of the creation component:
    ⟨creationComponent f n ψ, φ⟩_{S^(n+1)} = ⟨ψ, annihilationComponent f n φ⟩_{S^n}

    This is the fundamental adjointness relation between creation and annihilation
    on each sector. It is the sector-level version of a†(f)* = a(f).

    **Proof strategy (session 235):** Reduce to pure tensors by double quotient
    induction on `ψ` and `φ` and `PiTensorProduct.induction_on'`. On pure tensors
    `ψ = tprod g, φ = tprod k`:
    * LHS reduces to `bosonGramPerm h (Fin.cons f g) k` via `creationFun_tprod`
      + `bosonSectorInner_tprod_tprod`.
    * RHS reduces to `∑_j ⟨f, k j⟩ * bosonGramPerm h g (fun i => k (j.succAbove i))`
      via `annihilationFun_tprod`, sesquilinearity (`inner_add_right`,
      `inner_smul_right`), and `bosonSectorInner_tprod_tprod`.
    * The two are equated by the Laplace-expansion theorem
      `bosonGramPerm_cons_laplace` (an axiom until session 919).

    Reference: Reed & Simon Vol. II, Ch. X.7 (Prop. X.26). -/
theorem annihilationComponent_adjoint (f : h) (n : ℕ)
    (ψ : BosonNParticleSpaceAlg h n) (φ : BosonNParticleSpaceAlg h (n + 1)) :
    @inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      (creationComponent h f n ψ) φ =
    @inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
      ψ (annihilationComponent h f n φ) := by
  -- Step 1: Reduce both inner products to bosonSectorInner via the session 236
  -- reduction lemmas (BosonNParticleSpaceAlg.inner_eq), breaking the instance diamond.
  rw [BosonNParticleSpaceAlg.inner_eq, BosonNParticleSpaceAlg.inner_eq]
  -- Step 2: Reduce ψ and φ to PiTensor representatives, then to generators.
  -- Universal quantification allows us to handle the nested induction properly.
  suffices H : ∀ (a : ⨂[ℂ] (_ : Fin n), h) (b : ⨂[ℂ] (_ : Fin (n + 1)), h),
      bosonSectorInner h (n + 1)
        (creationComponent h f n
          ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a))
        ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b) =
      bosonSectorInner h n
        ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a)
        (annihilationComponent h f n
          ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b)) by
    induction ψ using AddCon.induction_on with
    | H a =>
      induction φ using AddCon.induction_on with
      | H b => exact H a b
  -- Step 3: Prove H by nested induction on a : ⨂[ℂ] (Fin n), h and b : ⨂[ℂ] (Fin (n+1)), h.
  -- Motive for outer induction on a: ∀ b, <equation>.
  intro a
  refine a.induction_on' (fun {c g} => ?_) (fun {a₁ a₂} iha₁ iha₂ => ?_)
  · -- Case: a = tprodCoeff c g. Inner induction on b.
    intro b
    refine b.induction_on' (fun {d k} => ?_) (fun {b₁ b₂} ihb₁ ihb₂ => ?_)
    · -- Generator-generator case: a = tprodCoeff c g, b = tprodCoeff d k.
      -- We prove both sides reduce to star(c) * d * ∑ j, ⟨f, k j⟩ * bosonGramPerm h g (k ∘ succAbove j).
      -- STEP 1: establish the key tprod-level rewrites as `have` lemmas.
      -- Reduction: mk'(tprodCoeff c g) = c • mk'(tprod g) = c • SymmetricPower.tprod ℂ g,
      -- since tprodCoeff c g = c • tprod g (via tprodCoeff_eq_smul_tprod).
      -- Then creationComponent on this equals c • SymmetricPower.tprod ℂ (Fin.cons f g).
      have h_mk_tprodCoeff_g :
          ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk'
              (PiTensorProduct.tprodCoeff ℂ c g) :
            BosonNParticleSpaceAlg h n) = c • SymmetricPower.tprod ℂ g := by
        rw [PiTensorProduct.tprodCoeff_eq_smul_tprod]
        rfl
      have h_mk_tprodCoeff_k :
          ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
              (PiTensorProduct.tprodCoeff ℂ d k) :
            BosonNParticleSpaceAlg h (n + 1)) = d • SymmetricPower.tprod ℂ k := by
        rw [PiTensorProduct.tprodCoeff_eq_smul_tprod]
        rfl
      rw [h_mk_tprodCoeff_g, h_mk_tprodCoeff_k]
      -- Now goal: bosonSectorInner h (n+1) (creationComponent h f n (c • tprod g)) (d • tprod k) =
      --          bosonSectorInner h n (c • tprod g) (annihilationComponent h f n (d • tprod k))
      -- STEP 2: Push creationComponent/annihilationComponent through smul (they are LinearMap).
      have h_cre_smul : (creationComponent h f n) (c • SymmetricPower.tprod ℂ g) =
          c • (creationComponent h f n) (SymmetricPower.tprod ℂ g) :=
        LinearMap.map_smul (creationComponent h f n) c (SymmetricPower.tprod ℂ g)
      have h_ann_smul : (annihilationComponent h f n) (d • SymmetricPower.tprod ℂ k) =
          d • (annihilationComponent h f n) (SymmetricPower.tprod ℂ k) :=
        LinearMap.map_smul (annihilationComponent h f n) d (SymmetricPower.tprod ℂ k)
      rw [h_cre_smul, h_ann_smul]
      -- Goal: bosonSectorInner (n+1) (c • creationComponent (tprod g)) (d • tprod k) =
      --       bosonSectorInner n (c • tprod g) (d • annihilationComponent (tprod k))
      -- STEP 3: Unfold creationComponent and annihilationComponent on pure tensors.
      have hcre : (creationComponent h f n) (SymmetricPower.tprod ℂ g) =
          SymmetricPower.tprod ℂ (Fin.cons f g) := creationFun_tprod h f n g
      have hann : (annihilationComponent h f n) (SymmetricPower.tprod ℂ k) =
          ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
            SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)) :=
        annihilationFun_tprod h f n k
      rw [hcre, hann]
      -- STEP 4: Apply sesquilinearity on both sides via calc.
      have h_lhs_sesqui :
          bosonSectorInner h (n + 1) (c • SymmetricPower.tprod ℂ (Fin.cons f g))
            (d • SymmetricPower.tprod ℂ k) =
          starRingEnd ℂ c * (d *
            bosonSectorInner h (n + 1) (SymmetricPower.tprod ℂ (Fin.cons f g))
              (SymmetricPower.tprod ℂ k)) := by
        calc bosonSectorInner h (n + 1) (c • SymmetricPower.tprod ℂ (Fin.cons f g))
              (d • SymmetricPower.tprod ℂ k)
            = starRingEnd ℂ c * bosonSectorInner h (n + 1)
                (SymmetricPower.tprod ℂ (Fin.cons f g))
                (d • SymmetricPower.tprod ℂ k) := by
              exact bosonSectorInner_smul_left h (n + 1) c
                (SymmetricPower.tprod ℂ (Fin.cons f g)) (d • SymmetricPower.tprod ℂ k)
          _ = starRingEnd ℂ c * (d * bosonSectorInner h (n + 1)
                (SymmetricPower.tprod ℂ (Fin.cons f g))
                (SymmetricPower.tprod ℂ k)) := by
              congr 1
              exact bosonSectorInner_smul_right h (n + 1) d
                (SymmetricPower.tprod ℂ (Fin.cons f g)) (SymmetricPower.tprod ℂ k)
      have h_rhs_sesqui :
          bosonSectorInner h n (c • SymmetricPower.tprod ℂ g)
            (d • (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
              SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))) =
          starRingEnd ℂ c * (d *
            bosonSectorInner h n (SymmetricPower.tprod ℂ g)
              (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))) := by
        calc bosonSectorInner h n (c • SymmetricPower.tprod ℂ g)
              (d • (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                SymmetricPower.tprod ℂ (fun i => k (j.succAbove i))))
            = starRingEnd ℂ c * bosonSectorInner h n (SymmetricPower.tprod ℂ g)
                (d • (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                  SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))) := by
              exact bosonSectorInner_smul_left h n c (SymmetricPower.tprod ℂ g)
                (d • (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                  SymmetricPower.tprod ℂ (fun i => k (j.succAbove i))))
          _ = starRingEnd ℂ c * (d * bosonSectorInner h n (SymmetricPower.tprod ℂ g)
                (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                  SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))) := by
              congr 1
              exact bosonSectorInner_smul_right h n d (SymmetricPower.tprod ℂ g)
                (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                  SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))
      -- STEP 5: First prove the distributional identity (sum pushes through inner).
      have hsum : bosonSectorInner h n (SymmetricPower.tprod ℂ g)
            (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
              SymmetricPower.tprod ℂ (fun i => k (j.succAbove i))) =
          ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
            bosonGramPerm h g (fun i => k (j.succAbove i)) := by
        induction (Finset.univ : Finset (Fin (n + 1))) using Finset.induction with
        | empty =>
          simp only [Finset.sum_empty]
          -- Goal: bosonSectorInner h n (tprod g) 0 = 0.
          -- Use: bosonSectorInner h n x (0 + 0) = bosonSectorInner h n x 0 + bosonSectorInner h n x 0.
          -- Since 0 + 0 = 0, we have bosonSectorInner h n x 0 = 2 * bosonSectorInner h n x 0,
          -- hence bosonSectorInner h n x 0 = 0.
          have h_add_self :
              bosonSectorInner h n (SymmetricPower.tprod ℂ g) (0 + 0) =
              bosonSectorInner h n (SymmetricPower.tprod ℂ g) 0 +
              bosonSectorInner h n (SymmetricPower.tprod ℂ g) 0 :=
            bosonSectorInner_add_right h n (SymmetricPower.tprod ℂ g) 0 0
          rw [add_zero] at h_add_self
          -- h_add_self : bSI (tprod g) 0 = bSI (tprod g) 0 + bSI (tprod g) 0
          -- hence 0 = bSI (tprod g) 0
          have : bosonSectorInner h n (SymmetricPower.tprod ℂ g) 0 = 0 := by
            have := sub_eq_zero.mpr h_add_self
            -- bSI (tprod g) 0 - (bSI (tprod g) 0 + bSI (tprod g) 0) = 0
            -- -bSI (tprod g) 0 = 0 ⇒ bSI (tprod g) 0 = 0
            linear_combination - this
          exact this
        | @insert j s hjs ih =>
          -- sum (insert j s) (f) = f j + sum s f
          rw [Finset.sum_insert hjs]
          rw [bosonSectorInner_add_right]
          -- bSI (tprod g) (⟨f,k j⟩ • tprod (k ∘ succAbove j)) + bSI (tprod g) (sum) = ...
          -- Split the sum on RHS via Finset.sum_insert.
          rw [Finset.sum_insert hjs]
          -- Now use congr_arg₂ to split into two goals:
          --  1) bSI (tprod g) (⟨f,k j⟩ • tprod (k ∘ succAbove j)) = ⟨f,k j⟩ * bosonGramPerm h g ...
          --  2) bSI (tprod g) (sum over s) = ∑ x ∈ s, ⟨f,k x⟩ * bosonGramPerm h g (...)
          have h1 : bosonSectorInner h n (SymmetricPower.tprod ℂ g)
                (@inner ℂ h _ f (k j) • SymmetricPower.tprod ℂ (fun i => k (j.succAbove i))) =
              @inner ℂ h _ f (k j) * bosonGramPerm h g (fun i => k (j.succAbove i)) := by
            calc bosonSectorInner h n (SymmetricPower.tprod ℂ g)
                  (@inner ℂ h _ f (k j) • SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))
                = @inner ℂ h _ f (k j) * bosonSectorInner h n (SymmetricPower.tprod ℂ g)
                    (SymmetricPower.tprod ℂ (fun i => k (j.succAbove i))) :=
                  bosonSectorInner_smul_right h n (@inner ℂ h _ f (k j))
                    (SymmetricPower.tprod ℂ g)
                    (SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))
              _ = @inner ℂ h _ f (k j) * bosonGramPerm h g (fun i => k (j.succAbove i)) := by
                  rw [bosonSectorInner_tprod_tprod]
          exact congr_arg₂ (· + ·) h1 ih
      -- STEP 6: Compute LHS and RHS via calc, using the sesquilinearity haves.
      calc bosonSectorInner h (n + 1)
            (c • SymmetricPower.tprod ℂ (Fin.cons f g))
            (d • SymmetricPower.tprod ℂ k)
          = starRingEnd ℂ c * (d *
              bosonSectorInner h (n + 1) (SymmetricPower.tprod ℂ (Fin.cons f g))
                (SymmetricPower.tprod ℂ k)) := h_lhs_sesqui
        _ = starRingEnd ℂ c * (d * bosonGramPerm h (Fin.cons f g) k) := by
            rw [bosonSectorInner_tprod_tprod]
        _ = starRingEnd ℂ c * (d * ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
              bosonGramPerm h g (fun i => k (j.succAbove i))) := by
            rw [bosonGramPerm_cons_laplace]
        _ = starRingEnd ℂ c * (d * bosonSectorInner h n (SymmetricPower.tprod ℂ g)
              (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))) := by
            rw [hsum]
        _ = bosonSectorInner h n (c • SymmetricPower.tprod ℂ g)
              (d • (∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
                SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)))) :=
          h_rhs_sesqui.symm
    · -- Additive case in b: b = b₁ + b₂.
      -- Instead of rewrites, we prove the equation directly via congr_arg₂ + explicit equations.
      set mkb₁ : BosonNParticleSpaceAlg h (n + 1) :=
        (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b₁ with hmkb₁_def
      set mkb₂ : BosonNParticleSpaceAlg h (n + 1) :=
        (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b₂ with hmkb₂_def
      set mka : BosonNParticleSpaceAlg h n :=
        (addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk'
          (PiTensorProduct.tprodCoeff ℂ c g) with hmka_def
      have h_mk_add :
          ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' (b₁ + b₂) :
              BosonNParticleSpaceAlg h (n + 1)) = mkb₁ + mkb₂ :=
        (AddCon.mk' _).map_add b₁ b₂
      have h_ann_add :
          (annihilationComponent h f n) (mkb₁ + mkb₂) =
          (annihilationComponent h f n) mkb₁ +
          (annihilationComponent h f n) mkb₂ :=
        LinearMap.map_add (annihilationComponent h f n) _ _
      rw [h_mk_add, h_ann_add,
          bosonSectorInner_add_right h (n + 1) _ mkb₁ mkb₂,
          bosonSectorInner_add_right h n mka _ _]
      exact congr_arg₂ (· + ·) ihb₁ ihb₂
  · -- Additive case in a: a = a₁ + a₂.
    intro b
    set mka₁ : BosonNParticleSpaceAlg h n :=
      (addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a₁ with hmka₁_def
    set mka₂ : BosonNParticleSpaceAlg h n :=
      (addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a₂ with hmka₂_def
    set mkb : BosonNParticleSpaceAlg h (n + 1) :=
      (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b with hmkb_def
    have h_mk_add :
        ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' (a₁ + a₂) :
            BosonNParticleSpaceAlg h n) = mka₁ + mka₂ :=
      (AddCon.mk' _).map_add a₁ a₂
    have h_cre_add :
        (creationComponent h f n) (mka₁ + mka₂) =
        (creationComponent h f n) mka₁ +
        (creationComponent h f n) mka₂ :=
      LinearMap.map_add (creationComponent h f n) _ _
    rw [h_mk_add, h_cre_add,
        bosonSectorInner_add_left h (n + 1) _ _ mkb,
        bosonSectorInner_add_left h n mka₁ mka₂ _]
    exact congr_arg₂ (· + ·) (iha₁ b) (iha₂ b)

/-! ### Sector-level CCR identity on pure tensors

The next two lemmas (`bosonGramPerm_cons_self_decomp` and its consequence for
`creationComponent_bounded`) implement Reed-Simon's Vol II Ch X.7 sector-level
canonical commutation relation, restricted to pure tensors. Together with
sesquilinearity (`bosonSectorInner_add_*`, `bosonSectorInner_smul_*`) they
suffice to bound `creationComponent f n` on `Sym[ℂ]^n h` by induction on n.

The key identity, on pure tensor `⨂ₛ g ∈ Sym^(n+1)`:

  `bosonGramPerm h (Fin.cons f g) (Fin.cons f g)`
    `= ⟨f, f⟩ * bosonGramPerm h g g + ‖annihilation f n (⨂ₛ g)‖²`

This is equivalent to the squared-norm identity
  `‖a*(f) ψ‖² = ‖f‖² ‖ψ‖² + ‖a(f) ψ‖²`
on pure tensors, which is the operator-level statement of CCR
`[a(f), a*(f)] = ‖f‖²` after taking inner products against ψ.

The proof: apply the Laplace expansion `bosonGramPerm_cons_laplace` twice
(once on each side, with the second application going through
`bosonGramPerm_conj` to flip arguments), and match the resulting double sums
via reindexing.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics II*, §X.7. -/

/-- `(Fin.cons f g) ∘ Fin.succAbove (Fin.succ j) = Fin.cons f (g ∘ Fin.succAbove j)`.

    Geometrically: skipping position `j+1` in `(f, g_0, ..., g_n)` and reindexing
    yields `(f, [g without g_j])`. The proof is a case-split on `Fin.eq_zero_or_eq_succ`.

    This is a **pure-Fin combinatorial helper** for the eventual sector-level
    CCR proof on pure tensors. Session 319 attempted the full
    `bosonGramPerm_cons_self_decomp` (the j ≥ 1 reorganization) but ran into
    persistent dependent-elaboration issues with `Fin.cons` in fresh
    `have`-statements: Lean failed to unify the dependent codomain
    `(Fin.cons _ _ : (i : Fin (n+1)) → ?α i)` against the expected
    non-dependent `Fin (n+1) → h`. Three workarounds attempted (explicit type
    annotation, `show`/`change`, `simp` vs `simp only` for eta-reduction)
    all bounced off different parts of the same elaborator wall. -/
private lemma cons_comp_succAbove_succ {α : Type*} (f : α) {n : ℕ}
    (g : Fin (n + 1) → α) (j : Fin (n + 1)) :
    (Fin.cons f g) ∘ Fin.succAbove (Fin.succ j) = Fin.cons f (g ∘ Fin.succAbove j) := by
  funext i
  rcases Fin.eq_zero_or_eq_succ i with rfl | ⟨i', rfl⟩
  · -- i = 0: succAbove (Fin.succ j) 0 = 0 (since Fin.succ j ≠ 0), so both sides reduce to f.
    simp [Fin.succ_succAbove_zero]
  · -- i = Fin.succ i': use Fin.succ_succAbove_succ to commute succ past succAbove.
    simp [Fin.succ_succAbove_succ]

/-! ### `Fin.cons` non-dependent wrapper (session 320 Phase A)

`Fin.cons : (a : α 0) → ((i : Fin n) → α i.succ) → ((i : Fin (n+1)) → α i)` has a
dependent codomain. Inside fresh `have`-statements where the motive isn't fixed
by context, Lean creates metavariables for `α` and fails to unify them against
the expected non-dependent codomain (the "Fin.cons elaboration trap" of session
319). The wrapper below is *definitionally* `Fin.cons` but exposes a
non-dependent signature `α → (Fin n → α) → (Fin (n+1) → α)`, sidestepping the
trap. Simp lemmas `prependCons_zero` / `prependCons_succ` recover the value at
each index. -/

/-- Non-dependent wrapper for `Fin.cons`. Identical value, easier elaboration. -/
private def prependCons {α : Type*} {n : ℕ} (f : α) (g : Fin n → α) :
    Fin (n + 1) → α :=
  Fin.cons f g

private lemma prependCons_eq_cons {α : Type*} {n : ℕ} (f : α) (g : Fin n → α) :
    prependCons f g = Fin.cons f g := rfl

@[simp] private lemma prependCons_zero {α : Type*} {n : ℕ} (f : α) (g : Fin n → α) :
    prependCons f g 0 = f := rfl

@[simp] private lemma prependCons_succ {α : Type*} {n : ℕ} (f : α) (g : Fin n → α)
    (i : Fin n) : prependCons f g i.succ = g i := rfl

/-- `cons_comp_succAbove_succ` restated for `prependCons`. -/
private lemma prependCons_comp_succAbove_succ {α : Type*} (f : α) {n : ℕ}
    (g : Fin (n + 1) → α) (j : Fin (n + 1)) :
    prependCons f g ∘ Fin.succAbove (Fin.succ j) =
      prependCons f (g ∘ Fin.succAbove j) :=
  cons_comp_succAbove_succ f g j

/-! ### Sector-level CCR on pure tensors (session 320, supersedes session 319's deferred block)

The next two lemmas implement the **sector-level canonical commutation
relation on pure tensors** — Reed-Simon Vol II §X.7 — using the `prependCons`
wrapper from Phase A to sidestep the `Fin.cons` elaboration trap that bounced
session 319. Together with sesquilinearity (`bosonSectorInner_add_*`,
`bosonSectorInner_smul_*`) and induction on `n`, this closes
`creationComponent_bounded` (FockSpaceContinuityHarness.lean). -/

/-- **Laplace expansion through second-argument cons.**

    `bosonGramPerm h g (Fin.cons f h')
      = ∑ k, star⟨f, g k⟩ * bosonGramPerm h (g ∘ k.succAbove) h'`.

    Combines `bosonGramPerm_cons_laplace` (first-argument expansion, a theorem since s919)
    with `bosonGramPerm_conj` (conjugation symmetry) to get the
    second-argument expansion. -/
private lemma bosonGramPerm_g_cons {n : ℕ}
    (g : Fin (n + 1) → h) (f : h) (h' : Fin n → h) :
    bosonGramPerm h g (Fin.cons f h')
      = ∑ k : Fin (n + 1), starRingEnd ℂ (@inner ℂ h _ f (g k))
          * bosonGramPerm h (g ∘ Fin.succAbove k) h' := by
  -- bosonGramPerm h g (Fin.cons f h') = star (bosonGramPerm h (Fin.cons f h') g)
  rw [← bosonGramPerm_conj h (Fin.cons f h') g,
      bosonGramPerm_cons_laplace h f h' g, map_sum]
  apply Finset.sum_congr rfl
  intro k _
  rw [map_mul]
  -- Goal: star ⟨f, g k⟩ * star (bosonGramPerm h h' (fun i => g (k.succAbove i)))
  --     = star ⟨f, g k⟩ * bosonGramPerm h (g ∘ Fin.succAbove k) h'
  congr 1
  -- star (bosonGramPerm h h' (fun i => g (k.succAbove i)))
  --   = bosonGramPerm h (fun i => g (k.succAbove i)) h'
  --   = bosonGramPerm h (g ∘ Fin.succAbove k) h'   [eta]
  exact bosonGramPerm_conj h h' (fun i => g (Fin.succAbove k i))

/-- `bosonSectorInner h n 0 y = 0` (additivity of the inner in its first arg). -/
private lemma bosonSectorInner_zero_left (n : ℕ) (y : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n (0 : BosonNParticleSpaceAlg h n) y = 0 := by
  -- bsi(0 + 0, y) = bsi(0, y) + bsi(0, y); since 0 + 0 = 0, get bsi(0, y) = 2 * bsi(0, y),
  -- hence bsi(0, y) = 0.
  have hadd : bosonSectorInner h n (0 : BosonNParticleSpaceAlg h n) y =
              bosonSectorInner h n 0 y + bosonSectorInner h n 0 y := by
    nth_rw 1 [show (0 : BosonNParticleSpaceAlg h n) = 0 + 0 from (zero_add _).symm]
    exact bosonSectorInner_add_left h n 0 0 y
  have : bosonSectorInner h n 0 y + 0 = bosonSectorInner h n 0 y + bosonSectorInner h n 0 y := by
    rw [add_zero]; exact hadd
  exact (add_left_cancel this).symm

/-- `bosonSectorInner h n x 0 = 0` (additivity in the second arg, via conjugation symmetry). -/
private lemma bosonSectorInner_zero_right (n : ℕ) (x : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n x (0 : BosonNParticleSpaceAlg h n) = 0 := by
  have hcs := bosonSectorInner_conj_symm h n x 0
  rw [bosonSectorInner_zero_left h n x, map_zero] at hcs
  exact hcs.symm

/-- Finite-sum extension of `bosonSectorInner_add_left`. -/
private lemma bosonSectorInner_sum_left {ι : Type*} (n : ℕ) (s : Finset ι)
    (φ : ι → BosonNParticleSpaceAlg h n) (ψ : BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n (∑ i ∈ s, φ i) ψ =
      ∑ i ∈ s, bosonSectorInner h n (φ i) ψ := by
  classical
  induction s using Finset.induction with
  | empty => simp [bosonSectorInner_zero_left h n ψ]
  | insert a t ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha,
        bosonSectorInner_add_left, ih]

/-- Finite-sum extension of `bosonSectorInner_add_right`. -/
private lemma bosonSectorInner_sum_right {ι : Type*} (n : ℕ) (s : Finset ι)
    (ψ : BosonNParticleSpaceAlg h n) (φ : ι → BosonNParticleSpaceAlg h n) :
    bosonSectorInner h n ψ (∑ i ∈ s, φ i) =
      ∑ i ∈ s, bosonSectorInner h n ψ (φ i) := by
  classical
  induction s using Finset.induction with
  | empty => simp [bosonSectorInner_zero_right h n ψ]
  | insert a t ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha,
        bosonSectorInner_add_right, ih]

set_option backward.isDefEq.respectTransparency false in
/-- **Sesquilinear expansion of `bosonSectorInner` of two annihilation results
    on the same pure tensor.**

    Expanding the diagonal `⟨a(f) ⨂ₛ g, a(f) ⨂ₛ g⟩` via `annihilationFun_tprod`
    plus sesquilinearity, giving the double-sum form needed for the
    sector-CCR identity. -/
private lemma bosonSectorInner_annihilation_self_pure_tensor
    {n : ℕ} (f : h) (g : Fin (n + 1) → h) :
    bosonSectorInner h n
        (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
        (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
      = ∑ k1 : Fin (n + 1), ∑ k2 : Fin (n + 1),
          starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (g k2)
            * bosonGramPerm h (g ∘ Fin.succAbove k1) (g ∘ Fin.succAbove k2) := by
  -- Unfold annihilationComponent on a pure tensor via annihilationFun_tprod.
  have ha : annihilationComponent h f n (SymmetricPower.tprod ℂ g)
      = ∑ j : Fin (n + 1),
          @inner ℂ h _ f (g j) • SymmetricPower.tprod ℂ (fun i => g (j.succAbove i)) := by
    change annihilationFun h f n (SymmetricPower.tprod ℂ g) = _
    exact annihilationFun_tprod h f n g
  rw [ha]
  -- Right-arg single-term expansion (for a fixed k1, distribute bSI over the RHS sum).
  have hexpand_right : ∀ k1 : Fin (n + 1),
      bosonSectorInner h n
          (@inner ℂ h _ f (g k1) •
            SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
          (∑ k2 : Fin (n + 1), @inner ℂ h _ f (g k2) •
            SymmetricPower.tprod ℂ (fun i => g (k2.succAbove i)))
        = ∑ k2 : Fin (n + 1),
            starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (g k2)
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (g ∘ Fin.succAbove k2) := by
    intro k1
    induction (Finset.univ : Finset (Fin (n + 1))) using Finset.induction with
    | empty =>
      simp only [Finset.sum_empty]
      rw [bosonSectorInner_zero_right]
    | @insert kk s hks ih =>
      rw [Finset.sum_insert hks, bosonSectorInner_add_right, ih,
          Finset.sum_insert hks]
      -- Goal: bSI X (⟨f, g kk⟩ • tprod_{kk.succAbove}) + ∑_s term
      --     = (star⟨f, g k1⟩ * ⟨f, g kk⟩ * bgp) + ∑_s term
      have hsingle : bosonSectorInner h n
            (@inner ℂ h _ f (g k1) •
              SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
            (@inner ℂ h _ f (g kk) •
              SymmetricPower.tprod ℂ (fun i => g (kk.succAbove i)))
          = starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (g kk)
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (g ∘ Fin.succAbove kk) := by
        calc bosonSectorInner h n
              (@inner ℂ h _ f (g k1) •
                SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
              (@inner ℂ h _ f (g kk) •
                SymmetricPower.tprod ℂ (fun i => g (kk.succAbove i)))
            = starRingEnd ℂ (@inner ℂ h _ f (g k1)) *
                bosonSectorInner h n
                  (SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
                  (@inner ℂ h _ f (g kk) •
                    SymmetricPower.tprod ℂ (fun i => g (kk.succAbove i))) :=
              bosonSectorInner_smul_left h n _ _ _
          _ = starRingEnd ℂ (@inner ℂ h _ f (g k1)) *
              (@inner ℂ h _ f (g kk) *
                bosonSectorInner h n
                  (SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
                  (SymmetricPower.tprod ℂ (fun i => g (kk.succAbove i)))) := by
              congr 1
              exact bosonSectorInner_smul_right h n _ _ _
          _ = starRingEnd ℂ (@inner ℂ h _ f (g k1)) *
              (@inner ℂ h _ f (g kk) *
                bosonGramPerm h (g ∘ Fin.succAbove k1) (g ∘ Fin.succAbove kk)) := by
              congr 2
              exact bosonSectorInner_tprod_tprod h n _ _
          _ = starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (g kk)
                * bosonGramPerm h (g ∘ Fin.succAbove k1) (g ∘ Fin.succAbove kk) := by
              ring
      rw [hsingle]
  -- Left-arg expansion (distribute bSI over LHS sum, generalized over a Finset `t`).
  suffices H : ∀ t : Finset (Fin (n + 1)),
      bosonSectorInner h n
          (∑ k1 ∈ t, @inner ℂ h _ f (g k1) •
            SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
          (∑ k2 : Fin (n + 1), @inner ℂ h _ f (g k2) •
            SymmetricPower.tprod ℂ (fun i => g (k2.succAbove i)))
        = ∑ k1 ∈ t, ∑ k2 : Fin (n + 1),
            starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (g k2)
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (g ∘ Fin.succAbove k2) from
    H Finset.univ
  intro t
  induction t using Finset.induction with
  | empty =>
    simp only [Finset.sum_empty]
    rw [bosonSectorInner_zero_left]
  | @insert kk s hks ih =>
    rw [Finset.sum_insert hks, bosonSectorInner_add_left, ih,
        Finset.sum_insert hks]
    congr 1
    exact hexpand_right kk

set_option backward.isDefEq.respectTransparency false in
/-- **Off-diagonal sesquilinear expansion of `bSI ∘ annihilation` on pure tensors**.

    Polarization of `bosonSectorInner_annihilation_self_pure_tensor`:
    same proof structure with `g` on the left arg and `k` on the right.

    For `f : h` and `g, k : Fin (n+1) → h`,
    `bSI n (a(f) ⨂ₛ g) (a(f) ⨂ₛ k)
       = ∑_{k1, k2} star⟨f, g k1⟩ · ⟨f, k k2⟩ · bgp h (g ∘ succAbove k1) (k ∘ succAbove k2)`.

    Together with the off-diagonal CCR identity (forthcoming), this closes
    the sesquilinear extension of the pure-tensor CCR to all of Sym^(n+1).
    Path 1 of the Phase C closure (see fockspace-mathlib-scope-317.md). -/
private lemma bosonSectorInner_annihilation_pure_tensor_off_diag
    {n : ℕ} (f : h) (g k : Fin (n + 1) → h) :
    bosonSectorInner h n
        (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
        (annihilationComponent h f n (SymmetricPower.tprod ℂ k))
      = ∑ k1 : Fin (n + 1), ∑ k2 : Fin (n + 1),
          starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (k k2)
            * bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove k2) := by
  have ha_left : annihilationComponent h f n (SymmetricPower.tprod ℂ g)
      = ∑ j : Fin (n + 1),
          @inner ℂ h _ f (g j) • SymmetricPower.tprod ℂ (fun i => g (j.succAbove i)) := by
    change annihilationFun h f n (SymmetricPower.tprod ℂ g) = _
    exact annihilationFun_tprod h f n g
  have ha_right : annihilationComponent h f n (SymmetricPower.tprod ℂ k)
      = ∑ j : Fin (n + 1),
          @inner ℂ h _ f (k j) • SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)) := by
    change annihilationFun h f n (SymmetricPower.tprod ℂ k) = _
    exact annihilationFun_tprod h f n k
  rw [ha_left, ha_right]
  have hexpand_right : ∀ k1 : Fin (n + 1),
      bosonSectorInner h n
          (@inner ℂ h _ f (g k1) •
            SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
          (∑ k2 : Fin (n + 1), @inner ℂ h _ f (k k2) •
            SymmetricPower.tprod ℂ (fun i => k (k2.succAbove i)))
        = ∑ k2 : Fin (n + 1),
            starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (k k2)
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove k2) := by
    intro k1
    induction (Finset.univ : Finset (Fin (n + 1))) using Finset.induction with
    | empty =>
      simp only [Finset.sum_empty]
      rw [bosonSectorInner_zero_right]
    | @insert kk s hks ih =>
      rw [Finset.sum_insert hks, bosonSectorInner_add_right, ih,
          Finset.sum_insert hks]
      have hsingle : bosonSectorInner h n
            (@inner ℂ h _ f (g k1) •
              SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
            (@inner ℂ h _ f (k kk) •
              SymmetricPower.tprod ℂ (fun i => k (kk.succAbove i)))
          = starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (k kk)
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove kk) := by
        calc bosonSectorInner h n
              (@inner ℂ h _ f (g k1) •
                SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
              (@inner ℂ h _ f (k kk) •
                SymmetricPower.tprod ℂ (fun i => k (kk.succAbove i)))
            = starRingEnd ℂ (@inner ℂ h _ f (g k1)) *
                bosonSectorInner h n
                  (SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
                  (@inner ℂ h _ f (k kk) •
                    SymmetricPower.tprod ℂ (fun i => k (kk.succAbove i))) :=
              bosonSectorInner_smul_left h n _ _ _
          _ = starRingEnd ℂ (@inner ℂ h _ f (g k1)) *
              (@inner ℂ h _ f (k kk) *
                bosonSectorInner h n
                  (SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
                  (SymmetricPower.tprod ℂ (fun i => k (kk.succAbove i)))) := by
              congr 1
              exact bosonSectorInner_smul_right h n _ _ _
          _ = starRingEnd ℂ (@inner ℂ h _ f (g k1)) *
              (@inner ℂ h _ f (k kk) *
                bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove kk)) := by
              congr 2
              exact bosonSectorInner_tprod_tprod h n _ _
          _ = starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (k kk)
                * bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove kk) := by
              ring
      rw [hsingle]
  suffices H : ∀ t : Finset (Fin (n + 1)),
      bosonSectorInner h n
          (∑ k1 ∈ t, @inner ℂ h _ f (g k1) •
            SymmetricPower.tprod ℂ (fun i => g (k1.succAbove i)))
          (∑ k2 : Fin (n + 1), @inner ℂ h _ f (k k2) •
            SymmetricPower.tprod ℂ (fun i => k (k2.succAbove i)))
        = ∑ k1 ∈ t, ∑ k2 : Fin (n + 1),
            starRingEnd ℂ (@inner ℂ h _ f (g k1)) * @inner ℂ h _ f (k k2)
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove k2) from
    H Finset.univ
  intro t
  induction t using Finset.induction with
  | empty =>
    simp only [Finset.sum_empty]
    rw [bosonSectorInner_zero_left]
  | @insert kk s hks ih =>
    rw [Finset.sum_insert hks, bosonSectorInner_add_left, ih,
        Finset.sum_insert hks]
    congr 1
    exact hexpand_right kk

/-- **Sector-level CCR identity on pure tensors** (Reed-Simon Vol II §X.7).

    `bosonGramPerm h (Fin.cons f g) (Fin.cons f g)
      = ⟨f, f⟩ * bosonGramPerm h g g
        + ⟨a(f) ⨂ₛ g, a(f) ⨂ₛ g⟩_{Sym^n}`.

    The squared-norm form of the canonical commutation relation
    `[a(f), a*(f)] = ‖f‖²` restricted to pure tensors. With sesquilinearity
    and induction on `n`, this suffices to bound `creationComponent f n`,
    closing `creationComponent_bounded` (FockSpaceContinuityHarness.lean). -/
private lemma bosonGramPerm_cons_self_decomp {n : ℕ}
    (f : h) (g : Fin (n + 1) → h) :
    bosonGramPerm h (Fin.cons f g) (Fin.cons f g)
      = @inner ℂ h _ f f * bosonGramPerm h g g
        + bosonSectorInner h n
            (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
            (annihilationComponent h f n (SymmetricPower.tprod ℂ g)) := by
  -- Step 1: Laplace expand LHS along the cons of arg 1.
  rw [bosonGramPerm_cons_laplace h f g (Fin.cons f g)]
  -- Step 2: Split the (n+2)-sum at j=0 vs j=j'.succ.
  rw [Fin.sum_univ_succ]
  -- Step 3: Substitute the bosonSectorInner on the RHS.
  rw [bosonSectorInner_annihilation_self_pure_tensor h f g]
  -- Step 4: Simplify the j=0 summand to ⟨f, f⟩ * bosonGramPerm h g g.
  have h_j0 :
      @inner ℂ h _ f ((Fin.cons f g : Fin (n + 2) → h) 0) *
        bosonGramPerm h g (fun i =>
          (Fin.cons f g : Fin (n + 2) → h) ((0 : Fin (n + 2)).succAbove i))
      = @inner ℂ h _ f f * bosonGramPerm h g g := by
    -- (Fin.cons f g) 0 = f and (0 : Fin (n+2)).succAbove i = i.succ → (Fin.cons f g) i.succ = g i.
    have hg : (fun i : Fin (n + 1) =>
          (Fin.cons f g : Fin (n + 2) → h) ((0 : Fin (n + 2)).succAbove i)) = g := by
      funext i
      rw [Fin.zero_succAbove, Fin.cons_succ]
    rw [hg, Fin.cons_zero]
  rw [h_j0]
  -- Step 5: Cancel the ⟨f, f⟩ * bosonGramPerm h g g term on each side.
  rw [add_right_inj]
  -- Step 6: Simplify each j'-term using cons_succ + cons_comp_succAbove_succ + bosonGramPerm_g_cons.
  -- Each j'-term becomes ⟨f, g j'⟩ * (∑ k, star⟨f, g k⟩ * bgp(g ∘ k.succAbove)(g ∘ j'.succAbove)).
  -- Distribute mul into the inner sum.
  have hsimp : ∀ j' : Fin (n + 1),
      @inner ℂ h _ f ((Fin.cons f g : Fin (n + 2) → h) j'.succ) *
        bosonGramPerm h g
          (fun i => (Fin.cons f g : Fin (n + 2) → h) (j'.succ.succAbove i))
      = ∑ k : Fin (n + 1),
          @inner ℂ h _ f (g j') *
            (starRingEnd ℂ (@inner ℂ h _ f (g k))
              * bosonGramPerm h (g ∘ Fin.succAbove k) (g ∘ Fin.succAbove j')) := by
    intro j'
    rw [Fin.cons_succ]
    have h_eta : (fun i : Fin (n + 1) =>
          (Fin.cons f g : Fin (n + 2) → h) (j'.succ.succAbove i))
        = Fin.cons f (g ∘ Fin.succAbove j') := cons_comp_succAbove_succ f g j'
    rw [h_eta, bosonGramPerm_g_cons h g f (g ∘ Fin.succAbove j'), Finset.mul_sum]
  rw [Finset.sum_congr rfl (fun j' _ => hsimp j')]
  -- Step 7: Now LHS = ∑ j', ∑ k, ⟨f, g j'⟩ * (star⟨f, g k⟩ * bgp(...k.succAbove..., ...j'.succAbove...))
  --         RHS = ∑ k1, ∑ k2, star⟨f, g k1⟩ * ⟨f, g k2⟩ * bgp(...k1.succAbove..., ...k2.succAbove...)
  -- Swap the LHS sum order (j' ↔ k → k1, k → k1, j' → k2).
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k1 _
  apply Finset.sum_congr rfl
  intro k2 _
  ring

/-- **Off-diagonal sector-level CCR identity on pure tensors**.

    Polarization of `bosonGramPerm_cons_self_decomp`. For `g, k : Fin (n+1) → h`:

    `bgp h (Fin.cons f g) (Fin.cons f k)
       = ⟨f, f⟩ * bgp h g k
         + bSI h n (a(f) ⨂ₛ g) (a(f) ⨂ₛ k)`.

    Combined with sesquilinearity in (ψ, η), this extends the diagonal
    operator-form CCR from pure tensors to all of Sym^(n+1) via
    polarization (path 1 of the Phase C closure).

    Proof structure mirrors the diagonal `bosonGramPerm_cons_self_decomp`
    with `g → k` substitution on the right-arg side. -/
private lemma bosonGramPerm_cons_decomp_off_diag {n : ℕ}
    (f : h) (g k : Fin (n + 1) → h) :
    bosonGramPerm h (Fin.cons f g) (Fin.cons f k)
      = @inner ℂ h _ f f * bosonGramPerm h g k
        + bosonSectorInner h n
            (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
            (annihilationComponent h f n (SymmetricPower.tprod ℂ k)) := by
  rw [bosonGramPerm_cons_laplace h f g (Fin.cons f k)]
  rw [Fin.sum_univ_succ]
  rw [bosonSectorInner_annihilation_pure_tensor_off_diag h f g k]
  -- j=0 term: ⟨f, (cons f k) 0⟩ · bgp h g (fun i => (cons f k)(0.succAbove i))
  --         = ⟨f, f⟩ · bgp h g k.
  have h_j0 :
      @inner ℂ h _ f ((Fin.cons f k : Fin (n + 2) → h) 0) *
        bosonGramPerm h g (fun i =>
          (Fin.cons f k : Fin (n + 2) → h) ((0 : Fin (n + 2)).succAbove i))
      = @inner ℂ h _ f f * bosonGramPerm h g k := by
    have hk : (fun i : Fin (n + 1) =>
          (Fin.cons f k : Fin (n + 2) → h) ((0 : Fin (n + 2)).succAbove i)) = k := by
      funext i
      rw [Fin.zero_succAbove, Fin.cons_succ]
    rw [hk, Fin.cons_zero]
  rw [h_j0]
  rw [add_right_inj]
  -- Each j' term: ⟨f, k j'⟩ · bgp h g (fun i => (cons f k)(j'.succ.succAbove i))
  --         expands to a sum over k1 via cons_comp_succAbove_succ + bgp_g_cons.
  have hsimp : ∀ j' : Fin (n + 1),
      @inner ℂ h _ f ((Fin.cons f k : Fin (n + 2) → h) j'.succ) *
        bosonGramPerm h g
          (fun i => (Fin.cons f k : Fin (n + 2) → h) (j'.succ.succAbove i))
      = ∑ k1 : Fin (n + 1),
          @inner ℂ h _ f (k j') *
            (starRingEnd ℂ (@inner ℂ h _ f (g k1))
              * bosonGramPerm h (g ∘ Fin.succAbove k1) (k ∘ Fin.succAbove j')) := by
    intro j'
    rw [Fin.cons_succ]
    have h_eta : (fun i : Fin (n + 1) =>
          (Fin.cons f k : Fin (n + 2) → h) (j'.succ.succAbove i))
        = Fin.cons f (k ∘ Fin.succAbove j') := cons_comp_succAbove_succ f k j'
    rw [h_eta, bosonGramPerm_g_cons h g f (k ∘ Fin.succAbove j'), Finset.mul_sum]
  rw [Finset.sum_congr rfl (fun j' _ => hsimp j')]
  -- LHS = ∑_{j'} ∑_{k1} ⟨f, k j'⟩ * (star⟨f, g k1⟩ * bgp(g ∘ k1, k ∘ j'))
  -- RHS = ∑_{k1} ∑_{k2} star⟨f, g k1⟩ * ⟨f, k k2⟩ * bgp(g ∘ k1, k ∘ k2)
  -- Swap j' ↔ k1 then rename j' → k2.
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k1 _
  apply Finset.sum_congr rfl
  intro k2 _
  ring

/-- **Pure-tensor squared norm of `creationComponent`** equals the
    `bosonGramPerm` of the prepended-cons sequence. Pure plumbing of
    `creationFun_tprod` through `bosonSectorInner_tprod_tprod`. -/
private lemma creationComponent_tprod_sq_eq_gramPerm
    {n : ℕ} (f : h) (g : Fin n → h) :
    bosonSectorInner h (n + 1)
        (creationComponent h f n (SymmetricPower.tprod ℂ g))
        (creationComponent h f n (SymmetricPower.tprod ℂ g))
      = bosonGramPerm h (Fin.cons f g) (Fin.cons f g) := by
  -- creationComponent on a pure tensor prepends f via Fin.cons.
  show bosonSectorInner h (n + 1)
      (creationFun h f n (SymmetricPower.tprod ℂ g))
      (creationFun h f n (SymmetricPower.tprod ℂ g))
    = bosonGramPerm h (Fin.cons f g) (Fin.cons f g)
  rw [creationFun_tprod h f n g]
  exact bosonSectorInner_tprod_tprod h (n + 1) (Fin.cons f g) (Fin.cons f g)

/-- **Off-diagonal pure-tensor inner product of `creationComponent`** equals
    `bosonGramPerm` on the prepended-cons sequences. Polarization of
    `creationComponent_tprod_sq_eq_gramPerm`. -/
private lemma creationComponent_tprod_inner_eq_gramPerm
    {n : ℕ} (f : h) (g k : Fin n → h) :
    bosonSectorInner h (n + 1)
        (creationComponent h f n (SymmetricPower.tprod ℂ g))
        (creationComponent h f n (SymmetricPower.tprod ℂ k))
      = bosonGramPerm h (Fin.cons f g) (Fin.cons f k) := by
  show bosonSectorInner h (n + 1)
      (creationFun h f n (SymmetricPower.tprod ℂ g))
      (creationFun h f n (SymmetricPower.tprod ℂ k))
    = bosonGramPerm h (Fin.cons f g) (Fin.cons f k)
  rw [creationFun_tprod h f n g, creationFun_tprod h f n k]
  exact bosonSectorInner_tprod_tprod h (n + 1) (Fin.cons f g) (Fin.cons f k)

/-- **Operator-form CCR on pure tensors** (squared-norm version).

    For `g : Fin (n+1) → h`,
    `‖a*(f) ⨂ₛ g‖²_{Sym^(n+2)} = ⟨f, f⟩ · ‖⨂ₛ g‖²_{Sym^(n+1)} + ‖a(f) ⨂ₛ g‖²_{Sym^n}`.

    Annihilation maps `Sym^(n+1) → Sym^n`, so the n-shift on the
    annihilation term is intrinsic to the identity (not an off-by-one).
    This is `bosonGramPerm_cons_self_decomp` lifted to operator form via
    `creationComponent_tprod_sq_eq_gramPerm` + `bosonSectorInner_tprod_tprod`.
    The Reed-Simon identity in the form most useful for the inductive
    `creationComponent_bounded` chain. -/
private lemma creationComponent_tprod_sq_decomp
    {n : ℕ} (f : h) (g : Fin (n + 1) → h) :
    bosonSectorInner h (n + 2)
        (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
        (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
      = @inner ℂ h _ f f
          * bosonSectorInner h (n + 1)
              (SymmetricPower.tprod ℂ g) (SymmetricPower.tprod ℂ g)
        + bosonSectorInner h n
            (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
            (annihilationComponent h f n (SymmetricPower.tprod ℂ g)) := by
  rw [creationComponent_tprod_sq_eq_gramPerm h f g,
      bosonGramPerm_cons_self_decomp h f g,
      ← bosonSectorInner_tprod_tprod h (n + 1) g g]

/-- **Off-diagonal operator-form CCR on pure tensors**.

    Polarization of `creationComponent_tprod_sq_decomp`. For
    `g, k : Fin (n+1) → h`,
    `bSI (n+2) (a*(f) ⊗ₛ g) (a*(f) ⊗ₛ k)
       = ⟨f, f⟩ · bSI (n+1) (⊗ₛ g) (⊗ₛ k) + bSI n (a(f) ⊗ₛ g) (a(f) ⊗ₛ k)`.

    Both sides are sesquilinear in (g, k) when extended via the AddCon
    structure, so this identity propagates to all (ψ, η) ∈ Sym^(n+1) × Sym^(n+1)
    by linearity. The diagonal restriction `ψ = η` then closes the
    operator bound by induction on n. -/
private lemma creationComponent_tprod_inner_decomp_off_diag
    {n : ℕ} (f : h) (g k : Fin (n + 1) → h) :
    bosonSectorInner h (n + 2)
        (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
        (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ k))
      = @inner ℂ h _ f f
          * bosonSectorInner h (n + 1)
              (SymmetricPower.tprod ℂ g) (SymmetricPower.tprod ℂ k)
        + bosonSectorInner h n
            (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
            (annihilationComponent h f n (SymmetricPower.tprod ℂ k)) := by
  rw [creationComponent_tprod_inner_eq_gramPerm h f g k,
      bosonGramPerm_cons_decomp_off_diag h f g k,
      ← bosonSectorInner_tprod_tprod h (n + 1) g k]

/-- **Pure-tensor real-valued bound on `creationComponent`** via the Gram
    permanent absolute-value bound (Cauchy-Schwarz on each factor).

    `‖a*(f) ⨂ₛ g‖²_{Sym^(n+1)} ≤ (n+1)! · ‖f‖² · ∏ ‖g i‖²`.

    This is `creationComponent_tprod_sq_eq_gramPerm` chained with
    `bosonGramPerm_abs_le` and `Fin.prod_cons`. The constant `(n+1)!`
    is loose by a factor of `n!` versus the operator-norm bound — but
    sufficient for boundedness once lifted to general elements. -/
private lemma creationComponent_tprod_norm_sq_le
    {n : ℕ} (f : h) (g : Fin n → h) :
    ‖creationComponent h f n (SymmetricPower.tprod ℂ g)‖ ^ 2
      ≤ ((n + 1).factorial : ℝ) * ‖f‖ ^ 2 * (∏ i, ‖g i‖ ^ 2) := by
  -- ‖x‖² = re ⟨x, x⟩ for the Sym^(n+1) inner product
  rw [@norm_sq_eq_re_inner ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1))
      (creationComponent h f n (SymmetricPower.tprod ℂ g))]
  -- The inner product = bosonSectorInner = bosonGramPerm of cons
  have hsq : @inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      (creationComponent h f n (SymmetricPower.tprod ℂ g))
      (creationComponent h f n (SymmetricPower.tprod ℂ g))
      = bosonGramPerm h (Fin.cons f g) (Fin.cons f g) :=
    creationComponent_tprod_sq_eq_gramPerm h f g
  rw [hsq]
  -- re z ≤ |re z| ≤ ‖z‖
  refine le_trans (RCLike.re_le_norm _) ?_
  -- ‖bgp h (cons f g) (cons f g)‖ ≤ (n+1)! · ∏ ‖cons f g‖ · ∏ ‖cons f g‖
  refine le_trans (bosonGramPerm_abs_le h (Fin.cons f g) (Fin.cons f g)) ?_
  -- ∏ ‖cons f g i‖ = ‖f‖ · ∏ ‖g i‖, so product² = ‖f‖² · ∏‖g i‖²
  have hprod : (∏ i, ‖(Fin.cons f g : Fin (n + 1) → h) i‖) = ‖f‖ * ∏ i, ‖g i‖ := by
    rw [show (fun i : Fin (n + 1) => ‖(Fin.cons f g : Fin (n + 1) → h) i‖)
        = Fin.cons (‖f‖) (fun i => ‖g i‖) by
          funext i; refine Fin.cases ?_ ?_ i <;> simp]
    exact Fin.prod_cons ‖f‖ _
  -- Two factors of the prod, so two ‖f‖ · ∏‖g‖ — square them out.
  rw [hprod]
  have hsq_g : (∏ i, ‖g i‖) ^ 2 = ∏ i, ‖g i‖ ^ 2 := by
    rw [← Finset.prod_pow]
  -- Goal: ((n+1)! : ℝ) * (‖f‖ * ∏‖g i‖) * (‖f‖ * ∏‖g i‖)
  --       ≤ ((n+1)! : ℝ) * ‖f‖² * ∏ ‖g i‖²
  -- Pull squares: (‖f‖ * P)² = ‖f‖² * P². Then the two sides are equal.
  have heq : ((n + 1).factorial : ℝ) * (‖f‖ * ∏ i, ‖g i‖) * (‖f‖ * ∏ i, ‖g i‖)
      = ((n + 1).factorial : ℝ) * ‖f‖ ^ 2 * ∏ i, ‖g i‖ ^ 2 := by
    rw [← hsq_g]; ring
  exact heq.le

/-! ### Phase C step 3d (session 320): sesquilinear lift to general elements

The pure-tensor off-diagonal CCR identity
`creationComponent_tprod_inner_decomp_off_diag` lifts to all
`(ψ, η) ∈ Sym^(n+1) h × Sym^(n+1) h` by sesquilinearity. Both sides are
linear in `η` (creation/annihilation are linear maps; `bosonSectorInner`
is linear in its right argument) and conjugate-linear in `ψ`. The proof
mirrors `annihilationComponent_adjoint` (FockSpace.lean §x.7), using a
double `AddCon.induction_on` to reduce to PiTensor representatives,
followed by nested `PiTensorProduct.induction_on'`. The diagonal restriction
`ψ = η` then yields the operator-form CCR
`‖a*(f) ψ‖²_{Sym^(n+2)} = ‖f‖² · ‖ψ‖²_{Sym^(n+1)} + ‖a(f) ψ‖²_{Sym^n}`,
which closes the operator bound on `creationComponent` by induction on n. -/

/-- **Off-diagonal sector-level CCR identity, lifted to general elements**.

    Extends `creationComponent_tprod_inner_decomp_off_diag` from
    `(⊗ₛg, ⊗ₛk)` to all `(ψ, η) ∈ BosonNParticleSpaceAlg h (n+1) ×
    BosonNParticleSpaceAlg h (n+1)` via sesquilinearity. The diagonal case
    `ψ = η` gives the operator-form CCR
    `‖a*(f) ψ‖² = ‖f‖² · ‖ψ‖² + ‖a(f) ψ‖²`, which is the load-bearing
    identity for the inductive operator-bound proof on
    `creationComponent`. -/
private lemma creationComponent_inner_decomp_general {n : ℕ}
    (f : h) (ψ η : BosonNParticleSpaceAlg h (n + 1)) :
    bosonSectorInner h (n + 2)
        (creationComponent h f (n + 1) ψ)
        (creationComponent h f (n + 1) η)
      = @inner ℂ h _ f f
          * bosonSectorInner h (n + 1) ψ η
        + bosonSectorInner h n
            (annihilationComponent h f n ψ)
            (annihilationComponent h f n η) := by
  -- Reduce ψ, η to PiTensor representatives.
  suffices H : ∀ (a b : ⨂[ℂ] (_ : Fin (n + 1)), h),
      bosonSectorInner h (n + 2)
          (creationComponent h f (n + 1)
            ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' a))
          (creationComponent h f (n + 1)
            ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b))
        = @inner ℂ h _ f f
            * bosonSectorInner h (n + 1)
                ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' a)
                ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b)
          + bosonSectorInner h n
              (annihilationComponent h f n
                ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' a))
              (annihilationComponent h f n
                ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b)) by
    induction ψ using AddCon.induction_on with
    | H a =>
      induction η using AddCon.induction_on with
      | H b => exact H a b
  -- Nested induction on a (outer) and b (inner).
  intro a
  refine a.induction_on' (fun {c g} => ?_) (fun {a₁ a₂} iha₁ iha₂ => ?_)
  · -- Outer case: a = tprodCoeff c g.  Inner induction on b.
    intro b
    refine b.induction_on' (fun {d k} => ?_) (fun {b₁ b₂} ihb₁ ihb₂ => ?_)
    · -- Generator-generator case.
      have h_mk_a : ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
            (PiTensorProduct.tprodCoeff ℂ c g) :
              BosonNParticleSpaceAlg h (n + 1)) = c • SymmetricPower.tprod ℂ g := by
        rw [PiTensorProduct.tprodCoeff_eq_smul_tprod]; rfl
      have h_mk_b : ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
            (PiTensorProduct.tprodCoeff ℂ d k) :
              BosonNParticleSpaceAlg h (n + 1)) = d • SymmetricPower.tprod ℂ k := by
        rw [PiTensorProduct.tprodCoeff_eq_smul_tprod]; rfl
      rw [h_mk_a, h_mk_b]
      -- Push c, d through creation and annihilation via LinearMap.map_smul (as `have`).
      have h_cre_c : (creationComponent h f (n + 1)) (c • SymmetricPower.tprod ℂ g) =
          c • (creationComponent h f (n + 1)) (SymmetricPower.tprod ℂ g) :=
        LinearMap.map_smul (creationComponent h f (n + 1)) c (SymmetricPower.tprod ℂ g)
      have h_cre_d : (creationComponent h f (n + 1)) (d • SymmetricPower.tprod ℂ k) =
          d • (creationComponent h f (n + 1)) (SymmetricPower.tprod ℂ k) :=
        LinearMap.map_smul (creationComponent h f (n + 1)) d (SymmetricPower.tprod ℂ k)
      have h_ann_c : (annihilationComponent h f n) (c • SymmetricPower.tprod ℂ g) =
          c • (annihilationComponent h f n) (SymmetricPower.tprod ℂ g) :=
        LinearMap.map_smul (annihilationComponent h f n) c (SymmetricPower.tprod ℂ g)
      have h_ann_d : (annihilationComponent h f n) (d • SymmetricPower.tprod ℂ k) =
          d • (annihilationComponent h f n) (SymmetricPower.tprod ℂ k) :=
        LinearMap.map_smul (annihilationComponent h f n) d (SymmetricPower.tprod ℂ k)
      rw [h_cre_c, h_cre_d, h_ann_c, h_ann_d]
      -- Pull out c, d via bSI sesquilinearity, packaged as `have`s, then
      -- combine with the pure-tensor identity via `linear_combination`.
      have h_lhs_smul :
          bosonSectorInner h (n + 2)
              (c • creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
              (d • creationComponent h f (n + 1) (SymmetricPower.tprod ℂ k))
            = starRingEnd ℂ c * d *
                bosonSectorInner h (n + 2)
                  (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
                  (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ k)) := by
        have h1 := bosonSectorInner_smul_left h (n + 2) c
              (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
              (d • creationComponent h f (n + 1) (SymmetricPower.tprod ℂ k))
        have h2 := bosonSectorInner_smul_right h (n + 2) d
              (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ g))
              (creationComponent h f (n + 1) (SymmetricPower.tprod ℂ k))
        linear_combination h1 + (starRingEnd ℂ c) * h2
      have h_rhs1_smul :
          bosonSectorInner h (n + 1) (c • SymmetricPower.tprod ℂ g)
              (d • SymmetricPower.tprod ℂ k)
            = starRingEnd ℂ c * d *
                bosonSectorInner h (n + 1) (SymmetricPower.tprod ℂ g)
                  (SymmetricPower.tprod ℂ k) := by
        have h1 := bosonSectorInner_smul_left h (n + 1) c
              (SymmetricPower.tprod ℂ g) (d • SymmetricPower.tprod ℂ k)
        have h2 := bosonSectorInner_smul_right h (n + 1) d
              (SymmetricPower.tprod ℂ g) (SymmetricPower.tprod ℂ k)
        linear_combination h1 + (starRingEnd ℂ c) * h2
      have h_rhs2_smul :
          bosonSectorInner h n
              (c • annihilationComponent h f n (SymmetricPower.tprod ℂ g))
              (d • annihilationComponent h f n (SymmetricPower.tprod ℂ k))
            = starRingEnd ℂ c * d *
                bosonSectorInner h n
                  (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
                  (annihilationComponent h f n (SymmetricPower.tprod ℂ k)) := by
        have h1 := bosonSectorInner_smul_left h n c
              (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
              (d • annihilationComponent h f n (SymmetricPower.tprod ℂ k))
        have h2 := bosonSectorInner_smul_right h n d
              (annihilationComponent h f n (SymmetricPower.tprod ℂ g))
              (annihilationComponent h f n (SymmetricPower.tprod ℂ k))
        linear_combination h1 + (starRingEnd ℂ c) * h2
      have h_pt := creationComponent_tprod_inner_decomp_off_diag h f g k
      linear_combination h_lhs_smul + (starRingEnd ℂ c * d) * h_pt
        - (@inner ℂ h _ f f) * h_rhs1_smul - h_rhs2_smul
    · -- Inner additive: b = b₁ + b₂.
      set mka : BosonNParticleSpaceAlg h (n + 1) :=
        (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk'
          (PiTensorProduct.tprodCoeff ℂ c g) with hmka_def
      set mkb₁ : BosonNParticleSpaceAlg h (n + 1) :=
        (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b₁ with hmkb₁_def
      set mkb₂ : BosonNParticleSpaceAlg h (n + 1) :=
        (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b₂ with hmkb₂_def
      have h_mk_add :
          ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' (b₁ + b₂) :
            BosonNParticleSpaceAlg h (n + 1)) = mkb₁ + mkb₂ :=
        (AddCon.mk' _).map_add b₁ b₂
      have h_cre_add : (creationComponent h f (n + 1)) (mkb₁ + mkb₂) =
          (creationComponent h f (n + 1)) mkb₁ +
          (creationComponent h f (n + 1)) mkb₂ :=
        LinearMap.map_add (creationComponent h f (n + 1)) _ _
      have h_ann_add : (annihilationComponent h f n) (mkb₁ + mkb₂) =
          (annihilationComponent h f n) mkb₁ + (annihilationComponent h f n) mkb₂ :=
        LinearMap.map_add (annihilationComponent h f n) _ _
      rw [h_mk_add, h_cre_add, h_ann_add,
          bosonSectorInner_add_right h (n + 2) (creationComponent h f (n + 1) mka) _ _,
          bosonSectorInner_add_right h (n + 1) mka mkb₁ mkb₂,
          bosonSectorInner_add_right h n (annihilationComponent h f n mka) _ _,
          mul_add]
      linear_combination ihb₁ + ihb₂
  · -- Outer additive: a = a₁ + a₂.
    intro b
    set mka₁ : BosonNParticleSpaceAlg h (n + 1) :=
      (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' a₁ with hmka₁_def
    set mka₂ : BosonNParticleSpaceAlg h (n + 1) :=
      (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' a₂ with hmka₂_def
    set mkb : BosonNParticleSpaceAlg h (n + 1) :=
      (addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' b with hmkb_def
    have h_mk_add :
        ((addConGen (SymmetricPower.Rel ℂ (Fin (n + 1)) h)).mk' (a₁ + a₂) :
          BosonNParticleSpaceAlg h (n + 1)) = mka₁ + mka₂ :=
      (AddCon.mk' _).map_add a₁ a₂
    have h_cre_add : (creationComponent h f (n + 1)) (mka₁ + mka₂) =
        (creationComponent h f (n + 1)) mka₁ + (creationComponent h f (n + 1)) mka₂ :=
      LinearMap.map_add (creationComponent h f (n + 1)) _ _
    have h_ann_add : (annihilationComponent h f n) (mka₁ + mka₂) =
        (annihilationComponent h f n) mka₁ + (annihilationComponent h f n) mka₂ :=
      LinearMap.map_add (annihilationComponent h f n) _ _
    rw [h_mk_add, h_cre_add, h_ann_add,
        bosonSectorInner_add_left h (n + 2) _ _ (creationComponent h f (n + 1) mkb),
        bosonSectorInner_add_left h (n + 1) mka₁ mka₂ mkb,
        bosonSectorInner_add_left h n _ _ (annihilationComponent h f n mkb),
        mul_add]
    linear_combination iha₁ b + iha₂ b

/-- **Diagonal CCR norm-squared identity** (Phase C step 4 corollary).

    Specialization of `creationComponent_inner_decomp_general` to `ψ = η`,
    converted from the ℂ-valued identity to its real norm-squared form:

    `‖a*(f) ψ‖²_{Sym^(n+2)} = ‖f‖² · ‖ψ‖²_{Sym^(n+1)} + ‖a(f) ψ‖²_{Sym^n}`.

    This is the load-bearing identity for the inductive operator-bound proof
    on `creationComponent`. -/
lemma creationComponent_norm_sq_decomp {n : ℕ}
    (f : h) (ψ : BosonNParticleSpaceAlg h (n + 1)) :
    ‖creationComponent h f (n + 1) ψ‖ ^ 2
      = ‖f‖ ^ 2 * ‖ψ‖ ^ 2 + ‖annihilationComponent h f n ψ‖ ^ 2 := by
  -- Reduce ‖·‖² in BosonNParticleSpaceAlg to re bosonSectorInner via the instance.
  have h_norm_aux : ∀ {k : ℕ} (x : BosonNParticleSpaceAlg h k),
      ‖x‖ ^ 2 = RCLike.re (bosonSectorInner h k x x) := fun {k} x => by
    have h1 := @norm_sq_eq_re_inner ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h k) x
    rw [BosonNParticleSpaceAlg.inner_eq h k] at h1
    exact h1
  have h_f_sq : ‖f‖ ^ 2 = RCLike.re (@inner ℂ h _ f f) :=
    @norm_sq_eq_re_inner ℂ h _ _ _ f
  rw [h_norm_aux (creationComponent h f (n + 1) ψ),
      h_norm_aux ψ,
      h_norm_aux (annihilationComponent h f n ψ),
      h_f_sq,
      creationComponent_inner_decomp_general h f ψ ψ]
  -- RCLike.re distributes over +; on ℂ, .re of mul uses Complex.mul_re.
  -- Convert the goal back to Complex.re via the definitional equality.
  show ((@inner ℂ h _ f f * bosonSectorInner h (n + 1) ψ ψ
          + bosonSectorInner h n
              (annihilationComponent h f n ψ) (annihilationComponent h f n ψ)) : ℂ).re
        = (@inner ℂ h _ f f).re * (bosonSectorInner h (n + 1) ψ ψ).re
          + (bosonSectorInner h n
              (annihilationComponent h f n ψ) (annihilationComponent h f n ψ)).re
  rw [Complex.add_re, Complex.mul_re]
  have h_im_zero : (@inner ℂ h _ f f).im = 0 := @inner_self_im ℂ _ _ _ _ f
  rw [h_im_zero]
  ring

set_option backward.isDefEq.respectTransparency false in
/-- **Structural lemma at sector 0**: every `ψ : BosonNParticleSpaceAlg h 0`
    is a scalar multiple of `SymmetricPower.tprod ℂ Fin.elim0`.

    Sym^0 h is 1-dim over ℂ (isomorphic to ℂ via `symZeroToℂ`), with
    `tprod Fin.elim0` as the generator. The proof uses `AddCon.induction_on`
    to reduce to PiTensor representatives, then `PiTensorProduct.induction_on'`
    to handle pure tensors and additive sums. -/
lemma sym_zero_pure_form (ψ : BosonNParticleSpaceAlg h 0) :
    ∃ c : ℂ, ψ = c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h) := by
  induction ψ using AddCon.induction_on with
  | H a =>
    refine a.induction_on'
      (fun {c g} => ⟨c, ?_⟩)
      (fun {a₁ a₂} ⟨c₁, h₁⟩ ⟨c₂, h₂⟩ => ⟨c₁ + c₂, ?_⟩)
    · -- a = tprodCoeff c g.  g must be Fin.elim0 (only function Fin 0 → h).
      have hg : g = Fin.elim0 := funext (fun i => i.elim0)
      subst hg
      show ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk'
              (PiTensorProduct.tprodCoeff ℂ c (Fin.elim0 : Fin 0 → h)) :
            BosonNParticleSpaceAlg h 0)
          = c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)
      rw [PiTensorProduct.tprodCoeff_eq_smul_tprod]
      rfl
    · -- a = a₁ + a₂.  Use map_add via AddMonoidHom coercion + IHs.
      -- IHs h₁, h₂ use `↑a` notation; we use simp to handle the ↑/mk' display.
      have h_add : ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' (a₁ + a₂) :
                      BosonNParticleSpaceAlg h 0)
                  = ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' a₁ :
                      BosonNParticleSpaceAlg h 0)
                    + ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' a₂ :
                        BosonNParticleSpaceAlg h 0) :=
        ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk').map_add a₁ a₂
      calc ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' (a₁ + a₂) :
              BosonNParticleSpaceAlg h 0)
          = ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' a₁ :
              BosonNParticleSpaceAlg h 0)
            + ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk' a₂ :
                BosonNParticleSpaceAlg h 0) := h_add
        _ = c₁ • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)
            + c₂ • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h) := by
              -- h₁, h₂ are about ↑a₁, ↑a₂; ↑a = mk' a definitionally so exact closes.
              exact congr_arg₂ (· + ·) h₁ h₂
        _ = (c₁ + c₂) • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h) := by
              rw [← add_smul]

/-- **Norm of `tprod Fin.elim0` in Sym^0 h** equals 1.

    Same computation as in `vacuum_norm` (line 2375). Uses `@norm` with an
    explicit instance argument to pin the type to `BosonNParticleSpaceAlg h 0`,
    avoiding the def-unfolding-loses-instance issue. -/
lemma sym_zero_tprod_norm (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] [CompleteSpace h] :
    @norm (BosonNParticleSpaceAlg h 0)
        (BosonNParticleSpaceAlg.instNormedAddCommGroup h 0).toNorm
        (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)) = 1 := by
  rw [@norm_eq_sqrt_re_inner ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h 0)
      (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))]
  change Real.sqrt (RCLike.re (bosonSectorInner h 0
    (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))
    (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)))) = 1
  change Real.sqrt (RCLike.re (bosonZeroInner h
    (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))
    (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)))) = 1
  unfold bosonZeroInner
  rw [symZeroToℂ_tprod]
  simp [map_one, one_mul, RCLike.one_re, Real.sqrt_one]

/-- **Norm of `c • tprod Fin.elim0` in Sym^0 h** equals `‖c‖` (session 322).

    The `c • tprod` form has a `Norm` synthesis trap at sector 0 (the
    Pattern 5 def-unfolding tax in `docs/COERCION-DISPLAY-PATTERNS.md`).
    This lemma sidesteps that by computing the norm via the explicit
    `bosonZeroInner` form, accessing the `symZeroToℂ`/`symZeroToℂ_tprod`
    private machinery available in this file. -/
lemma sym_zero_smul_tprod_norm (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] [CompleteSpace h] (c : ℂ) :
    @norm (BosonNParticleSpaceAlg h 0)
        (BosonNParticleSpaceAlg.instNormedAddCommGroup h 0).toNorm
        (c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)) = ‖c‖ := by
  rw [@norm_eq_sqrt_re_inner ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h 0)
      (c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))]
  change Real.sqrt (RCLike.re (bosonSectorInner h 0
    (c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))
    (c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)))) = ‖c‖
  change Real.sqrt (RCLike.re (bosonZeroInner h
    (c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))
    (c • SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)))) = ‖c‖
  unfold bosonZeroInner
  rw [symZeroToℂ_smul, symZeroToℂ_tprod]
  -- Goal: sqrt (re (star (c • 1) * (c • 1))) = ‖c‖.
  simp only [mul_one]
  -- Goal: sqrt (re (starRingEnd ℂ c * c)) = ‖c‖.
  -- starRingEnd ℂ c = conj c, and RCLike.conj_mul gives conj c * c = ‖c‖^2 (in ℂ).
  have h_cm : (starRingEnd ℂ) c * c = ((‖c‖ ^ 2 : ℝ) : ℂ) := by
    rw [mul_comm]; exact_mod_cast RCLike.mul_conj c
  rw [h_cm]
  -- Goal: sqrt (RCLike.re ((‖c‖^2 : ℝ) : ℂ)) = ‖c‖.
  rw [show RCLike.re (((‖c‖ ^ 2 : ℝ) : ℂ)) = ‖c‖ ^ 2 from RCLike.ofReal_re _]
  exact Real.sqrt_sq (norm_nonneg _)

/-- **Continuity of bosonic creation at sector 0** (session 322 base case).

    Direct existence of a constant bounding `‖creationComponent f 0 ψ‖`
    by `‖ψ‖`. Proved using `sym_zero_pure_form` (every Sym^0 element
    is `c • tprod e₀`) and `sym_zero_smul_tprod_norm` (`‖c • tprod‖ = ‖c‖`).

    This is the n=0 base case of the eventual `creationComponent_bounded`
    induction. Lives in `FockSpace.lean` to access the private machinery
    needed to dodge the Pattern 5 def-unfolding tax. -/
lemma creationComponent_bounded_zero (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] [CompleteSpace h] (f : h) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h 0,
      ‖creationComponent h f 0 ψ‖ ≤ C * ‖ψ‖ := by
  refine ⟨‖creationComponent h f 0
      (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))‖, fun ψ => ?_⟩
  obtain ⟨c, hψ⟩ := sym_zero_pure_form h ψ
  -- ‖creation f 0 ψ‖ at sector 1 (no def-unfolding issue at n=1).
  have h_cre : creationComponent h f 0 ψ
        = c • creationComponent h f 0 (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)) := by
    rw [hψ]; exact LinearMap.map_smul _ _ _
  have h_cre_norm : ‖creationComponent h f 0 ψ‖ = ‖c‖ *
      ‖creationComponent h f 0 (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h))‖ := by
    rw [h_cre]; exact norm_smul _ _
  -- ‖ψ‖ at sector 0 via sym_zero_smul_tprod_norm (the private-machinery helper).
  have h_psi_norm : ‖ψ‖ = ‖c‖ := by
    rw [hψ]; exact sym_zero_smul_tprod_norm h c
  rw [h_cre_norm, h_psi_norm, mul_comm ‖c‖ _]

/-! ### Moved from FockSpaceContinuityHarness — boundedness theorems

Session 329 (Commit 2 of `prop-2026-04-25-003`): the boundedness
theorems and continuous-linear-map upgrades were moved here from
`FockSpaceContinuityHarness.lean` so that `creationH`/`annihilationH`
(the completion lifts used by the migrated `creation`/`annihilation`
operators below) can be defined in the same file.

The harness file retains aliases for backward compatibility. -/

/-- **Squared-norm identity via the adjoint** (session 315 helper, moved s329). -/
private lemma creationComponent_norm_sq_eq_inner_with_annihilation
    (f : h) (n : ℕ) (ψ : BosonNParticleSpaceAlg h n) :
    ‖creationComponent h f n ψ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ))) := by
  rw [@norm_sq_eq_re_inner ℂ _ _ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1))
        (creationComponent h f n ψ)]
  congr 1
  exact annihilationComponent_adjoint h f n ψ (creationComponent h f n ψ)

/-- **Conditional reduction** (session 315, moved s329). -/
theorem creation_bounded_of_annihilation_bounded
    (f : h) (n : ℕ)
    (hann : ∃ K : ℝ, ∀ φ : BosonNParticleSpaceAlg h (n + 1),
      ‖annihilationComponent h f n φ‖ ≤ K * ‖φ‖) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h n,
      ‖creationComponent h f n ψ‖ ≤ C * ‖ψ‖ := by
  obtain ⟨K, hK⟩ := hann
  refine ⟨max K 0, ?_⟩
  intro ψ
  set Cψ : ℝ := ‖creationComponent h f n ψ‖ with hCψ_def
  have hsq : Cψ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ))) := by
    rw [hCψ_def]
    exact creationComponent_norm_sq_eq_inner_with_annihilation h f n ψ
  have hCS :
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ))) ≤
        ‖ψ‖ * ‖annihilationComponent h f n (creationComponent h f n ψ)‖ := by
    refine le_trans ?_ (@norm_inner_le_norm ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h n) ψ
      (annihilationComponent h f n (creationComponent h f n ψ)))
    have := @RCLike.re_le_norm ℂ _
      (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ)))
    simpa using this
  have hannK : ‖annihilationComponent h f n (creationComponent h f n ψ)‖ ≤ K * Cψ := by
    rw [hCψ_def]
    exact hK (creationComponent h f n ψ)
  have hCψ_nonneg : 0 ≤ Cψ := norm_nonneg _
  have hψ_nonneg : 0 ≤ ‖ψ‖ := norm_nonneg _
  have hCψ_sq_le : Cψ ^ 2 ≤ ‖ψ‖ * (K * Cψ) := by
    rw [hsq]
    refine le_trans hCS ?_
    exact mul_le_mul_of_nonneg_left hannK hψ_nonneg
  rcases lt_or_eq_of_le hCψ_nonneg with hCψ_pos | hCψ_zero
  · have hCψ_ne : Cψ ≠ 0 := ne_of_gt hCψ_pos
    have h₁ : Cψ ^ 2 = Cψ * Cψ := sq Cψ
    have h₂ : Cψ * Cψ ≤ K * ‖ψ‖ * Cψ := by
      rw [← h₁]
      calc Cψ ^ 2 ≤ ‖ψ‖ * (K * Cψ) := hCψ_sq_le
        _ = K * ‖ψ‖ * Cψ := by ring
    have : Cψ ≤ K * ‖ψ‖ := by
      have := (mul_le_mul_iff_of_pos_right hCψ_pos).mp h₂
      exact this
    have hK_le_max : K ≤ max K 0 := le_max_left _ _
    calc Cψ ≤ K * ‖ψ‖ := this
      _ ≤ max K 0 * ‖ψ‖ := mul_le_mul_of_nonneg_right hK_le_max hψ_nonneg
  · rw [← hCψ_zero]
    have hmax_nn : 0 ≤ max K 0 := le_max_right _ _
    exact mul_nonneg hmax_nn hψ_nonneg

/-- **Symmetric squared-norm identity** (session 315 helper, moved s329). -/
private lemma annihilationComponent_norm_sq_eq_inner_with_creation
    (f : h) (n : ℕ) (φ : BosonNParticleSpaceAlg h (n + 1)) :
    ‖annihilationComponent h f n φ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ) := by
  rw [@norm_sq_eq_re_inner ℂ _ _ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n)
        (annihilationComponent h f n φ)]
  congr 1
  exact (annihilationComponent_adjoint h f n
    (annihilationComponent h f n φ) φ).symm

/-- **Conditional reduction (symmetric)** (session 315, moved s329). -/
theorem annihilation_bounded_of_creation_bounded
    (f : h) (n : ℕ)
    (hcre : ∃ K : ℝ, ∀ ψ : BosonNParticleSpaceAlg h n,
      ‖creationComponent h f n ψ‖ ≤ K * ‖ψ‖) :
    ∃ C : ℝ, ∀ φ : BosonNParticleSpaceAlg h (n + 1),
      ‖annihilationComponent h f n φ‖ ≤ C * ‖φ‖ := by
  obtain ⟨K, hK⟩ := hcre
  refine ⟨max K 0, ?_⟩
  intro φ
  set Cφ : ℝ := ‖annihilationComponent h f n φ‖ with hCφ_def
  have hsq : Cφ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ) := by
    rw [hCφ_def]
    exact annihilationComponent_norm_sq_eq_inner_with_creation h f n φ
  have hCS :
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ) ≤
        ‖creationComponent h f n (annihilationComponent h f n φ)‖ * ‖φ‖ := by
    refine le_trans ?_ (@norm_inner_le_norm ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1))
      (creationComponent h f n (annihilationComponent h f n φ)) φ)
    have := @RCLike.re_le_norm ℂ _
      (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ)
    simpa using this
  have hcreK : ‖creationComponent h f n (annihilationComponent h f n φ)‖ ≤ K * Cφ := by
    rw [hCφ_def]
    exact hK (annihilationComponent h f n φ)
  have hCφ_nonneg : 0 ≤ Cφ := norm_nonneg _
  have hφ_nonneg : 0 ≤ ‖φ‖ := norm_nonneg _
  have hCφ_sq_le : Cφ ^ 2 ≤ K * Cφ * ‖φ‖ :=
    hsq ▸ le_trans hCS (mul_le_mul_of_nonneg_right hcreK hφ_nonneg)
  rcases lt_or_eq_of_le hCφ_nonneg with hCφ_pos | hCφ_zero
  · have h₁ : Cφ ^ 2 = Cφ * Cφ := sq Cφ
    have h₂ : Cφ * Cφ ≤ K * ‖φ‖ * Cφ := by
      rw [← h₁]
      calc Cφ ^ 2 ≤ K * Cφ * ‖φ‖ := hCφ_sq_le
        _ = K * ‖φ‖ * Cφ := by ring
    have hbound : Cφ ≤ K * ‖φ‖ :=
      (mul_le_mul_iff_of_pos_right hCφ_pos).mp h₂
    have hK_le_max : K ≤ max K 0 := le_max_left _ _
    calc Cφ ≤ K * ‖φ‖ := hbound
      _ ≤ max K 0 * ‖φ‖ := mul_le_mul_of_nonneg_right hK_le_max hφ_nonneg
  · rw [← hCφ_zero]
    have hmax_nn : 0 ≤ max K 0 := le_max_right _ _
    exact mul_nonneg hmax_nn hφ_nonneg

/-- **Continuity of bosonic creation** (session 322, moved s329).
    Closed via `creationComponent_bounded_zero` (n=0) + induction with
    diagonal CCR `creationComponent_norm_sq_decomp` + adjoint reduction. -/
theorem creationComponent_bounded
    (f : h) (n : ℕ) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h n,
      ‖creationComponent h f n ψ‖ ≤ C * ‖ψ‖ := by
  induction n with
  | zero => exact creationComponent_bounded_zero h f
  | succ k ih =>
    obtain ⟨L_raw, hL_raw⟩ := annihilation_bounded_of_creation_bounded h f k ih
    set L : ℝ := max L_raw 0 with hL_def
    have hL_nn : (0 : ℝ) ≤ L := by rw [hL_def]; exact le_max_right _ _
    have hL : ∀ φ : BosonNParticleSpaceAlg h (k + 1),
        ‖annihilationComponent h f k φ‖ ≤ L * ‖φ‖ := fun φ =>
      le_trans (hL_raw φ)
        (mul_le_mul_of_nonneg_right (by rw [hL_def]; exact le_max_left _ _)
          (norm_nonneg _))
    refine ⟨Real.sqrt (‖f‖ ^ 2 + L ^ 2), fun φ => ?_⟩
    have h_le_sq :
        ‖creationComponent h f (k + 1) φ‖ ^ 2 ≤ (‖f‖ ^ 2 + L ^ 2) * ‖φ‖ ^ 2 := by
      rw [creationComponent_norm_sq_decomp]
      have h_ann_sq :
          ‖annihilationComponent h f k φ‖ ^ 2 ≤ L ^ 2 * ‖φ‖ ^ 2 := by
        have h1 := hL φ
        have h3 :
            ‖annihilationComponent h f k φ‖ ^ 2 ≤ (L * ‖φ‖) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) h1 2
        rw [mul_pow] at h3
        exact h3
      nlinarith [sq_nonneg (‖f‖ * ‖φ‖)]
    have h_norm_nn : (0 : ℝ) ≤ ‖creationComponent h f (k + 1) φ‖ := norm_nonneg _
    have h_sum_nn : (0 : ℝ) ≤ ‖f‖ ^ 2 + L ^ 2 := by positivity
    have h_norm_sq_eq :
        Real.sqrt (‖creationComponent h f (k + 1) φ‖ ^ 2)
          = ‖creationComponent h f (k + 1) φ‖ := Real.sqrt_sq h_norm_nn
    have h_rhs_eq :
        Real.sqrt ((‖f‖ ^ 2 + L ^ 2) * ‖φ‖ ^ 2)
          = Real.sqrt (‖f‖ ^ 2 + L ^ 2) * ‖φ‖ := by
      rw [Real.sqrt_mul h_sum_nn, Real.sqrt_sq (norm_nonneg _)]
    have h_sqrt_step :
        Real.sqrt (‖creationComponent h f (k + 1) φ‖ ^ 2)
          ≤ Real.sqrt ((‖f‖ ^ 2 + L ^ 2) * ‖φ‖ ^ 2) :=
      Real.sqrt_le_sqrt h_le_sq
    linarith [h_sqrt_step, h_norm_sq_eq, h_rhs_eq]

/-- **Continuity of bosonic annihilation** (session 322, moved s329). -/
theorem annihilationComponent_bounded
    (f : h) (n : ℕ) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h (n + 1),
      ‖annihilationComponent h f n ψ‖ ≤ C * ‖ψ‖ :=
  annihilation_bounded_of_creation_bounded h f n (creationComponent_bounded h f n)

/-- The continuous-linear-map upgrade of `creationComponent` (moved s329). -/
noncomputable def creationComponentL
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpaceAlg h (n + 1) :=
  LinearMap.mkContinuousOfExistsBound (creationComponent h f n)
    (creationComponent_bounded h f n)

/-- The continuous-linear-map upgrade of `annihilationComponent` (moved s329). -/
noncomputable def annihilationComponentL
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h (n + 1) →L[ℂ] BosonNParticleSpaceAlg h n :=
  LinearMap.mkContinuousOfExistsBound (annihilationComponent h f n)
    (annihilationComponent_bounded h f n)

/-! ### Hilbert-completion lifts (Step 2 — session 329)

`creationH` / `annihilationH` lift the algebraic continuous-linear-map
operators `creationComponentL` / `annihilationComponentL` to the
Hilbert-completion `BosonNParticleSpace h n` via
`ContinuousLinearMap.completion` (Mathlib's lift of a CLM through
`UniformSpace.Completion`). -/

/-- **Bosonic creation lift to the Hilbert completion** (session 329).
    Lifts `creationComponentL h f n` from the algebraic CLM
    `BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpaceAlg h (n+1)`
    to the completion-typed CLM
    `BosonNParticleSpace h n →L[ℂ] BosonNParticleSpace h (n+1)`. -/
noncomputable def creationH (f : h) (n : ℕ) :
    BosonNParticleSpace h n →L[ℂ] BosonNParticleSpace h (n + 1) :=
  (creationComponentL h f n).completion

/-- **Bosonic annihilation lift to the Hilbert completion** (session 329). -/
noncomputable def annihilationH (f : h) (n : ℕ) :
    BosonNParticleSpace h (n + 1) →L[ℂ] BosonNParticleSpace h n :=
  (annihilationComponentL h f n).completion

/-! ### Creation and annihilation operators -/

open Classical in
/-- Creation operator a†(f) on F₊(h) for f ∈ h.

    (a†(f)Ψ)ₙ₊₁ = creationComponent f n (Ψₙ)

    The creation operator maps each n-particle component of Ψ to the
    (n+1)-particle sector via the creation component map. It adds a
    particle with wavefunction f to the state.

    Note: a†(f) is an unbounded operator defined on finite-particle states
    (states with Ψₙ = 0 for n sufficiently large). Its domain is dense in F_+(h).

    The operator is defined component-wise using `creationComponent`. Since a†(f)
    is unbounded, the definition uses `Classical.dec` on `Memℓp` to handle cases
    where the output is not square-summable: if the output IS in lp it is returned,
    otherwise 0 is returned. On finite-particle states (the natural domain) the
    first branch is always taken. -/
noncomputable def creation (f : h) : BoseFockSpace h → BoseFockSpace h :=
  fun Ψ =>
    -- After session 329 Commit 2, `Ψ.1 n : BosonNParticleSpace h n`
    -- (the Hilbert completion). Per-component creation uses `creationH`,
    -- the `ContinuousLinearMap.completion`-lift of `creationComponentL`.
    let component : (n : ℕ) → BosonNParticleSpace h n := fun n =>
      match n with
      | 0     => 0  -- a†(f) contributes nothing to the 0-particle sector
      | n + 1 => creationH h f n (Ψ.1 n)
    -- a†(f) is an unbounded operator: for generic Ψ ∈ lp the output may not
    -- be square-summable.  We use Classical.dec to make the definition total:
    -- if the output IS in lp we return it, otherwise we return 0.
    -- On finite-particle states (the natural domain) the output is always in lp,
    -- so the first branch is taken.
    if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0

open Classical in
/-- Annihilation operator a(f) on F₊(h) for f ∈ h.

    (a(f)Ψ)ₙ = annihilationComponent f n (Ψₙ₊₁)

    The annihilation operator maps each (n+1)-particle component of Ψ to the
    n-particle sector via the annihilation component map (contraction with f).
    It removes a particle with wavefunction f from the state.

    Note: Like creation, a(f) is unbounded. It is defined on finite-particle
    states and extended by closure.

    **Session 329** (Commit 2): operates on the Hilbert-completion type via
    `annihilationH = annihilationComponentL.completion`. -/
noncomputable def annihilation (f : h) : BoseFockSpace h → BoseFockSpace h :=
  fun Ψ =>
    let component : (n : ℕ) → BosonNParticleSpace h n := fun n =>
      annihilationH h f n (Ψ.1 (n + 1))
    -- a(f) is unbounded: for generic Ψ ∈ lp the output may not be
    -- square-summable.  Total definition via Classical.dec on Memℓp.
    if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0

set_option backward.isDefEq.respectTransparency false in
/-- Annihilation of the vacuum is zero: a(f)|0⟩ = 0.

    The vacuum has all components zero except at sector 0. The annihilation operator
    maps sector n+1 to sector n, so it reads from sectors 1, 2, ... of the vacuum,
    which are all zero. Since the annihilation component maps are linear (map 0 to 0),
    all output components are zero, the Memℓp condition holds trivially, and the
    result is the zero element of the Fock space.

    This is the defining property of the vacuum in the Fock space formalism:
    there are no particles to annihilate. -/
theorem vacuum_annihilation (f : h) :
    annihilation h f (vacuum h) = 0 := by
  -- Strategy: show all components of annihilation f vacuum are 0.
  -- The vacuum is lp.single 2 0 v, so (vacuum h).1 (n+1) = 0 for all n.
  have hvac : ∀ n, (vacuum h).1 (n + 1) = 0 := fun n => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : n + 1 ≠ 0)
  suffices h_comp : ∀ n, (annihilation h f (vacuum h)).1 n = 0 by
    apply Subtype.ext; funext n
    exact h_comp n
  intro n
  show (annihilation h f (vacuum h)).1 n = 0
  simp only [annihilation]
  split
  · simp only [hvac n, map_zero]
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Creation at sector 0 is always zero: (a†(f)Ψ)₀ = 0.

    The creation operator maps sector n to sector n+1, so it never contributes
    to the 0-particle sector. This holds regardless of the Memℓp branch. -/
theorem creation_sector0 (f : h) (Ψ : BoseFockSpace h) :
    (creation h f Ψ).1 0 = 0 := by
  simp only [creation]
  split <;> rfl

set_option backward.isDefEq.respectTransparency false in
/-- Annihilation of zero is zero: a(f)(0) = 0.

    The zero element of the Fock space has all components zero. Annihilation reads
    each component and applies the linear annihilationComponent, which maps 0 to 0. -/
theorem annihilation_zero (f : h) :
    annihilation h f (0 : BoseFockSpace h) = 0 := by
  suffices h_comp : ∀ n, (annihilation h f (0 : BoseFockSpace h)).1 n = 0 by
    apply Subtype.ext; funext n; exact h_comp n
  intro n
  have h0 : ∀ m, (0 : BoseFockSpace h).1 m = (0 : BosonNParticleSpace h m) := fun _ => rfl
  show (annihilation h f (0 : BoseFockSpace h)).1 n = 0
  simp only [annihilation]
  split
  · simp only [h0, map_zero]
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Creation of zero is zero: a†(f)(0) = 0.

    The zero element of the Fock space has all components zero. Creation reads
    each component and applies the linear creationComponent, which maps 0 to 0. -/
theorem creation_zero (f : h) :
    creation h f (0 : BoseFockSpace h) = 0 := by
  suffices h_comp : ∀ n, (creation h f (0 : BoseFockSpace h)).1 n = 0 by
    apply Subtype.ext; funext n; exact h_comp n
  intro n
  have h0 : ∀ m, (0 : BoseFockSpace h).1 m = (0 : BosonNParticleSpace h m) := fun _ => rfl
  show (creation h f (0 : BoseFockSpace h)).1 n = 0
  simp only [creation]
  split
  · match n with
    | 0 => rfl
    | n + 1 => simp only [h0, map_zero]
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Applying bosonic creation to the vacuum produces a one-particle state.
    Each component of a†(g)|0⟩ is determined:
    - Sector 0: always 0 (creation never contributes to sector 0)
    - Sector 1: creationComponent g 0 applied to the vacuum's sector-0 element
    - Sector n+2: 0 (because the vacuum is 0 in sectors ≥ 1)

    This resolves the `dite (Memℓp ...)` branching: the component function has finite
    support (at most {1}), so `Memℓp` holds and the positive branch is taken. -/
theorem creation_vacuum_component (g : h) (n : ℕ) :
    (creation h g (vacuum h)).1 n =
    match n with
    | 0 => 0
    | 1 => creationH h g 0 ((vacuum h).1 0)
    | _ + 2 => 0 := by
  have hvac_succ : ∀ m, (vacuum h).1 (m + 1) = 0 := fun m => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : m + 1 ≠ 0)
  set component : (k : ℕ) → BosonNParticleSpace h k := fun k =>
    match k with
    | 0 => 0
    | k + 1 => creationH h g k ((vacuum h).1 k) with hcomp
  have hcomp_eq : ∀ k, k ≠ 1 → component k = 0 := by
    intro k hk
    match k with
    | 0 => rfl
    | 1 => omega
    | k + 2 =>
      change creationH h g (k + 1) ((vacuum h).1 (k + 1)) = 0
      rw [hvac_succ]; exact map_zero _
  have hmem : Memℓp component 2 := by
    apply (memℓp_zero ?_).of_exponent_ge zero_le
    apply (Set.finite_singleton 1).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    exact Set.mem_singleton_iff.mpr (by
      by_contra h_ne
      exact hk (hcomp_eq k h_ne))
  simp only [creation]
  rw [dif_pos hmem]
  match n with
  | 0 => rfl
  | 1 => rfl
  | n + 2 =>
    change creationH h g (n + 1) ((vacuum h).1 (n + 1)) = 0
    rw [hvac_succ]; exact map_zero _

set_option backward.isDefEq.respectTransparency false in
/-- Helper: each component of bosonic `creation h f Ψ` at sector n+1 is either 0
(when the output is not square-summable) or `creationH h f n (Ψ.1 n)`.
At sector 0, it is always 0. This factorizes the dite branching.

**Session 329 (Commit 2):** updated to use the Hilbert-completion lift
`creationH` instead of the algebraic `creationComponent`. -/
theorem creation_component_eq (f : h) (Ψ : BoseFockSpace h) (n : ℕ) :
    (creation h f Ψ).1 (n + 1) = 0 ∨
    (creation h f Ψ).1 (n + 1) = creationH h f n (Ψ.1 n) := by
  simp only [creation]
  split
  · right; rfl
  · left; rfl

set_option backward.isDefEq.respectTransparency false in
/-- Helper: each component of bosonic `annihilation h f Ψ` at sector n is either 0
(when the output is not square-summable) or `annihilationH h f n (Ψ.1 (n+1))`.
This factorizes the dite branching.

**Session 329 (Commit 2):** updated to use the Hilbert-completion lift
`annihilationH` instead of the algebraic `annihilationComponent`. -/
theorem annihilation_component_eq (f : h) (Ψ : BoseFockSpace h) (n : ℕ) :
    (annihilation h f Ψ).1 n = 0 ∨
    (annihilation h f Ψ).1 n = annihilationH h f n (Ψ.1 (n + 1)) := by
  simp only [annihilation]
  split
  · right; rfl
  · left; rfl

/-- **Sector-level completion adjoint** (session 650). The Hilbert-completion
    lifts `creationH` / `annihilationH` inherit the algebraic sector adjointness
    `annihilationComponent_adjoint`:
    `⟪creationH f n x, y⟫_{n+1} = ⟪x, annihilationH f n y⟫_n`
    for `x : BosonNParticleSpace h n` and `y : BosonNParticleSpace h (n+1)`.

    Both sides are continuous sesquilinear forms; on the dense coe-image of the
    algebraic symmetric power they reduce, via
    `ContinuousLinearMap.completion_apply_coe` and
    `UniformSpace.Completion.inner_coe`, to `annihilationComponent_adjoint`
    (a fully discharged, sorry-free theorem since the s328-329 Fock refactor).
    The identity then extends to the whole completion by `Completion.induction_on₂`.

    Reference: Reed & Simon Vol. II, Ch. X.7 (Prop. X.26). -/
theorem creationH_adjoint (f : h) (n : ℕ)
    (x : BosonNParticleSpace h n) (y : BosonNParticleSpace h (n + 1)) :
    @inner ℂ _ _ (creationH h f n x) y =
    @inner ℂ _ _ x (annihilationH h f n y) := by
  refine UniformSpace.Completion.induction_on₂ x y ?_ (fun a b => ?_)
  · exact isClosed_eq
      (((creationH h f n).continuous.comp continuous_fst).inner continuous_snd)
      (continuous_fst.inner ((annihilationH h f n).continuous.comp continuous_snd))
  · rw [show creationH h f n
            ((a : BosonNParticleSpaceAlg h n) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h f n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1))) from
        (creationComponentL h f n).completion_apply_coe a,
        show annihilationH h f n
            ((b : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
          = ((annihilationComponentL h f n b : BosonNParticleSpaceAlg h n) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h n)) from
        (annihilationComponentL h f n).completion_apply_coe b]
    erw [UniformSpace.Completion.inner_coe, UniformSpace.Completion.inner_coe]
    exact annihilationComponent_adjoint h f n a b

/-- The `BoseFockSpace` inner product is the sector-wise `tsum` (the `lp` direct-sum
    inner product), restated with the project's `instInnerProductSpace` so that `rw`
    matches the explicit-instance form used throughout this file. -/
private theorem fock_inner_eq_tsum (F G : BoseFockSpace h) :
    @inner ℂ _ (instInnerProductSpace h).toInner F G
      = ∑' n, @inner ℂ _ _ (F.1 n) (G.1 n) :=
  lp.inner_eq_tsum F G

set_option backward.isDefEq.respectTransparency false in
/-- **Creation is the formal adjoint of annihilation, on the operators' domains**
    (session 650 — corrected from the FALSE session-239 axiom; see NOTE below).

    For `Φ, Ψ ∈ F₊(h)` whose creation/annihilation images are square-summable
    (i.e. both operators act within their natural domain, not the
    extension-by-zero of the `dite`), creation and annihilation are formal
    adjoints: `⟨a†(f)Φ, Ψ⟩ = ⟨Φ, a(f)Ψ⟩`. Every finite-particle state satisfies
    the two `Memℓp` hypotheses, so this is the honest adjoint identity on the
    dense natural domain `D(a†(f)) × D(a(f))`.

    **Proof.** `lp.inner_eq_tsum` expands both inner products sector-by-sector;
    the creation side's 0-th sector vanishes, so a one-step index shift
    (`Summable.tsum_eq_zero_add`) aligns it with the annihilation side, and
    the sector-level `creationH_adjoint` equates the summands termwise.

    **NOTE (session 650): the session-239 `creation_adjoint_axiom` was FALSE and
    has been removed.** It asserted this identity for ALL `Φ, Ψ` with no domain
    hypothesis. But `a†(f)` is unbounded — `creationComponent_tprod_sq_decomp`
    gives `‖a†(f)ψ‖²_{n+2} = ⟨f,f⟩·‖ψ‖²_{n+1} + ‖a(f)ψ‖²_n`, so the per-sector
    norm grows like `√(n+1)·‖f‖`. The total `dite` therefore sends a
    domain-escaping `Φ` to `0`. Concretely on `h = ℂ`, `f = 1`: the normalized
    vectors `v̂ₙ` give `‖a†(1)v̂ₙ‖² = n+1`, so `Φ` with `Φₙ = v̂ₙ/(n+1)` lies in
    `lp²` (`∑ 1/(n+1)² < ∞`) while its creation image has `∑ 1/(n+1) = ∞`. Hence
    `a†(1)Φ = 0` and `⟨a†(1)Φ, Ψ⟩ = 0`, yet `⟨Φ, a(1)Ψ⟩ ≠ 0` for a single-particle
    `Ψ` (e.g. `Ψ = v̂₂`) whose annihilation overlaps `Φ₁`. The unrestricted
    identity is thus refutable; only the domain-restricted form below is true.

    References: Reed & Simon Vol. II, Ch. X.7; Bratteli-Robinson Vol. 2,
    Prop. 5.2.1. -/
theorem creation_adjoint (f : h) (Φ Ψ : BoseFockSpace h)
    (hΦ : Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Φ.1 k)) 2)
    (hΨ : Memℓp (fun n => annihilationH h f n (Ψ.1 (n + 1))) 2) :
    @inner ℂ _ (instInnerProductSpace h).toInner (creation h f Φ) Ψ =
    @inner ℂ _ (instInnerProductSpace h).toInner Φ (annihilation h f Ψ) := by
  -- Resolve the `dite` on both operators to their good (square-summable) branch.
  have hcre : creation h f Φ
      = (⟨fun n => match n with
          | 0 => (0 : BosonNParticleSpace h 0)
          | k + 1 => creationH h f k (Φ.1 k), hΦ⟩ : BoseFockSpace h) := by
    simp only [creation]; rw [dif_pos hΦ]
  have hann : annihilation h f Ψ
      = (⟨fun n => annihilationH h f n (Ψ.1 (n + 1)), hΨ⟩ : BoseFockSpace h) := by
    simp only [annihilation]; rw [dif_pos hΨ]
  rw [hcre, hann, fock_inner_eq_tsum, fock_inner_eq_tsum]
  -- Both sides are now sector-wise tsums.  The creation side's 0-th sector is 0,
  -- so a one-step index shift aligns it with the annihilation side.
  have hsumm : Summable (fun n => @inner ℂ _ _
      ((⟨fun n => match n with
          | 0 => (0 : BosonNParticleSpace h 0)
          | k + 1 => creationH h f k (Φ.1 k), hΦ⟩ : BoseFockSpace h).1 n) (Ψ.1 n)) :=
    lp.summable_inner _ Ψ
  rw [hsumm.tsum_eq_zero_add]
  have h0 : @inner ℂ _ _
      ((⟨fun n => match n with
          | 0 => (0 : BosonNParticleSpace h 0)
          | k + 1 => creationH h f k (Φ.1 k), hΦ⟩ : BoseFockSpace h).1 0)
      (Ψ.1 0) = 0 := inner_zero_left _
  rw [h0, zero_add]
  refine tsum_congr (fun n => ?_)
  exact creationH_adjoint h f n (Φ.1 n) (Ψ.1 (n + 1))

set_option backward.isDefEq.respectTransparency false in
/-- **CCR on the vacuum (special case):**
    a(f)a†(g)|0⟩ - a†(g)a(f)|0⟩ = ⟨f, g⟩|0⟩.

    This is the CCR identity restricted to the vacuum state. Since a(f)|0⟩ = 0
    (vacuum_annihilation), the second term vanishes and we get:
      a(f)a†(g)|0⟩ = ⟨f, g⟩|0⟩.

    The proof resolves the `dite (Memℓp ...)` branching by showing finite support
    of the component functions, then chases through the algebraic definitions:
    - Creation maps vacuum to one-particle state at sector 1
    - Annihilation contracts with ⟨f, k_j⟩ over Fin 1
    - Since Fin 1 has one element, gives ⟨f,g⟩ · vacuum
    - All higher sectors contribute 0.

    This is a model for the full CCR proof: it demonstrates the algebraic mechanism
    (the `dite (Memℓp ...)` branch is resolved by finite support alone). -/
theorem ccr_vacuum (f g : h) :
    annihilation h f (creation h g (vacuum h)) -
    creation h g (annihilation h f (vacuum h)) =
    (inner (𝕜 := ℂ) f g : ℂ) • (vacuum h) := by
  -- Since a(f)|0⟩ = 0, a†(g)(0) = 0, the second term is 0
  rw [vacuum_annihilation, creation_zero]
  simp only [sub_zero]
  -- Reduce to component-wise equality
  apply Subtype.ext; funext n
  -- We need: (annihilation h f (creation h g (vacuum h))).1 n = (⟨f,g⟩ • vacuum h).1 n
  -- First resolve the annihilation's Memℓp branching.
  -- The input (creation h g (vacuum h)) has components nonzero only at sector 1
  -- (by creation_vacuum_component), so annihilation's output has finite support.
  have hcv := creation_vacuum_component h g
  set Ψ := creation h g (vacuum h) with hΨ_def
  -- Per session 329 Commit 2: ann_comp now lives in BosonNParticleSpace (completion).
  set ann_comp : (k : ℕ) → BosonNParticleSpace h k := fun k =>
    annihilationH h f k (Ψ.1 (k + 1)) with hann_def
  have hann_zero : ∀ k, k ≥ 1 → ann_comp k = 0 := by
    intro k hk
    change annihilationH h f k (Ψ.1 (k + 1)) = 0
    have : Ψ.1 (k + 1) = 0 := by
      have h2 : k + 1 ≥ 2 := by omega
      obtain ⟨m, hm⟩ : ∃ m, k + 1 = m + 2 := ⟨k - 1, by omega⟩
      rw [hm]; exact hcv (m + 2) ▸ rfl
    rw [this, map_zero]
  have hmem : Memℓp ann_comp 2 := by
    apply (memℓp_zero ?_).of_exponent_ge zero_le
    apply (Set.finite_singleton 0).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    exact Set.mem_singleton_iff.mpr (by
      by_contra h_ne
      have : k ≥ 1 := Nat.one_le_iff_ne_zero.mpr h_ne
      exact hk (hann_zero k this))
  -- The algebraic chase below is expressed through
  -- `ContinuousLinearMap.completion_apply_coe`, translating
  -- `annihilationH (↑x) = ↑(annihilationComponentL x)`; the sector-0 case uses
  -- `(vacuum h).1 0 = ↑(vacuumAlg h)`. No sorry. (A former TODO here deferred
  -- this chase to s329 Commit 3; the chase landed with that TODO in s329 Commit 2.)
  match n with
  | 0 =>
    -- LHS: annihilationH f 0 (Ψ.1 1) where Ψ.1 1 = creationH g 0 ((vacuum h).1 0).
    -- Using (vacuum h).1 0 = ↑(vacuumAlg h) (Completion.coe-image of the algebraic
    -- vacuum), and ContinuousLinearMap.completion_apply_coe twice, we reduce
    -- the LHS to ↑(annihilationComponent f 0 (creationComponent g 0 vacuumAlg)).
    -- Original computation proved this equals ⟨f,g⟩ • vacuumAlg, and Completion.coe_smul
    -- gives ↑(⟨f,g⟩ • vacuumAlg) = ⟨f,g⟩ • ↑vacuumAlg = ⟨f,g⟩ • (vacuum h).1 0.
    change (annihilation h f Ψ).1 0 = _
    simp only [annihilation]
    rw [dif_pos hmem]
    show annihilationH h f 0 (Ψ.1 1) = _
    rw [show Ψ.1 1 = creationH h g 0 ((vacuum h).1 0) from hcv 1]
    -- Reduce annihilationH and creationH to algebraic versions via completion_apply_coe.
    -- (vacuum h).1 0 = toComplL vacuumAlg = ↑vacuumAlg
    have hvac0 : (vacuum h).1 0 =
        ((vacuumAlg h : BosonNParticleSpaceAlg h 0) :
          UniformSpace.Completion (BosonNParticleSpaceAlg h 0)) := by
      simp only [vacuum, lp.single_apply_self]
      rfl
    rw [hvac0]
    -- creationH g 0 (↑vacuumAlg) = ↑(creationComponentL g 0 vacuumAlg).
    -- Use ContinuousLinearMap.completion_apply_coe directly.
    rw [show creationH h g 0
          ((vacuumAlg h : BosonNParticleSpaceAlg h 0) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h 0))
        = ((creationComponentL h g 0 (vacuumAlg h) : BosonNParticleSpaceAlg h 1) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h 1)) from
      (creationComponentL h g 0).completion_apply_coe (vacuumAlg h)]
    -- Now annihilationH f 0 (↑(creationComponentL g 0 vacuumAlg))
    --   = ↑(annihilationComponentL f 0 (creationComponentL g 0 vacuumAlg))
    rw [show annihilationH h f 0
          ((creationComponentL h g 0 (vacuumAlg h) : BosonNParticleSpaceAlg h 1) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h 1))
        = ((annihilationComponentL h f 0
            (creationComponentL h g 0 (vacuumAlg h)) : BosonNParticleSpaceAlg h 0) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h 0)) from
      (annihilationComponentL h f 0).completion_apply_coe
        (creationComponentL h g 0 (vacuumAlg h))]
    -- Algebraic claim: annihilationComponent f 0 (creationComponent g 0 vacuumAlg)
    --   = ⟨f, g⟩ • vacuumAlg. This is the same chain as the original ccr_vacuum proof,
    -- because creationComponentL f n = mkContinuousOfExistsBound (creationComponent ...)
    -- so its underlying function is creationComponent.
    have h_alg : annihilationComponentL h f 0
          (creationComponentL h g 0 (vacuumAlg h)) =
        (inner (𝕜 := ℂ) f g) • vacuumAlg h := by
      change annihilationComponent h f 0
          (creationComponent h g 0 (vacuumAlg h)) =
        (inner (𝕜 := ℂ) f g) • vacuumAlg h
      -- Original ccr_vacuum sector-0 chain: tprod path through AddCon.lift / PiTensorProduct.lift.
      simp only [vacuumAlg]
      have h_create :
          creationComponent h g 0
            (SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0) =
          SymmetricPower.tprod ℂ (ι := Fin 1) (M := h) (Fin.cons g Fin.elim0) := by
        change creationFun h g 0 (SymmetricPower.tprod ℂ Fin.elim0) =
               SymmetricPower.tprod ℂ (Fin.cons g Fin.elim0)
        change AddCon.lift _
          (creationOnPiTensor h g 0).toAddMonoidHom
          (creationOnPiTensor_respects h g 0)
          ((addConGen (SymmetricPower.Rel ℂ (Fin 0) h)).mk'
            (PiTensorProduct.tprod ℂ Fin.elim0)) =
          (addConGen (SymmetricPower.Rel ℂ (Fin 1) h)).mk'
            (PiTensorProduct.tprod ℂ (Fin.cons g Fin.elim0))
        rw [AddCon.lift_mk']
        change (creationOnPiTensor h g 0)
          (PiTensorProduct.tprod ℂ Fin.elim0) =
          (addConGen (SymmetricPower.Rel ℂ (Fin 1) h)).mk'
            (PiTensorProduct.tprod ℂ (Fin.cons g Fin.elim0))
        simp only [creationOnPiTensor, PiTensorProduct.lift.tprod,
          creationMultilinear, MultilinearMap.curryLeft_apply]
        rfl
      rw [h_create]
      have h_annihilate : annihilationComponent h f 0
          (SymmetricPower.tprod ℂ (ι := Fin 1) (M := h) (Fin.cons g Fin.elim0)) =
          (inner (𝕜 := ℂ) f g) • SymmetricPower.tprod ℂ (ι := Fin 0) (M := h) Fin.elim0 := by
        change annihilationFun h f 0
          (SymmetricPower.tprod ℂ (Fin.cons g Fin.elim0)) =
          (inner (𝕜 := ℂ) f g) • SymmetricPower.tprod ℂ Fin.elim0
        change AddCon.lift _
          (annihilationOnPiTensor h f 0).toAddMonoidHom
          (annihilationOnPiTensor_respects h f 0)
          ((addConGen (SymmetricPower.Rel ℂ (Fin 1) h)).mk'
            (PiTensorProduct.tprod ℂ
              (Fin.cons g Fin.elim0))) =
          (inner (𝕜 := ℂ) f g) •
            SymmetricPower.tprod ℂ Fin.elim0
        rw [AddCon.lift_mk']
        change (annihilationOnPiTensor h f 0)
          (PiTensorProduct.tprod ℂ (Fin.cons g Fin.elim0)) =
          (inner (𝕜 := ℂ) f g) •
            SymmetricPower.tprod ℂ Fin.elim0
        simp only [annihilationOnPiTensor, PiTensorProduct.lift.tprod,
                    annihilationMultilinear, MultilinearMap.sum_apply]
        rw [Fin.sum_univ_one]
        simp only [contractionAtJ, MultilinearMap.coe_mk, Fin.cons_zero]
        rfl
      exact h_annihilate
    rw [h_alg]
    -- Goal: ↑(⟨f,g⟩ • vacuumAlg h) = (⟨f,g⟩ • vacuum h).1 0.
    -- Use Completion.coe_smul + the lp.single_smul characterization.
    rw [show ((((inner (𝕜 := ℂ) f g) • vacuumAlg h : BosonNParticleSpaceAlg h 0) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h 0)))
        = (inner (𝕜 := ℂ) f g) •
              ((vacuumAlg h : BosonNParticleSpaceAlg h 0) :
                UniformSpace.Completion (BosonNParticleSpaceAlg h 0)) from
      UniformSpace.Completion.coe_smul (inner (𝕜 := ℂ) f g) (vacuumAlg h)]
    -- Goal: ⟨f,g⟩ • ↑(vacuumAlg h) = (⟨f,g⟩ • vacuum h).1 0.
    rw [← hvac0]
    rfl
  | n + 1 =>
    change (annihilation h f Ψ).1 (n + 1) = _
    simp only [annihilation]
    rw [dif_pos hmem]
    show annihilationH h f (n + 1) (Ψ.1 (n + 2)) = _
    have : Ψ.1 (n + 2) = 0 := by
      rw [show n + 2 = (n) + 2 from rfl]; exact hcv (n + 2) ▸ rfl
    rw [this, map_zero]
    -- RHS: smul on vacuum at sector n+1
    symm; change (inner (𝕜 := ℂ) f g) • (vacuum h).1 (n + 1) = 0
    rw [show (vacuum h).1 (n + 1) = (0 : BosonNParticleSpace h (n + 1)) from by
      simp [vacuum]]
    exact smul_zero _

/-! ### Algebraic sector-level CCR (session 653)

The full Fock-level `ccr` reduces, on the finite-particle domain, to a
sector-by-sector operator identity on the algebraic symmetric powers
`BosonNParticleSpaceAlg h n = Sym[ℂ]^n h`, lifted through the Hilbert
completion (the `creationH_adjoint` s650 pattern). These lemmas establish the
algebraic identity; the `*H` lemmas below lift it; `ccr` assembles. -/

/-- `creationComponent` on a pure tensor prepends `f` (LinearMap restatement of
    the private `creationFun_tprod`). -/
private lemma creationComponent_tprod (f : h) (n : ℕ) (v : Fin n → h) :
    creationComponent h f n (SymmetricPower.tprod ℂ v) =
    SymmetricPower.tprod ℂ (Fin.cons f v) :=
  creationFun_tprod h f n v

/-- `annihilationComponent` on a pure tensor contracts with `f` at each position
    (LinearMap restatement of the private `annihilationFun_tprod`). -/
private lemma annihilationComponent_tprod (f : h) (n : ℕ) (k : Fin (n + 1) → h) :
    annihilationComponent h f n (SymmetricPower.tprod ℂ k) =
    ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) •
      SymmetricPower.tprod ℂ (fun i => k (j.succAbove i)) :=
  annihilationFun_tprod h f n k

/-- `a(f) a†(g)` on a pure `(m+1)`-tensor: the `j = 0` contraction yields the
    `⟨f,g⟩` term, the remaining `j = i.succ` contractions reindex to a sum of
    `g`-prepended tensors that cancels `a†(g) a(f)` (see `cre_ann_tprod`). -/
private lemma ann_cre_tprod (f g : h) (m : ℕ) (v : Fin (m + 1) → h) :
    annihilationComponent h f (m + 1) (creationComponent h g (m + 1)
        (SymmetricPower.tprod ℂ v)) =
    (inner (𝕜 := ℂ) f g : ℂ) • SymmetricPower.tprod ℂ v +
      ∑ i : Fin (m + 1), @inner ℂ h _ f (v i) •
        SymmetricPower.tprod ℂ (Fin.cons g (fun j => v (i.succAbove j))) := by
  -- the j = 0 contraction reindexes `(Fin.cons g v) ∘ succAbove 0` to `v`
  have e0 : (fun i : Fin (m + 1) =>
      (Fin.cons g v : Fin (m + 2) → h) ((0 : Fin (m + 2)).succAbove i)) = v := by
    funext i; simp only [Fin.succAbove_zero, Fin.cons_succ]
  -- the j = i.succ contractions reindex by `succ_succAbove_succ`
  have es : ∀ i : Fin (m + 1),
      (fun j : Fin (m + 1) =>
        (Fin.cons g v : Fin (m + 2) → h) ((i.succ).succAbove j))
        = Fin.cons g (fun j => v (i.succAbove j)) := by
    intro i; funext j
    refine Fin.cases ?_ (fun q => ?_) j
    · rw [Fin.succ_succAbove_zero, Fin.cons_zero, Fin.cons_zero]
    · rw [Fin.succ_succAbove_succ, Fin.cons_succ, Fin.cons_succ]
  rw [creationComponent_tprod, annihilationComponent_tprod, Fin.sum_univ_succ,
      Fin.cons_zero, e0]
  congr 1
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Fin.cons_succ, es i]

/-- `a†(g) a(f)` on a pure `(m+1)`-tensor: exactly the reindexed sum produced by
    the `j ≠ 0` contractions in `ann_cre_tprod`, so the two cancel. -/
private lemma cre_ann_tprod (f g : h) (m : ℕ) (v : Fin (m + 1) → h) :
    creationComponent h g m (annihilationComponent h f m
        (SymmetricPower.tprod ℂ v)) =
    ∑ i : Fin (m + 1), @inner ℂ h _ f (v i) •
      SymmetricPower.tprod ℂ (Fin.cons g (fun j => v (i.succAbove j))) := by
  rw [annihilationComponent_tprod]
  refine (map_sum (creationComponent h g m) _ Finset.univ).trans ?_
  refine Finset.sum_congr rfl fun i _ => ?_
  erw [LinearMap.map_smul, creationComponent_tprod]
  rfl

/-- **Algebraic sector CCR, sector 0.**
    `a(f) a†(g) = ⟨f,g⟩` on `Sym[ℂ]^0 h` (the second commutator term is absent at
    sector 0 because `a(f)` lowers into `Sym^{-1} = 0`). -/
private lemma ccr_sector_alg_zero (f g : h) (x : BosonNParticleSpaceAlg h 0) :
    annihilationComponent h f 0 (creationComponent h g 0 x) =
    (inner (𝕜 := ℂ) f g : ℂ) • x := by
  -- two ℂ-linear maps agreeing on the `tprod` generators agree everywhere
  suffices key : (annihilationComponent h f 0).comp (creationComponent h g 0)
      = (inner (𝕜 := ℂ) f g : ℂ) • LinearMap.id from LinearMap.congr_fun key x
  refine LinearMap.ext_on
    (SymmetricPower.span_tprod_eq_top (R := ℂ) (ι := Fin 0) (M := h)) ?_
  rintro _ ⟨v, rfl⟩
  show annihilationComponent h f 0 (creationComponent h g 0 (SymmetricPower.tprod ℂ v))
      = (inner (𝕜 := ℂ) f g : ℂ) • SymmetricPower.tprod ℂ v
  rw [creationComponent_tprod, annihilationComponent_tprod, Fin.sum_univ_one]
  have hfun0 : (fun i : Fin 0 =>
      (Fin.cons g v : Fin 1 → h) ((0 : Fin 1).succAbove i)) = v := by
    funext i; exact i.elim0
  rw [Fin.cons_zero, hfun0]

/-- **Algebraic sector CCR, sector `m+1`.**
    `a(f) a†(g) − a†(g) a(f) = ⟨f,g⟩` on `Sym[ℂ]^{m+1} h`. Proved on pure tensors
    via `ann_cre_tprod`/`cre_ann_tprod` (the reindexed sums cancel) and extended
    to all of `Sym^{m+1}` by `span_tprod_eq_top`. -/
private lemma ccr_sector_alg_succ (f g : h) (m : ℕ) (x : BosonNParticleSpaceAlg h (m + 1)) :
    annihilationComponent h f (m + 1) (creationComponent h g (m + 1) x)
    - creationComponent h g m (annihilationComponent h f m x)
    = (inner (𝕜 := ℂ) f g : ℂ) • x := by
  suffices key : (annihilationComponent h f (m + 1)).comp (creationComponent h g (m + 1))
      - (creationComponent h g m).comp (annihilationComponent h f m)
      = (inner (𝕜 := ℂ) f g : ℂ) • LinearMap.id from LinearMap.congr_fun key x
  refine LinearMap.ext_on
    (SymmetricPower.span_tprod_eq_top (R := ℂ) (ι := Fin (m + 1)) (M := h)) ?_
  rintro _ ⟨v, rfl⟩
  show annihilationComponent h f (m + 1) (creationComponent h g (m + 1)
        (SymmetricPower.tprod ℂ v))
      - creationComponent h g m (annihilationComponent h f m (SymmetricPower.tprod ℂ v))
      = (inner (𝕜 := ℂ) f g : ℂ) • SymmetricPower.tprod ℂ v
  rw [ann_cre_tprod, cre_ann_tprod]; abel

/-! ### Lift the sector CCR through the Hilbert completion (session 653)

`creationH = creationComponentL.completion`, `annihilationH = annihilationComponentL.completion`.
The algebraic sector identity extends to the completion-typed operators by
`UniformSpace.Completion.induction_on` + continuity (the `creationH_adjoint` s650
template): the identity is closed (both sides continuous), and on the dense
coe-image it reduces through `ContinuousLinearMap.completion_apply_coe` and
`Completion.coe_sub`/`coe_smul` to `ccr_sector_alg_*`. -/

/-- **Sector CCR on the completion, sector 0.** -/
private lemma ccr_sectorH_zero (f g : h) (y : BosonNParticleSpace h 0) :
    annihilationH h f 0 (creationH h g 0 y) = (inner (𝕜 := ℂ) f g : ℂ) • y := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq
      ((annihilationH h f 0).continuous.comp (creationH h g 0).continuous)
      (continuous_id.const_smul (inner ℂ f g))
  · rw [show creationH h g 0 ((a : BosonNParticleSpaceAlg h 0) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h 0))
          = ((creationComponentL h g 0 a : BosonNParticleSpaceAlg h 1) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h 1))
        from (creationComponentL h g 0).completion_apply_coe a,
        show annihilationH h f 0
            ((creationComponentL h g 0 a : BosonNParticleSpaceAlg h 1) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h 1))
          = ((annihilationComponentL h f 0 (creationComponentL h g 0 a) :
              BosonNParticleSpaceAlg h 0) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h 0))
        from (annihilationComponentL h f 0).completion_apply_coe (creationComponentL h g 0 a),
        show annihilationComponentL h f 0 (creationComponentL h g 0 a)
          = (inner (𝕜 := ℂ) f g : ℂ) • a from ccr_sector_alg_zero h f g a]
    exact UniformSpace.Completion.coe_smul (inner (𝕜 := ℂ) f g) a

/-- **Sector CCR on the completion, sector `m+1`.** -/
private lemma ccr_sectorH_succ (f g : h) (m : ℕ) (y : BosonNParticleSpace h (m + 1)) :
    annihilationH h f (m + 1) (creationH h g (m + 1) y)
    - creationH h g m (annihilationH h f m y)
    = (inner (𝕜 := ℂ) f g : ℂ) • y := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq
      (((annihilationH h f (m + 1)).continuous.comp (creationH h g (m + 1)).continuous).sub
        ((creationH h g m).continuous.comp (annihilationH h f m).continuous))
      (continuous_id.const_smul (inner ℂ f g))
  · rw [show creationH h g (m + 1) ((a : BosonNParticleSpaceAlg h (m + 1)) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h (m + 1)))
          = ((creationComponentL h g (m + 1) a : BosonNParticleSpaceAlg h (m + 2)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (m + 2)))
        from (creationComponentL h g (m + 1)).completion_apply_coe a,
        show annihilationH h f (m + 1)
            ((creationComponentL h g (m + 1) a : BosonNParticleSpaceAlg h (m + 2)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (m + 2)))
          = ((annihilationComponentL h f (m + 1) (creationComponentL h g (m + 1) a) :
              BosonNParticleSpaceAlg h (m + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (m + 1)))
        from (annihilationComponentL h f (m + 1)).completion_apply_coe
          (creationComponentL h g (m + 1) a),
        show annihilationH h f m ((a : BosonNParticleSpaceAlg h (m + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (m + 1)))
          = ((annihilationComponentL h f m a : BosonNParticleSpaceAlg h m) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h m))
        from (annihilationComponentL h f m).completion_apply_coe a,
        show creationH h g m ((annihilationComponentL h f m a : BosonNParticleSpaceAlg h m) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h m))
          = ((creationComponentL h g m (annihilationComponentL h f m a) :
              BosonNParticleSpaceAlg h (m + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (m + 1)))
        from (creationComponentL h g m).completion_apply_coe (annihilationComponentL h f m a)]
    erw [← UniformSpace.Completion.coe_sub
          (annihilationComponentL h f (m + 1) (creationComponentL h g (m + 1) a))
          (creationComponentL h g m (annihilationComponentL h f m a))]
    rw [show annihilationComponentL h f (m + 1) (creationComponentL h g (m + 1) a)
          - creationComponentL h g m (annihilationComponentL h f m a)
          = (inner (𝕜 := ℂ) f g : ℂ) • a from ccr_sector_alg_succ h f g m a]
    exact UniformSpace.Completion.coe_smul (inner (𝕜 := ℂ) f g) a

/-! ### Finite-particle Memℓp resolution (session 653)

On a finite-particle state the creation/annihilation component functions have
finite support, so each `dite (Memℓp …)` in the operator definitions takes its
good branch. These two lemmas supply the `Memℓp` witnesses that resolve the
branching in the `ccr` assembly. -/

/-- For a finite-particle `Ψ`, the bosonic creation component function (used in
    the `dite` of `creation`) has finite support, hence is square-summable. -/
lemma creation_memℓp_of_finite (g : h) (Ψ : BoseFockSpace h) (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h g k (Ψ.1 k)) 2 := by
  apply (memℓp_zero ?_).of_exponent_ge zero_le
  apply Set.Finite.subset (Set.finite_Iic N)
  intro n hn
  simp only [Set.mem_setOf_eq, ne_eq] at hn
  rw [Set.mem_Iic]
  match n with
  | 0 => exact Nat.zero_le N
  | k + 1 =>
    by_contra hgt
    rw [not_le] at hgt
    apply hn
    show creationH h g k (Ψ.1 k) = 0
    rw [hΨ k (by omega), map_zero]

/-- For a finite-particle `Ψ`, the bosonic annihilation component function (used
    in the `dite` of `annihilation`) has finite support, hence is square-summable. -/
lemma annihilation_memℓp_of_finite (f : h) (Ψ : BoseFockSpace h) (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    Memℓp (fun n => annihilationH h f n (Ψ.1 (n + 1))) 2 := by
  apply (memℓp_zero ?_).of_exponent_ge zero_le
  apply Set.Finite.subset (Set.finite_Iic N)
  intro n hn
  simp only [Set.mem_setOf_eq, ne_eq] at hn
  rw [Set.mem_Iic]
  by_contra hgt
  rw [not_le] at hgt
  exact hn (by rw [hΨ (n + 1) (by omega), map_zero])

set_option backward.isDefEq.respectTransparency false in
/-- **Canonical Commutation Relations (CCR), on the finite-particle domain**
    (session 651 — corrected from the FALSE session-239 `ccr_axiom`; see NOTE).

    For `f, g ∈ h` and a finite-particle state `Ψ ∈ F₊(h)` (`Ψₙ = 0` for all
    large `n`), the bosonic creation/annihilation operators satisfy the
    canonical commutation relation
    `[a(f), a†(g)] Ψ = a(f)a†(g)Ψ − a†(g)a(f)Ψ = ⟨f, g⟩ · Ψ`,
    the defining algebraic identity of second quantization for bosons. On the
    finite-particle domain every intermediate image is square-summable, so each
    `dite` takes its good branch and the sector-level identity
    `annihilationComponent f n (creationComponent g n Ψₙ)`
      `− creationComponent g (n−1) (annihilationComponent f (n−1) Ψₙ) = ⟨f,g⟩·Ψₙ`
    assembles to the Fock-level statement. The finite-particle states are the
    dense natural domain on which the unbounded `a(f)`, `a†(g)` are defined.

    **NOTE (session 651): the session-239 `ccr_axiom` was FALSE and has been
    removed.** It asserted this identity for ALL `Ψ` with no domain hypothesis.
    But `a(f)` and `a†(g)` are unbounded — the per-sector norm grows like
    `√(n+1)·‖f‖` (`creationComponent_norm_sq_decomp`: the `+‖a(f)ψ‖²` term),
    so the total `dite … else 0` sends a domain-escaping `Ψ` to `0`. Concretely
    on `h = ℂ`: with `Ψₙ = v̂ₙ/(n+1)` (so `Ψ ∈ lp²`, `∑ 1/(n+1)² < ∞`), BOTH
    `a†(g)Ψ` and `a(f)Ψ` escape `lp²` (`∑ n/(n+1)² = ∞`) and are sent to `0`,
    hence `a(f)a†(g)Ψ − a†(g)a(f)Ψ = a(f)0 − a†(g)0 = 0`, while `⟨f,g⟩·Ψ ≠ 0`
    for `f = g ≠ 0`. The unrestricted identity is refutable; only the
    finite-particle form below is true. The fermionic CAR (`car`) does NOT have
    this problem: fermionic creation/annihilation are bounded by `‖f‖` uniformly
    (Pauli exclusion; `fermionicCreationComponent_norm_le`), so their `dite` bad
    branch is unreachable and `car` is a genuine theorem on ALL of `lp²`
    (discharged s654, no domain restriction). The
    commutator-vs-anticommutator sign is the root cause of the asymmetry
    (boson `+‖a(f)ψ‖²` unbounded vs fermion `−` cross-term capped at `‖f‖`).

    **Closed (session 653).** The former build-queue referent here is
    discharged: the general sector-level CCR identity
    (`ccr_sectorH_zero`/`_succ`), the completion lift (cf.
    `creationH_adjoint`, session 650), and the finite-particle branch
    resolution were assembled into the finite-particle-domain theorem
    below in session 653; no open `sorry` remains in this file.

    **References.** Reed & Simon Vol. I §VIII.5; Bratteli–Robinson Vol. 2
    Prop. 5.2.3; Haag, *Local Quantum Physics* §II.1. -/
theorem ccr (f g : h) (Ψ : BoseFockSpace h)
    (hΨ : ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0) :
    annihilation h f (creation h g Ψ) -
    creation h g (annihilation h f Ψ) =
    (inner (𝕜 := ℂ) f g : ℂ) • Ψ := by
  -- session 653: assembled from the sector-level CCR (`ccr_sectorH_zero/_succ`)
  -- via finite-particle Memℓp resolution of the four `dite` branches.
  obtain ⟨N, hΨN⟩ := hΨ
  -- `a†(g)Ψ`: square-summable good branch + finite-particle (bound `N+1`).
  have hcre_mem := creation_memℓp_of_finite h g Ψ N hΨN
  have hcre_eq : creation h g Ψ = ⟨fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h g k (Ψ.1 k), hcre_mem⟩ := by
    simp only [creation]; rw [dif_pos hcre_mem]
  have hcre_valS : ∀ k, (creation h g Ψ).1 (k + 1) = creationH h g k (Ψ.1 k) :=
    fun k => by rw [hcre_eq]
  have hcre_fin : ∀ n, N + 1 ≤ n → (creation h g Ψ).1 n = 0 := by
    intro n hn
    match n with
    | 0 => omega
    | k + 1 => rw [hcre_valS k, hΨN k (by omega), map_zero]
  -- `a(f)Ψ`: good branch + finite-particle (bound `N`).
  have hann_mem := annihilation_memℓp_of_finite h f Ψ N hΨN
  have hann_eq : annihilation h f Ψ
      = ⟨fun n => annihilationH h f n (Ψ.1 (n + 1)), hann_mem⟩ := by
    simp only [annihilation]; rw [dif_pos hann_mem]
  have hann_valS : ∀ n, (annihilation h f Ψ).1 n = annihilationH h f n (Ψ.1 (n + 1)) :=
    fun n => by rw [hann_eq]
  have hann_fin : ∀ n, N ≤ n → (annihilation h f Ψ).1 n = 0 := by
    intro n hn; rw [hann_valS n, hΨN (n + 1) (by omega), map_zero]
  -- `a(f) a†(g) Ψ` and `a†(g) a(f) Ψ`: good branches of the outer operators.
  have houter_a_mem := annihilation_memℓp_of_finite h f (creation h g Ψ) (N + 1) hcre_fin
  have houter_a_eq : annihilation h f (creation h g Ψ)
      = ⟨fun n => annihilationH h f n ((creation h g Ψ).1 (n + 1)), houter_a_mem⟩ := by
    simp only [annihilation]; rw [dif_pos houter_a_mem]
  have houter_c_mem := creation_memℓp_of_finite h g (annihilation h f Ψ) N hann_fin
  have houter_c_eq : creation h g (annihilation h f Ψ) = ⟨fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h g k ((annihilation h f Ψ).1 k), houter_c_mem⟩ := by
    simp only [creation]; rw [dif_pos houter_c_mem]
  -- Sector-by-sector: resolve each component, then apply the sector CCR.
  apply Subtype.ext
  funext n
  show (annihilation h f (creation h g Ψ)).1 n - (creation h g (annihilation h f Ψ)).1 n
      = (inner (𝕜 := ℂ) f g : ℂ) • Ψ.1 n
  rw [houter_a_eq, houter_c_eq]
  match n with
  | 0 =>
    show annihilationH h f 0 ((creation h g Ψ).1 (0 + 1)) - (0 : BosonNParticleSpace h 0)
        = (inner (𝕜 := ℂ) f g : ℂ) • Ψ.1 0
    rw [sub_zero, hcre_valS 0]
    exact ccr_sectorH_zero h f g (Ψ.1 0)
  | k + 1 =>
    show annihilationH h f (k + 1) ((creation h g Ψ).1 (k + 1 + 1))
        - creationH h g k ((annihilation h f Ψ).1 k)
        = (inner (𝕜 := ℂ) f g : ℂ) • Ψ.1 (k + 1)
    rw [hcre_valS (k + 1), hann_valS k]
    exact ccr_sectorH_succ h f g k (Ψ.1 (k + 1))


/-! ### The finite-particle submodule (session 904, `prop-2026-09-09-002` option (a))

The natural dense domain of the unbounded `creation`/`annihilation` operators:
states with `Ψₙ = 0` for all large `n`. On it every `dite (Memℓp …)` inside
`creation`/`annihilation` takes its good branch, so the operators are genuinely
linear there. They are NOT additive on all of `lp²` — `DomainEscaper.segalFn_not_additive`
below exhibits the failure, and `ScalarField.lean`'s
`freeScalarField_fieldMap_map_add_yields_false` turns it into a refutation of
the s239 axiom that asserted additivity on `⊤`. This submodule is what the free
scalar field's `commonDomain` became in s904. -/

/-- **The finite-particle submodule** `D_fin ⊆ F₊(h)`: states with `Ψₙ = 0` for
    all large `n`. -/
def finiteParticle : Submodule ℂ (BoseFockSpace h) where
  carrier := { Ψ | ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0 }
  add_mem' := fun {a b} ⟨N₁, h₁⟩ ⟨N₂, h₂⟩ =>
    ⟨max N₁ N₂, fun n hn => by
      show a.1 n + b.1 n = 0
      rw [h₁ n ((le_max_left _ _).trans hn), h₂ n ((le_max_right _ _).trans hn), add_zero]⟩
  zero_mem' := ⟨0, fun _ _ => rfl⟩
  smul_mem' := fun c Ψ ⟨N, hN⟩ =>
    ⟨N, fun n hn => by show c • Ψ.1 n = 0; rw [hN n hn, smul_zero]⟩

theorem mem_finiteParticle_iff {Ψ : BoseFockSpace h} :
    Ψ ∈ finiteParticle h ↔ ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0 := Iff.rfl

theorem vacuum_mem_finiteParticle : vacuum h ∈ finiteParticle h :=
  ⟨1, fun n hn => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega)⟩

theorem single_mem_finiteParticle (i : ℕ) (v : BosonNParticleSpace h i) :
    lp.single 2 i v ∈ finiteParticle h :=
  ⟨i + 1, fun n hn => lp.single_apply_ne 2 i v (by omega)⟩

/-- Finite-particle states are dense in `F₊(h)`: the finitely supported
    truncations of any `Ψ ∈ lp²` converge to `Ψ` (`lp.hasSum_single`). -/
theorem finiteParticle_dense :
    Dense ((finiteParticle h : Submodule ℂ (BoseFockSpace h)) : Set (BoseFockSpace h)) := by
  intro Ψ
  have hsum : HasSum (fun i : ℕ => lp.single 2 i (Ψ.1 i)) Ψ :=
    lp.hasSum_single (by norm_num) Ψ
  refine mem_closure_of_tendsto hsum (Filter.Eventually.of_forall fun s => ?_)
  exact Submodule.sum_mem _ fun i _ => single_mem_finiteParticle h i (Ψ.1 i)

set_option backward.isDefEq.respectTransparency false in
/-- On a finite-particle state, `creation` takes its good `dite` branch. -/
theorem creation_eq_of_finite (g : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    creation h g Ψ = ⟨fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h g k (Ψ.1 k), creation_memℓp_of_finite h g Ψ N hΨ⟩ := by
  simp only [creation]
  split
  · rfl
  · rename_i hneg; exact absurd (creation_memℓp_of_finite h g Ψ N hΨ) hneg

set_option backward.isDefEq.respectTransparency false in
theorem annihilation_eq_of_finite (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    annihilation h f Ψ
      = ⟨fun n => annihilationH h f n (Ψ.1 (n + 1)), annihilation_memℓp_of_finite h f Ψ N hΨ⟩ := by
  simp only [annihilation]
  split
  · rfl
  · rename_i hneg; exact absurd (annihilation_memℓp_of_finite h f Ψ N hΨ) hneg

theorem creation_mem_finiteParticle (g : h) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) : creation h g Ψ ∈ finiteParticle h := by
  obtain ⟨N, hN⟩ := hΨ
  refine ⟨N + 1, fun n hn => ?_⟩
  rw [creation_eq_of_finite h g N hN]
  match n with
  | 0 => rfl
  | k + 1 =>
    show creationH h g k (Ψ.1 k) = 0
    rw [hN k (by omega), map_zero]

theorem annihilation_mem_finiteParticle (f : h) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) : annihilation h f Ψ ∈ finiteParticle h := by
  obtain ⟨N, hN⟩ := hΨ
  refine ⟨N, fun n hn => ?_⟩
  rw [annihilation_eq_of_finite h f N hN]
  show annihilationH h f n (Ψ.1 (n + 1)) = 0
  rw [hN (n + 1) (by omega), map_zero]

/-- `a†(g)` IS additive on its natural domain — the honest form of the statement
    the s239 axiom asserted on all of `lp²` (and which is FALSE there:
    `freeScalarField_fieldMap_map_add_yields_false`). -/
theorem creation_add_of_finite (g : h) {x y : BoseFockSpace h}
    (hx : x ∈ finiteParticle h) (hy : y ∈ finiteParticle h) :
    creation h g (x + y) = creation h g x + creation h g y := by
  obtain ⟨Nx, hNx⟩ := hx
  obtain ⟨Ny, hNy⟩ := hy
  have hxy : ∀ n, max Nx Ny ≤ n → (x + y).1 n = 0 := fun n hn => by
    show x.1 n + y.1 n = 0
    rw [hNx n ((le_max_left _ _).trans hn), hNy n ((le_max_right _ _).trans hn), add_zero]
  rw [creation_eq_of_finite h g Nx hNx, creation_eq_of_finite h g Ny hNy,
      creation_eq_of_finite h g (max Nx Ny) hxy]
  apply Subtype.ext
  funext n
  match n with
  | 0 => show (0 : BosonNParticleSpace h 0) = 0 + 0; rw [add_zero]
  | k + 1 =>
    show creationH h g k ((x + y).1 k) = creationH h g k (x.1 k) + creationH h g k (y.1 k)
    have hc : (x + y).1 k = x.1 k + y.1 k := rfl
    rw [hc, map_add]

theorem annihilation_add_of_finite (f : h) {x y : BoseFockSpace h}
    (hx : x ∈ finiteParticle h) (hy : y ∈ finiteParticle h) :
    annihilation h f (x + y) = annihilation h f x + annihilation h f y := by
  obtain ⟨Nx, hNx⟩ := hx
  obtain ⟨Ny, hNy⟩ := hy
  have hxy : ∀ n, max Nx Ny ≤ n → (x + y).1 n = 0 := fun n hn => by
    show x.1 n + y.1 n = 0
    rw [hNx n ((le_max_left _ _).trans hn), hNy n ((le_max_right _ _).trans hn), add_zero]
  rw [annihilation_eq_of_finite h f Nx hNx, annihilation_eq_of_finite h f Ny hNy,
      annihilation_eq_of_finite h f (max Nx Ny) hxy]
  apply Subtype.ext
  funext n
  show annihilationH h f n ((x + y).1 (n + 1))
      = annihilationH h f n (x.1 (n + 1)) + annihilationH h f n (y.1 (n + 1))
  have hc : (x + y).1 (n + 1) = x.1 (n + 1) + y.1 (n + 1) := rfl
  rw [hc, map_add]

/-! ### The creation-domain escaper (session 903 audit S8, landed s904)

`a†(f)` is unbounded, so its natural domain `D(a†(f)) = {Φ : a†(f)Φ ∈ lp²}` is
proper: the vector `Φₙ = (a†(f))ⁿΩ / ((n+1)‖(a†(f))ⁿΩ‖)` has `‖Φₙ‖ = 1/(n+1)`
(square-summable) while `‖a†(f)Φₙ‖ = ‖f‖/√(n+1)` (not square-summable). Off the
summable class `creation` returns its `dite` default `0`, so
`a†(f)(Φ + Ω) = 0 ≠ a†(f)Φ + a†(f)Ω` — additivity FAILS on all of `lp²`. This is
the mechanism by which `creation_adjoint_axiom` (s650) and `ccr_axiom` (s651)
were found false; `freeScalarField_fieldMap_map_add_axiom` was the third member
of that class and the last survivor (`prop-2026-09-09-002`).

Every declaration here is `sorryAx`-free. Until session 919 the closure also
carried `bosonGramPerm_cons_laplace` (the inner-product instance's permanent
debt); that axiom is now a theorem, so these declarations rest on the kernel
axioms alone. Kernel-checked in the
s903 audit (`META/batch1-soundness-2026-09-08/findings/S8-fieldmap-REFUTATION-VERIFIED.lean.txt`). -/

namespace DomainEscaper

variable {h}




set_option backward.isDefEq.respectTransparency false in
/-- Off the summable class, `creation` returns the default `0`. -/
theorem creation_eq_zero_of_not_memℓp (f : h) (Ψ : BoseFockSpace h)
    (hnm : ¬ Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Ψ.1 k)) 2) : creation h f Ψ = 0 := by
  simp only [creation]
  split
  · rename_i hmem; exact absurd hmem hnm
  · rfl

/-- `annihilation` is blind to adding the vacuum: the two component families are
    literally the same function, so the `dite` takes the same branch. -/
theorem annihilation_add_vacuum (f : h) (Φ : BoseFockSpace h) :
    annihilation h f (Φ + vacuum h) = annihilation h f Φ := by
  have hvac : ∀ n : ℕ, (vacuum h).1 (n + 1) = 0 := fun n => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : n + 1 ≠ 0)
  have hfun : (fun n => annihilationH h f n ((Φ + vacuum h).1 (n + 1)))
            = (fun n => annihilationH h f n (Φ.1 (n + 1))) := by
    funext n
    have hc : (Φ + vacuum h).1 (n + 1) = Φ.1 (n + 1) + (vacuum h).1 (n + 1) := rfl
    rw [hc, hvac n, add_zero]
  simp only [annihilation]
  rw [hfun]

/-- The creation component family of `Φ + Ω` differs from that of `Φ` only at
    sector 1, so the two lie in `Memℓp` together. -/
theorem creComp_add_vacuum_memℓp_iff (f : h) (Φ : BoseFockSpace h) :
    Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k ((Φ + vacuum h).1 k)) 2
    ↔ Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Φ.1 k)) 2 := by
  classical
  set A : (n : ℕ) → BosonNParticleSpace h n := fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k ((Φ + vacuum h).1 k) with hA
  set B : (n : ℕ) → BosonNParticleSpace h n := fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k (Φ.1 k) with hB
  set C : (n : ℕ) → BosonNParticleSpace h n := fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k ((vacuum h).1 k) with hC
  have hvac : ∀ n : ℕ, (vacuum h).1 (n + 1) = 0 := fun n => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : n + 1 ≠ 0)
  have hCmem : Memℓp C 2 := by
    apply (memℓp_zero ?_).of_exponent_ge zero_le
    apply Set.Finite.subset (Set.finite_Iic 1)
    intro n hn
    simp only [Set.mem_setOf_eq, ne_eq] at hn
    rw [Set.mem_Iic]
    by_contra hgt
    rw [not_le] at hgt
    apply hn
    match n with
    | 0 => rfl
    | 1 => omega
    | k + 2 =>
      show creationH h f (k + 1) ((vacuum h).1 (k + 1)) = 0
      rw [hvac k, map_zero]
  have hAeq : A = fun n => B n + C n := by
    funext n
    match n with
    | 0 => simp [hA, hB, hC]
    | k + 1 =>
      show creationH h f k ((Φ + vacuum h).1 k) = creationH h f k (Φ.1 k)
              + creationH h f k ((vacuum h).1 k)
      have hc : (Φ + vacuum h).1 k = Φ.1 k + (vacuum h).1 k := rfl
      rw [hc, map_add]
  constructor
  · intro hAm
    have : B = fun n => A n - C n := by
      funext n; rw [hAeq]; ring_nf; simp
    rw [this]
    exact hAm.sub hCmem
  · intro hBm
    rw [hAeq]
    exact hBm.add hCmem

/-- `a†(f)|0⟩ ≠ 0` for `f ≠ 0`, from the vacuum CCR. -/
theorem creation_vacuum_ne_zero (f : h) (hf : f ≠ 0) :
    creation h f (vacuum h) ≠ 0 := by
  intro hzero
  have hccr := ccr_vacuum h f f
  rw [vacuum_annihilation, creation_zero, sub_zero, hzero, annihilation_zero] at hccr
  have hin : (inner (𝕜 := ℂ) f f : ℂ) ≠ 0 := by simpa using hf
  have hvne : (vacuum h) ≠ 0 := by
    intro hv
    have hn := vacuum_norm h
    rw [hv, norm_zero] at hn
    exact zero_ne_one hn
  exact hvne ((smul_eq_zero.mp hccr.symm).resolve_left hin)

/-- **The skeleton refutation.** If the creation operator's natural domain is
    PROPER (some `Φ` escapes `Memℓp`) and `f ≠ 0`, then the Segal field function
    `Ψ ↦ a(f)Ψ + a†(f)Ψ` is NOT additive on all of Fock space. -/
theorem segalFn_not_additive
    (f : h) (hf : f ≠ 0) (Φ : BoseFockSpace h)
    (hesc : ¬ Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Φ.1 k)) 2) :
    ¬ (∀ x y : BoseFockSpace h,
        annihilation h f (x + y) + creation h f (x + y)
          = (annihilation h f x + creation h f x)
            + (annihilation h f y + creation h f y)) := by
  intro hadd
  have hesc' : ¬ Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k ((Φ + vacuum h).1 k)) 2 :=
    fun hm => hesc ((creComp_add_vacuum_memℓp_iff f Φ).mp hm)
  have H := hadd Φ (vacuum h)
  rw [creation_eq_zero_of_not_memℓp f _ hesc',
      creation_eq_zero_of_not_memℓp f _ hesc,
      annihilation_add_vacuum, vacuum_annihilation] at H
  simp only [add_zero, zero_add] at H
  apply creation_vacuum_ne_zero f hf
  have hd := congrArg (fun z => z - annihilation h f Φ) H
  simpa using hd.symm





/-- finite-particle states -/
def FP (Ψ : BoseFockSpace h) : Prop := ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0

lemma creMem (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) :
    Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k (Ψ.1 k)) 2 := by
  obtain ⟨N, hN⟩ := hΨ
  apply (memℓp_zero ?_).of_exponent_ge zero_le
  apply Set.Finite.subset (Set.finite_Iic N)
  intro n hn
  simp only [Set.mem_setOf_eq, ne_eq] at hn
  rw [Set.mem_Iic]
  match n with
  | 0 => exact Nat.zero_le N
  | k + 1 =>
    by_contra hgt
    rw [not_le] at hgt
    apply hn
    show creationH h f k (Ψ.1 k) = 0
    rw [hN k (by omega), map_zero]

lemma annMem (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) :
    Memℓp (fun n => annihilationH h f n (Ψ.1 (n + 1))) 2 := by
  obtain ⟨N, hN⟩ := hΨ
  apply (memℓp_zero ?_).of_exponent_ge zero_le
  apply Set.Finite.subset (Set.finite_Iic N)
  intro n hn
  simp only [Set.mem_setOf_eq, ne_eq] at hn
  rw [Set.mem_Iic]
  by_contra hgt
  rw [not_le] at hgt
  exact hn (by rw [hN (n + 1) (by omega), map_zero])

set_option backward.isDefEq.respectTransparency false in
lemma creation_coe_succ (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) (n : ℕ) :
    (creation h f Ψ).1 (n + 1) = creationH h f n (Ψ.1 n) := by
  simp only [creation]
  split
  · rfl
  · rename_i hmem; exact absurd (creMem f Ψ hΨ) hmem

set_option backward.isDefEq.respectTransparency false in
lemma annihilation_coe (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) (n : ℕ) :
    (annihilation h f Ψ).1 n = annihilationH h f n (Ψ.1 (n + 1)) := by
  simp only [annihilation]
  split
  · rfl
  · rename_i hmem; exact absurd (annMem f Ψ hΨ) hmem

lemma FP_creation (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) : FP (creation h f Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  refine ⟨N + 1, ?_⟩
  intro n hn
  match n with
  | 0 => exact creation_sector0 h f Ψ
  | k + 1 =>
    rw [creation_coe_succ f Ψ ⟨N, hN⟩ k, hN k (by omega), map_zero]

lemma FP_smul (c : ℂ) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) : FP (c • Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  refine ⟨N, fun n hn => ?_⟩
  show c • Ψ.1 n = 0
  rw [hN n hn, smul_zero]

lemma creation_smul_of_finite (f : h) (c : ℂ) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) :
    creation h f (c • Ψ) = c • creation h f Ψ := by
  apply Subtype.ext; funext n
  match n with
  | 0 =>
    rw [creation_sector0 h f (c • Ψ)]
    show (0 : BosonNParticleSpace h 0) = c • (creation h f Ψ).1 0
    rw [creation_sector0 h f Ψ, smul_zero]
  | k + 1 =>
    rw [creation_coe_succ f (c • Ψ) (FP_smul c Ψ hΨ) k]
    show creationH h f k (c • Ψ.1 k) = c • (creation h f Ψ).1 (k + 1)
    rw [creation_coe_succ f Ψ hΨ k, map_smul]

/-- The Fock ladder `y n = (a†(f))ⁿ Ω`. -/
noncomputable def y (f : h) : ℕ → BoseFockSpace h
  | 0 => vacuum h
  | n + 1 => creation h f (y f n)

lemma FP_y (f : h) : ∀ n, FP (y f n)
  | 0 => ⟨1, fun n hn => by
      show (vacuum h).1 n = 0
      simp only [vacuum]
      exact lp.single_apply_ne 2 0 _ (by omega)⟩
  | n + 1 => FP_creation f _ (FP_y f n)

/-- `a(f) (a†(f))ⁿ⁺¹ Ω = (n+1)‖f‖² (a†(f))ⁿ Ω`. -/
lemma ann_y (f : h) : ∀ n : ℕ,
    annihilation h f (y f (n + 1)) = (((n : ℂ) + 1) * (inner (𝕜 := ℂ) f f)) • y f n
  | 0 => by
      have hccr := ccr_vacuum h f f
      rw [vacuum_annihilation, creation_zero, sub_zero] at hccr
      show annihilation h f (creation h f (vacuum h)) = _
      rw [hccr]
      norm_num
      rfl
  | n + 1 => by
      have hFP := FP_y f (n + 1)
      have hccr := ccr h f f (y f (n + 1)) hFP
      -- a(f)(a†(f) Ψ) = ⟨f,f⟩ • Ψ + a†(f)(a(f) Ψ)
      have hstep : annihilation h f (creation h f (y f (n + 1)))
          = (inner (𝕜 := ℂ) f f) • y f (n + 1)
            + creation h f (annihilation h f (y f (n + 1))) := by
        rw [← hccr]; abel
      show annihilation h f (creation h f (y f (n + 1))) = _
      rw [hstep, ann_y f n,
          creation_smul_of_finite f _ (y f n) (FP_y f n)]
      show (inner (𝕜 := ℂ) f f) • y f (n + 1)
            + (((n : ℂ) + 1) * (inner (𝕜 := ℂ) f f)) • creation h f (y f n) = _
      show (inner (𝕜 := ℂ) f f) • y f (n + 1)
            + (((n : ℂ) + 1) * (inner (𝕜 := ℂ) f f)) • y f (n + 1) = _
      rw [← add_smul]
      congr 1
      push_cast
      ring

/-- `y f n` is supported in sector `n`. -/
lemma y_support (f : h) : ∀ n k, k ≠ n → (y f n).1 k = 0
  | 0, k, hk => by
      show (vacuum h).1 k = 0
      simp only [vacuum]
      exact lp.single_apply_ne 2 0 _ hk
  | n + 1, 0, _ => creation_sector0 h f (y f n)
  | n + 1, k + 1, hk => by
      show (creation h f (y f n)).1 (k + 1) = 0
      rw [creation_coe_succ f (y f n) (FP_y f n) k,
          y_support f n k (by omega), map_zero]

lemma y_eq_single (f : h) (n : ℕ) : y f n = lp.single 2 n ((y f n).1 n) := by
  apply Subtype.ext; funext k
  by_cases hk : k = n
  · subst hk; exact (lp.single_apply_self 2 k _).symm
  · rw [y_support f n k hk]
    exact (lp.single_apply_ne 2 n _ hk).symm

lemma norm_y_eq (f : h) (n : ℕ) : ‖y f n‖ = ‖(y f n).1 n‖ := by
  conv_lhs => rw [y_eq_single f n]
  exact lp.norm_single (by norm_num) n _

/-- `‖(a†)ⁿ⁺¹Ω‖² = (n+1)‖f‖²‖(a†)ⁿΩ‖²` — the √(n+1) growth. -/
lemma norm_y_rec (f : h) (n : ℕ) :
    ‖y f (n + 1)‖ ^ 2 = ((n : ℝ) + 1) * ‖f‖ ^ 2 * ‖y f n‖ ^ 2 := by
  have hadj := creation_adjoint h f (y f n) (y f (n + 1))
      (creMem f (y f n) (FP_y f n)) (annMem f (y f (n + 1)) (FP_y f (n + 1)))
  rw [show creation h f (y f n) = y f (n + 1) from rfl, ann_y f n,
      inner_smul_right] at hadj
  simp only [inner_self_eq_norm_sq_to_K] at hadj
  have hc : ((‖y f (n+1)‖ ^ 2 : ℝ) : ℂ)
      = ((((n : ℝ) + 1) * ‖f‖ ^ 2 * ‖y f n‖ ^ 2 : ℝ) : ℂ) := by
    push_cast
    exact hadj
  exact_mod_cast hc

lemma norm_y_pos (f : h) (hf : f ≠ 0) : ∀ n, 0 < ‖y f n‖
  | 0 => by
      show 0 < ‖vacuum h‖
      rw [vacuum_norm]; norm_num
  | n + 1 => by
      have hrec := norm_y_rec f n
      have hprev := norm_y_pos f hf n
      have hfpos : (0:ℝ) < ‖f‖ := norm_pos_iff.mpr hf
      have hsq : 0 < ‖y f (n+1)‖ ^ 2 := by rw [hrec]; positivity
      nlinarith [norm_nonneg (y f (n+1))]

/-! ### The escaper -/

noncomputable def escCoef (f : h) (n : ℕ) : ℂ :=
  ((1 / ((n + 1 : ℝ) * ‖y f n‖) : ℝ) : ℂ)

noncomputable def esc (f : h) (n : ℕ) : BosonNParticleSpace h n :=
  escCoef f n • (y f n).1 n

lemma norm_esc (f : h) (hf : f ≠ 0) (n : ℕ) :
    ‖esc f n‖ = 1 / ((n : ℝ) + 1) := by
  have hy : (0:ℝ) < ‖y f n‖ := norm_y_pos f hf n
  have hn : (0:ℝ) < (n : ℝ) + 1 := by positivity
  have hsec : ‖(y f n).1 n‖ = ‖y f n‖ := (norm_y_eq f n).symm
  show ‖escCoef f n • (y f n).1 n‖ = _
  rw [norm_smul, hsec]
  have : ‖escCoef f n‖ = 1 / (((n : ℝ) + 1) * ‖y f n‖) := by
    show ‖((1 / (((n : ℝ) + 1) * ‖y f n‖) : ℝ) : ℂ)‖ = _
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  rw [this]
  field_simp

lemma cre_esc_eq (f : h) (n : ℕ) :
    creationH h f n (esc f n) = escCoef f n • (y f (n + 1)).1 (n + 1) := by
  show creationH h f n (escCoef f n • (y f n).1 n) = _
  rw [map_smul, ← creation_coe_succ f (y f n) (FP_y f n) n]
  rfl

lemma norm_cre_esc (f : h) (hf : f ≠ 0) (n : ℕ) :
    ‖creationH h f n (esc f n)‖ = ‖f‖ / Real.sqrt ((n : ℝ) + 1) := by
  have hy : (0:ℝ) < ‖y f n‖ := norm_y_pos f hf n
  have hn : (0:ℝ) < (n : ℝ) + 1 := by positivity
  have hy1 : ‖(y f (n+1)).1 (n+1)‖ = ‖y f (n+1)‖ := (norm_y_eq f (n+1)).symm
  have hrec := norm_y_rec f n
  have hnext : ‖y f (n+1)‖ = Real.sqrt ((n : ℝ) + 1) * ‖f‖ * ‖y f n‖ := by
    have hnn : (0:ℝ) ≤ Real.sqrt ((n : ℝ) + 1) * ‖f‖ * ‖y f n‖ := by positivity
    have : (Real.sqrt ((n : ℝ) + 1) * ‖f‖ * ‖y f n‖) ^ 2
        = ((n : ℝ) + 1) * ‖f‖ ^ 2 * ‖y f n‖ ^ 2 := by
      have hs : Real.sqrt ((n:ℝ) + 1) ^ 2 = (n : ℝ) + 1 :=
        Real.sq_sqrt (le_of_lt hn)
      nlinarith [hs]
    nlinarith [norm_nonneg (y f (n+1)), hrec, this]
  rw [cre_esc_eq, norm_smul, hy1, hnext]
  have hc : ‖escCoef f n‖ = 1 / (((n : ℝ) + 1) * ‖y f n‖) := by
    show ‖((1 / (((n : ℝ) + 1) * ‖y f n‖) : ℝ) : ℂ)‖ = _
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  rw [hc]
  have hsq : Real.sqrt ((n:ℝ) + 1) > 0 := Real.sqrt_pos.mpr hn
  have hs2 : Real.sqrt ((n:ℝ)+1) * Real.sqrt ((n:ℝ)+1) = (n:ℝ)+1 :=
    Real.mul_self_sqrt (le_of_lt hn)
  field_simp
  nlinarith [hs2, hy.le, norm_nonneg f]

/-! ### Summability: Φ ∈ lp² but a†(f)Φ ∉ lp² -/

lemma esc_memℓp (f : h) (hf : f ≠ 0) : Memℓp (esc f) 2 := by
  apply memℓp_gen
  have hfun : (fun n : ℕ => ‖esc f n‖ ^ (2 : ENNReal).toReal)
      = fun n : ℕ => (1 / ((n : ℝ) + 1)) ^ (2 : ℕ) := by
    funext n
    rw [norm_esc f hf n]
    rw [show (2 : ENNReal).toReal = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
  rw [hfun]
  have hs : Summable (fun n : ℕ => 1 / ((n : ℝ) + 1) ^ (2 : ℕ)) := by
    have := (summable_nat_add_iff (f := fun n : ℕ => 1 / ((n : ℝ)) ^ (2 : ℕ)) 1).mpr
      (Real.summable_one_div_nat_pow.mpr one_lt_two)
    simpa using this
  refine hs.congr (fun n => ?_)
  rw [div_pow, one_pow]

/-- **The escaper.** `Φ = ⟨esc f, …⟩` lies in `lp²` but its creation image does not. -/
lemma esc_creComp_not_memℓp (f : h) (hf : f ≠ 0) :
    ¬ Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k
          ((⟨esc f, esc_memℓp f hf⟩ : BoseFockSpace h).1 k)) 2 := by
  intro hm
  rw [memℓp_gen_iff (by norm_num : (0:ℝ) < (2 : ENNReal).toReal)] at hm
  have hshift := (summable_nat_add_iff (k := 1)).mpr hm
  have hfun : (fun n : ℕ => ‖(match n + 1 with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k
          ((⟨esc f, esc_memℓp f hf⟩ : BoseFockSpace h).1 k) : BosonNParticleSpace h (n+1))‖
        ^ (2 : ENNReal).toReal)
      = fun n : ℕ => ‖f‖ ^ 2 / ((n : ℝ) + 1) := by
    funext n
    show ‖creationH h f n (esc f n)‖ ^ (2 : ENNReal).toReal = _
    rw [norm_cre_esc f hf n,
        show (2 : ENNReal).toReal = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    have hn : (0:ℝ) < (n : ℝ) + 1 := by positivity
    rw [div_pow, Real.sq_sqrt (le_of_lt hn)]
  rw [hfun] at hshift
  have hff : (0:ℝ) < ‖f‖ ^ 2 := by positivity
  have hharm : ¬ Summable (fun n : ℕ => 1 / ((n : ℝ) + 1)) := by
    intro hc
    exact Real.not_summable_one_div_natCast
      ((summable_nat_add_iff (f := fun n : ℕ => 1 / (n : ℝ)) 1).mp (by simpa using hc))
  apply hharm
  have := hshift.mul_left (‖f‖ ^ 2)⁻¹
  refine this.congr (fun n => ?_)
  field_simp

theorem exists_creation_domain_escaper (f : h) (hf : f ≠ 0) :
    ∃ Φ : BoseFockSpace h, ¬ Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k (Φ.1 k)) 2 :=
  ⟨⟨esc f, esc_memℓp f hf⟩, esc_creComp_not_memℓp f hf⟩

end DomainEscaper

/-! ### Abstract Segal Field & Conjugate Momentum Operator Algebra (session 977)

The abstract Segal field operator `Φ(f) = a(f) + a†(f)` and conjugate momentum
`Π(f) = -i(a(f) - a†(f))` on `BoseFockSpace h` over any one-particle Hilbert
space `h`. On the dense finite-particle domain `finiteParticle h`:
- Both `Φ(f)` and `Π(f)` preserve `finiteParticle h`, are `ℂ`-linear in the
  Fock-state argument, real-linear in the test-function argument `f : h`, and
  are formally symmetric (`⟨Φ(f)Ψ₁, Ψ₂⟩ = ⟨Ψ₁, Φ(f)Ψ₂⟩` and
  `⟨Π(f)Ψ₁, Ψ₂⟩ = ⟨Ψ₁, Π(f)Ψ₂⟩`).
- Creation operators commute (`[a†(f), a†(g)] = 0`) and annihilation operators
  commute (`[a(f), a(g)] = 0`) on `finiteParticle h`.
- The Segal field commutator satisfies
  `[Φ(f), Φ(g)] Ψ = (⟨f, g⟩ - ⟨g, f⟩) • Ψ`,
  the operator-algebraic core of bosonic microcausality / locality: `Φ(f)` and
  `Φ(g)` commute on `finiteParticle h` whenever `⟨f, g⟩ = ⟨g, f⟩` (i.e.
  `Im⟨f, g⟩ = 0`), and fail to commute on the vacuum whenever `⟨f, g⟩ ≠ ⟨g, f⟩`
  (in particular for `g = i • f` with `f ≠ 0`).
- Vacuum expectation values: the 1-point function vanishes
  (`⟨Ω, Φ(f)Ω⟩ = 0`), and the 2-point function equals the one-particle inner
  product (`⟨Ω, Φ(f)Φ(g)Ω⟩ = ⟨Φ(f)Ω, Φ(g)Ω⟩ = ⟨f, g⟩`, with `‖Φ(f)Ω‖ = ‖f‖`).
- The canonical equal-time field–momentum commutator satisfies
  `[Φ(f), Π(g)] Ψ = (i (⟨f, g⟩ + ⟨g, f⟩)) • Ψ`. -/

section SegalFieldAlgebra

variable {h}

/-- Predicate for finite-particle states in `BoseFockSpace h`, i.e., membership in
    the dense submodule `finiteParticle h` (`∃ N, ∀ n, N ≤ n → Ψ.1 n = 0`). -/
abbrev hasFiniteParticles (Ψ : BoseFockSpace h) : Prop :=
  Ψ ∈ finiteParticle h

theorem hasFiniteParticles_iff {Ψ : BoseFockSpace h} :
    hasFiniteParticles Ψ ↔ ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0 := Iff.rfl

theorem vacuum_hasFiniteParticles : hasFiniteParticles (vacuum h) :=
  vacuum_mem_finiteParticle h

theorem zero_hasFiniteParticles : hasFiniteParticles (0 : BoseFockSpace h) :=
  Submodule.zero_mem (finiteParticle h)

theorem hasFiniteParticles_add {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    hasFiniteParticles (Ψ₁ + Ψ₂) :=
  Submodule.add_mem (finiteParticle h) h₁ h₂

theorem hasFiniteParticles_neg {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : hasFiniteParticles (-Ψ) :=
  Submodule.neg_mem (finiteParticle h) hΨ

theorem hasFiniteParticles_sub {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    hasFiniteParticles (Ψ₁ - Ψ₂) :=
  Submodule.sub_mem (finiteParticle h) h₁ h₂

theorem hasFiniteParticles_smul (c : ℂ) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : hasFiniteParticles (c • Ψ) :=
  Submodule.smul_mem (finiteParticle h) c hΨ

theorem creation_preserve_finiteParticles (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : hasFiniteParticles (creation h f Ψ) :=
  creation_mem_finiteParticle h f hΨ

theorem annihilation_preserve_finiteParticles (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : hasFiniteParticles (annihilation h f Ψ) :=
  annihilation_mem_finiteParticle h f hΨ

/-! #### Sector-level test-function linearity and creation/annihilation commutativity -/

private lemma fin_cons_update_zero {α : Type*} {n : ℕ} (f g : α) (v : Fin n → α) :
    Function.update (Fin.cons f v : Fin (n + 1) → α) 0 g = (Fin.cons g v : Fin (n + 1) → α) := by
  ext j; refine Fin.cases ?_ (fun i => ?_) j <;> simp

set_option backward.isDefEq.respectTransparency false in
private lemma creationComponent_add_left (f g : h) (n : ℕ) (x : BosonNParticleSpaceAlg h n) :
    creationComponent h (f + g) n x =
    creationComponent h f n x + creationComponent h g n x := by
  suffices key : creationComponent h (f + g) n =
      creationComponent h f n + creationComponent h g n from
    LinearMap.congr_fun key x
  refine LinearMap.ext_on
    (SymmetricPower.span_tprod_eq_top (R := ℂ) (ι := Fin n) (M := h)) ?_
  rintro _ ⟨v, rfl⟩
  change creationComponent h (f + g) n (SymmetricPower.tprod ℂ v) =
    creationComponent h f n (SymmetricPower.tprod ℂ v) +
    creationComponent h g n (SymmetricPower.tprod ℂ v)
  rw [creationComponent_tprod, creationComponent_tprod, creationComponent_tprod]
  have h1 := (SymmetricPower.tprod ℂ (ι := Fin (n + 1)) (M := h)).map_update_add
    (Fin.cons f v) 0 f g
  simpa [fin_cons_update_zero] using h1

set_option backward.isDefEq.respectTransparency false in
private lemma creationComponent_smul_left (c : ℂ) (f : h) (n : ℕ)
    (x : BosonNParticleSpaceAlg h n) :
    creationComponent h (c • f) n x = c • creationComponent h f n x := by
  suffices key : creationComponent h (c • f) n = c • creationComponent h f n from
    LinearMap.congr_fun key x
  refine LinearMap.ext_on
    (SymmetricPower.span_tprod_eq_top (R := ℂ) (ι := Fin n) (M := h)) ?_
  rintro _ ⟨v, rfl⟩
  change creationComponent h (c • f) n (SymmetricPower.tprod ℂ v) =
    c • creationComponent h f n (SymmetricPower.tprod ℂ v)
  rw [creationComponent_tprod, creationComponent_tprod]
  have h1 := (SymmetricPower.tprod ℂ (ι := Fin (n + 1)) (M := h)).map_update_smul
    (Fin.cons f v) 0 c f
  simpa [fin_cons_update_zero] using h1

private lemma creationComponent_comm (f g : h) (n : ℕ) (x : BosonNParticleSpaceAlg h n) :
    creationComponent h f (n + 1) (creationComponent h g n x) =
    creationComponent h g (n + 1) (creationComponent h f n x) := by
  suffices key : (creationComponent h f (n + 1)).comp (creationComponent h g n) =
      (creationComponent h g (n + 1)).comp (creationComponent h f n) from
    LinearMap.congr_fun key x
  refine LinearMap.ext_on
    (SymmetricPower.span_tprod_eq_top (R := ℂ) (ι := Fin n) (M := h)) ?_
  rintro _ ⟨v, rfl⟩
  change creationComponent h f (n + 1) (creationComponent h g n (SymmetricPower.tprod ℂ v)) =
    creationComponent h g (n + 1) (creationComponent h f n (SymmetricPower.tprod ℂ v))
  rw [creationComponent_tprod, creationComponent_tprod,
      creationComponent_tprod, creationComponent_tprod]
  let σ : Equiv.Perm (Fin (n + 2)) := Equiv.swap 0 (Fin.succ 0)
  have hswap : (Fin.cons f (Fin.cons g v) : Fin (n + 2) → h) =
      (Fin.cons g (Fin.cons f v)) ∘ σ := by
    funext j
    refine Fin.cases ?_ (fun j' => ?_) j
    · simp [σ]
    · refine Fin.cases ?_ (fun k => ?_) j'
      · simp [σ]
      · have h1 : (Fin.succ (Fin.succ k) : Fin (n + 2)) ≠ 0 := Fin.succ_ne_zero _
        have h2 : (Fin.succ (Fin.succ k) : Fin (n + 2)) ≠ Fin.succ 0 :=
          fun heq => Fin.succ_ne_zero k (Fin.succ_injective _ heq)
        have hσ : σ (Fin.succ (Fin.succ k)) = Fin.succ (Fin.succ k) :=
          Equiv.swap_apply_of_ne_of_ne h1 h2
        simp [Function.comp_apply, hσ]
  rw [hswap]
  exact SymmetricPower.tprod_equiv σ (Fin.cons g (Fin.cons f v))

private lemma creationH_add_left (f g : h) (n : ℕ) (y : BosonNParticleSpace h n) :
    creationH h (f + g) n y = creationH h f n y + creationH h g n y := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq (creationH h (f + g) n).continuous
      ((creationH h f n).continuous.add (creationH h g n).continuous)
  · rw [show creationH h (f + g) n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h (f + g) n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h (f + g) n).completion_apply_coe a,
        show creationH h f n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h f n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h f n).completion_apply_coe a,
        show creationH h g n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h g n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h g n).completion_apply_coe a]
    erw [← UniformSpace.Completion.coe_add (creationComponentL h f n a)
          (creationComponentL h g n a)]
    congr 1
    exact creationComponent_add_left f g n a

private lemma creationH_smul_left (c : ℂ) (f : h) (n : ℕ) (y : BosonNParticleSpace h n) :
    creationH h (c • f) n y = c • creationH h f n y := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq (creationH h (c • f) n).continuous
      ((creationH h f n).continuous.const_smul c)
  · rw [show creationH h (c • f) n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h (c • f) n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h (c • f) n).completion_apply_coe a,
        show creationH h f n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h f n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h f n).completion_apply_coe a,
        show creationComponentL h (c • f) n a = c • creationComponentL h f n a
        from creationComponent_smul_left c f n a]
    exact UniformSpace.Completion.coe_smul c (creationComponentL h f n a)

private lemma creationH_zero_left (n : ℕ) (y : BosonNParticleSpace h n) :
    creationH h (0 : h) n y = 0 := by
  rw [← zero_smul ℂ (0 : h), creationH_smul_left, zero_smul]

private lemma creationH_neg_left (f : h) (n : ℕ) (y : BosonNParticleSpace h n) :
    creationH h (-f) n y = - creationH h f n y := by
  rw [← neg_one_smul ℂ f, creationH_smul_left, neg_one_smul]

private lemma creationH_comm (f g : h) (n : ℕ) (y : BosonNParticleSpace h n) :
    creationH h f (n + 1) (creationH h g n y) =
    creationH h g (n + 1) (creationH h f n y) := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq
      ((creationH h f (n + 1)).continuous.comp (creationH h g n).continuous)
      ((creationH h g (n + 1)).continuous.comp (creationH h f n).continuous)
  · rw [show creationH h g n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h g n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h g n).completion_apply_coe a,
        show creationH h f (n + 1)
            ((creationComponentL h g n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
          = ((creationComponentL h f (n + 1) (creationComponentL h g n a) :
              BosonNParticleSpaceAlg h (n + 2)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 2)))
        from (creationComponentL h f (n + 1)).completion_apply_coe (creationComponentL h g n a),
        show creationH h f n ((a : BosonNParticleSpaceAlg h n) :
            UniformSpace.Completion (BosonNParticleSpaceAlg h n))
          = ((creationComponentL h f n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
        from (creationComponentL h f n).completion_apply_coe a,
        show creationH h g (n + 1)
            ((creationComponentL h f n a : BosonNParticleSpaceAlg h (n + 1)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))
          = ((creationComponentL h g (n + 1) (creationComponentL h f n a) :
              BosonNParticleSpaceAlg h (n + 2)) :
              UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 2)))
        from (creationComponentL h g (n + 1)).completion_apply_coe (creationComponentL h f n a)]
    congr 1
    exact creationComponent_comm f g n a

private lemma annihilationH_add_left (f g : h) (n : ℕ) (y : BosonNParticleSpace h (n + 1)) :
    annihilationH h (f + g) n y = annihilationH h f n y + annihilationH h g n y := by
  apply ext_inner_left ℂ; intro x
  rw [← creationH_adjoint, creationH_add_left, inner_add_left,
      creationH_adjoint, creationH_adjoint, ← inner_add_right]

private lemma annihilationH_smul_left (c : ℂ) (f : h) (n : ℕ)
    (y : BosonNParticleSpace h (n + 1)) :
    annihilationH h (c • f) n y = starRingEnd ℂ c • annihilationH h f n y := by
  apply ext_inner_left ℂ; intro x
  rw [← creationH_adjoint, creationH_smul_left, inner_smul_left,
      creationH_adjoint, ← inner_smul_right]

private lemma annihilationH_zero_left (n : ℕ) (y : BosonNParticleSpace h (n + 1)) :
    annihilationH h (0 : h) n y = 0 := by
  rw [← zero_smul ℂ (0 : h), annihilationH_smul_left, map_zero, zero_smul]

private lemma annihilationH_neg_left (f : h) (n : ℕ) (y : BosonNParticleSpace h (n + 1)) :
    annihilationH h (-f) n y = - annihilationH h f n y := by
  rw [← neg_one_smul ℂ f, annihilationH_smul_left, map_neg, map_one, neg_one_smul]

private lemma annihilationH_comm (f g : h) (n : ℕ) (y : BosonNParticleSpace h (n + 2)) :
    annihilationH h f n (annihilationH h g (n + 1) y) =
    annihilationH h g n (annihilationH h f (n + 1) y) := by
  apply ext_inner_left ℂ; intro x
  rw [← creationH_adjoint, ← creationH_adjoint, creationH_comm,
      creationH_adjoint, creationH_adjoint]

/-! #### Fock-level creation and annihilation algebra on the finite-particle domain -/

/-- Alias for `vacuum_annihilation` with implicit `h`: `a(f)|0⟩ = 0`. -/
theorem annihilation_vacuum (f : h) : annihilation h f (vacuum h) = 0 :=
  vacuum_annihilation h f

set_option backward.isDefEq.respectTransparency false in
/-- Creation of the zero test function vanishes on all of Fock space: `a†(0)Ψ = 0`. -/
theorem creation_zero_left (Ψ : BoseFockSpace h) : creation h (0 : h) Ψ = 0 := by
  apply Subtype.ext; funext n
  change (creation h (0 : h) Ψ).1 n = 0
  simp only [creation]
  split
  · match n with
    | 0 => rfl
    | k + 1 => exact creationH_zero_left k (Ψ.1 k)
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Annihilation of the zero test function vanishes on all of Fock space: `a(0)Ψ = 0`. -/
theorem annihilation_zero_left (Ψ : BoseFockSpace h) : annihilation h (0 : h) Ψ = 0 := by
  apply Subtype.ext; funext n
  change (annihilation h (0 : h) Ψ).1 n = 0
  simp only [annihilation]
  split
  · exact annihilationH_zero_left n (Ψ.1 (n + 1))
  · rfl

theorem creation_smul_left (c : ℂ) (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    creation h (c • f) Ψ = c • creation h f Ψ := by
  obtain ⟨N, hN⟩ := hΨ
  rw [creation_eq_of_finite h (c • f) N hN, creation_eq_of_finite h f N hN]
  apply Subtype.ext; funext n
  match n with
  | 0 => change (0 : BosonNParticleSpace h 0) = c • 0; rw [smul_zero]
  | k + 1 => exact creationH_smul_left c f k (Ψ.1 k)

theorem annihilation_smul_left (c : ℂ) (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    annihilation h (c • f) Ψ = starRingEnd ℂ c • annihilation h f Ψ := by
  obtain ⟨N, hN⟩ := hΨ
  rw [annihilation_eq_of_finite h (c • f) N hN, annihilation_eq_of_finite h f N hN]
  apply Subtype.ext; funext n
  exact annihilationH_smul_left c f n (Ψ.1 (n + 1))

theorem creation_neg_left (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    creation h (-f) Ψ = - creation h f Ψ := by
  rw [← neg_one_smul ℂ f, creation_smul_left (-1) f hΨ, neg_one_smul]

theorem annihilation_neg_left (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    annihilation h (-f) Ψ = - annihilation h f Ψ := by
  rw [← neg_one_smul ℂ f, annihilation_smul_left (-1) f hΨ, map_neg, map_one, neg_one_smul]

theorem creation_add_left (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    creation h (f + g) Ψ = creation h f Ψ + creation h g Ψ := by
  obtain ⟨N, hN⟩ := hΨ
  rw [creation_eq_of_finite h (f + g) N hN,
      creation_eq_of_finite h f N hN,
      creation_eq_of_finite h g N hN]
  apply Subtype.ext; funext n
  match n with
  | 0 => change (0 : BosonNParticleSpace h 0) = 0 + 0; rw [add_zero]
  | k + 1 => exact creationH_add_left f g k (Ψ.1 k)

theorem annihilation_add_left (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    annihilation h (f + g) Ψ = annihilation h f Ψ + annihilation h g Ψ := by
  obtain ⟨N, hN⟩ := hΨ
  rw [annihilation_eq_of_finite h (f + g) N hN,
      annihilation_eq_of_finite h f N hN,
      annihilation_eq_of_finite h g N hN]
  apply Subtype.ext; funext n
  exact annihilationH_add_left f g n (Ψ.1 (n + 1))

theorem creation_smul_of_finite (f : h) (c : ℂ) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    creation h f (c • Ψ) = c • creation h f Ψ :=
  DomainEscaper.creation_smul_of_finite f c Ψ hΨ

theorem annihilation_smul_of_finite (f : h) (c : ℂ) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    annihilation h f (c • Ψ) = c • annihilation h f Ψ := by
  obtain ⟨N, hN⟩ := hΨ
  obtain ⟨Nc, hNc⟩ := hasFiniteParticles_smul c ⟨N, hN⟩
  rw [annihilation_eq_of_finite h f Nc hNc, annihilation_eq_of_finite h f N hN]
  apply Subtype.ext; funext n
  change annihilationH h f n (c • Ψ.1 (n + 1)) = c • annihilationH h f n (Ψ.1 (n + 1))
  exact map_smul _ c _

theorem creation_neg_of_finite (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    creation h f (-Ψ) = - creation h f Ψ := by
  rw [← neg_one_smul ℂ Ψ, creation_smul_of_finite f (-1) hΨ, neg_one_smul]

theorem annihilation_neg_of_finite (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    annihilation h f (-Ψ) = - annihilation h f Ψ := by
  rw [← neg_one_smul ℂ Ψ, annihilation_smul_of_finite f (-1) hΨ, neg_one_smul]

theorem creation_sub_of_finite (f : h) {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    creation h f (Ψ₁ - Ψ₂) = creation h f Ψ₁ - creation h f Ψ₂ := by
  rw [sub_eq_add_neg, creation_add_of_finite h f h₁ (hasFiniteParticles_neg h₂),
      creation_neg_of_finite f h₂, ← sub_eq_add_neg]

theorem annihilation_sub_of_finite (f : h) {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    annihilation h f (Ψ₁ - Ψ₂) = annihilation h f Ψ₁ - annihilation h f Ψ₂ := by
  rw [sub_eq_add_neg, annihilation_add_of_finite h f h₁ (hasFiniteParticles_neg h₂),
      annihilation_neg_of_finite f h₂, ← sub_eq_add_neg]

/-- Formal adjointness `⟨a†(f)Φ, Ψ⟩ = ⟨Φ, a(f)Ψ⟩` specialized to the finite-particle domain. -/
theorem creation_adjoint_of_finite (f : h) {Φ Ψ : BoseFockSpace h}
    (hΦ : hasFiniteParticles Φ) (hΨ : hasFiniteParticles Ψ) :
    @inner ℂ (BoseFockSpace h) _ (creation h f Φ) Ψ =
    @inner ℂ (BoseFockSpace h) _ Φ (annihilation h f Ψ) := by
  obtain ⟨NΦ, hNΦ⟩ := hΦ
  obtain ⟨NΨ, hNΨ⟩ := hΨ
  exact creation_adjoint h f Φ Ψ
    (creation_memℓp_of_finite h f Φ NΦ hNΦ)
    (annihilation_memℓp_of_finite h f Ψ NΨ hNΨ)

set_option backward.isDefEq.respectTransparency false in
/-- Conjugate formal adjointness `⟨a(f)Φ, Ψ⟩ = ⟨Φ, a†(f)Ψ⟩` on the finite-particle domain. -/
theorem annihilation_adjoint_of_finite (f : h) {Φ Ψ : BoseFockSpace h}
    (hΦ : hasFiniteParticles Φ) (hΨ : hasFiniteParticles Ψ) :
    @inner ℂ (BoseFockSpace h) _ (annihilation h f Φ) Ψ =
    @inner ℂ (BoseFockSpace h) _ Φ (creation h f Ψ) := by
  rw [← inner_conj_symm (annihilation h f Φ) Ψ,
      ← creation_adjoint_of_finite f hΨ hΦ,
      inner_conj_symm]

/-- **Creation operators commute on the finite-particle domain:**
    `a†(f) a†(g) Ψ = a†(g) a†(f) Ψ`. -/
theorem creation_comm (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    creation h f (creation h g Ψ) = creation h g (creation h f Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  obtain ⟨Ng, hNg⟩ := creation_preserve_finiteParticles g ⟨N, hN⟩
  obtain ⟨Nf, hNf⟩ := creation_preserve_finiteParticles f ⟨N, hN⟩
  rw [creation_eq_of_finite h f Ng hNg, creation_eq_of_finite h g Nf hNf]
  apply Subtype.ext; funext n
  match n with
  | 0 => rfl
  | 1 =>
    change creationH h f 0 ((creation h g Ψ).1 0) = creationH h g 0 ((creation h f Ψ).1 0)
    rw [creation_sector0, creation_sector0, map_zero, map_zero]
  | k + 2 =>
    change creationH h f (k + 1) ((creation h g Ψ).1 (k + 1)) =
      creationH h g (k + 1) ((creation h f Ψ).1 (k + 1))
    rw [creation_eq_of_finite h g N hN, creation_eq_of_finite h f N hN]
    exact creationH_comm f g k (Ψ.1 k)

/-- **Annihilation operators commute on the finite-particle domain:**
    `a(f) a(g) Ψ = a(g) a(f) Ψ`. -/
theorem annihilation_comm (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    annihilation h f (annihilation h g Ψ) = annihilation h g (annihilation h f Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  obtain ⟨Ng, hNg⟩ := annihilation_preserve_finiteParticles g ⟨N, hN⟩
  obtain ⟨Nf, hNf⟩ := annihilation_preserve_finiteParticles f ⟨N, hN⟩
  rw [annihilation_eq_of_finite h f Ng hNg, annihilation_eq_of_finite h g Nf hNf]
  apply Subtype.ext; funext n
  change annihilationH h f n ((annihilation h g Ψ).1 (n + 1)) =
    annihilationH h g n ((annihilation h f Ψ).1 (n + 1))
  rw [annihilation_eq_of_finite h g N hN, annihilation_eq_of_finite h f N hN]
  exact annihilationH_comm f g n (Ψ.1 (n + 2))

/-! #### Abstract Segal Field Operator `Φ(f) = a(f) + a†(f)` -/

/-- **The abstract Segal field operator** `Φ(f) Ψ = a(f)Ψ + a†(f)Ψ` on `BoseFockSpace h`.
    Reference: Reed & Simon Vol. II, §X.7 (Eq. X.82). -/
noncomputable def segalField (f : h) (Ψ : BoseFockSpace h) : BoseFockSpace h :=
  annihilation h f Ψ + creation h f Ψ

/-- `Φ(f)` preserves the dense finite-particle domain `hasFiniteParticles`. -/
theorem segalField_preserve_finiteParticles (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : hasFiniteParticles (segalField f Ψ) :=
  hasFiniteParticles_add
    (annihilation_preserve_finiteParticles f hΨ)
    (creation_preserve_finiteParticles f hΨ)

/-- `Φ(0) Ψ = 0` on all of `BoseFockSpace h`. -/
theorem segalField_zero (Ψ : BoseFockSpace h) : segalField (0 : h) Ψ = 0 := by
  unfold segalField
  rw [annihilation_zero_left, creation_zero_left, add_zero]

/-- `Φ(-f) Ψ = - Φ(f) Ψ` on the finite-particle domain. -/
theorem segalField_neg (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : segalField (-f) Ψ = - segalField f Ψ := by
  unfold segalField
  rw [annihilation_neg_left f hΨ, creation_neg_left f hΨ, neg_add]

/-- Additivity of the Segal field in the test-function argument on the finite-particle domain:
    `Φ(f + g) Ψ = Φ(f) Ψ + Φ(g) Ψ`. -/
theorem segalField_add_left (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    segalField (f + g) Ψ = segalField f Ψ + segalField g Ψ := by
  unfold segalField
  rw [annihilation_add_left f g hΨ, creation_add_left f g hΨ]
  abel

/-- Real-scalar homogeneity of the Segal field in the test-function argument:
    `Φ(r • f) Ψ = r • Φ(f) Ψ` for `r : ℝ` (since `conj r = r`, matching the
    conjugate-linear `a(f)` and linear `a†(f)`). -/
theorem segalField_smul_real (r : ℝ) (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    segalField ((r : ℂ) • f) Ψ = (r : ℂ) • segalField f Ψ := by
  unfold segalField
  rw [annihilation_smul_left (r : ℂ) f hΨ, creation_smul_left (r : ℂ) f hΨ,
      Complex.conj_ofReal, smul_add]

/-- `Φ(f) 0 = 0`. -/
theorem segalField_map_zero (f : h) : segalField f (0 : BoseFockSpace h) = 0 := by
  unfold segalField
  rw [annihilation_zero, creation_zero, add_zero]

/-- Additivity of `Φ(f)` in the state-vector argument on the finite-particle domain:
    `Φ(f)(Ψ₁ + Ψ₂) = Φ(f)Ψ₁ + Φ(f)Ψ₂`. -/
theorem segalField_map_add (f : h) {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    segalField f (Ψ₁ + Ψ₂) = segalField f Ψ₁ + segalField f Ψ₂ := by
  unfold segalField
  rw [annihilation_add_of_finite h f h₁ h₂, creation_add_of_finite h f h₁ h₂]
  abel

/-- Complex-scalar homogeneity of `Φ(f)` in the state-vector argument on the finite-particle domain:
    `Φ(f)(c • Ψ) = c • Φ(f)Ψ`. -/
theorem segalField_map_smul (f : h) (c : ℂ) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    segalField f (c • Ψ) = c • segalField f Ψ := by
  unfold segalField
  rw [annihilation_smul_of_finite f c hΨ, creation_smul_of_finite f c hΨ, smul_add]

theorem segalField_map_neg (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    segalField f (-Ψ) = - segalField f Ψ := by
  rw [← neg_one_smul ℂ Ψ, segalField_map_smul f (-1) hΨ, neg_one_smul]

theorem segalField_map_sub (f : h) {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    segalField f (Ψ₁ - Ψ₂) = segalField f Ψ₁ - segalField f Ψ₂ := by
  rw [sub_eq_add_neg, segalField_map_add f h₁ (hasFiniteParticles_neg h₂),
      segalField_map_neg f h₂, ← sub_eq_add_neg]

set_option backward.isDefEq.respectTransparency false in
/-- **Symmetry of the Segal field operator on the finite-particle domain:**
    `⟨Φ(f)Ψ₁, Ψ₂⟩ = ⟨Ψ₁, Φ(f)Ψ₂⟩`.
    Follows immediately from `⟨a(f)Ψ₁, Ψ₂⟩ = ⟨Ψ₁, a†(f)Ψ₂⟩` and
    `⟨a†(f)Ψ₁, Ψ₂⟩ = ⟨Ψ₁, a(f)Ψ₂⟩`. -/
theorem segalField_symmetric (f : h) {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    @inner ℂ (BoseFockSpace h) _ (segalField f Ψ₁) Ψ₂ =
    @inner ℂ (BoseFockSpace h) _ Ψ₁ (segalField f Ψ₂) := by
  unfold segalField
  rw [inner_add_left, inner_add_right,
      annihilation_adjoint_of_finite f h₁ h₂,
      creation_adjoint_of_finite f h₁ h₂,
      add_comm]

/-! #### Vacuum expectation values (1-point and 2-point Wightman functions) -/

/-- Action of the Segal field on the vacuum creates a one-particle state:
    `Φ(f)|0⟩ = a†(f)|0⟩`. -/
theorem segalField_vacuum (f : h) :
    segalField f (vacuum h) = creation h f (vacuum h) := by
  unfold segalField
  rw [annihilation_vacuum, zero_add]

set_option backward.isDefEq.respectTransparency false in
/-- The vacuum is normalized to unit inner product with itself: `⟨Ω, Ω⟩ = 1`. -/
theorem vacuum_inner_self :
    @inner ℂ (BoseFockSpace h) _ (vacuum h) (vacuum h) = 1 := by
  rw [inner_self_eq_norm_sq_to_K, vacuum_norm]
  simp

set_option backward.isDefEq.respectTransparency false in
/-- Any creation image of a finite-particle state is orthogonal to the vacuum:
    `⟨Ω, a†(f)Ψ⟩ = ⟨a(f)Ω, Ψ⟩ = 0`. -/
theorem vacuum_inner_creation (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    @inner ℂ (BoseFockSpace h) _ (vacuum h) (creation h f Ψ) = 0 := by
  rw [← annihilation_adjoint_of_finite f vacuum_hasFiniteParticles hΨ,
      annihilation_vacuum, inner_zero_left]

/-- **Vanishing 1-point vacuum expectation value of the Segal field:**
    `⟨Ω, Φ(f)Ω⟩ = 0`. -/
theorem segalField_vacuum_vev_zero (f : h) :
    @inner ℂ (BoseFockSpace h) _ (vacuum h) (segalField f (vacuum h)) = 0 := by
  rw [segalField_vacuum]
  exact vacuum_inner_creation f vacuum_hasFiniteParticles

/-- `a(f) a†(g) |0⟩ = ⟨f, g⟩ • |0⟩`. -/
theorem annihilation_creation_vacuum (f g : h) :
    annihilation h f (creation h g (vacuum h)) =
    (@inner ℂ h _ f g) • (vacuum h) := by
  have hccr := ccr_vacuum h f g
  rw [vacuum_annihilation, creation_zero, sub_zero] at hccr
  exact hccr

set_option backward.isDefEq.respectTransparency false in
/-- **2-point vacuum expectation value of the abstract Segal field:**
    `⟨Ω, Φ(f) Φ(g) Ω⟩ = ⟨f, g⟩_h`.
    The two-point Wightman function of the Segal field on Fock space equals
    the one-particle inner product of the test vectors. -/
theorem segalField_twoPoint_vacuum (f g : h) :
    @inner ℂ (BoseFockSpace h) _ (vacuum h) (segalField f (segalField g (vacuum h))) =
    @inner ℂ h _ f g := by
  rw [segalField_vacuum g]
  unfold segalField
  rw [inner_add_right,
      annihilation_creation_vacuum f g,
      vacuum_inner_creation f (creation_preserve_finiteParticles g vacuum_hasFiniteParticles),
      add_zero, inner_smul_right, vacuum_inner_self, mul_one]

/-- **One-particle isometry of the Segal field on the vacuum:**
    `⟨Φ(f)Ω, Φ(g)Ω⟩ = ⟨f, g⟩_h`. -/
theorem segalField_vacuum_inner_eq (f g : h) :
    @inner ℂ (BoseFockSpace h) _ (segalField f (vacuum h)) (segalField g (vacuum h)) =
    @inner ℂ h _ f g := by
  rw [segalField_symmetric f vacuum_hasFiniteParticles
        (segalField_preserve_finiteParticles g vacuum_hasFiniteParticles)]
  exact segalField_twoPoint_vacuum f g

set_option backward.isDefEq.respectTransparency false in
/-- Squared norm of a one-particle Segal excitation: `‖Φ(f)Ω‖² = ‖f‖²`. -/
theorem segalField_vacuum_norm_sq (f : h) :
    ‖segalField f (vacuum h)‖ ^ 2 = ‖f‖ ^ 2 := by
  rw [← inner_self_eq_norm_sq (𝕜 := ℂ), ← inner_self_eq_norm_sq (𝕜 := ℂ),
      segalField_vacuum_inner_eq f f]

/-- Norm of a one-particle Segal excitation: `‖Φ(f)Ω‖ = ‖f‖`. -/
theorem segalField_vacuum_norm (f : h) :
    ‖segalField f (vacuum h)‖ = ‖f‖ := by
  have hsq := segalField_vacuum_norm_sq f
  nlinarith [norm_nonneg (segalField f (vacuum h)), norm_nonneg f]

/-! #### Segal Field Commutator Identity & Locality / Non-Commutativity Criteria -/

/-- **Segal Field Commutator Identity on the finite-particle domain:**
    `[Φ(f), Φ(g)] Ψ = Φ(f)(Φ(g)Ψ) - Φ(g)(Φ(f)Ψ) = (⟨f, g⟩ - ⟨g, f⟩) • Ψ`.
    This is the pure-kernel operator-algebraic core of bosonic locality:
    since `[a(f), a(g)] = 0` and `[a†(f), a†(g)] = 0` on `finiteParticle h`,
    only the cross terms `[a(f), a†(g)] = ⟨f, g⟩` and `[a†(f), a(g)] = -⟨g, f⟩`
    survive in `[Φ(f), Φ(g)]`. -/
theorem segalField_commutator (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    segalField f (segalField g Ψ) - segalField g (segalField f Ψ) =
    (@inner ℂ h _ f g - @inner ℂ h _ g f) • Ψ := by
  have ha_g := annihilation_preserve_finiteParticles g hΨ
  have hc_g := creation_preserve_finiteParticles g hΨ
  have ha_f := annihilation_preserve_finiteParticles f hΨ
  have hc_f := creation_preserve_finiteParticles f hΨ
  have h1 : segalField f (segalField g Ψ) =
      (annihilation h f (annihilation h g Ψ) + annihilation h f (creation h g Ψ)) +
      (creation h f (annihilation h g Ψ) + creation h f (creation h g Ψ)) := by
    change annihilation h f (annihilation h g Ψ + creation h g Ψ) +
        creation h f (annihilation h g Ψ + creation h g Ψ) = _
    rw [annihilation_add_of_finite h f ha_g hc_g, creation_add_of_finite h f ha_g hc_g]
  have h2 : segalField g (segalField f Ψ) =
      (annihilation h g (annihilation h f Ψ) + annihilation h g (creation h f Ψ)) +
      (creation h g (annihilation h f Ψ) + creation h g (creation h f Ψ)) := by
    change annihilation h g (annihilation h f Ψ + creation h f Ψ) +
        creation h g (annihilation h f Ψ + creation h f Ψ) = _
    rw [annihilation_add_of_finite h g ha_f hc_f, creation_add_of_finite h g ha_f hc_f]
  have hcomm_a := annihilation_comm f g hΨ
  have hcomm_c := creation_comm f g hΨ
  have hccr_fg := ccr h f g Ψ hΨ
  have hccr_gf := ccr h g f Ψ hΨ
  have hrearrange :
      segalField f (segalField g Ψ) - segalField g (segalField f Ψ) =
      (annihilation h f (creation h g Ψ) - creation h g (annihilation h f Ψ)) -
      (annihilation h g (creation h f Ψ) - creation h f (annihilation h g Ψ)) := by
    rw [h1, h2, hcomm_a, hcomm_c]
    abel
  rw [hrearrange, hccr_fg, hccr_gf, ← sub_smul]

/-- **Abelian / Locality Commutation Criterion:**
    Whenever `⟨f, g⟩ = ⟨g, f⟩` (equivalently `Im⟨f, g⟩ = 0`, which holds in
    relativistic free-field theory when `f` and `g` have spacelike-separated supports
    so the Pauli–Jordan commutator distribution vanishes), the Segal field operators
    `Φ(f)` and `Φ(g)` commute on the entire finite-particle domain. -/
theorem segalField_comm_of_inner_eq (f g : h)
    (hfg : @inner ℂ h _ f g = @inner ℂ h _ g f)
    {Ψ : BoseFockSpace h} (hΨ : hasFiniteParticles Ψ) :
    segalField f (segalField g Ψ) = segalField g (segalField f Ψ) := by
  have hcomm := segalField_commutator f g hΨ
  rw [hfg, sub_self, zero_smul] at hcomm
  exact sub_eq_zero.mp hcomm

/-- **Non-commutativity witness on the vacuum:**
    Whenever `⟨f, g⟩ ≠ ⟨g, f⟩` (i.e. `Im⟨f, g⟩ ≠ 0`), `Φ(f)` and `Φ(g)` do NOT
    commute on the Fock vacuum `Ω`. -/
theorem segalField_noncomm_of_inner_ne (f g : h)
    (hfg : @inner ℂ h _ f g ≠ @inner ℂ h _ g f) :
    segalField f (segalField g (vacuum h)) ≠
    segalField g (segalField f (vacuum h)) := by
  intro heq
  have hcomm := segalField_commutator f g vacuum_hasFiniteParticles
  rw [heq, sub_self] at hcomm
  have hvne : vacuum h ≠ 0 := by
    intro hv
    have hn := vacuum_norm h
    rw [hv, norm_zero] at hn
    exact zero_ne_one hn
  exact sub_ne_zero.mpr hfg ((smul_eq_zero.mp hcomm.symm).resolve_right hvne)

/-- **Explicit non-commutativity falsifier (`g = i • f`):**
    For any nonzero `f : h`, `⟨f, i • f⟩ - ⟨i • f, f⟩ = 2 i ‖f‖² ≠ 0`, so
    `Φ(f)` and `Φ(i • f)` fail to commute on the Fock vacuum. -/
theorem segalField_noncomm_I_smul (f : h) (hf : f ≠ 0) :
    segalField f (segalField (Complex.I • f) (vacuum h)) ≠
    segalField (Complex.I • f) (segalField f (vacuum h)) := by
  apply segalField_noncomm_of_inner_ne f (Complex.I • f)
  rw [inner_smul_right, inner_smul_left, Complex.conj_I]
  intro heq
  have h2 : (2 * Complex.I) * @inner ℂ h _ f f = 0 := by
    linear_combination heq
  have h2I : (2 * Complex.I : ℂ) ≠ 0 := mul_ne_zero two_ne_zero Complex.I_ne_zero
  have hff : @inner ℂ h _ f f ≠ 0 := inner_self_ne_zero.mpr hf
  exact mul_ne_zero h2I hff h2

/-! #### Conjugate Momentum Operator `Π(f) = -i(a(f) - a†(f))` and Equal-Time CCR -/

/-- **The abstract conjugate momentum operator** `Π(f) Ψ = (-i) • (a(f)Ψ - a†(f)Ψ)`
    on `BoseFockSpace h`. Notice that `Π(f) = Φ(i • f)` on the finite-particle domain. -/
noncomputable def conjugateMomentum (f : h) (Ψ : BoseFockSpace h) : BoseFockSpace h :=
  (-Complex.I) • (annihilation h f Ψ - creation h f Ψ)

/-- On the finite-particle domain, `Π(f) Ψ = Φ(i • f) Ψ`. -/
theorem conjugateMomentum_eq_segalField_I_smul (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    conjugateMomentum f Ψ = segalField (Complex.I • f) Ψ := by
  unfold conjugateMomentum segalField
  rw [annihilation_smul_left Complex.I f hΨ, creation_smul_left Complex.I f hΨ,
      Complex.conj_I, smul_sub, neg_smul, neg_smul, sub_eq_add_neg, neg_neg]

/-- `Π(f)` preserves the finite-particle domain `hasFiniteParticles`. -/
theorem conjugateMomentum_preserve_finiteParticles (f : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) : hasFiniteParticles (conjugateMomentum f Ψ) :=
  hasFiniteParticles_smul (-Complex.I)
    (hasFiniteParticles_sub
      (annihilation_preserve_finiteParticles f hΨ)
      (creation_preserve_finiteParticles f hΨ))

/-- **Symmetry of the conjugate momentum operator on the finite-particle domain:**
    `⟨Π(f)Ψ₁, Ψ₂⟩ = ⟨Ψ₁, Π(f)Ψ₂⟩`. -/
theorem conjugateMomentum_symmetric (f : h) {Ψ₁ Ψ₂ : BoseFockSpace h}
    (h₁ : hasFiniteParticles Ψ₁) (h₂ : hasFiniteParticles Ψ₂) :
    @inner ℂ (BoseFockSpace h) _ (conjugateMomentum f Ψ₁) Ψ₂ =
    @inner ℂ (BoseFockSpace h) _ Ψ₁ (conjugateMomentum f Ψ₂) := by
  rw [conjugateMomentum_eq_segalField_I_smul f h₁,
      conjugateMomentum_eq_segalField_I_smul f h₂]
  exact segalField_symmetric (Complex.I • f) h₁ h₂

/-- **Canonical Equal-Time Field–Momentum Commutator on the finite-particle domain:**
    `[Φ(f), Π(g)] Ψ = (i * (⟨f, g⟩ + ⟨g, f⟩)) • Ψ`.
    For `f = g`, this yields `[Φ(f), Π(f)] Ψ = (2 i ‖f‖²) • Ψ`. -/
theorem segalField_conjugateMomentum_commutator (f g : h) {Ψ : BoseFockSpace h}
    (hΨ : hasFiniteParticles Ψ) :
    segalField f (conjugateMomentum g Ψ) - conjugateMomentum g (segalField f Ψ) =
    (Complex.I * (@inner ℂ h _ f g + @inner ℂ h _ g f)) • Ψ := by
  rw [conjugateMomentum_eq_segalField_I_smul g hΨ,
      conjugateMomentum_eq_segalField_I_smul g (segalField_preserve_finiteParticles f hΨ),
      segalField_commutator f (Complex.I • g) hΨ,
      inner_smul_right, inner_smul_left, Complex.conj_I]
  congr 1
  ring

/-! #### Inline Typecheck & Concrete `h = ℂ` Verification Pins -/

#check @segalField
#check @segalField_preserve_finiteParticles
#check @segalField_zero
#check @segalField_neg
#check @segalField_add_left
#check @segalField_smul_real
#check @segalField_map_zero
#check @segalField_map_add
#check @segalField_map_smul
#check @segalField_map_neg
#check @segalField_map_sub
#check @segalField_symmetric
#check @annihilation_vacuum
#check @segalField_vacuum_vev_zero
#check @segalField_twoPoint_vacuum
#check @segalField_vacuum_inner_eq
#check @segalField_vacuum_norm_sq
#check @segalField_vacuum_norm
#check @creation_comm
#check @annihilation_comm
#check @segalField_commutator
#check @segalField_comm_of_inner_eq
#check @segalField_noncomm_of_inner_ne
#check @segalField_noncomm_I_smul
#check @conjugateMomentum
#check @conjugateMomentum_eq_segalField_I_smul
#check @conjugateMomentum_preserve_finiteParticles
#check @conjugateMomentum_symmetric
#check @segalField_conjugateMomentum_commutator

-- Concrete instantiation on the 1-mode Fock space `BoseFockSpace ℂ`:
example : @inner ℂ (BoseFockSpace ℂ) _ (vacuum ℂ) (segalField (1 : ℂ) (vacuum ℂ)) = 0 :=
  segalField_vacuum_vev_zero (1 : ℂ)

example : ‖segalField (1 : ℂ) (vacuum ℂ)‖ = 1 := by
  rw [segalField_vacuum_norm (1 : ℂ), norm_one]

example : segalField (1 : ℂ) (segalField (Complex.I • (1 : ℂ)) (vacuum ℂ)) ≠
    segalField (Complex.I • (1 : ℂ)) (segalField (1 : ℂ) (vacuum ℂ)) :=
  segalField_noncomm_I_smul (1 : ℂ) one_ne_zero

end SegalFieldAlgebra

/-! ### Public completed pure-tensor interface

These maps expose the existing algebraic tensor formulas after the genuine
Hilbert completion. They support cyclicity arguments without replacing a
completed sector by its dense algebraic subspace.
-/

/-- The symmetric pure tensor, continuously multilinear in its one-particle
    entries, valued in the completed bosonic sector. -/
noncomputable def pureTensor (n : ℕ) :
    ContinuousMultilinearMap ℂ (fun _ : Fin n => h) (BosonNParticleSpace h n) :=
  (UniformSpace.Completion.toComplL :
      BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n).compContinuousMultilinearMap
    { toMultilinearMap := tprodAlg h n, cont := continuous_tprodAlg h n }

@[simp] theorem pureTensor_apply (n : ℕ) (v : Fin n → h) :
    pureTensor h n v = (UniformSpace.Completion.toComplL :
      BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n)
        (SymmetricPower.tprod ℂ v) := rfl

/-- Creation prepends a one-particle vector to a completed pure tensor. -/
theorem creationH_pureTensor (f : h) (n : ℕ) (v : Fin n → h) :
    creationH h f n (pureTensor h n v) = pureTensor h (n + 1) (Fin.cons f v) := by
  have hc := (creationComponentL h f n).completion_apply_coe
    (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h n)
  change creationH h f n (pureTensor h n v) =
    (UniformSpace.Completion.toComplL : BosonNParticleSpaceAlg h (n + 1) →L[ℂ]
      BosonNParticleSpace h (n + 1))
        (creationFun h f n (SymmetricPower.tprod ℂ v)) at hc
  rw [creationFun_tprod] at hc
  exact hc

/-- Annihilation contracts each tensor entry, including the correct complex
    inner-product coefficient, in the completed sector. -/
theorem annihilationH_pureTensor (f : h) (n : ℕ) (v : Fin (n + 1) → h) :
    annihilationH h f n (pureTensor h (n + 1) v) =
      ∑ j : Fin (n + 1), inner ℂ f (v j) •
        pureTensor h n (fun i => v (j.succAbove i)) := by
  have hc := (annihilationComponentL h f n).completion_apply_coe
    (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h (n + 1))
  change annihilationH h f n (pureTensor h (n + 1) v) =
    (UniformSpace.Completion.toComplL : BosonNParticleSpaceAlg h n →L[ℂ]
      BosonNParticleSpace h n)
        (annihilationFun h f n (SymmetricPower.tprod ℂ v)) at hc
  rw [annihilationFun_tprod] at hc
  refine hc.trans ?_
  let L : BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n :=
    UniformSpace.Completion.toComplL
  change L (∑ j : Fin (n + 1), inner ℂ f (v j) •
    (SymmetricPower.tprod ℂ (fun i => v (j.succAbove i)) : BosonNParticleSpaceAlg h n)) = _
  exact (map_sum L _ _).trans (Finset.sum_congr rfl (fun j _ => L.map_smul _ _))

#check @pureTensor
#check @creationH_pureTensor
#check @annihilationH_pureTensor
assert_pure_kernel pureTensor
assert_pure_kernel creationH_pureTensor
assert_pure_kernel annihilationH_pureTensor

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

    The n-particle sector analytic instances (norm, inner product, completeness)
    are PROVED for the public completion type `FermionNParticleSpace` (genuine
    via `inferInstance` over `UniformSpace.Completion`, session 328).
    The Fock space instances follow from `lp`'s instances on this Hilbert-completion
    sequence.

    **Session 329 (Commit 3 of prop-2026-04-25-003).** `FermiFockSpace` now wraps
    `lp` over the **completion** type `FermionNParticleSpace h n` rather than the
    algebraic `FermionNParticleSpaceAlg h n`. Per `docs/FOCKSPACE-BLUEPRINT.md`
    this is the Reed-Simon Vol. II Ch. X.7 Hilbert direct sum.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def FermiFockSpace (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] : Type u :=
  ↥(lp (fun n : ℕ => FermionNParticleSpace h n) 2)

namespace FermiFockSpace

-- Classical decidability is needed only for `creation` and `annihilation` below
-- (they use `dite` on `Memℓp component 2`, which is not decidable constructively).
-- All other definitions in this namespace are constructive.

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

/-! ### Sector maps for fermionic creation

The fermionic creation component uses the exterior algebra's multiplicative structure:
left multiplication by `ExteriorAlgebra.ι ℂ f` maps degree n to degree n+1, which
corresponds to wedging with f. This is the mathematical content of c†(f): it adds
a particle with wavefunction f to the antisymmetric n-particle state. -/

/-- Left multiplication by ι f maps the degree-n component to the degree-(n+1) component.
This is the key ingredient for the fermionic creation operator: wedging with f
preserves the grading of the exterior algebra. -/
private lemma ι_mul_mem_exteriorPower (f : h) (n : ℕ) (x : ⋀[ℂ]^n h) :
    (ExteriorAlgebra.ι ℂ (M := h)) f * (x : ExteriorAlgebra ℂ h) ∈
    (⋀[ℂ]^(n + 1) h : Submodule ℂ (ExteriorAlgebra ℂ h)) := by
  -- ι f ∈ ⋀^1 h and x ∈ ⋀^n h, so ι f * x ∈ ⋀^(1+n) h = ⋀^(n+1) h
  -- by the GradedMonoid structure on the exterior algebra grading.
  have hι : (ExteriorAlgebra.ι ℂ (M := h)) f ∈
      (⋀[ℂ]^1 h : Submodule ℂ (ExteriorAlgebra ℂ h)) :=
    (set_option backward.isDefEq.respectTransparency false in
      by simpa only [pow_one] using LinearMap.mem_range_self (ExteriorAlgebra.ι ℂ (M := h)) f)
  have hmul := SetLike.GradedMul.mul_mem (A := fun i : ℕ => ⋀[ℂ]^i h) (i := 1) (j := n) hι x.prop
  rwa [show 1 + n = n + 1 from by omega] at hmul

/-- The fermionic creation component map on sector n: given f ∈ h and ψ ∈ Λ^n(h),
    produces f ∧ ψ ∈ Λ^(n+1)(h) via left multiplication by ι f in the exterior algebra.

    The `map_add'` and `map_smul'` proofs work because the NormedAddCommGroup and
    InnerProductSpace instances on `FermionNParticleSpaceAlg` are built via
    `InnerProductSpace.Core.toNormedAddCommGroup`, which preserves the concrete
    `Submodule.add` and `Submodule.smul` operations. This makes `mul_add` and
    `Algebra.mul_smul_comm` from `ExteriorAlgebra` applicable.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def fermionicCreationComponent (f : h) (n : ℕ) :
    FermionNParticleSpaceAlg h n →ₗ[ℂ] FermionNParticleSpaceAlg h (n + 1) where
  toFun x :=
    let x' : ↥(⋀[ℂ]^n h) := x
    ⟨(ExteriorAlgebra.ι ℂ (M := h)) f * (x'.val : ExteriorAlgebra ℂ h),
     ι_mul_mem_exteriorPower h f n x'⟩
  map_add' x y := by
    -- The + on FermionNParticleSpaceAlg is from Core.toNormedAddCommGroup which uses
    -- the concrete Submodule addition (definitionally equal). So mul_add applies.
    refine Subtype.ext ?_
    exact mul_add ((ExteriorAlgebra.ι ℂ (M := h)) f) x.val y.val
  map_smul' r x := by
    -- The smul on FermionNParticleSpaceAlg is from InnerProductSpace which uses
    -- the concrete Submodule scalar multiplication. So Algebra.mul_smul_comm applies.
    refine Subtype.ext ?_
    simp only [RingHom.id_apply]
    exact Algebra.mul_smul_comm r ((ExteriorAlgebra.ι ℂ (M := h)) f) x.val

set_option backward.isDefEq.respectTransparency false in
/-- Left contraction (interior product) with a dual vector d maps the degree-(n+1)
    component of the exterior algebra to the degree-n component. This is proved by
    induction on the exterior algebra using `contractLeft_ι_mul`.

    In physics: this is the fermionic annihilation acting on a single sector. -/
private lemma contractLeft_mem_exteriorPower (d : Module.Dual ℂ h) (n : ℕ)
    (x : FermionNParticleSpaceAlg h (n + 1)) :
    CliffordAlgebra.contractLeft d ((x : ↥(⋀[ℂ]^(n + 1) h)).val : ExteriorAlgebra ℂ h) ∈
    (⋀[ℂ]^n h : Submodule ℂ (ExteriorAlgebra ℂ h)) := by
  -- Prove: ∀ k, y ∈ ⋀^(k+1) → d⌋y ∈ ⋀^k, by induction on k.
  -- Key tool: contractLeft_ι_mul + Submodule.mul_induction_on.
  -- Note: ⋀[ℂ]^k h is notation for ExteriorAlgebra.exteriorPower ℂ k h,
  -- which is an abbrev for (ι ℂ).range ^ k. The notation handles variable k
  -- even though raw Submodule ^ k fails typeclass synthesis.
  set ιR := LinearMap.range (ExteriorAlgebra.ι ℂ : h →ₗ[ℂ] ExteriorAlgebra ℂ h)
  suffices aux : ∀ (k : ℕ) (y : ExteriorAlgebra ℂ h),
      y ∈ (⋀[ℂ]^(k + 1) h : Submodule ℂ (ExteriorAlgebra ℂ h)) →
      CliffordAlgebra.contractLeft d y ∈
        (⋀[ℂ]^k h : Submodule ℂ (ExteriorAlgebra ℂ h)) by
    exact aux n x.val x.prop
  intro k
  induction k with
  | zero =>
    -- y ∈ ⋀^1 = ιR. So y = ι c for some c.
    intro y hy
    -- ⋀^(0+1) = ⋀^1 = ιR
    have : (⋀[ℂ]^(0 + 1) h : Submodule ℂ _) = ιR := by
      show ιR ^ (0 + 1) = ιR; simp [pow_one]
    rw [this] at hy
    obtain ⟨c, rfl⟩ := LinearMap.mem_range.mp hy
    rw [show (ExteriorAlgebra.ι ℂ) c = (ExteriorAlgebra.ι ℂ) c * 1 from (mul_one _).symm]
    rw [CliffordAlgebra.contractLeft_ι_mul, CliffordAlgebra.contractLeft_one, mul_zero, sub_zero]
    -- d(c) • 1 ∈ ⋀^0 = ⊤ (ιR^0 = 1 = ⊤ for submodule algebra)
    show d c • (1 : ExteriorAlgebra ℂ h) ∈ (ιR ^ 0 : Submodule ℂ _)
    rw [pow_zero, Submodule.one_eq_span]
    exact Submodule.smul_mem _ _ (Submodule.mem_span_singleton_self _)
  | succ k ih =>
    -- y ∈ ⋀^(k+2) = ιR * ⋀^(k+1)
    intro y hy
    have hpow : (⋀[ℂ]^(k + 1 + 1) h : Submodule ℂ _) =
        ιR * (⋀[ℂ]^(k + 1) h : Submodule ℂ _) := by
      show ιR ^ (k + 2) = ιR * ιR ^ (k + 1); rw [pow_succ']
    rw [hpow] at hy
    refine Submodule.mul_induction_on hy ?_ ?_
    · -- Generator: y = (ι c) * b with b ∈ ⋀^(k+1)
      intro a ha b hb
      obtain ⟨c, rfl⟩ := LinearMap.mem_range.mp ha
      rw [CliffordAlgebra.contractLeft_ι_mul]
      -- Goal: d(c) • b - (ι c) * (d⌋b) ∈ ⋀^(k+1) = ιR * ⋀^k
      have hgoal : (⋀[ℂ]^(k + 1) h : Submodule ℂ _) =
          ιR * (⋀[ℂ]^k h : Submodule ℂ _) := by
        show ιR ^ (k + 1) = ιR * ιR ^ k; rw [pow_succ']
      rw [hgoal]
      apply sub_mem
      · -- d(c) • b ∈ ιR * ⋀^k: b ∈ ⋀^(k+1) = ιR * ⋀^k
        rw [← hgoal]
        exact Submodule.smul_mem _ _ hb
      · -- ι c * (d⌋b) ∈ ιR * ⋀^k
        exact Submodule.mul_mem_mul (LinearMap.mem_range.mpr ⟨c, rfl⟩) (ih b hb)
    · intro x₁ x₂ h₁ h₂
      rw [map_add]
      exact add_mem h₁ h₂

/-- The fermionic annihilation component map on sector n+1: given f ∈ h and ψ ∈ Λ^(n+1)(h),
    produces the contraction of ψ with f, landing in Λ^n(h).

    This uses `CliffordAlgebra.contractLeft` from Mathlib, which implements the interior
    product (left contraction) on the Clifford algebra. Since `ExteriorAlgebra ℂ h` is
    `CliffordAlgebra (0 : QuadraticForm ℂ h)`, this specializes to the exterior algebra.
    The dual vector used is `⟨f, •⟩_h` (the inner product with f, linear in the second
    argument via Lean/Mathlib convention).

    On generators: fermionicAnnihilationComponent f n (ι a₀ ∧ ... ∧ ι aₙ) =
      ∑_{j=0}^{n} (-1)^j ⟨f, aⱼ⟩ · (ι a₀ ∧ ... â̂ⱼ ... ∧ ι aₙ)

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def fermionicAnnihilationComponent (f : h) (n : ℕ) :
    FermionNParticleSpaceAlg h (n + 1) →ₗ[ℂ] FermionNParticleSpaceAlg h n where
  toFun x :=
    let x' : ↥(⋀[ℂ]^(n + 1) h) := x
    ⟨CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap) (x'.val : ExteriorAlgebra ℂ h),
     contractLeft_mem_exteriorPower h ((innerSL ℂ f).toLinearMap) n x⟩
  map_add' x y := by
    apply Subtype.ext
    exact map_add _ _ _
  map_smul' r x := by
    apply Subtype.ext
    show CliffordAlgebra.contractLeft _ (r • (x : ↥(⋀[ℂ]^(n + 1) h)).val) =
         r • CliffordAlgebra.contractLeft _ (x : ↥(⋀[ℂ]^(n + 1) h)).val
    exact map_smul _ _ _

/-! ### Fermion continuity harness (session 329 Commit 3)

Fermionic analogue of the Boson `creationComponent_bounded` /
`annihilationComponent_bounded` in `FockSpaceContinuityHarness.lean`.
The Fermion side historically tracked its non-trivial structural
content via the Mathlib-debt axiom `car_axiom` (in FermiFockSpace below) —
which was SOUND, and was **DISCHARGED to a genuine theorem in session 654**
(`car`; see its docstring). The Boson side lost two such axioms in sessions
650-651: `creation_adjoint_axiom` (s650) and `ccr_axiom` (s651) were both
found FALSE — they asserted universal identities over the extension-by-zero
of the *unbounded* bosonic operators, refutable by a domain-escaping state.
`creation_adjoint` was replaced by a proved, domain-restricted theorem; `ccr`
by a genuine finite-particle-domain theorem (s653). The fermionic CAR did NOT
fall to the same probe: fermionic creation/annihilation are bounded by `‖f‖`
uniformly (Pauli exclusion), so their `dite` bad branch is unreachable — which
is exactly why `car` holds on ALL of `lp²`, no domain restriction.
Boundedness of the fermionic component maps follows the same pattern:
the result is well-known (Reed-Simon Vol. II Ch. X.7, "fermionic
creation and annihilation are bounded operators with norm ‖f‖") but
its formal proof requires inner-product / norm infrastructure on
`ExteriorAlgebra` that is not yet in Mathlib at v4.30.0-rc1.

These axioms enable the `ContinuousLinearMap.completion`-lift of the
fermionic component maps, which is what the session-329 Commit 3
migration of `FermiFockSpace` to the Hilbert-completion type
`FermionNParticleSpace = HilbertExteriorPower (FermionNParticleSpaceAlg)`
requires. They mirror the Boson-side `creationComponent_bounded`
(s322, proved via Pattern 5 workaround) — once analogous proof
machinery exists for the exterior power's Gram-determinant norm,
these axioms can be retired identically. -/

/-! #### Rung 2 (session 331): pure-tensor bound on `fermionicCreationComponent`

The **bridge identity** `fermionicCreationComponent f n (ιMulti g) = ιMulti (Fin.cons f g)`
turns the operator action on a generator into a tuple-extension. Combined with
`fermionExteriorInner_ιMulti` (which equates the inner product of two ιMulti
generators to a `fermionGramDet`) and `fermionGramDet_abs_le` (Rung 1), this
gives the squared-norm bound `‖c*(f) ιMulti g‖² ≤ (n+1)! · ‖f‖² · ∏‖g i‖²`. -/

/-- **Bridge identity**: `fermionicCreationComponent f n` on a generator
    `ιMulti g : Λ^n h` equals `ιMulti (Fin.cons f g) : Λ^(n+1) h`.

    Proof: unfolding `fermionicCreationComponent.toFun`, the LHS is the subtype
    `⟨ι f * (ιMulti g).val, _⟩ : ⋀^(n+1) h`. The RHS as a subtype has value
    `(ιMulti (Fin.cons f g)).val = ExteriorAlgebra.ιMulti (n+1) (Fin.cons f g)`,
    which by `ExteriorAlgebra.ιMulti_succ_apply` equals
    `ι ((Fin.cons f g) 0) * ExteriorAlgebra.ιMulti n (Matrix.vecTail (Fin.cons f g))
       = ι f * ExteriorAlgebra.ιMulti n g`.  Equality follows by `Subtype.ext`. -/
private lemma fermionicCreationComponent_ιMulti
    (f : h) {n : ℕ} (g : Fin n → h) :
    fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n g) =
      exteriorPower.ιMulti ℂ (n + 1) (Fin.cons f g) := by
  refine Subtype.ext ?_
  -- LHS.val = ι f * (exteriorPower.ιMulti ℂ n g).val (definitionally)
  -- RHS.val = ExteriorAlgebra.ιMulti ℂ (n+1) (Fin.cons f g)
  --        = ι ((Fin.cons f g) 0) * ExteriorAlgebra.ιMulti ℂ n (vecTail (Fin.cons f g))
  --        = ι f * ExteriorAlgebra.ιMulti ℂ n g
  show (ExteriorAlgebra.ι ℂ (M := h)) f *
      ((exteriorPower.ιMulti ℂ n g : ↥(⋀[ℂ]^n h)).val : ExteriorAlgebra ℂ h) =
      ((exteriorPower.ιMulti ℂ (n + 1) (Fin.cons f g) : ↥(⋀[ℂ]^(n + 1) h)).val :
        ExteriorAlgebra ℂ h)
  rw [exteriorPower.ιMulti_apply_coe, exteriorPower.ιMulti_apply_coe]
  rw [ExteriorAlgebra.ιMulti_succ_apply]
  -- Goal: ι f * EAιMulti n g = ι (cons f g 0) * EAιMulti n (vecTail (cons f g))
  -- cons f g 0 = f (Fin.cons_zero) and vecTail (cons f g) = g, so this is rfl after simp.
  simp only [Fin.cons_zero, show Matrix.vecTail (Fin.cons f g) = g from by
    funext i; simp [Matrix.vecTail, Fin.cons_succ]]

/-- **Pure-tensor squared-norm bound** on `fermionicCreationComponent`.

    `‖fermionicCreationComponent f n (ιMulti g)‖² ≤ (n+1)! · ‖f‖² · ∏ ‖g i‖²`.

    This is `fermionicCreationComponent_ιMulti` chained with the inner-product
    identity `⟨ιMulti k, ιMulti k⟩ = fermionGramDet h k k` (via
    `fermionExteriorInner_ιMulti` plus the unfolding of the
    `FermionNParticleSpaceAlg.instInnerProductSpace`), then
    `fermionGramDet_abs_le` for the bound, finally `Fin.prod_cons` to split
    the cons product. The constant `(n+1)!` is loose by a factor of `n!`
    versus the optimal Hadamard bound — sufficient for boundedness once
    lifted to general elements via Submodule.span_induction.

    Mirror of the Boson `creationComponent_tprod_norm_sq_le` (session 320). -/
private lemma fermionicCreationComponent_ιMulti_norm_sq_le
    {n : ℕ} (f : h) (g : Fin n → h) :
    ‖fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n g)‖ ^ 2
      ≤ ((n + 1).factorial : ℝ) * ‖f‖ ^ 2 * (∏ i, ‖g i‖ ^ 2) := by
  -- ‖x‖² = re ⟨x, x⟩ for the Λ^(n+1) inner product
  rw [@norm_sq_eq_re_inner ℂ _ _ _
      (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1))
      (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n g))]
  -- Bridge: c*(f) ιMulti g = ιMulti (Fin.cons f g)
  rw [fermionicCreationComponent_ιMulti h f g]
  -- The inner product on FermionNParticleSpaceAlg is built from fermionSectorCore =
  -- fermionExteriorInner. Both are wrapped via ofCore/Core.toNormedAddCommGroup,
  -- so `inner` here is fermionExteriorInner up to definitional equality.
  -- Use fermionExteriorInner_ιMulti to convert to fermionGramDet.
  have hbridge : @inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (exteriorPower.ιMulti ℂ (n + 1) (Fin.cons f g))
        (exteriorPower.ιMulti ℂ (n + 1) (Fin.cons f g))
      = fermionGramDet h (Fin.cons f g) (Fin.cons f g) := by
    -- The inner product instance was built from fermionSectorCore via ofCore;
    -- the inner field is fermionExteriorInner.
    change fermionExteriorInner h _ _ = _
    exact fermionExteriorInner_ιMulti h (Fin.cons f g) (Fin.cons f g)
  rw [hbridge]
  -- re z ≤ |re z| ≤ ‖z‖
  refine le_trans (RCLike.re_le_norm _) ?_
  -- ‖fermionGramDet h (cons f g) (cons f g)‖ ≤ (n+1)! · ∏ ‖cons f g‖ · ∏ ‖cons f g‖
  refine le_trans (fermionGramDet_abs_le h (Fin.cons f g) (Fin.cons f g)) ?_
  -- ∏ ‖cons f g i‖ = ‖f‖ · ∏ ‖g i‖, so product² = ‖f‖² · ∏‖g i‖²
  have hprod : (∏ i, ‖(Fin.cons f g : Fin (n + 1) → h) i‖) = ‖f‖ * ∏ i, ‖g i‖ := by
    rw [show (fun i : Fin (n + 1) => ‖(Fin.cons f g : Fin (n + 1) → h) i‖)
        = Fin.cons (‖f‖) (fun i => ‖g i‖) by
          funext i; refine Fin.cases ?_ ?_ i <;> simp]
    exact Fin.prod_cons ‖f‖ _
  rw [hprod]
  have hsq_g : (∏ i, ‖g i‖) ^ 2 = ∏ i, ‖g i‖ ^ 2 := by
    rw [← Finset.prod_pow]
  -- Goal: ((n+1)! : ℝ) * (‖f‖ * ∏‖g i‖) * (‖f‖ * ∏‖g i‖)
  --       ≤ ((n+1)! : ℝ) * ‖f‖² * ∏ ‖g i‖²
  have heq : ((n + 1).factorial : ℝ) * (‖f‖ * ∏ i, ‖g i‖) * (‖f‖ * ∏ i, ‖g i‖)
      = ((n + 1).factorial : ℝ) * ‖f‖ ^ 2 * ∏ i, ‖g i‖ ^ 2 := by
    rw [← hsq_g]; ring
  exact heq.le

/-- **Sector-0 corollary** (session 331): the `n = 0, g = Fin.elim0`
    specialization of `fermionicCreationComponent_ιMulti_norm_sq_le` gives
    a sharp bound at sector 0 on the canonical generator `ιMulti elim0`:
    `‖c*(f) ιMulti elim0‖² ≤ ‖f‖²`.

    This is a Rung-2 derived fact that anchors any future Rung-3 lift via
    `Submodule.span_induction` (since `Λ^0 h = span {1} = span {ιMulti elim0}`,
    every ψ ∈ Λ^0 is `c · ιMulti elim0` for some `c ∈ ℂ`). -/
private lemma fermionicCreationComponent_ιMulti_elim0_norm_sq_le (f : h) :
    ‖fermionicCreationComponent h f 0 (exteriorPower.ιMulti ℂ 0 (Fin.elim0))‖ ^ 2
      ≤ ‖f‖ ^ 2 := by
  have h_le := fermionicCreationComponent_ιMulti_norm_sq_le h (n := 0) f Fin.elim0
  -- 0+1 = 1, factorial 1 = 1, product over Fin 0 is 1
  simpa using h_le

/-! #### Rung 3 (session 333): Algebra-level Laplace expansion of `contractLeft` on `ιMulti`.

The key identity that bridges the algebra-level `contractLeft d (ιMulti j)`
to the inner-product / Gram-determinant world is the cofactor expansion:

    contractLeft d (ιMulti (n+1) j) = ∑ i : Fin (n+1), (-1)^i • d (j i) • ιMulti n (j ∘ succAbove i)

This is the algebra-level Laplace cofactor expansion of the determinant
along the row corresponding to the "removed" particle, transferred from
linear algebra to the exterior-algebra setting via Mathlib's
`CliffordAlgebra.contractLeft_ι_mul`.

Proof: induction on n. Base (n=0): `ιMulti 1 j = ι (j 0)`, `contractLeft d (ι v) = d v • 1`,
RHS sum has only `i=0` with `(-1)^0 = 1`. Step: `ιMulti (n+2) j = ι (j 0) * ιMulti (n+1) (vecTail j)`,
apply `contractLeft_ι_mul` and the IH on `ιMulti (n+1) (vecTail j)`, regroup.

This is the missing identity for both the bound proof (Stage 4 below) and the
adjoint proof (Stage 2 below). Algebra-level statement → no inner product
machinery needed at this stage. -/

private lemma contractLeft_ιMulti_eq_alt_sum
    (d : Module.Dual ℂ h) :
    ∀ {n : ℕ} (j : Fin (n + 1) → h),
    CliffordAlgebra.contractLeft d (ExteriorAlgebra.ιMulti ℂ (n + 1) j) =
      ∑ i : Fin (n + 1), (-1 : ℂ) ^ (i : ℕ) • d (j i) •
        ExteriorAlgebra.ιMulti ℂ n (j ∘ Fin.succAbove i) := by
  intro n
  induction n with
  | zero =>
    intro j
    -- LHS: contractLeft d (ιMulti 1 j) = contractLeft d (ι (j 0))
    rw [show ExteriorAlgebra.ιMulti ℂ 1 j = ExteriorAlgebra.ι ℂ (j 0) from by
      rw [ExteriorAlgebra.ιMulti_succ_apply]
      simp [ExteriorAlgebra.ιMulti_zero_apply]]
    rw [CliffordAlgebra.contractLeft_ι]
    -- Goal: algebraMap ℂ _ (d (j 0)) = ∑ i : Fin 1, (-1)^(i:ℕ) • d (j i) • ιMulti 0 (j ∘ succAbove i)
    rw [Fin.sum_univ_succ]
    simp only [Fin.val_zero, pow_zero, one_smul, Finset.sum_empty, Finset.univ_eq_empty, add_zero,
               Fin.sum_univ_zero]
    -- Goal: algebraMap ℂ _ (d (j 0)) = d (j 0) • ιMulti 0 (j ∘ succAbove 0)
    rw [ExteriorAlgebra.ιMulti_zero_apply]
    -- Goal: algebraMap ℂ _ (d (j 0)) = d (j 0) • 1
    rw [Algebra.algebraMap_eq_smul_one]
  | succ k ih =>
    intro j
    -- ιMulti (k+2) j = ι (j 0) * ιMulti (k+1) (vecTail j)
    rw [ExteriorAlgebra.ιMulti_succ_apply]
    -- contractLeft d (ι (j 0) * ιMulti (k+1) (vecTail j))
    rw [CliffordAlgebra.contractLeft_ι_mul]
    -- = d(j 0) • ιMulti (k+1) (vecTail j) - ι (j 0) * (contractLeft d (ιMulti (k+1) (vecTail j)))
    rw [ih (Matrix.vecTail j)]
    -- = d(j 0) • ιMulti (k+1) (vecTail j) - ι (j 0) * ∑ i, (-1)^i • d(vecTail j i) • ιMulti k ((vecTail j) ∘ succAbove i)
    -- RHS: ∑ i : Fin (k+2), (-1)^i • d (j i) • ιMulti (k+1) (j ∘ succAbove i)
    -- Use a key fact first: j ∘ succAbove 0 = vecTail j
    have hsuccAbove0 : (j : Fin (k + 2) → h) ∘ (Fin.succAbove (0 : Fin (k + 2)))
        = Matrix.vecTail j := by
      funext i
      simp [Matrix.vecTail, Fin.succAbove_zero]
    -- Split RHS via Fin.sum_univ_succ: i=0 + ∑ over Fin.succ.
    -- IMPORTANT: scope to RHS via conv_rhs since IH already produced ∑ on the LHS.
    conv_rhs => rw [Fin.sum_univ_succ]
    -- Simplify i=0 term: (-1)^0 • d (j 0) • ιMulti (k+1) (j ∘ succAbove 0)
    --                    = d (j 0) • ιMulti (k+1) (vecTail j)
    rw [show ((-1 : ℂ) ^ ((0 : Fin (k + 2)) : ℕ)) • (d (j 0)) •
        ExteriorAlgebra.ιMulti ℂ (k + 1) (j ∘ Fin.succAbove (0 : Fin (k + 2))) =
        d (j 0) • ExteriorAlgebra.ιMulti ℂ (k + 1) (Matrix.vecTail j) from by
      rw [hsuccAbove0]; simp]
    -- Goal LHS: d(j 0) • ιMulti (k+1) (vecTail j) - ι (j 0) * ∑ i, (-1)^i • d(vecTail j i) • ιMulti k ((vecTail j) ∘ succAbove i)
    -- Goal RHS: d (j 0) • ιMulti (k+1) (vecTail j) + ∑ i : Fin (k+1), (-1)^(i.succ : ℕ) • d (j (succ i)) • ιMulti (k+1) (j ∘ succAbove (succ i))
    -- After Fin.sum_univ_succ on RHS: the i=0 term is the matched first term, sum is over i.succ.
    -- Subtract: residual identity
    --   - ι (j 0) * ∑ i, (-1)^i • d (vecTail j i) • ιMulti k (vecTail j ∘ succAbove i)
    --   = ∑ i, (-1)^(succ i : ℕ) • d (j (succ i)) • ιMulti (k+1) (j ∘ succAbove (succ i))
    -- Cancel matching first terms first via add_right_inj.
    -- Goal LHS: A - B; Goal RHS: A + C where A = d(j 0) • ιMulti (vecTail j).
    -- Rewrite LHS as A + (-B) then cancel.
    rw [sub_eq_add_neg]
    rw [add_right_inj]
    -- Now: - (ι (j 0) * ∑ i, ...) = ∑ i : Fin (k+1), ...
    rw [Finset.mul_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl (fun i _ => ?_)
    -- - ι (j 0) * ((-1)^i • d (vecTail j i) • ιMulti k (vecTail j ∘ succAbove i))
    --   = (-1)^(succ i : ℕ) • d (j (succ i)) • ιMulti (k+1) (j ∘ succAbove (succ i))
    -- Step 1: vecTail j i = j (succ i)
    have hvt : (Matrix.vecTail j) i = j (Fin.succ i) := by simp [Matrix.vecTail]
    rw [hvt]
    -- Step 2: ι (j 0) * ιMulti k (vecTail j ∘ succAbove i) = ιMulti (k+1) (cons (j 0) (vecTail j ∘ succAbove i))
    have hcons :
        (ExteriorAlgebra.ι ℂ : h →ₗ[ℂ] ExteriorAlgebra ℂ h) (j 0) *
          ExteriorAlgebra.ιMulti ℂ k ((Matrix.vecTail j) ∘ Fin.succAbove i) =
        ExteriorAlgebra.ιMulti ℂ (k + 1)
          (Fin.cons (j 0) ((Matrix.vecTail j) ∘ Fin.succAbove i)) := by
      rw [ExteriorAlgebra.ιMulti_succ_apply]
      have : Matrix.vecTail (Fin.cons (j 0) ((Matrix.vecTail j) ∘ Fin.succAbove i)) =
          (Matrix.vecTail j) ∘ Fin.succAbove i := by
        funext m
        simp [Matrix.vecTail, Fin.cons_succ]
      rw [this, Fin.cons_zero]
    -- Step 3: cons (j 0) (vecTail j ∘ succAbove i) = j ∘ succAbove (succ i)
    have hcomp : Fin.cons (j 0) ((Matrix.vecTail j) ∘ Fin.succAbove i) =
        j ∘ Fin.succAbove (Fin.succ i) := by
      funext m
      refine Fin.cases ?_ ?_ m
      · simp [Fin.cons_zero, Fin.succ_succAbove_zero]
      · intro k0
        simp [Fin.cons_succ, Matrix.vecTail, Fin.succ_succAbove_succ]
    -- Combine via mul_smul_comm to push smul past mul, then apply hcons + hcomp.
    have h_mul_smul : ∀ (a b : ℂ) (x : ExteriorAlgebra ℂ h),
        (ExteriorAlgebra.ι ℂ : h →ₗ[ℂ] ExteriorAlgebra ℂ h) (j 0) * (a • b • x) =
        a • b • ((ExteriorAlgebra.ι ℂ : h →ₗ[ℂ] ExteriorAlgebra ℂ h) (j 0) * x) := by
      intro a b x
      rw [Algebra.mul_smul_comm, Algebra.mul_smul_comm]
    rw [h_mul_smul, hcons, hcomp]
    -- Goal: -((-1)^i • d (j (succ i)) • ιMulti (k+1) (j ∘ succAbove (succ i)))
    --     = (-1)^(succ i : ℕ) • d (j (succ i)) • ιMulti (k+1) (j ∘ succAbove (succ i))
    -- Use Fin.val_succ: (succ i : ℕ) = (i : ℕ) + 1, then pow_succ + neg_smul.
    rw [Fin.val_succ, pow_succ]
    rw [show ((-1 : ℂ) ^ ((i : ℕ)) * (-1)) = - ((-1 : ℂ) ^ (i : ℕ)) from by ring]
    rw [neg_smul]

/-! #### Stage 2 (session 333): subtype-level Laplace expansion of `fermionicAnnihilationComponent` on `ιMulti`.

The subtype-level analogue of Stage 1's `contractLeft_ιMulti_eq_alt_sum`,
expressed in terms of `fermionicAnnihilationComponent` (which equals
`contractLeft (innerSL ℂ f).toLinearMap` on the `.val` projection):

    fermionicAnnihilationComponent f n (ιMulti (n+1) j) = ∑ i, (-1)^i • ⟨f, j i⟩ • ιMulti n (j ∘ Fin.succAbove i)

This is the analogue of the Boson `annihilationFun_tprod` and is the
key step needed for the adjoint identity at ιMulti × ιMulti generators
(Stage 3 below). -/

private lemma fermionicAnnihilationComponent_ιMulti
    (f : h) {n : ℕ} (j : Fin (n + 1) → h) :
    fermionicAnnihilationComponent h f n (exteriorPower.ιMulti ℂ (n + 1) j) =
      ∑ i : Fin (n + 1), (-1 : ℂ) ^ (i : ℕ) • (@inner ℂ h _ f (j i)) •
        exteriorPower.ιMulti ℂ n (j ∘ Fin.succAbove i) := by
  refine Subtype.ext ?_
  -- LHS.val = contractLeft (innerSL ℂ f).toLinearMap (ιMulti).val (definitional)
  show CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
      ((exteriorPower.ιMulti ℂ (n + 1) j : ↥(⋀[ℂ]^(n + 1) h)).val :
        ExteriorAlgebra ℂ h) =
      ((∑ i : Fin (n + 1), (-1 : ℂ) ^ (i : ℕ) • (@inner ℂ h _ f (j i)) •
        exteriorPower.ιMulti ℂ n (j ∘ Fin.succAbove i) :
          ↥(⋀[ℂ]^n h)).val : ExteriorAlgebra ℂ h)
  -- Convert .val of ιMulti to ExteriorAlgebra.ιMulti via ιMulti_apply_coe (rfl)
  rw [exteriorPower.ιMulti_apply_coe]
  -- Apply Stage 1: contractLeft d (ιMulti j) = ∑ ...
  -- Use @ to fix universe and let the implicit n unify.
  rw [@contractLeft_ιMulti_eq_alt_sum h _ _ _ ((innerSL ℂ f).toLinearMap) n j]
  -- Both sides should now be sums of identical terms (up to .val handling).
  -- d (j i) = (innerSL ℂ f).toLinearMap (j i) = innerSL ℂ f (j i) = ⟨f, j i⟩
  simp only [ContinuousLinearMap.coe_coe, innerSL_apply_apply]
  -- Now LHS: ∑ i, (-1)^i • ⟨f, j i⟩ • ExteriorAlgebra.ιMulti ℂ n (j ∘ succAbove i)
  -- RHS: (∑ i, (-1)^i • ⟨f, j i⟩ • exteriorPower.ιMulti ℂ n (j ∘ succAbove i)).val
  -- Need: .val of subtype-sum = sum of .val of ιMulti's.
  rw [Submodule.coe_sum]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [SetLike.val_smul, SetLike.val_smul]
  rw [exteriorPower.ιMulti_apply_coe]

/-! #### Stage 3 (session 333): Matrix Laplace expansion for `fermionGramDet`.

The matrix-side analogue of Stage 1: `Matrix.det_succ_row_zero` applied to
the Gram matrix of `(Fin.cons g k, j)`:

    fermionGramDet h (Fin.cons g k) j =
      ∑ i : Fin (n+1), (-1)^i • ⟨g, j i⟩ • fermionGramDet h k (j ∘ Fin.succAbove i)

This is the determinant-side identity that, together with Stages 1-2,
will give the adjoint at ιMulti × ιMulti. -/

private lemma fermionGramDet_cons_laplace
    {n : ℕ} (g : h) (k : Fin n → h) (j : Fin (n + 1) → h) :
    fermionGramDet h (Fin.cons g k) j =
      ∑ i : Fin (n + 1), (-1 : ℂ) ^ (i : ℕ) * (@inner ℂ h _ g (j i)) *
        fermionGramDet h k (j ∘ Fin.succAbove i) := by
  -- Unfold both sides as Matrix.det
  simp only [fermionGramDet]
  -- LHS: det (Matrix.of (fun (i : Fin (n+1)) (j' : Fin (n+1)) => ⟨(cons g k) i, j j'⟩))
  -- Apply det_succ_row_zero on row 0:
  rw [Matrix.det_succ_row_zero]
  -- Goal: ∑ j_idx, (-1)^j_idx * A 0 j_idx * det(A.submatrix Fin.succ j_idx.succAbove)
  --      = ∑ i, (-1)^i * ⟨g, j i⟩ * det(Matrix.of (fun (i' j') => ⟨k i', j (succAbove i j')⟩))
  -- Where A 0 j_idx = ⟨(cons g k) 0, j j_idx⟩ = ⟨g, j j_idx⟩
  -- And A.submatrix Fin.succ j_idx.succAbove = (i', j') ↦ ⟨(cons g k) (succ i'), j (succAbove j_idx j')⟩
  --                                          = (i', j') ↦ ⟨k i', j (succAbove j_idx j')⟩  (cons_succ)
  refine Finset.sum_congr rfl (fun i _ => ?_)
  -- Goal: (-1)^i * A 0 i * det(A.submatrix succ i.succAbove)
  --     = (-1)^i * ⟨g, j i⟩ * det(Matrix.of (fun i' j' => ⟨k i', j (succAbove i j')⟩))
  -- The (-1)^i and ⟨g, j i⟩ pieces match definitionally; only the det parts need work.
  -- A.submatrix succ i.succAbove (i', j') = ⟨(cons g k) (succ i'), j (succAbove i j')⟩
  --                                       = ⟨k i', j (succAbove i j')⟩  (cons_succ)
  -- This makes A.submatrix = Matrix.of (fun i' j' => ⟨k i', j (succAbove i j')⟩) definitionally,
  -- so the whole expression is rfl.
  rfl

/-! #### Stage 3 (session 333): Adjoint at ιMulti × ιMulti generators.

The Boson side proved the analogue `annihilationComponent_adjoint` over
multiple sessions (~session 237) via `bosonGramPerm_cons_laplace`. The
Fermion side follows the same template, with the alternating sign
introduced by the determinant (vs. permanent on the Boson side).

The adjoint identity at ιMulti × ιMulti generators:
    ⟨c*(f) ιMulti(k), ιMulti(j)⟩_{n+1} = ⟨ιMulti(k), c(f) ιMulti(j)⟩_n

Both sides reduce via `fermionExteriorInner_ιMulti` to the matrix
identity `fermionGramDet_cons_laplace`. -/

private lemma fermionicCreationComponent_adjoint_ιMulti
    {n : ℕ} (f : h) (k : Fin n → h) (j : Fin (n + 1) → h) :
    @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n k))
      (exteriorPower.ιMulti ℂ (n + 1) j) =
    @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
      (exteriorPower.ιMulti ℂ n k)
      (fermionicAnnihilationComponent h f n (exteriorPower.ιMulti ℂ (n + 1) j)) := by
  -- Step 1: Bridge LHS via fermionicCreationComponent_ιMulti.
  rw [fermionicCreationComponent_ιMulti h f k]
  -- LHS: ⟨ιMulti (cons f k), ιMulti j⟩ = fermionExteriorInner (ιMulti (cons f k)) (ιMulti j)
  -- = fermionGramDet h (cons f k) j
  show fermionExteriorInner h (exteriorPower.ιMulti ℂ (n + 1) (Fin.cons f k))
      (exteriorPower.ιMulti ℂ (n + 1) j) = _
  rw [fermionExteriorInner_ιMulti]
  -- LHS: fermionGramDet h (cons f k) j
  -- Step 2: Bridge RHS via fermionicAnnihilationComponent_ιMulti.
  rw [fermionicAnnihilationComponent_ιMulti h f j]
  -- RHS: ⟨ιMulti k, ∑ i, (-1)^i • ⟨f, j i⟩ • ιMulti (j ∘ succAbove i)⟩
  -- Use sesquilinear right-additivity (= linearity in 2nd argument).
  show _ = fermionExteriorInner h (exteriorPower.ιMulti ℂ n k)
      (∑ i : Fin (n + 1), (-1 : ℂ) ^ (i : ℕ) • (@inner ℂ h _ f (j i)) •
        exteriorPower.ιMulti ℂ n (j ∘ Fin.succAbove i))
  -- Push fermionExteriorInner through the sum (right-additivity).
  rw [fermionExteriorInner_sum_right]
  -- ∑ i, ⟨ιMulti k, (-1)^i • ⟨f, j i⟩ • ιMulti (j ∘ succAbove i)⟩
  -- Use right-smul-linearity twice.
  simp_rw [fermionExteriorInner_smul_right]
  simp_rw [fermionExteriorInner_ιMulti]
  -- ∑ i, (-1)^i * (⟨f, j i⟩ * fermionGramDet h k (j ∘ succAbove i))
  -- Apply Stage 3a lemma: fermionGramDet h (cons f k) j = ∑ i, (-1)^i * ⟨f, j i⟩ * fermionGramDet h k (j ∘ succAbove i)
  rw [fermionGramDet_cons_laplace]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  ring

/-! #### Stage 4a (session 333): Extend adjoint to general φ (linear in 2nd argument).

For fixed `ψ = ιMulti k`, both sides of the adjoint are linear in φ:
- LHS: `⟨c*(f) ιMulti(k), φ⟩_{n+1}` — inner is linear on right
- RHS: `⟨ιMulti(k), c(f) φ⟩_n` — c(f) is linear, inner is linear on right

So we can lift via `exteriorPower.linearMap_ext` (universal property of exterior power). -/

private lemma fermionicCreationComponent_adjoint_ιMulti_general_right
    {n : ℕ} (f : h) (k : Fin n → h)
    (φ : FermionNParticleSpaceAlg h (n + 1)) :
    @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n k))
      φ =
    @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
      (exteriorPower.ιMulti ℂ n k)
      (fermionicAnnihilationComponent h f n φ) := by
  -- Strategy: define LHS, RHS as linear maps in φ, show they agree on ιMulti generators (Stage 3),
  -- then linearMap_ext concludes equality on all φ.
  -- Build the linear maps:
  let lhs_map : (⋀[ℂ]^(n + 1) h) →ₗ[ℂ] ℂ := {
    toFun := fun ϕ => @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n k))
      ϕ
    map_add' := by
      intros
      exact @inner_add_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _ _
    map_smul' := by
      intros
      exact @inner_smul_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _ _
  }
  let rhs_map : (⋀[ℂ]^(n + 1) h) →ₗ[ℂ] ℂ := {
    toFun := fun ϕ => @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
      (exteriorPower.ιMulti ℂ n k)
      (fermionicAnnihilationComponent h f n ϕ)
    map_add' := by
      intros x y
      have h1 : fermionicAnnihilationComponent h f n (x + y) =
          fermionicAnnihilationComponent h f n x + fermionicAnnihilationComponent h f n y :=
        map_add (fermionicAnnihilationComponent h f n) x y
      rw [h1]
      exact @inner_add_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _ _ _
    map_smul' := by
      intros c x
      have h1 : fermionicAnnihilationComponent h f n (c • x) =
          c • fermionicAnnihilationComponent h f n x :=
        map_smul (fermionicAnnihilationComponent h f n) c x
      rw [h1]
      exact @inner_smul_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _ _ _
  }
  -- Show lhs_map φ = rhs_map φ via linearMap_ext.
  show lhs_map φ = rhs_map φ
  have h_eq : lhs_map = rhs_map := by
    apply exteriorPower.linearMap_ext
    -- Goal: lhs_map.compAlternatingMap (ιMulti) = rhs_map.compAlternatingMap (ιMulti)
    ext j
    -- Goal: lhs_map (ιMulti j) = rhs_map (ιMulti j) — exactly Stage 3.
    show @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n k))
        (exteriorPower.ιMulti ℂ (n + 1) j) =
      @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (exteriorPower.ιMulti ℂ n k)
        (fermionicAnnihilationComponent h f n (exteriorPower.ιMulti ℂ (n + 1) j))
    exact fermionicCreationComponent_adjoint_ιMulti h f k j
  rw [h_eq]

/-! #### Stage 4b (session 333): Extend adjoint to fully general ψ via conjugated form + linearMap_ext.

The original adjoint `⟨c*(f) ψ, φ⟩ = ⟨ψ, c(f) φ⟩` is conjugate-linear in ψ
(for fixed φ), which Mathlib's `linearMap_ext` cannot handle directly.

Workaround: take the conjugate. The equivalent identity
`⟨φ, c*(f) ψ⟩ = ⟨c(f) φ, ψ⟩` is LINEAR in ψ for fixed φ, and Stage 4a
already gave the version where φ is general. By conjugating Stage 4a:

    ⟨φ, c*(f) ιMulti(k)⟩ = conj⟨c*(f) ιMulti(k), φ⟩ = conj⟨ιMulti(k), c(f) φ⟩ = ⟨c(f) φ, ιMulti(k)⟩

So at ιMulti, the conjugated form holds for all φ. Then lift in ψ via
`linearMap_ext`. Then conjugate back to recover the standard form. -/

set_option backward.isDefEq.respectTransparency false in
private lemma fermionicCreationComponent_adjoint_general
    {n : ℕ} (f : h) (ψ : FermionNParticleSpaceAlg h n) (φ : FermionNParticleSpaceAlg h (n + 1)) :
    @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      (fermionicCreationComponent h f n ψ) φ =
    @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
      ψ (fermionicAnnihilationComponent h f n φ) := by
  -- Strategy: show the conjugated identity ⟨φ, c*(f) ψ⟩ = ⟨c(f) φ, ψ⟩ via linearMap_ext on ψ.
  -- Define maps in ψ:
  let lhs_map_conj : (⋀[ℂ]^n h) →ₗ[ℂ] ℂ := {
    toFun := fun ξ => @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      φ (fermionicCreationComponent h f n ξ)
    map_add' := by
      intros x y
      have h1 : fermionicCreationComponent h f n (x + y) =
          fermionicCreationComponent h f n x + fermionicCreationComponent h f n y :=
        map_add (fermionicCreationComponent h f n) x y
      rw [h1]
      exact @inner_add_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _ _
    map_smul' := by
      intros c x
      have h1 : fermionicCreationComponent h f n (c • x) =
          c • fermionicCreationComponent h f n x :=
        map_smul (fermionicCreationComponent h f n) c x
      rw [h1]
      exact @inner_smul_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _ _
  }
  let rhs_map_conj : (⋀[ℂ]^n h) →ₗ[ℂ] ℂ := {
    toFun := fun ξ => @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
      (fermionicAnnihilationComponent h f n φ) ξ
    map_add' := by
      intros x y
      exact @inner_add_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _ _ _
    map_smul' := by
      intros c x
      exact @inner_smul_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _ _ _
  }
  -- Key step: lhs_map_conj = rhs_map_conj
  have h_eq : lhs_map_conj = rhs_map_conj := by
    apply exteriorPower.linearMap_ext
    ext k
    -- Goal: lhs_map_conj (ιMulti k) = rhs_map_conj (ιMulti k)
    -- LHS: ⟨φ, c*(f) ιMulti(k)⟩
    -- RHS: ⟨c(f) φ, ιMulti(k)⟩
    show @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        φ (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n k)) =
      @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n φ) (exteriorPower.ιMulti ℂ n k)
    -- Apply Stage 4a: ⟨c*(f) ιMulti(k), φ⟩ = ⟨ιMulti(k), c(f) φ⟩
    -- Conjugate both sides:
    -- conj ⟨c*(f) ιMulti(k), φ⟩ = ⟨φ, c*(f) ιMulti(k)⟩
    -- conj ⟨ιMulti(k), c(f) φ⟩ = ⟨c(f) φ, ιMulti(k)⟩
    have h_adj := fermionicCreationComponent_adjoint_ιMulti_general_right h f k φ
    -- Take conj of both sides
    have h_conj : starRingEnd ℂ
        (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
          (fermionicCreationComponent h f n (exteriorPower.ιMulti ℂ n k)) φ) =
      starRingEnd ℂ
        (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
          (exteriorPower.ιMulti ℂ n k) (fermionicAnnihilationComponent h f n φ)) := by
      rw [h_adj]
    rw [@inner_conj_symm ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _,
        @inner_conj_symm ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _ _] at h_conj
    exact h_conj
  -- Now apply at ψ: lhs_map_conj ψ = rhs_map_conj ψ
  -- That gives: ⟨φ, c*(f) ψ⟩ = ⟨c(f) φ, ψ⟩
  -- Conjugate both sides to get the original form: ⟨c*(f) ψ, φ⟩ = ⟨ψ, c(f) φ⟩
  have h_conj_at_ψ : @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        φ (fermionicCreationComponent h f n ψ) =
      @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n φ) ψ := by
    have := DFunLike.congr_fun h_eq ψ
    exact this
  -- Now conjugate to flip:
  have h_orig : starRingEnd ℂ
      (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        φ (fermionicCreationComponent h f n ψ)) =
    starRingEnd ℂ
      (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n φ) ψ) := by
    rw [h_conj_at_ψ]
  rw [@inner_conj_symm ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _,
      @inner_conj_symm ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _ _] at h_orig
  exact h_orig

/-! #### Rung 3a (session 331, partial): structural lemmas for sector-0 lift.

The `Λ^0 h` sector is 1-dimensional, isomorphic to `ℂ` via the algebra
embedding `ℂ → ExteriorAlgebra ℂ h`.  Every element of `Λ^0 h` is a
scalar multiple of the canonical generator `ιMulti elim0`, whose
underlying ExteriorAlgebra element is `1`.

The Boson side has analogous machinery (`sym_zero_pure_form`,
`sym_zero_smul_tprod_norm`) — the Pattern 5 def-unfolding tax that
plagued sessions 320-322 lives at sector 0 (the base case of induction)
because of the special `Sym^0 h ≅ ℂ` (via `bosonZeroInner` /
`symZeroToℂ`).

For fermions, sector 0 is structurally simpler: `⋀^0 h = (ι.range)^0 = 1
= Submodule.span {1}`, no quotient. But the same Pattern-5-style trap
applies because `ψ : FermionNParticleSpaceAlg h 0 = ↥(⋀^0 h)` is a
`Subtype` whose `Norm` instance comes via `InnerProductSpace.Core.toNormedAddCommGroup`
on `fermionSectorCore` — which is *opaque* in terms of how scalar
multiplication interacts with `Subtype.val`. The Boson workaround
(unfolding the inner product to its concrete `bosonZeroInner` form) was
the load-bearing structural insight; the fermion analogue would need
a `fermion_zero_pure_form` + `fermion_zero_smul_ιMulti_elim0_norm`
ladder paralleling the Boson `sym_zero_*` infrastructure.

This represents 1-2 sessions of additional work and is left for a
future session. -/

/-! ### CAR identities (moved earlier, session 333)

These were originally placed after `creation`/`annihilation` definitions
(lines ~5944-5984 historically). Session 333 moves them earlier so that
the bound proofs (Stages 5+ below) can use them, enabling retirement of
`fermionicCreationComponent_bounded_axiom`. -/

omit [CompleteSpace h] in
/-- **Sector-level CAR identity (algebraic core of CAR).**

    For x ∈ Λ^n(h), the anti-commutator of annihilation and creation at the exterior
    algebra level equals the inner product:

      d⌋(ι g · x) + ι g · (d⌋x) = ⟨f, g⟩ · x

    where d = (innerSL ℂ f).toLinearMap is the dual vector associated to f.

    This is the purely algebraic core of the CAR — it holds without any inner product
    on the exterior power. It follows directly from Mathlib's `contractLeft_ι_mul`:
      d⌋(ι a · b) = d(a) · b − ι a · (d⌋b)
    rearranged to d⌋(ι a · b) + ι a · (d⌋b) = d(a) · b.

    The full Fock-space CAR (`car`, proved) lifts this sector-level identity, via
    `car_sector_graded` and the completion-level `car_sectorH_zero`/`car_sectorH_succ`,
    through the `dite (Memℓp ...)` branching. -/
theorem car_sector_level (f g : h) (x : ExteriorAlgebra ℂ h) :
    CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
      ((ExteriorAlgebra.ι ℂ (M := h)) g * x) +
    (ExteriorAlgebra.ι ℂ (M := h)) g *
      (CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap) x) =
    ((inner (𝕜 := ℂ) f g : ℂ) • x : ExteriorAlgebra ℂ h) := by
  -- contractLeft_ι_mul: d⌋(ι a * b) = d(a) • b - ι a * (d⌋b)
  have h1 := CliffordAlgebra.contractLeft_ι_mul ((innerSL ℂ f).toLinearMap) g x
  -- h1 : d⌋(ι g * x) = d(g) • x - ι g * (d⌋x)
  -- Rearrange: d⌋(ι g * x) + ι g * (d⌋x) = d(g) • x
  rw [h1, sub_add_cancel]
  -- d(g) = (innerSL ℂ f).toLinearMap g = innerSL ℂ f g = ⟨f, g⟩
  simp only [ContinuousLinearMap.coe_coe, innerSL_apply_apply]

/-- Specialization of `car_sector_level` to graded components: for x ∈ Λ^n(h),
    the annihilation-creation composition plus creation-annihilation composition
    equals ⟨f, g⟩ • x, stated in terms of the fermionic sector maps.

    This holds at the subtype level (FermionNParticleSpaceAlg), not just at the
    exterior algebra level. The proof coerces to the exterior algebra,
    applies `car_sector_level`, and lifts back. -/
theorem car_sector_graded (f g : h) (n : ℕ) (x : FermionNParticleSpaceAlg h n) :
    (fermionicAnnihilationComponent h f n
      (fermionicCreationComponent h g n x) : ↥(⋀[ℂ]^n h)).val +
    (ExteriorAlgebra.ι ℂ (M := h)) g *
      (CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
        ((x : ↥(⋀[ℂ]^n h)).val : ExteriorAlgebra ℂ h)) =
    (inner (𝕜 := ℂ) f g : ℂ) • ((x : ↥(⋀[ℂ]^n h)).val : ExteriorAlgebra ℂ h) := by
  -- Unfold the sector maps to their exterior algebra definitions
  -- fermionicCreationComponent g n x = ⟨ι g * x.val, _⟩
  -- fermionicAnnihilationComponent f n (ι g * x.val) = ⟨d⌋(ι g * x.val), _⟩
  -- The first term is d⌋(ι g * x.val) as an element of the exterior algebra.
  -- Apply car_sector_level.
  have h_create : (fermionicCreationComponent h g n x : ↥(⋀[ℂ]^(n + 1) h)).val =
      (ExteriorAlgebra.ι ℂ (M := h)) g * (x : ↥(⋀[ℂ]^n h)).val := rfl
  have h_ann : (fermionicAnnihilationComponent h f n
      (fermionicCreationComponent h g n x) : ↥(⋀[ℂ]^n h)).val =
      CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
        ((fermionicCreationComponent h g n x : ↥(⋀[ℂ]^(n + 1) h)).val) := rfl
  rw [h_ann, h_create]
  exact car_sector_level h f g (x : ↥(⋀[ℂ]^n h)).val

/-! ### Subtype-level CAR with f = g (session 333) — needed for bound retirement.

For ψ : FermionNParticleSpaceAlg h n, the CAR identity restricted to f = g:
- `n = 0`: `c(f) (c*(f) ψ) = ‖f‖² • ψ` (second CAR term vanishes)
- `n = k+1`: `c(f) (c*(f) ψ) + c*(f) (c(f) ψ) = ‖f‖² • ψ` -/

private lemma fermion_car_sector_zero (f : h) (ψ : FermionNParticleSpaceAlg h 0) :
    fermionicAnnihilationComponent h f 0 (fermionicCreationComponent h f 0 ψ) =
      (((‖f‖ ^ 2 : ℝ) : ℂ)) • ψ := by
  refine Subtype.ext ?_
  have h_car := car_sector_graded h f f 0 ψ
  have h_zero : CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
      ((ψ : ↥(⋀[ℂ]^0 h)).val : ExteriorAlgebra ℂ h) = 0 := by
    have h_top : (⋀[ℂ]^0 h : Submodule ℂ (ExteriorAlgebra ℂ h)) = 1 := pow_zero _
    have h_mem : ψ.val ∈ (1 : Submodule ℂ (ExteriorAlgebra ℂ h)) := by
      rw [← h_top]; exact ψ.prop
    rw [Submodule.one_eq_span] at h_mem
    obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.mp h_mem
    rw [← hc, LinearMap.map_smul, CliffordAlgebra.contractLeft_one]
    simp
  rw [h_zero, mul_zero, add_zero] at h_car
  rw [h_car]
  congr 1
  rw [@inner_self_eq_norm_sq_to_K ℂ _ _ _ _ f]
  norm_cast

private lemma fermion_car_sector_succ (f : h) (n : ℕ) (ψ : FermionNParticleSpaceAlg h (n + 1)) :
    fermionicAnnihilationComponent h f (n + 1) (fermionicCreationComponent h f (n + 1) ψ) +
    fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ) =
      (((‖f‖ ^ 2 : ℝ) : ℂ)) • ψ := by
  refine Subtype.ext ?_
  have h_car := car_sector_graded h f f (n + 1) ψ
  have h_second : (ExteriorAlgebra.ι ℂ : h →ₗ[ℂ] ExteriorAlgebra ℂ h) f *
        CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
          ((ψ : ↥(⋀[ℂ]^(n + 1) h)).val : ExteriorAlgebra ℂ h) =
      ((fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ) :
        ↥(⋀[ℂ]^(n + 1) h)).val : ExteriorAlgebra ℂ h) := rfl
  rw [h_second] at h_car
  show ((fermionicAnnihilationComponent h f (n + 1)
        (fermionicCreationComponent h f (n + 1) ψ) : ↥(⋀[ℂ]^(n + 1) h)).val :
        ExteriorAlgebra ℂ h) +
      ((fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ) :
        ↥(⋀[ℂ]^(n + 1) h)).val : ExteriorAlgebra ℂ h) = _
  rw [h_car]
  congr 1
  rw [@inner_self_eq_norm_sq_to_K ℂ _ _ _ _ f]
  norm_cast

/-! ### Sharp bounds at sector 0 and n+1 (session 333) — uses CAR + adjoint. -/

private lemma fermionicCreationComponent_bounded_sector_zero_proven (f : h) :
    ∀ ψ : FermionNParticleSpaceAlg h 0,
      ‖fermionicCreationComponent h f 0 ψ‖ ≤ ‖f‖ * ‖ψ‖ := by
  intro ψ
  have h_norm_sq :
      ‖fermionicCreationComponent h f 0 ψ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h 0).toInner
        ψ (fermionicAnnihilationComponent h f 0 (fermionicCreationComponent h f 0 ψ))) := by
    rw [@norm_sq_eq_re_inner ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h 1)
          (fermionicCreationComponent h f 0 ψ)]
    congr 1
    exact fermionicCreationComponent_adjoint_general h f ψ (fermionicCreationComponent h f 0 ψ)
  rw [fermion_car_sector_zero h f ψ] at h_norm_sq
  rw [@inner_smul_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h 0)
        ψ ψ ((‖f‖ ^ 2 : ℝ) : ℂ)] at h_norm_sq
  have h_re_real : RCLike.re ((((‖f‖ ^ 2 : ℝ) : ℂ)) *
        @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h 0).toInner ψ ψ) =
      (‖f‖ ^ 2 : ℝ) * RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h 0).toInner ψ ψ) :=
    RCLike.re_ofReal_mul (K := ℂ) _ _
  rw [h_re_real] at h_norm_sq
  have h_psi_sq : RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h 0).toInner ψ ψ) = ‖ψ‖ ^ 2 := by
    rw [← @norm_sq_eq_re_inner ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h 0) ψ]
  rw [h_psi_sq] at h_norm_sq
  have h_norm_nn : (0 : ℝ) ≤ ‖fermionicCreationComponent h f 0 ψ‖ := norm_nonneg _
  have h_rhs_eq : (‖f‖ ^ 2 : ℝ) * ‖ψ‖ ^ 2 = (‖f‖ * ‖ψ‖) ^ 2 := by ring
  rw [h_rhs_eq] at h_norm_sq
  have h_rhs_nn : (0 : ℝ) ≤ ‖f‖ * ‖ψ‖ := mul_nonneg (norm_nonneg _) (norm_nonneg _)
  have h_sqrt_eq : Real.sqrt (‖fermionicCreationComponent h f 0 ψ‖ ^ 2) = ‖f‖ * ‖ψ‖ := by
    rw [h_norm_sq, Real.sqrt_sq h_rhs_nn]
  rw [Real.sqrt_sq h_norm_nn] at h_sqrt_eq
  linarith

private lemma fermionicCreationComponent_bounded_sector_succ_proven (f : h) (n : ℕ) :
    ∀ ψ : FermionNParticleSpaceAlg h (n + 1),
      ‖fermionicCreationComponent h f (n + 1) ψ‖ ≤ ‖f‖ * ‖ψ‖ := by
  intro ψ
  have h_norm_sq :
      ‖fermionicCreationComponent h f (n + 1) ψ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        ψ (fermionicAnnihilationComponent h f (n + 1)
            (fermionicCreationComponent h f (n + 1) ψ))) := by
    rw [@norm_sq_eq_re_inner ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 2))
          (fermionicCreationComponent h f (n + 1) ψ)]
    congr 1
    exact fermionicCreationComponent_adjoint_general h f ψ
      (fermionicCreationComponent h f (n + 1) ψ)
  have h_car := fermion_car_sector_succ h f n ψ
  have h_split : fermionicAnnihilationComponent h f (n + 1)
      (fermionicCreationComponent h f (n + 1) ψ) =
    (((‖f‖ ^ 2 : ℝ) : ℂ)) • ψ -
      fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ) :=
    eq_sub_of_add_eq h_car
  rw [h_split] at h_norm_sq
  rw [@inner_sub_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1))
        ψ _ _] at h_norm_sq
  rw [@inner_smul_right ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1))
        ψ ψ ((‖f‖ ^ 2 : ℝ) : ℂ)] at h_norm_sq
  have h_4b := fermionicCreationComponent_adjoint_general h f
    (fermionicAnnihilationComponent h f n ψ) ψ
  have h_conj_eq : @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
      ψ (fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ)) =
    starRingEnd ℂ
      (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n ψ) (fermionicAnnihilationComponent h f n ψ)) := by
    rw [← h_4b]
    rw [@inner_conj_symm ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) _ _]
  rw [h_conj_eq] at h_norm_sq
  rw [@inner_self_conj ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n) _]
    at h_norm_sq
  rw [show RCLike.re ((((‖f‖ ^ 2 : ℝ) : ℂ)) *
        @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner ψ ψ -
        @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
          (fermionicAnnihilationComponent h f n ψ) (fermionicAnnihilationComponent h f n ψ)) =
      RCLike.re ((((‖f‖ ^ 2 : ℝ) : ℂ)) *
        @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner ψ ψ) -
      RCLike.re (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n ψ) (fermionicAnnihilationComponent h f n ψ))
      from by rw [map_sub]] at h_norm_sq
  have h_re_real : RCLike.re ((((‖f‖ ^ 2 : ℝ) : ℂ)) *
        @inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner ψ ψ) =
      (‖f‖ ^ 2 : ℝ) * RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner ψ ψ) :=
    RCLike.re_ofReal_mul (K := ℂ) _ _
  rw [h_re_real] at h_norm_sq
  have h_psi_sq : RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner ψ ψ) = ‖ψ‖ ^ 2 := by
    rw [← @norm_sq_eq_re_inner ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)) ψ]
  have h_ann_sq : RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n ψ)
        (fermionicAnnihilationComponent h f n ψ)) =
      ‖fermionicAnnihilationComponent h f n ψ‖ ^ 2 := by
    rw [← @norm_sq_eq_re_inner ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n)
          (fermionicAnnihilationComponent h f n ψ)]
  rw [h_psi_sq, h_ann_sq] at h_norm_sq
  have h_ann_nn : (0 : ℝ) ≤ ‖fermionicAnnihilationComponent h f n ψ‖ ^ 2 := sq_nonneg _
  have h_le_sq : ‖fermionicCreationComponent h f (n + 1) ψ‖ ^ 2 ≤ (‖f‖ ^ 2 : ℝ) * ‖ψ‖ ^ 2 := by
    rw [h_norm_sq]; linarith
  have h_lhs_nn : (0 : ℝ) ≤ ‖fermionicCreationComponent h f (n + 1) ψ‖ := norm_nonneg _
  have h_rhs_eq : (‖f‖ ^ 2 : ℝ) * ‖ψ‖ ^ 2 = (‖f‖ * ‖ψ‖) ^ 2 := by ring
  rw [h_rhs_eq] at h_le_sq
  have h_prod_nn : (0 : ℝ) ≤ ‖f‖ * ‖ψ‖ := mul_nonneg (norm_nonneg _) (norm_nonneg _)
  have h_sqrt :
      Real.sqrt (‖fermionicCreationComponent h f (n + 1) ψ‖ ^ 2) ≤
      Real.sqrt ((‖f‖ * ‖ψ‖) ^ 2) := Real.sqrt_le_sqrt h_le_sq
  rw [Real.sqrt_sq h_lhs_nn, Real.sqrt_sq h_prod_nn] at h_sqrt
  exact h_sqrt

/-- **THEOREM (session 333, retires axiom):** boundedness of fermionic creation
    component map.

    For every `f ∈ h` and `n : ℕ`, the linear map
    `fermionicCreationComponent h f n : Λ^n(h) →ₗ[ℂ] Λ^(n+1)(h)` is bounded:
    there exists a constant `C` such that `‖fermionicCreationComponent h f n ψ‖
    ≤ C · ‖ψ‖` for all `ψ ∈ Λ^n(h)`. The optimal `C` is `‖f‖` (Reed-Simon Vol. II
    X.7 Theorem X.41).

    **Proof strategy** (session 333 Stages 1-6):
    - Stage 1: algebra-level Laplace `contractLeft_ιMulti_eq_alt_sum`
    - Stage 2: subtype-level Laplace `fermionicAnnihilationComponent_ιMulti`
    - Stage 3a: matrix Laplace `fermionGramDet_cons_laplace` (via Mathlib's `det_succ_row_zero`)
    - Stage 3: adjoint at ιMulti × ιMulti via Stages 1-3a
    - Stage 4a: lift adjoint in φ via `linearMap_ext`
    - Stage 4b: lift adjoint in ψ via the conjugate-trick (workaround for missing
      semilinear universal property of exterior power)
    - Stage 5a: subtype-CAR sector 0 via `car_sector_graded` + `contractLeft_one`
    - Stage 5b/6b: sharp bounds via CAR + adjoint two times

    **Sharp bound** ‖f‖ achieved (no factorial loss).

    Replaces the s329 Mathlib-debt axiom `fermionicCreationComponent_bounded_axiom`. -/
theorem fermionicCreationComponent_bounded
    (f : h) (n : ℕ) :
    ∃ C : ℝ, ∀ ψ : FermionNParticleSpaceAlg h n,
      ‖fermionicCreationComponent h f n ψ‖ ≤ C * ‖ψ‖ := by
  refine ⟨‖f‖, ?_⟩
  match n with
  | 0 => exact fermionicCreationComponent_bounded_sector_zero_proven h f
  | n + 1 => exact fermionicCreationComponent_bounded_sector_succ_proven h f n

/-- **Pointwise sharp bound** `‖c†(f) ψ‖ ≤ ‖f‖ · ‖ψ‖` for fermionic creation, with
    the uniform-in-`n` constant `‖f‖` (Reed-Simon Vol. II X.7 Thm X.41). Session 654:
    the pointwise (non-existential) form, so the CAR Fock-level discharge can use the
    constant uniformly across all sectors (a per-sector `dite`-branch summability
    argument cannot consume the existential's hidden `C`). Just the per-sector
    `_proven` bounds, matched on `n`. -/
private lemma fermionicCreationComponent_norm_le
    (f : h) (n : ℕ) (ψ : FermionNParticleSpaceAlg h n) :
    ‖fermionicCreationComponent h f n ψ‖ ≤ ‖f‖ * ‖ψ‖ := by
  match n with
  | 0 => exact fermionicCreationComponent_bounded_sector_zero_proven h f ψ
  | k + 1 => exact fermionicCreationComponent_bounded_sector_succ_proven h f k ψ

/-! ### Annihilation bound via adjoint reduction (session 333). -/

/-- **Pointwise sharp bound** `‖c(f) ψ‖ ≤ ‖f‖ · ‖ψ‖` for fermionic annihilation,
    with the uniform-in-`n` constant `‖f‖` (Reed-Simon Vol. II X.7 Thm X.41). Session
    654: extracted from the existential `fermionicAnnihilationComponent_bounded` (which
    hides `C`) so the CAR Fock-level discharge can use the constant uniformly across all
    sectors. The proof is the session-333 adjoint-reduction derivation, unchanged. -/
private lemma fermionicAnnihilationComponent_norm_le
    (f : h) (n : ℕ) (ψ : FermionNParticleSpaceAlg h (n + 1)) :
    ‖fermionicAnnihilationComponent h f n ψ‖ ≤ ‖f‖ * ‖ψ‖ := by
  -- ‖c(f) ψ‖² = re ⟨c(f) ψ, c(f) ψ⟩ = re ⟨c*(f) (c(f) ψ), ψ⟩  (Stage 4b adjoint backwards)
  -- The Stage 4b adjoint is: ⟨c*(f) ξ, η⟩ = ⟨ξ, c(f) η⟩ for ξ : Λ^k, η : Λ^(k+1).
  -- Apply with ξ = c(f) ψ : Λ^n, η = ψ : Λ^(n+1):
  -- ⟨c*(f) (c(f) ψ), ψ⟩ = ⟨c(f) ψ, c(f) ψ⟩
  have h_adj := fermionicCreationComponent_adjoint_general h f
    (fermionicAnnihilationComponent h f n ψ) ψ
  -- h_adj: ⟨c*(f) (c(f) ψ), ψ⟩ = ⟨c(f) ψ, c(f) ψ⟩
  -- Take re of both sides
  have h_re_adj : RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ)) ψ) =
      RCLike.re (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n ψ) (fermionicAnnihilationComponent h f n ψ)) := by
    rw [h_adj]
  -- ‖c(f) ψ‖² = re ⟨c(f) ψ, c(f) ψ⟩
  have h_norm_sq :
      ‖fermionicAnnihilationComponent h f n ψ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n).toInner
        (fermionicAnnihilationComponent h f n ψ) (fermionicAnnihilationComponent h f n ψ)) :=
    @norm_sq_eq_re_inner ℂ _ _ _ (FermionNParticleSpaceAlg.instInnerProductSpace h n)
      (fermionicAnnihilationComponent h f n ψ)
  rw [← h_re_adj] at h_norm_sq
  -- Now: ‖c(f) ψ‖² = re ⟨c*(f) (c(f) ψ), ψ⟩ ≤ ‖c*(f) (c(f) ψ)‖ · ‖ψ‖  (by re ≤ |·| ≤ Cauchy-Schwarz)
  have h_cs : RCLike.re (@inner ℂ _
        (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ)) ψ) ≤
      ‖fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ)‖ * ‖ψ‖ := by
    refine le_trans ?_ (@norm_inner_le_norm ℂ _ _ _
      (FermionNParticleSpaceAlg.instInnerProductSpace h (n + 1))
      (fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ)) ψ)
    exact (@RCLike.re_le_norm ℂ _ _)
  -- Bound ‖c*(f) (c(f) ψ)‖ ≤ ‖f‖ · ‖c(f) ψ‖ via the bounds on c*(f).
  -- Use a unified version (call into theorem retiring the axiom).
  have h_create_bound :
      ‖fermionicCreationComponent h f n (fermionicAnnihilationComponent h f n ψ)‖ ≤
      ‖f‖ * ‖fermionicAnnihilationComponent h f n ψ‖ := by
    match n with
    | 0 =>
      exact fermionicCreationComponent_bounded_sector_zero_proven h f
        (fermionicAnnihilationComponent h f 0 ψ)
    | k + 1 =>
      exact fermionicCreationComponent_bounded_sector_succ_proven h f k
        (fermionicAnnihilationComponent h f (k + 1) ψ)
  -- Combine: ‖c(f) ψ‖² ≤ (‖f‖ · ‖c(f) ψ‖) · ‖ψ‖ = ‖f‖ · ‖c(f) ψ‖ · ‖ψ‖
  have h_sq_le : ‖fermionicAnnihilationComponent h f n ψ‖ ^ 2 ≤
      ‖f‖ * ‖fermionicAnnihilationComponent h f n ψ‖ * ‖ψ‖ := by
    rw [h_norm_sq]
    refine le_trans h_cs ?_
    exact mul_le_mul_of_nonneg_right h_create_bound (norm_nonneg _)
  -- If ‖c(f) ψ‖ = 0, trivially ≤ ‖f‖ · ‖ψ‖. Otherwise divide both sides by ‖c(f) ψ‖.
  by_cases h_zero : ‖fermionicAnnihilationComponent h f n ψ‖ = 0
  · rw [h_zero]
    exact mul_nonneg (norm_nonneg _) (norm_nonneg _)
  · have h_pos : (0 : ℝ) < ‖fermionicAnnihilationComponent h f n ψ‖ :=
      lt_of_le_of_ne (norm_nonneg _) (Ne.symm h_zero)
    have h_eq : ‖fermionicAnnihilationComponent h f n ψ‖ ^ 2 =
        ‖fermionicAnnihilationComponent h f n ψ‖ * ‖fermionicAnnihilationComponent h f n ψ‖ := sq _
    rw [h_eq] at h_sq_le
    have : ‖fermionicAnnihilationComponent h f n ψ‖ ≤ ‖f‖ * ‖ψ‖ := by
      have h_lhs_eq : ‖fermionicAnnihilationComponent h f n ψ‖ *
          ‖fermionicAnnihilationComponent h f n ψ‖ ≤
          ‖fermionicAnnihilationComponent h f n ψ‖ * (‖f‖ * ‖ψ‖) := by
        rw [show ‖f‖ * ‖fermionicAnnihilationComponent h f n ψ‖ * ‖ψ‖ =
            ‖fermionicAnnihilationComponent h f n ψ‖ * (‖f‖ * ‖ψ‖) from by ring] at h_sq_le
        exact h_sq_le
      exact (mul_le_mul_iff_of_pos_left h_pos).mp h_lhs_eq
    exact this

/-- **THEOREM (session 333, retires axiom; existential form):** boundedness of the
    fermionic annihilation component map. Delegates to the pointwise sharp bound
    `fermionicAnnihilationComponent_norm_le` (session 654 extraction). Replaces the
    s329 Mathlib-debt axiom `fermionicAnnihilationComponent_bounded_axiom`. -/
theorem fermionicAnnihilationComponent_bounded
    (f : h) (n : ℕ) :
    ∃ C : ℝ, ∀ ψ : FermionNParticleSpaceAlg h (n + 1),
      ‖fermionicAnnihilationComponent h f n ψ‖ ≤ C * ‖ψ‖ :=
  ⟨‖f‖, fun ψ => fermionicAnnihilationComponent_norm_le h f n ψ⟩

-- Axioms `fermionicCreationComponent_bounded_axiom` and
-- `fermionicAnnihilationComponent_bounded_axiom` (s329) RETIRED in session 333
-- via the Stage 1-6 ladder above (CAR-via-Clifford with adjoint reduction).
-- Their statements are now theorems `fermionicCreationComponent_bounded` and
-- `fermionicAnnihilationComponent_bounded`. Both proven via:
-- - Stage 1: algebra-level Laplace `contractLeft_ιMulti_eq_alt_sum`
-- - Stage 2: subtype-level Laplace `fermionicAnnihilationComponent_ιMulti`
-- - Stage 3a: matrix Laplace `fermionGramDet_cons_laplace` (Mathlib `det_succ_row_zero`)
-- - Stage 3: adjoint at ιMulti × ιMulti
-- - Stage 4a/b: lift adjoint to general elements (conjugate-trick workaround for
--   missing semilinear universal property)
-- - Stage 5/6: subtype-CAR via `car_sector_graded` + sharp bound via CAR + adjoint.
-- Sharp bound `‖f‖` (no factorial loss).

/-- The continuous-linear-map upgrade of `fermionicCreationComponent`
    (session 329 Commit 3, axiom retired session 333). Built via
    `mkContinuousOfExistsBound` from the proven theorem
    `fermionicCreationComponent_bounded`. Mirrors the Boson `creationComponentL`. -/
noncomputable def fermionicCreationComponentL (f : h) (n : ℕ) :
    FermionNParticleSpaceAlg h n →L[ℂ] FermionNParticleSpaceAlg h (n + 1) :=
  LinearMap.mkContinuousOfExistsBound (fermionicCreationComponent h f n)
    (fermionicCreationComponent_bounded (h := h) f n)

/-- The continuous-linear-map upgrade of `fermionicAnnihilationComponent`
    (session 329 Commit 3, axiom retired session 333). Mirrors the Boson
    `annihilationComponentL`. -/
noncomputable def fermionicAnnihilationComponentL (f : h) (n : ℕ) :
    FermionNParticleSpaceAlg h (n + 1) →L[ℂ] FermionNParticleSpaceAlg h n :=
  LinearMap.mkContinuousOfExistsBound (fermionicAnnihilationComponent h f n)
    (fermionicAnnihilationComponent_bounded (h := h) f n)

/-! ### Fermionic Hilbert-completion lifts (session 329 Commit 3)

`fermionicCreationH` / `fermionicAnnihilationH` lift the algebraic
continuous-linear-map operators `fermionicCreationComponentL` /
`fermionicAnnihilationComponentL` to the Hilbert-completion
`FermionNParticleSpace h n` via `ContinuousLinearMap.completion`
(Mathlib's lift of a CLM through `UniformSpace.Completion`). This is
the Fermion mirror of the Boson `creationH` / `annihilationH`. -/

/-- **Fermionic creation lift to the Hilbert completion** (session 329).
    Lifts `fermionicCreationComponentL h f n` from the algebraic CLM
    `FermionNParticleSpaceAlg h n →L[ℂ] FermionNParticleSpaceAlg h (n+1)`
    to the completion-typed CLM
    `FermionNParticleSpace h n →L[ℂ] FermionNParticleSpace h (n+1)`. -/
noncomputable def fermionicCreationH (f : h) (n : ℕ) :
    FermionNParticleSpace h n →L[ℂ] FermionNParticleSpace h (n + 1) :=
  (fermionicCreationComponentL h f n).completion

/-- **Fermionic annihilation lift to the Hilbert completion** (session 329). -/
noncomputable def fermionicAnnihilationH (f : h) (n : ℕ) :
    FermionNParticleSpace h (n + 1) →L[ℂ] FermionNParticleSpace h n :=
  (fermionicAnnihilationComponentL h f n).completion

open Classical in
/-- Fermionic creation operator c†(f) on F_-(h) for f ∈ h.

    (c†(f)Ψ)ₙ₊₁ = f ∧ Ψₙ

    The creation operator maps each n-particle component of Ψ to the
    (n+1)-particle sector via the wedge product with f (left multiplication
    by `ExteriorAlgebra.ι ℂ f` in the exterior algebra).

    Unlike the bosonic case, applying c†(f) twice gives zero (Pauli
    exclusion): c†(f)² = 0, because f ∧ f = 0 in the exterior algebra.
    This encodes the fundamental principle that no two identical fermions
    can occupy the same quantum state.

    The operator is defined component-wise using `fermionicCreationComponent`. Since
    c†(f) is unbounded, the definition uses `Classical.dec` on `Memℓp`: if the output
    is square-summable it is returned, otherwise 0 is returned.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def creation (f : h) :
    FermiFockSpace h → FermiFockSpace h :=
  fun Ψ =>
    -- After session 329 Commit 3, `Ψ.1 n : FermionNParticleSpace h n`
    -- (the Hilbert completion). Per-component creation uses `fermionicCreationH`,
    -- the `ContinuousLinearMap.completion`-lift of `fermionicCreationComponentL`.
    let component : (n : ℕ) → FermionNParticleSpace h n := fun n =>
      match n with
      | 0     => 0  -- c†(f) contributes nothing to the 0-particle sector
      | n + 1 => fermionicCreationH h f n (Ψ.1 n)
    -- c†(f) is unbounded: total definition via Classical.dec on Memℓp.
    if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0

open Classical in
/-- Fermionic annihilation operator c(f) on F_-(h) for f ∈ h.

    (c(f)Ψ)ₙ = fermionicAnnihilationComponent f n (Ψₙ₊₁)

    The annihilation operator maps each (n+1)-particle component of Ψ to the
    n-particle sector via the interior product (left contraction) with f using
    `CliffordAlgebra.contractLeft`. It removes a particle with wavefunction f
    from the antisymmetric state.

    Satisfies c(f)|0⟩ = 0 (the vacuum contains no particles to annihilate),
    and together with creation satisfies the CAR: {c(f), c†(g)} = ⟨f,g⟩·I.

    **Session 329** (Commit 3): operates on the Hilbert-completion type via
    `fermionicAnnihilationH = fermionicAnnihilationComponentL.completion`.

    Reference: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II, Ch. X.7. -/
noncomputable def annihilation (f : h) :
    FermiFockSpace h → FermiFockSpace h :=
  fun Ψ =>
    let component : (n : ℕ) → FermionNParticleSpace h n := fun n =>
      fermionicAnnihilationH h f n (Ψ.1 (n + 1))
    -- c(f) is unbounded: total definition via Classical.dec on Memℓp.
    if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0

set_option backward.isDefEq.respectTransparency false in
/-- Fermionic creation at sector 0 is always zero: (c†(f)Ψ)₀ = 0.

    The creation operator maps sector n to sector n+1, so it never contributes
    to the 0-particle sector. This holds regardless of the Memℓp branch. -/
theorem creation_sector0 (f : h) (Ψ : FermiFockSpace h) :
    (creation h f Ψ).1 0 = 0 := by
  simp only [creation]
  split <;> rfl

set_option backward.isDefEq.respectTransparency false in
/-- Fermionic annihilation of zero is zero: c(f)(0) = 0. -/
theorem annihilation_zero (f : h) :
    annihilation h f (0 : FermiFockSpace h) = 0 := by
  suffices h_comp : ∀ n, (annihilation h f (0 : FermiFockSpace h)).1 n = 0 by
    apply Subtype.ext; funext n; exact h_comp n
  intro n
  have h0 : ∀ m, (0 : FermiFockSpace h).1 m = (0 : FermionNParticleSpace h m) := fun _ => rfl
  show (annihilation h f (0 : FermiFockSpace h)).1 n = 0
  simp only [annihilation]
  split
  · simp only [h0, map_zero]
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Fermionic creation of zero is zero: c†(f)(0) = 0. -/
theorem creation_zero (f : h) :
    creation h f (0 : FermiFockSpace h) = 0 := by
  suffices h_comp : ∀ n, (creation h f (0 : FermiFockSpace h)).1 n = 0 by
    apply Subtype.ext; funext n; exact h_comp n
  intro n
  have h0 : ∀ m, (0 : FermiFockSpace h).1 m = (0 : FermionNParticleSpace h m) := fun _ => rfl
  show (creation h f (0 : FermiFockSpace h)).1 n = 0
  simp only [creation]
  split
  · match n with
    | 0 => rfl
    | n + 1 => simp only [h0, map_zero]
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Helper: each component of fermionic `annihilation h f Ψ` at sector n is either 0
(when the output is not square-summable) or `fermionicAnnihilationH h f n (Ψ.1 (n+1))`.
This factorizes the dite branching.

**Session 329 (Commit 3):** updated to use the Hilbert-completion lift
`fermionicAnnihilationH` instead of the algebraic `fermionicAnnihilationComponent`. -/
theorem annihilation_component_eq (f : h) (Ψ : FermiFockSpace h) (n : ℕ) :
    (annihilation h f Ψ).1 n = 0 ∨
    (annihilation h f Ψ).1 n = fermionicAnnihilationH h f n (Ψ.1 (n + 1)) := by
  simp only [annihilation]
  split
  · right; rfl
  · left; rfl

/-- The 0-particle algebraic vacuum element of the algebraic exterior power
    `Λ^0(h) = FermionNParticleSpaceAlg h 0`. The identity 1 ∈ ExteriorAlgebra ℂ h
    lives in degree 0 (i.e. in `⋀[ℂ]^0 h = (ExteriorAlgebra.ι ℂ).range ^ 0 = ⊤`).
    Session 329 Commit 3: this is the algebraic vacuum embedded into the
    Hilbert-completion `FermionNParticleSpace h 0` via `Completion.toComplL`. -/
noncomputable def vacuumAlg : FermionNParticleSpaceAlg h 0 :=
  ⟨1,
    set_option backward.isDefEq.respectTransparency false in by
      simpa only [pow_zero, Submodule.one_eq_span, SetLike.mem_coe] using
        Submodule.mem_span_singleton_self (1 : ExteriorAlgebra ℂ h)⟩

/-- The fermionic Fock vacuum |0⟩: the state with zero particles in every sector.

    Ω = (1, 0, 0, ...) where the n=0 component is 1 ∈ ℂ ≅ Λ⁰(h)
    embedded into the **completion** `FermionNParticleSpace h 0` via
    `UniformSpace.Completion.toComplL`, and all higher components are
    0 ∈ Λ^n(h).

    The vacuum is the unique (up to phase) unit vector in F_-(h) that is
    annihilated by all annihilation operators: c(f)|0⟩ = 0 for all f ∈ h.

    **Session 329** (Commit 3 of `prop-2026-04-25-003`). The completion
    coercion `(↑) : Λ^0 h → Completion (Λ^0 h)` is the
    `UniformSpace.Completion.toComplL` isometric inclusion, which preserves
    norms. -/
noncomputable def vacuum : FermiFockSpace h :=
  -- Inject vacuumAlg into the Hilbert completion `FermionNParticleSpace h 0`
  -- via the canonical Completion coercion (an isometric embedding), then
  -- embed at index 0 of the lp direct sum.
  lp.single 2 0
    ((UniformSpace.Completion.toComplL :
        FermionNParticleSpaceAlg h 0 →L[ℂ] FermionNParticleSpace h 0) (vacuumAlg h))

set_option backward.isDefEq.respectTransparency false in
/-- Fermionic annihilation of the vacuum is zero: c(f)|0⟩ = 0.

    The vacuum has all components zero except at sector 0. The annihilation operator
    maps sector n+1 to sector n, so it reads from sectors 1, 2, ... of the vacuum,
    which are all zero. Since the annihilation component maps are linear (map 0 to 0),
    all output components are zero. -/
theorem vacuum_annihilation (f : h) :
    annihilation h f (vacuum h) = 0 := by
  suffices h_comp : ∀ n, (annihilation h f (vacuum h)).1 n = 0 by
    apply Subtype.ext; funext n; exact h_comp n
  intro n
  have hvac : ∀ m, (vacuum h).1 (m + 1) = 0 := fun m => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : m + 1 ≠ 0)
  change (annihilation h f (vacuum h)).1 n = 0
  simp only [annihilation]
  split
  · -- Session 329 Commit 3: fermionicAnnihilationH is a CLM, so it sends 0 to 0.
    simp only [hvac n, map_zero]
  · rfl

set_option backward.isDefEq.respectTransparency false in
/-- Applying creation to the vacuum produces a one-particle state at sector 1.
    More precisely, each component of c†(g)|0⟩ is determined:
    - Sector 0: always 0 (creation never contributes to sector 0)
    - Sector 1: fermionicCreationComponent g 0 applied to the vacuum's sector-0 element
    - Sector n+2: 0 (because the vacuum is 0 in sectors ≥ 1)

    This is the foundational fact that creation operators build multi-particle states
    from the vacuum: c†(g)|0⟩ is a single-particle state with wavefunction g. -/
theorem creation_vacuum_component (g : h) (n : ℕ) :
    (creation h g (vacuum h)).1 n =
    match n with
    | 0 => 0
    | 1 => fermionicCreationH h g 0 ((vacuum h).1 0)
    | _ + 2 => 0 := by
  -- The creation component function on the vacuum has finite support (at most {1}).
  -- So Memℓp holds and the dite takes the positive branch.
  have hvac_succ : ∀ m, (vacuum h).1 (m + 1) = 0 := fun m => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : m + 1 ≠ 0)
  -- Define the component function
  set component : (k : ℕ) → FermionNParticleSpace h k := fun k =>
    match k with
    | 0 => 0
    | k + 1 => fermionicCreationH h g k ((vacuum h).1 k) with hcomp
  -- Show component k = 0 for k ≠ 1
  have hcomp_eq : ∀ k, k ≠ 1 → component k = 0 := by
    intro k hk
    match k with
    | 0 => rfl
    | 1 => omega
    | k + 2 =>
      change fermionicCreationH h g (k + 1) ((vacuum h).1 (k + 1)) = 0
      rw [hvac_succ]; exact map_zero _
  -- Show Memℓp
  have hmem : Memℓp component 2 := by
    apply (memℓp_zero ?_).of_exponent_ge zero_le
    apply (Set.finite_singleton 1).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    exact Set.mem_singleton_iff.mpr (by
      by_contra h_ne
      exact hk (hcomp_eq k h_ne))
  -- Now unfold creation and show it takes the positive branch
  simp only [creation]
  -- The Classical.dec decides Memℓp; since hmem holds, dite takes the positive branch
  rw [dif_pos hmem]
  match n with
  | 0 => rfl
  | 1 => rfl
  | n + 2 =>
    change fermionicCreationH h g (n + 1) ((vacuum h).1 (n + 1)) = 0
    rw [hvac_succ]; exact map_zero _

set_option backward.isDefEq.respectTransparency false in
/-- **CAR on the vacuum (special case):**
    c(f)c†(g)|0⟩ + c†(g)c(f)|0⟩ = ⟨f, g⟩|0⟩.

    This is the CAR identity restricted to the vacuum state. Since c(f)|0⟩ = 0
    (vacuum_annihilation), the second term vanishes and we get:
      c(f)c†(g)|0⟩ = ⟨f, g⟩|0⟩.

    The proof resolves the `dite (Memℓp ...)` branching by showing finite support
    of the component functions, then chases through the algebraic definitions:
    - Creation maps vacuum to one-particle state at sector 1 (ι g * 1 in exterior algebra)
    - Annihilation contracts with ⟨f, •⟩ via `contractLeft_ι_mul`
    - The sector-0 result is ⟨f,g⟩ · 1 = ⟨f,g⟩ · vac₀

    This mirrors `BoseFockSpace.ccr_vacuum` and demonstrates the fermionic algebraic
    mechanism: after the finite-support `Memℓp` resolution, the sector-0 step is
    `car_sector_level` applied to `x = 1`. -/
theorem car_vacuum (f g : h) :
    annihilation h f (creation h g (vacuum h)) +
    creation h g (annihilation h f (vacuum h)) =
    (inner (𝕜 := ℂ) f g : ℂ) • (vacuum h) := by
  -- Since c(f)|0⟩ = 0, c†(g)(0) = 0, the second term is 0
  rw [vacuum_annihilation, creation_zero]
  simp only [add_zero]
  -- Reduce to component-wise equality
  apply Subtype.ext; funext n
  -- First resolve the creation's Memℓp branching
  have hcv := creation_vacuum_component h g
  -- Set up the creation result
  set Ψ := creation h g (vacuum h) with hΨ_def
  -- Per session 329 Commit 3: ann_comp now lives in FermionNParticleSpace (completion).
  set ann_comp : (k : ℕ) → FermionNParticleSpace h k := fun k =>
    fermionicAnnihilationH h f k (Ψ.1 (k + 1)) with hann_def
  have hann_zero : ∀ k, k ≥ 1 → ann_comp k = 0 := by
    intro k hk
    change fermionicAnnihilationH h f k (Ψ.1 (k + 1)) = 0
    have : Ψ.1 (k + 1) = 0 := by
      have h2 : k + 1 ≥ 2 := by omega
      obtain ⟨m, hm⟩ : ∃ m, k + 1 = m + 2 := ⟨k - 1, by omega⟩
      rw [hm]; exact hcv (m + 2) ▸ rfl
    rw [this, map_zero]
  have hmem : Memℓp ann_comp 2 := by
    apply (memℓp_zero ?_).of_exponent_ge zero_le
    apply (Set.finite_singleton 0).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    exact Set.mem_singleton_iff.mpr (by
      by_contra h_ne
      have : k ≥ 1 := Nat.one_le_iff_ne_zero.mpr h_ne
      exact hk (hann_zero k this))
  match n with
  | 0 =>
    -- LHS: fermionicAnnihilationH f 0 (Ψ.1 1) where Ψ.1 1 = fermionicCreationH g 0 ((vacuum h).1 0).
    -- Using (vacuum h).1 0 = ↑(vacuumAlg h) (Completion.coe-image of the algebraic
    -- vacuum), and ContinuousLinearMap.completion_apply_coe twice, we reduce
    -- the LHS to ↑(fermionicAnnihilationComponent f 0 (fermionicCreationComponent g 0 vacuumAlg)).
    -- Original computation proved this equals ⟨f,g⟩ • vacuumAlg, and Completion.coe_smul
    -- gives ↑(⟨f,g⟩ • vacuumAlg) = ⟨f,g⟩ • ↑vacuumAlg = ⟨f,g⟩ • (vacuum h).1 0.
    change (annihilation h f Ψ).1 0 = _
    simp only [annihilation]
    rw [dif_pos hmem]
    show fermionicAnnihilationH h f 0 (Ψ.1 1) = _
    rw [show Ψ.1 1 = fermionicCreationH h g 0 ((vacuum h).1 0) from hcv 1]
    -- Reduce fermionicAnnihilationH and fermionicCreationH to algebraic versions via completion_apply_coe.
    -- (vacuum h).1 0 = toComplL vacuumAlg = ↑vacuumAlg
    have hvac0 : (vacuum h).1 0 =
        ((vacuumAlg h : FermionNParticleSpaceAlg h 0) :
          UniformSpace.Completion (FermionNParticleSpaceAlg h 0)) := by
      simp only [vacuum, lp.single_apply_self]
      rfl
    rw [hvac0]
    -- fermionicCreationH g 0 (↑vacuumAlg) = ↑(fermionicCreationComponentL g 0 vacuumAlg).
    rw [show fermionicCreationH h g 0
          ((vacuumAlg h : FermionNParticleSpaceAlg h 0) :
            UniformSpace.Completion (FermionNParticleSpaceAlg h 0))
        = ((fermionicCreationComponentL h g 0 (vacuumAlg h) : FermionNParticleSpaceAlg h 1) :
            UniformSpace.Completion (FermionNParticleSpaceAlg h 1)) from
      (fermionicCreationComponentL h g 0).completion_apply_coe (vacuumAlg h)]
    -- fermionicAnnihilationH f 0 (↑(fermionicCreationComponentL g 0 vacuumAlg))
    --   = ↑(fermionicAnnihilationComponentL f 0 (fermionicCreationComponentL g 0 vacuumAlg))
    rw [show fermionicAnnihilationH h f 0
          ((fermionicCreationComponentL h g 0 (vacuumAlg h) : FermionNParticleSpaceAlg h 1) :
            UniformSpace.Completion (FermionNParticleSpaceAlg h 1))
        = ((fermionicAnnihilationComponentL h f 0
            (fermionicCreationComponentL h g 0 (vacuumAlg h)) : FermionNParticleSpaceAlg h 0) :
            UniformSpace.Completion (FermionNParticleSpaceAlg h 0)) from
      (fermionicAnnihilationComponentL h f 0).completion_apply_coe
        (fermionicCreationComponentL h g 0 (vacuumAlg h))]
    -- Algebraic claim: fermionicAnnihilationComponent f 0 (fermionicCreationComponent g 0 vacuumAlg)
    --   = ⟨f, g⟩ • vacuumAlg. Same as the original car_vacuum sector-0 chain.
    have h_alg : fermionicAnnihilationComponentL h f 0
          (fermionicCreationComponentL h g 0 (vacuumAlg h)) =
        (inner (𝕜 := ℂ) f g) • vacuumAlg h := by
      change fermionicAnnihilationComponent h f 0
          (fermionicCreationComponent h g 0 (vacuumAlg h)) =
        (inner (𝕜 := ℂ) f g) • vacuumAlg h
      -- Original car_vacuum sector-0 chain:
      -- fermionicAnnihilationComponent f 0 (fermionicCreationComponent g 0 vac₀) = ⟨f,g⟩ • vac₀
      have hvac₀_val : (vacuumAlg h : ↥(⋀[ℂ]^0 h)).val = (1 : ExteriorAlgebra ℂ h) := rfl
      have h_create_val :
          (fermionicCreationComponent h g 0 (vacuumAlg h) : ↥(⋀[ℂ]^1 h)).val =
          (ExteriorAlgebra.ι ℂ (M := h)) g * (1 : ExteriorAlgebra ℂ h) := by
        change (ExteriorAlgebra.ι ℂ (M := h)) g * (vacuumAlg h : ↥(⋀[ℂ]^0 h)).val = _
        rw [hvac₀_val]
      apply Subtype.ext
      change CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
          ((fermionicCreationComponent h g 0 (vacuumAlg h) : ↥(⋀[ℂ]^1 h)).val) = _
      rw [h_create_val]
      have h_car := car_sector_level h f g (1 : ExteriorAlgebra ℂ h)
      rw [CliffordAlgebra.contractLeft_one, mul_zero, add_zero] at h_car
      rw [h_car]
      rfl
    rw [h_alg]
    -- Goal: ↑(⟨f,g⟩ • vacuumAlg h) = (⟨f,g⟩ • vacuum h).1 0.
    -- Use Completion.coe_smul + the lp.single_smul characterization.
    rw [show ((((inner (𝕜 := ℂ) f g) • vacuumAlg h : FermionNParticleSpaceAlg h 0) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h 0)))
        = (inner (𝕜 := ℂ) f g) •
              ((vacuumAlg h : FermionNParticleSpaceAlg h 0) :
                UniformSpace.Completion (FermionNParticleSpaceAlg h 0)) from
      UniformSpace.Completion.coe_smul (inner (𝕜 := ℂ) f g) (vacuumAlg h)]
    -- Goal: ⟨f,g⟩ • ↑(vacuumAlg h) = (⟨f,g⟩ • vacuum h).1 0.
    rw [← hvac0]
    rfl
  | n + 1 =>
    change (annihilation h f Ψ).1 (n + 1) = _
    simp only [annihilation]
    rw [dif_pos hmem]
    show fermionicAnnihilationH h f (n + 1) (Ψ.1 (n + 2)) = _
    have : Ψ.1 (n + 2) = 0 := by
      rw [show n + 2 = (n) + 2 from rfl]; exact hcv (n + 2) ▸ rfl
    rw [this, map_zero]
    -- RHS: smul on vacuum at sector n+1
    symm; change (inner (𝕜 := ℂ) f g) • (vacuum h).1 (n + 1) = 0
    rw [show (vacuum h).1 (n + 1) = (0 : FermionNParticleSpace h (n + 1)) from by
      simp [vacuum]]
    exact smul_zero _


/-! ### CAR discharge (session 654): Fock-level lift of the sector CAR.

`car_axiom` (s239) is SOUND (uniform `‖f‖` bound, Pauli) but was never discharged.
With `fermionicCreationComponent_norm_le` / `fermionicAnnihilationComponent_norm_le`
(the uniform pointwise bounds) and the algebraic sector CAR `car_sector_graded`
(s333) in hand, the discharge mirrors the bosonic `ccr` (s653) three-layer template
— *except* the finite-particle hypothesis is dropped: because the fermionic
operators are uniformly `‖f‖`-bounded, every `dite (Memℓp …)` takes its good branch
on ALL of `lp²`, not just finite-particle states. Three layers:

1. **Uniform completion bound** (`fermionic{Creation,Annihilation}H_norm_le`):
   `‖·‖ ≤ ‖f‖·‖y‖` on the completion operators, by `Completion.induction_on` +
   `completion_apply_coe` + `norm_coe` + the s333 component bounds.
2. **Memℓp on all of `lp²`** (`fermi_{creation,annihilation}_memℓp`): the image
   sequence is square-summable by `memℓp_gen` + domination against `‖f‖²·‖Ψₙ‖²`.
3. **Sector CAR on the completion** (`car_sectorH_{zero,succ}`): the general-`f,g`
   algebraic sector CAR (`car_sectorAlg_*`, from `car_sector_graded`) lifted through
   the completion (the `ccr_sectorH_*` idiom). Then `car` assembles sector-by-sector. -/

/-- **Uniform completion bound, creation.** `‖c†(f) y‖ ≤ ‖f‖·‖y‖` on the
    Hilbert-completion sector operator (uniform in the sector index — Pauli). -/
private lemma fermionicCreationH_norm_le (f : h) (n : ℕ) (y : FermionNParticleSpace h n) :
    ‖fermionicCreationH h f n y‖ ≤ ‖f‖ * ‖y‖ := by
  refine UniformSpace.Completion.induction_on y
    (isClosed_le (fermionicCreationH h f n).continuous.norm
      (continuous_const.mul continuous_norm)) (fun a => ?_)
  rw [show fermionicCreationH h f n ((a : FermionNParticleSpaceAlg h n) :
        UniformSpace.Completion (FermionNParticleSpaceAlg h n))
      = ((fermionicCreationComponentL h f n a : FermionNParticleSpaceAlg h (n + 1)) :
          UniformSpace.Completion (FermionNParticleSpaceAlg h (n + 1)))
    from (fermionicCreationComponentL h f n).completion_apply_coe a]
  -- flip the goal's norm instance from `FermionNParticleSpace` to `Completion` (defeq)
  -- so `norm_coe` matches the coercion's norm.
  change ‖((fermionicCreationComponentL h f n a : FermionNParticleSpaceAlg h (n + 1)) :
        UniformSpace.Completion (FermionNParticleSpaceAlg h (n + 1)))‖
      ≤ ‖f‖ * ‖((a : FermionNParticleSpaceAlg h n) :
        UniformSpace.Completion (FermionNParticleSpaceAlg h n))‖
  rw [UniformSpace.Completion.norm_coe, UniformSpace.Completion.norm_coe]
  exact fermionicCreationComponent_norm_le h f n a

/-- **Uniform completion bound, annihilation.** `‖c(f) y‖ ≤ ‖f‖·‖y‖`. -/
private lemma fermionicAnnihilationH_norm_le (f : h) (n : ℕ)
    (y : FermionNParticleSpace h (n + 1)) :
    ‖fermionicAnnihilationH h f n y‖ ≤ ‖f‖ * ‖y‖ := by
  refine UniformSpace.Completion.induction_on y
    (isClosed_le (fermionicAnnihilationH h f n).continuous.norm
      (continuous_const.mul continuous_norm)) (fun a => ?_)
  rw [show fermionicAnnihilationH h f n ((a : FermionNParticleSpaceAlg h (n + 1)) :
        UniformSpace.Completion (FermionNParticleSpaceAlg h (n + 1)))
      = ((fermionicAnnihilationComponentL h f n a : FermionNParticleSpaceAlg h n) :
          UniformSpace.Completion (FermionNParticleSpaceAlg h n))
    from (fermionicAnnihilationComponentL h f n).completion_apply_coe a]
  -- flip the goal's norm instance from `FermionNParticleSpace` to `Completion` (defeq).
  change ‖((fermionicAnnihilationComponentL h f n a : FermionNParticleSpaceAlg h n) :
        UniformSpace.Completion (FermionNParticleSpaceAlg h n))‖
      ≤ ‖f‖ * ‖((a : FermionNParticleSpaceAlg h (n + 1)) :
        UniformSpace.Completion (FermionNParticleSpaceAlg h (n + 1)))‖
  rw [UniformSpace.Completion.norm_coe, UniformSpace.Completion.norm_coe]
  exact fermionicAnnihilationComponent_norm_le h f n a

/-- **Memℓp on all of `lp²`, creation.** The creation component sequence of ANY
    `Ψ ∈ F₋(h)` is square-summable — uniform boundedness, no finite-particle
    hypothesis (contrast the bosonic `creation_memℓp_of_finite`). -/
private lemma fermi_creation_memℓp (g : h) (Ψ : FermiFockSpace h) :
    Memℓp (fun n => match n with
      | 0 => (0 : FermionNParticleSpace h 0)
      | k + 1 => fermionicCreationH h g k (Ψ.1 k)) 2 := by
  apply memℓp_gen
  have hq : (0 : ℝ) < (2 : ENNReal).toReal := by norm_num
  have hΨsum : Summable (fun n => ‖Ψ.1 n‖ ^ (2 : ENNReal).toReal) :=
    (lp.memℓp Ψ).summable hq
  have hmaj : Summable (fun n => match n with
      | 0 => (0 : ℝ)
      | k + 1 => ‖g‖ ^ (2 : ENNReal).toReal * ‖Ψ.1 k‖ ^ (2 : ENNReal).toReal) := by
    refine (summable_nat_add_iff 1).mp ?_
    exact hΨsum.mul_left _
  refine Summable.of_nonneg_of_le (fun n => Real.rpow_nonneg (norm_nonneg _) _)
    (fun n => ?_) hmaj
  match n with
  | 0 =>
    show ‖(0 : FermionNParticleSpace h 0)‖ ^ (2 : ENNReal).toReal ≤ (0 : ℝ)
    rw [norm_zero, Real.zero_rpow hq.ne']
  | k + 1 =>
    show ‖fermionicCreationH h g k (Ψ.1 k)‖ ^ (2 : ENNReal).toReal
        ≤ ‖g‖ ^ (2 : ENNReal).toReal * ‖Ψ.1 k‖ ^ (2 : ENNReal).toReal
    calc ‖fermionicCreationH h g k (Ψ.1 k)‖ ^ (2 : ENNReal).toReal
        ≤ (‖g‖ * ‖Ψ.1 k‖) ^ (2 : ENNReal).toReal :=
          Real.rpow_le_rpow (norm_nonneg _) (fermionicCreationH_norm_le h g k (Ψ.1 k)) hq.le
      _ = ‖g‖ ^ (2 : ENNReal).toReal * ‖Ψ.1 k‖ ^ (2 : ENNReal).toReal :=
          Real.mul_rpow (norm_nonneg _) (norm_nonneg _)

/-- **Memℓp on all of `lp²`, annihilation.** -/
private lemma fermi_annihilation_memℓp (f : h) (Ψ : FermiFockSpace h) :
    Memℓp (fun n => fermionicAnnihilationH h f n (Ψ.1 (n + 1))) 2 := by
  apply memℓp_gen
  have hq : (0 : ℝ) < (2 : ENNReal).toReal := by norm_num
  have hΨsum : Summable (fun n => ‖Ψ.1 n‖ ^ (2 : ENNReal).toReal) :=
    (lp.memℓp Ψ).summable hq
  have htail : Summable (fun n => ‖Ψ.1 (n + 1)‖ ^ (2 : ENNReal).toReal) :=
    hΨsum.comp_injective (add_left_injective 1)
  have hmaj : Summable (fun n =>
      ‖f‖ ^ (2 : ENNReal).toReal * ‖Ψ.1 (n + 1)‖ ^ (2 : ENNReal).toReal) := htail.mul_left _
  refine Summable.of_nonneg_of_le (fun n => Real.rpow_nonneg (norm_nonneg _) _)
    (fun n => ?_) hmaj
  calc ‖fermionicAnnihilationH h f n (Ψ.1 (n + 1))‖ ^ (2 : ENNReal).toReal
      ≤ (‖f‖ * ‖Ψ.1 (n + 1)‖) ^ (2 : ENNReal).toReal :=
        Real.rpow_le_rpow (norm_nonneg _)
          (fermionicAnnihilationH_norm_le h f n (Ψ.1 (n + 1))) hq.le
    _ = ‖f‖ ^ (2 : ENNReal).toReal * ‖Ψ.1 (n + 1)‖ ^ (2 : ENNReal).toReal :=
        Real.mul_rpow (norm_nonneg _) (norm_nonneg _)

/-- **General-`f,g` algebraic sector CAR, sector 0.** Generalizes `fermion_car_sector_zero`
    (the `f = g` case) — the second anticommutator term vanishes at sector 0. -/
private lemma car_sectorAlg_zero (f g : h) (x : FermionNParticleSpaceAlg h 0) :
    fermionicAnnihilationComponent h f 0 (fermionicCreationComponent h g 0 x)
      = (inner (𝕜 := ℂ) f g : ℂ) • x := by
  refine Subtype.ext ?_
  have h_car := car_sector_graded h f g 0 x
  have h_zero : CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
      ((x : ↥(⋀[ℂ]^0 h)).val : ExteriorAlgebra ℂ h) = 0 := by
    have h_top : (⋀[ℂ]^0 h : Submodule ℂ (ExteriorAlgebra ℂ h)) = 1 := pow_zero _
    have h_mem : (x : ↥(⋀[ℂ]^0 h)).val ∈ (1 : Submodule ℂ (ExteriorAlgebra ℂ h)) := by
      rw [← h_top]; exact x.prop
    rw [Submodule.one_eq_span] at h_mem
    obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.mp h_mem
    rw [← hc, LinearMap.map_smul, CliffordAlgebra.contractLeft_one]
    simp
  rw [h_zero, mul_zero, add_zero] at h_car
  rw [h_car]
  -- bridge the `FermionNParticleSpaceAlg` instance diamond: `↑(c • x) = c • ↑x`
  congr 1

/-- **General-`f,g` algebraic sector CAR, sector `m+1`.** Generalizes
    `fermion_car_sector_succ` — the full anticommutator
    `c(f) c†(g) + c†(g) c(f) = ⟨f,g⟩` on `Λ^{m+1}(h)`. -/
private lemma car_sectorAlg_succ (f g : h) (m : ℕ) (x : FermionNParticleSpaceAlg h (m + 1)) :
    fermionicAnnihilationComponent h f (m + 1) (fermionicCreationComponent h g (m + 1) x)
    + fermionicCreationComponent h g m (fermionicAnnihilationComponent h f m x)
      = (inner (𝕜 := ℂ) f g : ℂ) • x := by
  refine Subtype.ext ?_
  have h_car := car_sector_graded h f g (m + 1) x
  have h_second : (ExteriorAlgebra.ι ℂ : h →ₗ[ℂ] ExteriorAlgebra ℂ h) g *
        CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
          ((x : ↥(⋀[ℂ]^(m + 1) h)).val : ExteriorAlgebra ℂ h) =
      ((fermionicCreationComponent h g m (fermionicAnnihilationComponent h f m x) :
        ↥(⋀[ℂ]^(m + 1) h)).val : ExteriorAlgebra ℂ h) := rfl
  rw [h_second] at h_car
  show ((fermionicAnnihilationComponent h f (m + 1)
        (fermionicCreationComponent h g (m + 1) x) : ↥(⋀[ℂ]^(m + 1) h)).val :
        ExteriorAlgebra ℂ h) +
      ((fermionicCreationComponent h g m (fermionicAnnihilationComponent h f m x) :
        ↥(⋀[ℂ]^(m + 1) h)).val : ExteriorAlgebra ℂ h) = _
  rw [h_car]
  -- bridge the `FermionNParticleSpaceAlg` instance diamond: `↑(c • x) = c • ↑x`
  congr 1

/-- **Sector CAR on the completion, sector 0.** -/
private lemma car_sectorH_zero (f g : h) (y : FermionNParticleSpace h 0) :
    fermionicAnnihilationH h f 0 (fermionicCreationH h g 0 y)
      = (inner (𝕜 := ℂ) f g : ℂ) • y := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq
      ((fermionicAnnihilationH h f 0).continuous.comp (fermionicCreationH h g 0).continuous)
      (continuous_id.const_smul (inner ℂ f g))
  · rw [show fermionicCreationH h g 0 ((a : FermionNParticleSpaceAlg h 0) :
            UniformSpace.Completion (FermionNParticleSpaceAlg h 0))
          = ((fermionicCreationComponentL h g 0 a : FermionNParticleSpaceAlg h 1) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h 1))
        from (fermionicCreationComponentL h g 0).completion_apply_coe a,
        show fermionicAnnihilationH h f 0
            ((fermionicCreationComponentL h g 0 a : FermionNParticleSpaceAlg h 1) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h 1))
          = ((fermionicAnnihilationComponentL h f 0 (fermionicCreationComponentL h g 0 a) :
              FermionNParticleSpaceAlg h 0) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h 0))
        from (fermionicAnnihilationComponentL h f 0).completion_apply_coe
          (fermionicCreationComponentL h g 0 a),
        show fermionicAnnihilationComponentL h f 0 (fermionicCreationComponentL h g 0 a)
          = (inner (𝕜 := ℂ) f g : ℂ) • a from car_sectorAlg_zero h f g a]
    exact UniformSpace.Completion.coe_smul (inner (𝕜 := ℂ) f g) a

/-- **Sector CAR on the completion, sector `m+1`.** -/
private lemma car_sectorH_succ (f g : h) (m : ℕ) (y : FermionNParticleSpace h (m + 1)) :
    fermionicAnnihilationH h f (m + 1) (fermionicCreationH h g (m + 1) y)
    + fermionicCreationH h g m (fermionicAnnihilationH h f m y)
    = (inner (𝕜 := ℂ) f g : ℂ) • y := by
  refine UniformSpace.Completion.induction_on y ?_ (fun a => ?_)
  · exact isClosed_eq
      (((fermionicAnnihilationH h f (m + 1)).continuous.comp
          (fermionicCreationH h g (m + 1)).continuous).add
        ((fermionicCreationH h g m).continuous.comp (fermionicAnnihilationH h f m).continuous))
      (continuous_id.const_smul (inner ℂ f g))
  · rw [show fermionicCreationH h g (m + 1) ((a : FermionNParticleSpaceAlg h (m + 1)) :
            UniformSpace.Completion (FermionNParticleSpaceAlg h (m + 1)))
          = ((fermionicCreationComponentL h g (m + 1) a : FermionNParticleSpaceAlg h (m + 2)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (m + 2)))
        from (fermionicCreationComponentL h g (m + 1)).completion_apply_coe a,
        show fermionicAnnihilationH h f (m + 1)
            ((fermionicCreationComponentL h g (m + 1) a : FermionNParticleSpaceAlg h (m + 2)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (m + 2)))
          = ((fermionicAnnihilationComponentL h f (m + 1)
              (fermionicCreationComponentL h g (m + 1) a) :
              FermionNParticleSpaceAlg h (m + 1)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (m + 1)))
        from (fermionicAnnihilationComponentL h f (m + 1)).completion_apply_coe
          (fermionicCreationComponentL h g (m + 1) a),
        show fermionicAnnihilationH h f m ((a : FermionNParticleSpaceAlg h (m + 1)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (m + 1)))
          = ((fermionicAnnihilationComponentL h f m a : FermionNParticleSpaceAlg h m) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h m))
        from (fermionicAnnihilationComponentL h f m).completion_apply_coe a,
        show fermionicCreationH h g m
            ((fermionicAnnihilationComponentL h f m a : FermionNParticleSpaceAlg h m) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h m))
          = ((fermionicCreationComponentL h g m (fermionicAnnihilationComponentL h f m a) :
              FermionNParticleSpaceAlg h (m + 1)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (m + 1)))
        from (fermionicCreationComponentL h g m).completion_apply_coe
          (fermionicAnnihilationComponentL h f m a)]
    erw [← UniformSpace.Completion.coe_add
          (fermionicAnnihilationComponentL h f (m + 1) (fermionicCreationComponentL h g (m + 1) a))
          (fermionicCreationComponentL h g m (fermionicAnnihilationComponentL h f m a))]
    rw [show fermionicAnnihilationComponentL h f (m + 1) (fermionicCreationComponentL h g (m + 1) a)
          + fermionicCreationComponentL h g m (fermionicAnnihilationComponentL h f m a)
          = (inner (𝕜 := ℂ) f g : ℂ) • a from car_sectorAlg_succ h f g m a]
    exact UniformSpace.Completion.coe_smul (inner (𝕜 := ℂ) f g) a

set_option backward.isDefEq.respectTransparency false in
/-- **Mathlib debt axiom (session 239):** Canonical Anti-Commutation Relations
    on the fermionic Fock space `F_−(h)`.

    **Mathematical content.** For every `f, g ∈ h` and `Ψ ∈ F_−(h)`,
    `{c(f), c†(g)} Ψ = ⟨f, g⟩ · Ψ`. At the sector level this reduces to
    Mathlib's `CliffordAlgebra.contractLeft_ι_mul`
    (`d⌋(ι g · x) + ι g · (d⌋x) = d(g) · x`), which is an identity on the
    exterior algebra. The Fock-space-level lift requires determining which
    branch of `creation`/`annihilation`'s `Memℓp` dite is taken, which in
    turn needs norm bounds on `fermionicCreationComponent`.

    **SOUND, unlike the bosonic CCR (session 651 sweep).** The boson
    `ccr_axiom` was found FALSE this sweep (the unbounded bosonic operators
    escape `lp²`, so their `dite … else 0` breaks the universal identity).
    This fermionic CAR is NOT vulnerable: `fermionicCreationComponent_norm_le`
    and `fermionicAnnihilationComponent_norm_le` (proven, s333/s654) give the
    sharp UNIFORM bound `‖f‖` at every sector — "no factorial loss", because the
    anti-commutator's cross term is *subtracted* (`fermion_car_sector_succ`),
    where the boson commutator's is added. A uniform bound means the image of
    any `Ψ ∈ lp²` stays in `lp²`, so the `dite` always takes its good branch and
    the `else 0` escape that falsifies CCR cannot occur — hence the statement is
    TRUE on all of `F₋(h)`, no domain restriction (contrast the bosonic `ccr`,
    s653, which needs the finite-particle hypothesis).

    **Discharged in session 654** (the s239 `car_axiom` is retired). The proof
    mirrors the bosonic `ccr` (s653) three-layer template — uniform completion
    bound (`fermionic{Creation,Annihilation}H_norm_le`) ⟹ `Memℓp` on all of `lp²`
    (`fermi_{creation,annihilation}_memℓp`) ⟹ sector CAR on the completion
    (`car_sectorH_{zero,succ}`, lifting `car_sectorAlg_*` from `car_sector_graded`)
    ⟹ sector-by-sector assembly.

    **References.** Reed & Simon Vol. II, Ch. X.7 (Fermionic Fock space);
    Bratteli & Robinson Vol. 2, §5.2.3 (CAR as a C*-algebra identity);
    Haag, *Local Quantum Physics*, §II.1. -/
theorem car (f g : h) (Ψ : FermiFockSpace h) :
    annihilation h f (creation h g Ψ) +
    creation h g (annihilation h f Ψ) =
    (inner (𝕜 := ℂ) f g : ℂ) • Ψ := by
  -- session 654: discharged from the sector-level CAR (`car_sectorH_zero/_succ`)
  -- via Memℓp resolution of the four `dite` branches — which hold on ALL of `lp²`
  -- because the fermionic operators are uniformly `‖·‖`-bounded (Pauli exclusion).
  have hcre_mem := fermi_creation_memℓp h g Ψ
  have hcre_eq : creation h g Ψ = ⟨fun n => match n with
      | 0 => (0 : FermionNParticleSpace h 0)
      | k + 1 => fermionicCreationH h g k (Ψ.1 k), hcre_mem⟩ := by
    simp only [creation]; rw [dif_pos hcre_mem]
  have hcre_valS : ∀ k, (creation h g Ψ).1 (k + 1) = fermionicCreationH h g k (Ψ.1 k) :=
    fun k => by rw [hcre_eq]
  have hann_mem := fermi_annihilation_memℓp h f Ψ
  have hann_eq : annihilation h f Ψ
      = ⟨fun n => fermionicAnnihilationH h f n (Ψ.1 (n + 1)), hann_mem⟩ := by
    simp only [annihilation]; rw [dif_pos hann_mem]
  have hann_valS : ∀ n, (annihilation h f Ψ).1 n = fermionicAnnihilationH h f n (Ψ.1 (n + 1)) :=
    fun n => by rw [hann_eq]
  have houter_a_mem := fermi_annihilation_memℓp h f (creation h g Ψ)
  have houter_a_eq : annihilation h f (creation h g Ψ)
      = ⟨fun n => fermionicAnnihilationH h f n ((creation h g Ψ).1 (n + 1)), houter_a_mem⟩ := by
    simp only [annihilation]; rw [dif_pos houter_a_mem]
  have houter_c_mem := fermi_creation_memℓp h g (annihilation h f Ψ)
  have houter_c_eq : creation h g (annihilation h f Ψ) = ⟨fun n => match n with
      | 0 => (0 : FermionNParticleSpace h 0)
      | k + 1 => fermionicCreationH h g k ((annihilation h f Ψ).1 k), houter_c_mem⟩ := by
    simp only [creation]; rw [dif_pos houter_c_mem]
  apply Subtype.ext
  funext n
  show (annihilation h f (creation h g Ψ)).1 n + (creation h g (annihilation h f Ψ)).1 n
      = (inner (𝕜 := ℂ) f g : ℂ) • Ψ.1 n
  rw [houter_a_eq, houter_c_eq]
  match n with
  | 0 =>
    show fermionicAnnihilationH h f 0 ((creation h g Ψ).1 (0 + 1))
        + (0 : FermionNParticleSpace h 0)
        = (inner (𝕜 := ℂ) f g : ℂ) • Ψ.1 0
    rw [add_zero, hcre_valS 0]
    exact car_sectorH_zero h f g (Ψ.1 0)
  | k + 1 =>
    show fermionicAnnihilationH h f (k + 1) ((creation h g Ψ).1 (k + 1 + 1))
        + fermionicCreationH h g k ((annihilation h f Ψ).1 k)
        = (inner (𝕜 := ℂ) f g : ℂ) • Ψ.1 (k + 1)
    rw [hcre_valS (k + 1), hann_valS k]
    exact car_sectorH_succ h f g k (Ψ.1 (k + 1))

open Classical in
set_option backward.isDefEq.respectTransparency false in
/-- Helper: each component of `creation h f Φ` is either 0 (at sector 0, or when the
output is not square-summable) or `fermionicCreationH h f n (Φ.1 n)` at sector n+1.

**Session 329 (Commit 3):** updated to use the Hilbert-completion lift
`fermionicCreationH` instead of the algebraic `fermionicCreationComponent`. -/
private lemma creation_component_eq (f : h) (Φ : FermiFockSpace h) (n : ℕ) :
    (creation h f Φ).1 n =
    if _h_mem : Memℓp (fun n => match n with
      | 0 => (0 : FermionNParticleSpace h 0)
      | n + 1 => fermionicCreationH h f n (Φ.1 n)) 2 then
      (match n with
      | 0 => (0 : FermionNParticleSpace h 0)
      | n + 1 => fermionicCreationH h f n (Φ.1 n))
    else (0 : ↥(lp (fun n => FermionNParticleSpace h n) 2)).1 n := by
  simp only [creation]
  split <;> rfl

set_option backward.isDefEq.respectTransparency false in
/-- **Pauli exclusion: c†(f)² = 0** for fermionic creation.

    This is a direct consequence of `(ι f)² = 0` in the exterior algebra
    (`ExteriorAlgebra.ι_sq_zero`), lifted to the Hilbert-completion type
    via `ContinuousLinearMap.completion_apply_coe`. The algebraic identity
    `fermionicCreationComponentL f (n+1) ∘ fermionicCreationComponentL f n = 0`
    holds, and `(0).completion = 0` extends it to the completion.

    **Session 329 (Commit 3):** the proof now goes through density extension:
    `fermionicCreationH = (fermionicCreationComponentL).completion`, and the
    composition of completions is the completion of the composition. Since
    the algebraic composition is 0 (by Pauli at the algebraic level), the
    completion-typed composition is also 0. -/
theorem pauli_exclusion (f : h) (Ψ : FermiFockSpace h) :
    creation h f (creation h f Ψ) = 0 := by
  -- The key identity is (ι f)² = 0 in the exterior algebra (ExteriorAlgebra.ι_sq_zero).
  -- The creation definition uses dite on Memℓp; we handle both branches.
  -- We prove this by showing all components are zero.
  suffices h_comp : ∀ n, (creation h f (creation h f Ψ)).1 n = 0 by
    apply Subtype.ext; funext m
    change (creation h f (creation h f Ψ)).1 m = (0 : FermiFockSpace h).1 m
    rw [h_comp m]
    rfl
  intro n
  -- Helper: for any Φ, creation gives either 0 or the H-lift applied to Φ.1 n.
  have key : ∀ (Φ : FermiFockSpace h) (n : ℕ),
      (creation h f Φ).1 (n + 1) = 0 ∨
      (creation h f Φ).1 (n + 1) = fermionicCreationH h f n (Φ.1 n) := by
    intro Φ m
    simp only [creation]
    split
    · right; rfl
    · left; rfl
  -- Sector 0: always 0.
  have h_zero : ∀ (Φ : FermiFockSpace h), (creation h f Φ).1 0 = 0 := by
    intro Φ; simp only [creation]; split <;> rfl
  -- Algebraic Pauli at the component level: fermionicCreationComponent f (n+1) (fermionicCreationComponent f n x) = 0.
  have alg_pauli_comp : ∀ (n : ℕ) (x : FermionNParticleSpaceAlg h n),
      fermionicCreationComponent h f (n + 1)
        (fermionicCreationComponent h f n x) = 0 := by
    intro k x
    apply Subtype.ext
    simp only [fermionicCreationComponent, LinearMap.coe_mk, AddHom.coe_mk]
    rw [← mul_assoc, ExteriorAlgebra.ι_sq_zero, zero_mul]
    rfl
  -- Density-extension Pauli at the H-lift level: fermionicCreationH f (n+1) (fermionicCreationH f n y) = 0.
  -- Strategy: induction on `y` via `Completion.induction_on`. On the dense `coe`-image
  -- of the algebraic space, both H-lifts reduce to component maps via
  -- `ContinuousLinearMap.completion_apply_coe`, and the algebraic identity closes the goal.
  have H_pauli : ∀ (n : ℕ) (y : FermionNParticleSpace h n),
      fermionicCreationH h f (n + 1)
        (fermionicCreationH h f n y) = 0 := by
    intro k y
    -- Define the predicate P(y) := composition of H-lifts at y is 0.
    -- We'll show P holds on the dense `coe` image, then extend by closedness.
    have h_continuous : Continuous (fun y : FermionNParticleSpace h k =>
        fermionicCreationH h f (k + 1) (fermionicCreationH h f k y)) :=
      (fermionicCreationH h f (k + 1)).continuous.comp
        (fermionicCreationH h f k).continuous
    refine UniformSpace.Completion.induction_on (p := fun y =>
        fermionicCreationH h f (k + 1) (fermionicCreationH h f k y) = 0) y ?_ ?_
    · -- IsClosed { y | LHS = 0 }: continuous function = constant 0 is closed.
      exact isClosed_eq h_continuous continuous_const
    · -- For coerced x, both H-lifts equal coe-of-component-map.
      intro x
      rw [show fermionicCreationH h f k
              ((x : FermionNParticleSpaceAlg h k) :
                UniformSpace.Completion (FermionNParticleSpaceAlg h k))
          = ((fermionicCreationComponentL h f k x : FermionNParticleSpaceAlg h (k + 1)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (k + 1))) from
        (fermionicCreationComponentL h f k).completion_apply_coe x]
      rw [show fermionicCreationH h f (k + 1)
              ((fermionicCreationComponentL h f k x : FermionNParticleSpaceAlg h (k + 1)) :
                UniformSpace.Completion (FermionNParticleSpaceAlg h (k + 1)))
          = ((fermionicCreationComponentL h f (k + 1)
              (fermionicCreationComponentL h f k x) : FermionNParticleSpaceAlg h (k + 2)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (k + 2))) from
        (fermionicCreationComponentL h f (k + 1)).completion_apply_coe
          (fermionicCreationComponentL h f k x)]
      -- Now reduce the algebraic CLM composition to the component composition,
      -- which is 0 by alg_pauli_comp.
      have h_alg : fermionicCreationComponentL h f (k + 1)
            (fermionicCreationComponentL h f k x) = 0 := by
        change fermionicCreationComponent h f (k + 1)
          (fermionicCreationComponent h f k x) = 0
        exact alg_pauli_comp k x
      rw [h_alg]
      -- Goal: (↑(0 : FermionNParticleSpaceAlg h (k+2)) : Completion ...) = 0.
      exact UniformSpace.Completion.coe_zero
  -- Now combine: (creation (creation Ψ)).1 n = 0.
  match n with
  | 0 => exact h_zero _
  | 1 =>
    rcases key (creation h f Ψ) 0 with h1 | h1
    · exact h1
    · rw [h1, h_zero]; exact map_zero _
  | n + 2 =>
    rcases key (creation h f Ψ) (n + 1) with h1 | h1
    · exact h1
    · rw [h1]
      rcases key Ψ n with h2 | h2
      · rw [h2]; exact map_zero _
      · rw [h2]; exact H_pauli n (Ψ.1 n)

set_option backward.isDefEq.respectTransparency false in
/-- **Annihilation squared is zero:** c(f)² = 0 for fermionic annihilation.

    This is the dual of `pauli_exclusion` (c†(f)² = 0). It follows from
    `CliffordAlgebra.contractLeft_contractLeft`: the square of the interior
    product is zero, d⌋(d⌋x) = 0.

    Physically: you cannot annihilate the same fermion state twice.
    Together with `pauli_exclusion`, this shows that fermionic creation and
    annihilation operators are nilpotent of order 2.

    The proof handles the nested `dite (Memℓp ...)` branching in the same
    way as `pauli_exclusion`: either a branch returns 0 (trivial), or we
    reach the core algebraic identity. -/
theorem annihilation_sq (f : h) (Ψ : FermiFockSpace h) :
    annihilation h f (annihilation h f Ψ) = 0 := by
  -- The key identity is d⌋(d⌋x) = 0 (CliffordAlgebra.contractLeft_contractLeft)
  -- where d = (innerSL ℂ f).toLinearMap.
  -- The annihilation definition uses dite on Memℓp; we handle both branches.
  suffices h_comp : ∀ n, (annihilation h f (annihilation h f Ψ)).1 n = 0 by
    apply Subtype.ext; funext m
    change (annihilation h f (annihilation h f Ψ)).1 m = (0 : FermiFockSpace h).1 m
    rw [h_comp m]; rfl
  intro n
  -- Helper: for any Φ, annihilation at sector n is either 0 or the H-lift applied
  have key : ∀ (Φ : FermiFockSpace h) (k : ℕ),
      (annihilation h f Φ).1 k = 0 ∨
      (annihilation h f Φ).1 k = fermionicAnnihilationH h f k (Φ.1 (k + 1)) := by
    intro Φ k
    simp only [annihilation]
    split
    · right; rfl
    · left; rfl
  -- Algebraic annihilation_sq at the component level: contractLeft squared = 0.
  have alg_ann_sq_comp : ∀ (n : ℕ) (x : FermionNParticleSpaceAlg h (n + 2)),
      fermionicAnnihilationComponent h f n
        (fermionicAnnihilationComponent h f (n + 1) x) = 0 := by
    intro k x
    apply Subtype.ext
    simp only [fermionicAnnihilationComponent, LinearMap.coe_mk, AddHom.coe_mk]
    change CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap)
      (CliffordAlgebra.contractLeft ((innerSL ℂ f).toLinearMap) _) = _
    rw [CliffordAlgebra.contractLeft_contractLeft]
    rfl
  -- Density-extension annihilation_sq at the H-lift level via Completion.induction_on.
  have H_ann_sq : ∀ (n : ℕ) (y : FermionNParticleSpace h (n + 2)),
      fermionicAnnihilationH h f n
        (fermionicAnnihilationH h f (n + 1) y) = 0 := by
    intro k y
    have h_continuous : Continuous (fun y : FermionNParticleSpace h (k + 2) =>
        fermionicAnnihilationH h f k (fermionicAnnihilationH h f (k + 1) y)) :=
      (fermionicAnnihilationH h f k).continuous.comp
        (fermionicAnnihilationH h f (k + 1)).continuous
    refine UniformSpace.Completion.induction_on (p := fun y =>
        fermionicAnnihilationH h f k (fermionicAnnihilationH h f (k + 1) y) = 0) y ?_ ?_
    · exact isClosed_eq h_continuous continuous_const
    · intro x
      rw [show fermionicAnnihilationH h f (k + 1)
              ((x : FermionNParticleSpaceAlg h (k + 2)) :
                UniformSpace.Completion (FermionNParticleSpaceAlg h (k + 2)))
          = ((fermionicAnnihilationComponentL h f (k + 1) x :
                FermionNParticleSpaceAlg h (k + 1)) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h (k + 1))) from
        (fermionicAnnihilationComponentL h f (k + 1)).completion_apply_coe x]
      rw [show fermionicAnnihilationH h f k
              ((fermionicAnnihilationComponentL h f (k + 1) x :
                  FermionNParticleSpaceAlg h (k + 1)) :
                UniformSpace.Completion (FermionNParticleSpaceAlg h (k + 1)))
          = ((fermionicAnnihilationComponentL h f k
              (fermionicAnnihilationComponentL h f (k + 1) x) :
                FermionNParticleSpaceAlg h k) :
              UniformSpace.Completion (FermionNParticleSpaceAlg h k)) from
        (fermionicAnnihilationComponentL h f k).completion_apply_coe
          (fermionicAnnihilationComponentL h f (k + 1) x)]
      have h_alg : fermionicAnnihilationComponentL h f k
            (fermionicAnnihilationComponentL h f (k + 1) x) = 0 := by
        change fermionicAnnihilationComponent h f k
          (fermionicAnnihilationComponent h f (k + 1) x) = 0
        exact alg_ann_sq_comp k x
      rw [h_alg]
      exact UniformSpace.Completion.coe_zero
  -- For annihilation f X at sector n:
  -- either 0, or fermionicAnnihilationH f n (X.1 (n+1))
  -- For X = annihilation f Ψ:
  --   X.1 (n+1) is either 0 or fermionicAnnihilationH f (n+1) (Ψ.1 (n+2))
  rcases key (annihilation h f Ψ) n with h1 | h1
  · exact h1
  · rw [h1]
    rcases key Ψ (n + 1) with h2 | h2
    · rw [h2]; exact map_zero _
    · rw [h2]; exact H_ann_sq n (Ψ.1 (n + 2))

end FermiFockSpace

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry FermiFockSpace.ι_mul_mem_exteriorPower
-- Guards below re-enabled s797 (2026-08-06 audit: the "transitively depends on
-- sorry'd instances" notes had gone stale — the sector instances have been
-- fully proved since the bosonSectorCore/fermionSectorCore constructions and
-- the file carries zero sorry tokens).
assert_no_sorry FermiFockSpace.pauli_exclusion
assert_no_sorry FermiFockSpace.contractLeft_mem_exteriorPower
-- annihilationOnPiTensor_respects proved (session 084+)
assert_no_sorry BoseFockSpace.annihilationOnPiTensor_respects
-- Sector-level CAR identity: purely algebraic, no sorry in proof term
assert_no_sorry FermiFockSpace.car_sector_level
assert_no_sorry FermiFockSpace.car_sector_graded
assert_no_sorry BoseFockSpace.vacuum_norm
assert_no_sorry bosonSym_re_inner_nonneg
assert_no_sorry BoseFockSpace.annihilationComponent_adjoint
assert_no_sorry BoseFockSpace.creation_adjoint
-- FermiFockSpace.car: the s239 `car_axiom` was DISCHARGED to a genuine theorem in
-- session 654 (uniform `‖f‖` bound ⟹ Memℓp on all of `lp²` ⟹ sector CAR lift).
assert_no_sorry FermiFockSpace.car
-- BoseFockSpace.ccr: genuine theorem since s653 (finite-particle domain), replacing
-- the FALSE s239 `ccr_axiom` that s651 removed.
assert_no_sorry BoseFockSpace.ccr
-- s919: the file's last two private axiom families were retired by proof under their
-- own names and statements: `bosonGramPerm_cons_laplace` (via the generic
-- `permSum_cons_laplace`) and the `fermionDualMapExt` quartet (constructed through
-- the conjugate module). Each is sorry-free and rests on the kernel axioms alone.
assert_no_sorry permSum_cons_laplace
assert_pure_kernel permSum_cons_laplace
assert_no_sorry bosonGramPerm_cons_laplace
assert_pure_kernel bosonGramPerm_cons_laplace
assert_no_sorry fermionDualMapExt
assert_pure_kernel fermionDualMapExt
assert_no_sorry fermionDualMapExt_ιMulti
assert_pure_kernel fermionDualMapExt_ιMulti
assert_no_sorry fermionDualMapExt_add
assert_pure_kernel fermionDualMapExt_add
assert_no_sorry fermionDualMapExt_smul
assert_pure_kernel fermionDualMapExt_smul
-- Their headline consumers, pure kernel since the same retirement (the module
-- header states this; these lines make it a build invariant).
assert_pure_kernel BoseFockSpace.creation_adjoint
assert_pure_kernel BoseFockSpace.ccr
assert_pure_kernel FermiFockSpace.car
assert_pure_kernel FermiFockSpace.pauli_exclusion
-- s977: Abstract Segal field operator Φ(f) = a(f) + a†(f) and conjugate momentum
-- Π(f) = -i(a(f) - a†(f)) algebra, vacuum Wightman functions, and commutator CCR.
assert_no_sorry BoseFockSpace.vacuum_hasFiniteParticles
assert_pure_kernel BoseFockSpace.vacuum_hasFiniteParticles
assert_no_sorry BoseFockSpace.creation_preserve_finiteParticles
assert_pure_kernel BoseFockSpace.creation_preserve_finiteParticles
assert_no_sorry BoseFockSpace.annihilation_preserve_finiteParticles
assert_pure_kernel BoseFockSpace.annihilation_preserve_finiteParticles
assert_no_sorry BoseFockSpace.segalField_preserve_finiteParticles
assert_pure_kernel BoseFockSpace.segalField_preserve_finiteParticles
assert_no_sorry BoseFockSpace.creation_zero_left
assert_pure_kernel BoseFockSpace.creation_zero_left
assert_no_sorry BoseFockSpace.creation_add_left
assert_pure_kernel BoseFockSpace.creation_add_left
assert_no_sorry BoseFockSpace.creation_smul_left
assert_pure_kernel BoseFockSpace.creation_smul_left
assert_no_sorry BoseFockSpace.creation_neg_left
assert_pure_kernel BoseFockSpace.creation_neg_left
assert_no_sorry BoseFockSpace.annihilation_zero_left
assert_pure_kernel BoseFockSpace.annihilation_zero_left
assert_no_sorry BoseFockSpace.annihilation_add_left
assert_pure_kernel BoseFockSpace.annihilation_add_left
assert_no_sorry BoseFockSpace.annihilation_smul_left
assert_pure_kernel BoseFockSpace.annihilation_smul_left
assert_no_sorry BoseFockSpace.annihilation_neg_left
assert_pure_kernel BoseFockSpace.annihilation_neg_left
assert_no_sorry BoseFockSpace.segalField_zero
assert_pure_kernel BoseFockSpace.segalField_zero
assert_no_sorry BoseFockSpace.segalField_neg
assert_pure_kernel BoseFockSpace.segalField_neg
assert_no_sorry BoseFockSpace.segalField_add_left
assert_pure_kernel BoseFockSpace.segalField_add_left
assert_no_sorry BoseFockSpace.segalField_smul_real
assert_pure_kernel BoseFockSpace.segalField_smul_real
assert_no_sorry BoseFockSpace.segalField_map_zero
assert_pure_kernel BoseFockSpace.segalField_map_zero
assert_no_sorry BoseFockSpace.segalField_map_add
assert_pure_kernel BoseFockSpace.segalField_map_add
assert_no_sorry BoseFockSpace.segalField_map_smul
assert_pure_kernel BoseFockSpace.segalField_map_smul
assert_no_sorry BoseFockSpace.segalField_map_neg
assert_pure_kernel BoseFockSpace.segalField_map_neg
assert_no_sorry BoseFockSpace.segalField_map_sub
assert_pure_kernel BoseFockSpace.segalField_map_sub
assert_no_sorry BoseFockSpace.segalField_symmetric
assert_pure_kernel BoseFockSpace.segalField_symmetric
assert_no_sorry BoseFockSpace.annihilation_vacuum
assert_pure_kernel BoseFockSpace.annihilation_vacuum
assert_no_sorry BoseFockSpace.segalField_vacuum_vev_zero
assert_pure_kernel BoseFockSpace.segalField_vacuum_vev_zero
assert_no_sorry BoseFockSpace.segalField_twoPoint_vacuum
assert_pure_kernel BoseFockSpace.segalField_twoPoint_vacuum
assert_no_sorry BoseFockSpace.segalField_vacuum_inner_eq
assert_pure_kernel BoseFockSpace.segalField_vacuum_inner_eq
assert_no_sorry BoseFockSpace.segalField_vacuum_norm_sq
assert_pure_kernel BoseFockSpace.segalField_vacuum_norm_sq
assert_no_sorry BoseFockSpace.segalField_vacuum_norm
assert_pure_kernel BoseFockSpace.segalField_vacuum_norm
assert_no_sorry BoseFockSpace.creation_comm
assert_pure_kernel BoseFockSpace.creation_comm
assert_no_sorry BoseFockSpace.annihilation_comm
assert_pure_kernel BoseFockSpace.annihilation_comm
assert_no_sorry BoseFockSpace.segalField_commutator
assert_pure_kernel BoseFockSpace.segalField_commutator
assert_no_sorry BoseFockSpace.segalField_comm_of_inner_eq
assert_pure_kernel BoseFockSpace.segalField_comm_of_inner_eq
assert_no_sorry BoseFockSpace.segalField_noncomm_of_inner_ne
assert_pure_kernel BoseFockSpace.segalField_noncomm_of_inner_ne
assert_no_sorry BoseFockSpace.segalField_noncomm_I_smul
assert_pure_kernel BoseFockSpace.segalField_noncomm_I_smul
assert_no_sorry BoseFockSpace.conjugateMomentum_eq_segalField_I_smul
assert_pure_kernel BoseFockSpace.conjugateMomentum_eq_segalField_I_smul
assert_no_sorry BoseFockSpace.conjugateMomentum_preserve_finiteParticles
assert_pure_kernel BoseFockSpace.conjugateMomentum_preserve_finiteParticles
assert_no_sorry BoseFockSpace.conjugateMomentum_symmetric
assert_pure_kernel BoseFockSpace.conjugateMomentum_symmetric
assert_no_sorry BoseFockSpace.segalField_conjugateMomentum_commutator
assert_pure_kernel BoseFockSpace.segalField_conjugateMomentum_commutator
end PhysProof
-- ============================================================


namespace PhysProof.BoseFockSpace

/-- Completed symmetric pure tensors have the full Gram-permanent inner product.
    This exposes the existing algebraic identity through the isometric completion. -/
theorem inner_pureTensor (h : Type*) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] [CompleteSpace h] (n : ℕ) (v w : Fin n → h) :
    inner ℂ (pureTensor h n v) (pureTensor h n w) =
      ∑ σ : Equiv.Perm (Fin n), ∏ i, inner ℂ (v i) (w (σ i)) := by
  change inner ℂ
    (UniformSpace.Completion.coe' (α := BosonNParticleSpaceAlg h n)
      (SymmetricPower.tprod ℂ v))
    (UniformSpace.Completion.coe' (α := BosonNParticleSpaceAlg h n)
      (SymmetricPower.tprod ℂ w)) = _
  exact (UniformSpace.Completion.inner_coe (𝕜 := ℂ) (E := BosonNParticleSpaceAlg h n)
    (SymmetricPower.tprod ℂ v) (SymmetricPower.tprod ℂ w)).trans
      ((BosonNParticleSpaceAlg.inner_eq h n _ _).trans
        (bosonSectorInner_tprod_tprod h n v w))

assert_pure_kernel inner_pureTensor
end PhysProof.BoseFockSpace
