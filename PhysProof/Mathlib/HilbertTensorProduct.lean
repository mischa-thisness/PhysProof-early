/- @dashboard
id: hilbert_tensor_product
label: Hilbert Tensor Product (n-Particle Sector Completion)
phase: 0
difficulty: medium
blocks: fock
blockedBy:
desc: Hilbert tensor product via UniformSpace.Completion — the correct Hilbert-space structure for n-particle FockSpace sectors (Reed-Simon Vol. II, Ch. X.7). Since session 328, FockSpace's public BosonNParticleSpace / FermionNParticleSpace are defined as these completions of the algebraic BosonNParticleSpaceAlg (Sym[ℂ]^n h) / FermionNParticleSpaceAlg (⋀[ℂ]^n h).
relevance: FockSpace.lean defines BosonNParticleSpace h n as HilbertSymmetricPower (BosonNParticleSpaceAlg h n) and FermionNParticleSpace h n as HilbertExteriorPower (FermionNParticleSpaceAlg h n) (session 328), and their CompleteSpace instances are inferInstanceAs over this module's. The two sorry'd instCompleteSpace instances this module once cited (FockSpace.lean:1418 and :2113) asserted completeness of the algebraic powers; session 329 deleted them as false statements, so they were removed, not proved. Generic: given any type with a UniformSpace instance (provided downstream by FockSpace via its InnerProductSpace.Core structure), UniformSpace.Completion yields CompleteSpace via inferInstance — no axioms required.
diffRationale: Infrastructure module. Zero sorrys. Zero axioms. Pure re-export of UniformSpace.Completion under domain-specific names.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Tensor_product_of_Hilbert_spaces
links:
  - Tensor product of Hilbert spaces (Wikipedia) | https://en.wikipedia.org/wiki/Tensor_product_of_Hilbert_spaces | wiki
  - Reed Simon Vol II | https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics | book
  - UniformSpace.Completion (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/UniformSpace/Completion.html | doc
  - Bohm 2023: Beyond trace class — tensor products of Hilbert spaces and operator ideals in quantum physics | https://arxiv.org/abs/2308.04627 | paper
---
# Hilbert Tensor Product Module

## Purpose

The n-particle sectors of a Bose/Fermi Fock space are traditionally defined
(Reed & Simon Vol. II, Ch. X.7) as the **Hilbert completion** of the algebraic
symmetric (resp. exterior) tensor power, equipped with the natural
Gram-permanent (resp. Gram-determinant) inner product.

The algebraic `Sym[ℂ]^n h` and `⋀[ℂ]^n h` (used in
`PhysProof/Physics/QFT/FreeField/FockSpace.lean` as `BosonNParticleSpaceAlg` /
`FermionNParticleSpaceAlg`) are NOT complete metric
spaces when `h` is infinite-dimensional (the canonical application:
`h = L²(ℝ³, dΩ_m)` in `ScalarField.lean`). Completeness only holds in
the Hilbert-completion sense.

This module introduces `HilbertSymmetricPower` / `HilbertExteriorPower`,
the Hilbert-completion wrappers. Their `CompleteSpace` instance follows
from `UniformSpace.Completion.completeSpace` — a real Mathlib lemma, no
axioms. They are parameterised over a `UniformSpace` argument because the
algebraic symmetric/exterior power only carries a uniform structure via
the `InnerProductSpace.Core` constructed in `FockSpace.lean`; that
`UniformSpace` is synthesised at the use-site.

## Status

The refactor this module was written for landed in sessions 328-329.
`FockSpace.lean` defines

- `BosonNParticleSpace h n := HilbertSymmetricPower (BosonNParticleSpaceAlg h n)`
- `FermionNParticleSpace h n := HilbertExteriorPower (FermionNParticleSpaceAlg h n)`

where `BosonNParticleSpaceAlg h n` is `Sym[ℂ]^n h` and
`FermionNParticleSpaceAlg h n` is `↥(⋀[ℂ]^n h)`. Their `CompleteSpace`
instances (`BosonNParticleSpace.instCompleteSpace`,
`FermionNParticleSpace.instCompleteSpace`) are `inferInstanceAs` over
`HilbertSymmetricPower.instCompleteSpace` and
`HilbertExteriorPower.instCompleteSpace` below.

The two sorry'd instances this section used to cite (`FockSpace.lean:1418`
and `:2113`, then named `BosonNParticleSpace.instCompleteSpace` /
`FermionNParticleSpace.instCompleteSpace`) asserted completeness of the
algebraic powers. Session 328 renamed them to `*Alg.instCompleteSpace`, and
session 329 (commit a737aaf76) deleted them as false statements; they were
not proved. The current instances of the same names live on the completions.

The `CompleteSpace` instances in this module are real proofs (not sorries,
not axiom-discharges).
-/

/- NARRATIVE
This module builds the correct mathematical home for the n-particle states of a quantum Fock space: when you have a quantum field with infinitely many possible modes, the naive algebraic tensor power of single-particle states is not a complete space, so limits of physically reasonable sequences can fall outside it; the standard cure, going back to Reed and Simon's Methods of Modern Mathematical Physics Vol. II Ch. X.7, is to take the Hilbert completion. The file introduces two type-level wrappers, HilbertSymmetricPower (bosonic) and HilbertExteriorPower (fermionic), each defined as UniformSpace.Completion of an arbitrary uniform space, and equips them with instances HilbertSymmetricPower.instCompleteSpace, instNormedAddCommGroup, and instInnerProductSpace (and the exterior analogues), every one delegated to a genuine Mathlib lemma such as UniformSpace.Completion.completeSpace via inferInstance. It follows Reed-Simon, Bratteli-Robinson Vol. II §5.2.1, and Folland §4.2. The empirical through-line is indirect: these completed sectors are the spaces on which the free scalar field L²(ℝ³, dΩ_m) and its Fock tower are eventually built, the arena of particle counting. On scope: the file contains zero proof-term sorrys and declares no axioms. Since sessions 328-329, FockSpace.lean defines its public n-particle sectors BosonNParticleSpace and FermionNParticleSpace as these completions and takes their CompleteSpace instances from this file; the earlier sorry'd instances, which asserted completeness of the algebraic powers, were deleted as false, not proved.
-/

/- PLAIN
Think of the rational numbers as a ruler with invisible pinholes: you can write a sequence of fractions creeping toward the square root of two, yet that limit point itself is missing, so the ruler has gaps. This file does the same gap-filling for the space of many-particle quantum states, taking the rough algebraic version and forming its **completion** — adding the missing limit points so that every convergent sequence of states actually lands somewhere solid. It wraps that completed space under two names, one for boson-like and one for fermion-like states (the two filled tracks), and certifies each is now gap-free with off-the-shelf machinery. Downstream, the Fock-space code now builds its many-particle sectors on exactly these completed spaces.
confidence: 70
breaks: The two tracks look identical, hiding the bosonic-symmetric versus fermionic-antisymmetric inner-product difference, and the ruler image drops that this module is only a wrapper certifying completeness, not the symmetry structure itself.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="22" x2="50" y2="22" stroke="var(--text2)"/>
  <circle cx="14" cy="22" r="2" stroke="var(--text2)"/>
  <circle cx="26" cy="22" r="1.6" stroke="var(--text2)"/>
  <circle cx="36" cy="22" r="1.2" stroke="var(--text2)"/>
  <circle cx="50" cy="22" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="8" y1="40" x2="50" y2="40" stroke="var(--text2)"/>
  <circle cx="14" cy="40" r="2" stroke="var(--text2)"/>
  <circle cx="26" cy="40" r="1.6" stroke="var(--text2)"/>
  <circle cx="36" cy="40" r="1.2" stroke="var(--text2)"/>
  <circle cx="50" cy="40" r="3.4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/-
  # Hilbert Tensor Product

  Implements the Hilbert tensor product / Hilbert symmetric power / Hilbert
  exterior power via `UniformSpace.Completion`, the canonical construction
  from Reed-Simon Vol. II, Ch. X.7.

  ## Mathlib chain

  Given a normed space `E` over `ℂ`:

  1. `UniformSpace E`            — from `PseudoMetricSpace.toUniformSpace`.
  2. `UniformSpace.Completion E` — Mathlib: the Hausdorff completion.
  3. `CompleteSpace (Completion E)` — `Completion.completeSpace`.
  4. `NormedAddCommGroup (Completion E)` — `Completion.normedAddCommGroup`.
  5. `InnerProductSpace ℂ (Completion E)` — `Completion.innerProductSpace`
     (if `E` has `InnerProductSpace`).

  All five are REAL Mathlib lemmas. Since session 328, `FockSpace.lean`
  connects its `InnerProductSpace.Core` on `Sym[ℂ]^n h` and `⋀[ℂ]^n h`
  to this machinery.

  ## References

  * Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II, Ch. X.7.
  * Bratteli & Robinson, *Operator Algebras and Quantum Statistical Mechanics*
    Vol. II, §5.2.1.
  * Folland, *Quantum Field Theory: A Tourist Guide for Mathematicians*, §4.2.
-/

import Mathlib.Topology.UniformSpace.Completion
import Mathlib.Analysis.Normed.Module.Completion
import Mathlib.Analysis.InnerProductSpace.Completion

noncomputable section

namespace PhysProof.Mathlib

universe u

/-! ## Hilbert Symmetric Power (abstract)

A type-level wrapper around `UniformSpace.Completion`. Specialising it to
`Sym[ℂ]^n h` (with the FockSpace-side `UniformSpace` instance) gives the
n-particle bosonic Hilbert sector. -/

/-- The **Hilbert symmetric power** of a uniform space `S` (semantically:
    the algebraic symmetric tensor power `S = Sym[ℂ]^n h`, carrying the
    uniform structure induced from `h`'s inner-product-space structure
    via `InnerProductSpace.Core.toNormedAddCommGroup`).

    Defined as `UniformSpace.Completion S`, this is always a `CompleteSpace`
    (by `UniformSpace.Completion.completeSpace`). When the input carries an
    `InnerProductSpace ℂ` structure, the completion inherits one
    automatically via `UniformSpace.Completion.innerProductSpace`.

    **Specialisation in FockSpace.** In `FockSpace.lean`,
    `BosonNParticleSpaceAlg h n` (that is, `Sym[ℂ]^n h`) carries a
    `NormedAddCommGroup` structure (from `bosonSectorCore h n` via
    `InnerProductSpace.Core.toNormedAddCommGroup`), which induces a
    `UniformSpace` instance, and `BosonNParticleSpace h n` is defined as
    `HilbertSymmetricPower (BosonNParticleSpaceAlg h n)`, the Reed-Simon
    n-particle bosonic sector.

    **Reference.** Reed & Simon Vol. II, Ch. X.7 (definition of
    `F_+^n(h)` as the completion of the algebraic symmetric tensor power). -/
def HilbertSymmetricPower (S : Type u) [UniformSpace S] : Type u :=
  UniformSpace.Completion S

instance HilbertSymmetricPower.instUniformSpace
    (S : Type u) [UniformSpace S] :
    UniformSpace (HilbertSymmetricPower S) :=
  show UniformSpace (UniformSpace.Completion S) from inferInstance

/-- **The main `CompleteSpace` instance.** Follows immediately from
    `UniformSpace.Completion.completeSpace`. Real Mathlib lemma, no sorry,
    no axiom. `BosonNParticleSpace.instCompleteSpace` in `FockSpace.lean`
    is `inferInstanceAs` over this instance. -/
instance HilbertSymmetricPower.instCompleteSpace
    (S : Type u) [UniformSpace S] :
    CompleteSpace (HilbertSymmetricPower S) :=
  show CompleteSpace (UniformSpace.Completion S) from inferInstance

/-- The Hilbert symmetric power inherits a `NormedAddCommGroup` from the
    base uniform space whenever the base is a `SeminormedAddCommGroup`.

    This is what lets us continue to reason about norms / inner products
    on the completion downstream. -/
instance HilbertSymmetricPower.instNormedAddCommGroup
    (S : Type u) [SeminormedAddCommGroup S] :
    NormedAddCommGroup (HilbertSymmetricPower S) :=
  show NormedAddCommGroup (UniformSpace.Completion S) from inferInstance

/-- The Hilbert symmetric power inherits an `InnerProductSpace` from the
    base whenever the base is an `InnerProductSpace ℂ`. This is the
    correct inner product for the Hilbert completion of an inner product
    space (Reed-Simon Vol. II Ch. X.7, "inner product extended continuously
    from the dense algebraic subspace"). -/
instance HilbertSymmetricPower.instInnerProductSpace
    (S : Type u) [SeminormedAddCommGroup S] [InnerProductSpace ℂ S] :
    InnerProductSpace ℂ (HilbertSymmetricPower S) :=
  show InnerProductSpace ℂ (UniformSpace.Completion S) from inferInstance

/-! ## Hilbert Exterior Power (abstract)

Fermionic analogue. -/

/-- The **Hilbert exterior power** of a uniform space `E`
    (semantically: the algebraic exterior power `E = ↥(⋀[ℂ]^n h)` with
    its FockSpace-side uniform structure).

    Defined as `UniformSpace.Completion E`, this is always a `CompleteSpace`.
    Reference: Reed & Simon Vol. II, Ch. X.7 (fermionic n-particle sector
    = completion of algebraic exterior power). -/
def HilbertExteriorPower (E : Type u) [UniformSpace E] : Type u :=
  UniformSpace.Completion E

instance HilbertExteriorPower.instUniformSpace
    (E : Type u) [UniformSpace E] :
    UniformSpace (HilbertExteriorPower E) :=
  show UniformSpace (UniformSpace.Completion E) from inferInstance

/-- **`CompleteSpace`** for the Hilbert exterior power. Real proof via
    `UniformSpace.Completion.completeSpace`. `FermionNParticleSpace.instCompleteSpace`
    in `FockSpace.lean` is `inferInstanceAs` over this instance. -/
instance HilbertExteriorPower.instCompleteSpace
    (E : Type u) [UniformSpace E] :
    CompleteSpace (HilbertExteriorPower E) :=
  show CompleteSpace (UniformSpace.Completion E) from inferInstance

instance HilbertExteriorPower.instNormedAddCommGroup
    (E : Type u) [SeminormedAddCommGroup E] :
    NormedAddCommGroup (HilbertExteriorPower E) :=
  show NormedAddCommGroup (UniformSpace.Completion E) from inferInstance

instance HilbertExteriorPower.instInnerProductSpace
    (E : Type u) [SeminormedAddCommGroup E] [InnerProductSpace ℂ E] :
    InnerProductSpace ℂ (HilbertExteriorPower E) :=
  show InnerProductSpace ℂ (UniformSpace.Completion E) from inferInstance

/-! ## Tests -/

section Tests

/-- On any uniform space we get `CompleteSpace` for free via Mathlib. -/
example (S : Type) [UniformSpace S] : CompleteSpace (HilbertSymmetricPower S) :=
  inferInstance

example (S : Type) [UniformSpace S] : CompleteSpace (HilbertExteriorPower S) :=
  inferInstance

/-- On a seminormed space we additionally get a NormedAddCommGroup on the
    completion. -/
example (S : Type) [SeminormedAddCommGroup S] :
    NormedAddCommGroup (HilbertSymmetricPower S) := inferInstance

/-- On an inner product space we get an InnerProductSpace on the completion. -/
example (S : Type) [SeminormedAddCommGroup S] [InnerProductSpace ℂ S] :
    InnerProductSpace ℂ (HilbertSymmetricPower S) := inferInstance

#check @HilbertSymmetricPower.instCompleteSpace
#check @HilbertExteriorPower.instCompleteSpace
#check @HilbertSymmetricPower.instInnerProductSpace
#check @HilbertExteriorPower.instInnerProductSpace

end Tests

end PhysProof.Mathlib
