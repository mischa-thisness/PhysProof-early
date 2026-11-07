/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

Ported from AxiomMath/Stacks (`https://github.com/AxiomMath/Stacks`, Apache-2.0 license)
at commit `f8e70c5dd04bfabcb423d5e325461f527c85a5d6`:
- `StacksCore/Algebra/Homology/HomologicalBicomplex.lean` (Stacks Tags 012Y, 0G6B, 0G6A)
- `StacksCore/Algebra/Homology/SpectralSequence/Basic.lean` (Stacks Tag 011N)
- `StacksCore/CategoryTheory/Subobject/Limits.lean` (Subobject image composition lemmas)
- `StacksCore/Algebra/Homology/ExactCouple.lean` (Stacks Tags 011Q, 011R)
-/

/- @dashboard
id: stacks_core_spectral_sequence
label: StacksCore Double Complexes, Spectral Sequences & Derived Exact Couples
phase: 1
difficulty: hard
blocks:
blockedBy: phys_tag_attribute, assert_pure_kernel
desc: Pure-kernel port of AxiomMath/Stacks StacksCore homological algebra bricks
  (Tags 012Y, 0G6B, 0G6A, 011N, 011Q, 011R) for double complexes and exact couples.
relevance: Complements PhysProof's CechSetCohomology and SheafOfSorries with abelian
  double complexes, spectral sequence pages, and Massey's derived exact couple functor.
ref: PhysProof/CategoryTheory/CechSetCohomology.lean, PhysProof/Util/PhysTagAttribute.lean
links:
  - Stacks Project, Tag 012Y: Double complexes | https://stacks.math.columbia.edu/tag/012Y | doc
  - Stacks Project, Tag 011N: Spectral sequences | https://stacks.math.columbia.edu/tag/011N | doc
  - Stacks Project, Tag 011Q: Exact couples | https://stacks.math.columbia.edu/tag/011Q | doc
  - Stacks Project, Tag 011R: Derived exact couple | https://stacks.math.columbia.edu/tag/011R | doc
  - Axiom Math 2026: Stacks Project in Lean | https://github.com/AxiomMath/Stacks | code
integrity: 100
findings: 0
contagion: 0
---
# StacksCore Double Complexes, Spectral Sequences & Derived Exact Couples

Pure-kernel port of `AxiomMath/Stacks` (`StacksCore/Algebra/Homology/*`) to
Lean `v4.36.0-rc2`, providing `DoubleComplex ≃ HomologicalComplex₂`, ungraded
spectral sequences (`Stacks 011N`), and exact couples with their derived-couple
endofunctor (`Stacks 011Q`, `011R`).
-/

/- NARRATIVE
In both mathematical physics (BRST–anti-BRST gauge bicomplexes, Čech-de Rham
double complexes) and PhysProof's metatheoretic sheaf of local-to-global proof
obstructions (`SheafOfSorries.lean`, `CechSetCohomology.lean`), spectral
sequences arise either from a double complex or from Massey's exact couple
triangle `A →α A →g E →f A`. This module ports the core homological algebra
bricks from Axiom Math's `StacksCore/Algebra/Homology` library into PhysProof on
Lean `v4.36.0-rc2` under the Apache-2.0 license:
1. **Stacks 012Y (`DoubleComplex` & `DoubleComplex.equivHomologicalComplex₂`):**
   defines a `ℤ × ℤ`-graded double complex `(X p q, d₁, d₂)` with `d₁ ∘ d₁ = 0`,
   `d₂ ∘ d₂ = 0`, and commuting squares `d₂ ∘ d₁ = d₁ ∘ d₂`, and constructs the
   explicit bijection with Mathlib's complex-of-complexes
   `HomologicalComplex₂ C (up ℤ) (up ℤ)`.
2. **Stacks 011N (`Ungraded` Spectral Sequences):** specializes Mathlib's
   `CategoryTheory.SpectralSequence` to the ungraded shape `ComplexShape.refl Unit`,
   providing `(E_r, d_r)` with `d_r ∘ d_r = 0`, `homologyIso : H(E_r) ≅ E_{r+1}`,
   and functorial page transition compatibility `Hom.homologyMap_comm`.
3. **Stacks 011Q & 011R (`ExactCouple`, `derived`, `derivedFunctor`):** formalizes
   exact couples `(A, E, α, f, g)` in an arbitrary abelian category `C`, proves
   the subobject identities `Ker d = f⁻¹(Ker g) = f⁻¹(Im α)` and
   `Im d = g(Im f) = g(Ker α)` for `d = g ∘ f`, constructs the derived exact
   couple `(Im α, Ker d / Im d, α', f', g')` using Mathlib's diagram-chase
   refinements (`ShortComplex.exact_iff_exact_up_to_refinements`) without
   pseudoelements, and packages derivation into the endofunctor
   `derivedFunctor : ExactCouple C ⥤ ExactCouple C`.
Every declaration in this module is tagged `@[phys_tier core]` and verified
pure-kernel by `verify_phys_tier_core` and `assert_pure_kernel`.
-/

/- PLAIN
Picture a two-way ledger grid (**DoubleComplex**) where every row step and every
column step square to zero, alongside a three-corner gear triangle `A → A → E → A`
(**ExactCouple**) where the output of each gear is the exact dead-zone of the next.
Turning the crank once on the gear triangle compresses `A` to its image `Im α` and
replaces `E` by the surviving cohomology `Ker d / Im d`, producing a brand-new exact
gear triangle (**derived**)—the engine that generates page after page of a spectral
sequence.
confidence: 88
breaks: The gear metaphor does not show that exactness of the derived couple
  (`exact_α'`, `exact_g'`, `exact_f'`) is proved in an arbitrary abelian category
  via epimorphic refinements (`exact_up_to_refinements`) rather than elements.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6"
  stroke-linecap="round" stroke-linejoin="round">
  <circle cx="24" cy="24" r="6" stroke="var(--green)"/>
  <circle cx="56" cy="24" r="6" stroke="var(--green)"/>
  <circle cx="40" cy="56" r="7" stroke="var(--amber)"/>
  <line x1="30" y1="24" x2="50" y2="24" stroke="var(--green)"/>
  <polyline points="46,21 50,24 46,27" stroke="var(--green)"/>
  <line x1="53" y1="30" x2="44" y2="50" stroke="var(--text2)"/>
  <polyline points="43,45 44,50 48,47" stroke="var(--text2)"/>
  <line x1="36" y1="50" x2="27" y2="30" stroke="var(--text2)"/>
  <polyline points="26,35 27,30 31,33" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
CODE: Axiom Math, "Stacks Project in Lean — StacksCore/Algebra/Homology" (2026)
  url: https://github.com/AxiomMath/Stacks
  "Upstream Apache-2.0 formalization of Stacks tags 012Y, 011N, 011Q, 011R"

ONLINE: The Stacks Project Authors, "The Stacks Project, Chapter 12: Homological Algebra" (2026)
  url: https://stacks.math.columbia.edu/browse
  "Tags 012Y (Double complexes), 011N (Spectral sequences), 011Q (Exact couples), 011R (Derived)"

PAPER: Massey, "Exact Couples in Algebraic Topology (Parts I and II)", Ann. of Math. 56 (1952)
  doi: 10.2307/1969795
  "Foundational construction of the derived exact couple and its associated spectral sequence"
-/

import Mathlib.Algebra.Homology.HomologicalBicomplex
import Mathlib.Algebra.Homology.SpectralSequence.Basic
import Mathlib.CategoryTheory.Abelian.Exact
import Mathlib.CategoryTheory.Abelian.Refinements
import Mathlib.CategoryTheory.Balanced
import Mathlib.CategoryTheory.Subobject.Limits
import PhysProof.Util.PhysTagAttribute
import PhysProof.Linter

/-! # Double Complexes, Spectral Sequences, and Derived Exact Couples (`StacksCore` Port)

This module ports three foundational homological algebra files from `AxiomMath/Stacks`
(`StacksCore/Algebra/Homology/*`) to Lean `v4.36.0-rc2`:
1. `DoubleComplex` and its bijection with `HomologicalComplex₂ C (up ℤ) (up ℤ)` (Stacks `012Y`),
2. `Ungraded` spectral sequences in an abelian category (Stacks `011N`), and
3. `ExactCouple`, the subobject identities for `Ker d` and `Im d`, the derived exact couple
   `ExactCouple.derived`, and the endofunctor `ExactCouple.derivedFunctor` (Stacks `011Q`, `011R`).
-/

open CategoryTheory Limits Category Preadditive ComplexShape

namespace PhysProof.CategoryTheory.StacksCoreSpectralSequence

/-! ## 1. Double Complexes & Bicomplex Equivalence (Stacks 012Y, 0G6B, 0G6A) -/

add_to_phys_tag "012Y" "complex of complexes" HomologicalComplex₂
add_to_lit_ref STACKS "012Y" "complex of complexes" HomologicalComplex₂

add_to_phys_tag "012Y" "rule (1) d₁ ∘ d₁ = 0" HomologicalComplex₂.d_f_comp_d_f
add_to_lit_ref STACKS "012Y" "rule (1) d₁ ∘ d₁ = 0" HomologicalComplex₂.d_f_comp_d_f

add_to_phys_tag "012Y" "rule (3) squares commute" HomologicalComplex₂.d_comm
add_to_lit_ref STACKS "012Y" "rule (3) squares commute" HomologicalComplex₂.d_comm

add_to_phys_tag "0G6B" "outer index p" HomologicalComplex₂
add_to_lit_ref STACKS "0G6B" "outer index p" HomologicalComplex₂

add_to_phys_tag "0G6A" "outer index q flip" HomologicalComplex₂.flip
add_to_lit_ref STACKS "0G6A" "outer index q flip" HomologicalComplex₂.flip

section DoubleComplex

variable {C : Type*} [Category* C] [HasZeroMorphisms C]

/-- **Stacks 012Y.** A double complex: a `ℤ × ℤ`-indexed family of objects with a horizontal and
a vertical differential, such that `d₁ ∘ d₁ = 0`, `d₂ ∘ d₂ = 0` and the squares commute.

Ported from `StacksCore/Algebra/Homology/HomologicalBicomplex.lean` (Apache-2.0). -/
@[phys_tier core "double complex",
  phys_tag "012Y" "double complex structure",
  lit_ref STACKS "012Y" "double complex structure",
  lit_ref SGA "4 XVII 0.4" "case |I| = 2"]
structure DoubleComplex (C : Type*) [Category* C] [HasZeroMorphisms C] where
  /-- The object in bidegree `(p, q)`. -/
  X : ℤ → ℤ → C
  /-- The horizontal differential `d₁^{p, q} : A^{p, q} → A^{p + 1, q}`. -/
  d₁ (p q : ℤ) : X p q ⟶ X (p + 1) q
  /-- The vertical differential `d₂^{p, q} : A^{p, q} → A^{p, q + 1}`. -/
  d₂ (p q : ℤ) : X p q ⟶ X p (q + 1)
  /-- Rule (1): `d₁^{p + 1, q} ∘ d₁^{p, q} = 0`. -/
  d₁_comp_d₁ (p q : ℤ) : d₁ p q ≫ d₁ (p + 1) q = 0 := by cat_disch
  /-- Rule (2): `d₂^{p, q + 1} ∘ d₂^{p, q} = 0`. -/
  d₂_comp_d₂ (p q : ℤ) : d₂ p q ≫ d₂ p (q + 1) = 0 := by cat_disch
  /-- Rule (3): `d₁^{p, q + 1} ∘ d₂^{p, q} = d₂^{p + 1, q} ∘ d₁^{p, q}`. -/
  comm (p q : ℤ) : d₂ p q ≫ d₁ p (q + 1) = d₁ p q ≫ d₂ (p + 1) q := by cat_disch

namespace DoubleComplex

variable (A : DoubleComplex C)

/-- The bicomplex of a double complex. The columns and the outer complex are `CochainComplex.of`,
which extends `d₂` and the horizontal differential by zero away from adjacent degrees; the
horizontal differential `d p (p + 1)` is `CochainComplex.ofHom` with components `d₁ p`. -/
@[implicit_reducible, phys_tier core "to bicomplex"]
def toHomologicalComplex₂ : HomologicalComplex₂ C (up ℤ) (up ℤ) :=
  CochainComplex.of (fun p => CochainComplex.of (A.X p) (A.d₂ p) (A.d₂_comp_d₂ p))
    (fun p => CochainComplex.ofHom (A.d₁ p) fun q => by
      simpa [CochainComplex.of_d] using (A.comm p q).symm)
    fun p => by
      ext q
      simpa using A.d₁_comp_d₁ p q

/-- The bicomplex of a double complex has the same objects. -/
@[simp, phys_tier core]
lemma toHomologicalComplex₂_X_X (p q : ℤ) : (A.toHomologicalComplex₂.X p).X q = A.X p q := rfl

/-- The columns of the bicomplex of a double complex have differential `d₂`. -/
@[simp, phys_tier core]
lemma toHomologicalComplex₂_X_d (p q : ℤ) :
    (A.toHomologicalComplex₂.X p).d q (q + 1) = A.d₂ p q := by
  simp [toHomologicalComplex₂, CochainComplex.of_d]

/-- The horizontal differential of the bicomplex of a double complex has components `d₁`. -/
@[simp, phys_tier core]
lemma toHomologicalComplex₂_d_f (p q : ℤ) :
    (A.toHomologicalComplex₂.d p (p + 1)).f q = A.d₁ p q := by
  simp [toHomologicalComplex₂, CochainComplex.of_d]

end DoubleComplex

/-- The double complex of a bicomplex: its objects, the components of its differential, and the
differentials of its columns. -/
@[implicit_reducible, simps, phys_tier core "from bicomplex"]
def toDoubleComplex (K : HomologicalComplex₂ C (up ℤ) (up ℤ)) : DoubleComplex C where
  X p q := (K.X p).X q
  d₁ p q := (K.d p (p + 1)).f q
  d₂ p q := (K.X p).d q (q + 1)
  d₁_comp_d₁ _ _ := K.d_f_comp_d_f _ _ _ _
  d₂_comp_d₂ p _ := (K.X p).d_comp_d _ _ _
  comm _ _ := (K.d_comm _ _ _ _).symm

/-- **Stacks 012Y**, identified with Mathlib: double complexes are exactly the bicomplexes
`HomologicalComplex₂ C (up ℤ) (up ℤ)`, over any category with zero morphisms. -/
@[simps,
  phys_tier core "bicomplex equivalence",
  phys_tag "012Y" "bijection with bicomplex",
  lit_ref STACKS "012Y" "bijection with bicomplex"]
def DoubleComplex.equivHomologicalComplex₂ (C : Type*) [Category* C] [HasZeroMorphisms C] :
    DoubleComplex C ≃ HomologicalComplex₂ C (up ℤ) (up ℤ) where
  toFun := DoubleComplex.toHomologicalComplex₂
  invFun := toDoubleComplex
  left_inv A := by
    rcases A with ⟨X, d₁, d₂, -, -, -⟩
    simp [toDoubleComplex, DoubleComplex.toHomologicalComplex₂]
  right_inv K := by
    refine HomologicalComplex.ext (funext fun p => HomologicalComplex.ext rfl fun q q' hqq' => ?_)
      fun p p' hpp' => ?_
    · obtain rfl : q + 1 = q' := hqq'
      simp
    · obtain rfl : p + 1 = p' := hpp'
      ext; simp

end DoubleComplex

/-! ## 2. Ungraded Spectral Sequences (Stacks 011N) -/

add_to_phys_tag "011N" "(1) spectral sequence" CategoryTheory.SpectralSequence
add_to_lit_ref STACKS "011N" "(1) spectral sequence" CategoryTheory.SpectralSequence

add_to_phys_tag "011N" "(2) morphism of pages" CategoryTheory.SpectralSequence.Hom
add_to_lit_ref STACKS "011N" "(2) morphism of pages" CategoryTheory.SpectralSequence.Hom

section UngradedSpectralSequence

variable (C : Type*) [Category* C] [Abelian C] (r₀ : ℤ)

/-- **Stacks 011N (1).** Stacks' ungraded spectral sequences `(E_r, d_r)_{r ≥ r₀}` in `C`:
`E_r ∈ C`, `d_r : E_r → E_r` with `d_r ∘ d_r = 0`, and `E_{r+1} ≅ Ker(d_r)/Im(d_r)`.
This is Mathlib's `SpectralSequence` for the shape `ComplexShape.refl Unit` on every page.

Ported from `StacksCore/Algebra/Homology/SpectralSequence/Basic.lean` (Apache-2.0). -/
@[phys_tier core "ungraded spec seq",
  phys_tag "011N" "(1) ungraded case",
  lit_ref STACKS "011N" "(1) ungraded case"]
abbrev Ungraded := CategoryTheory.SpectralSequence C (fun _ ↦ ComplexShape.refl Unit) r₀

namespace Ungraded

variable {C r₀} (E : Ungraded C r₀)

/-- `E_r`, the `r`-th term of an ungraded spectral sequence. -/
@[phys_tier core]
abbrev X (r : ℤ) (hr : r₀ ≤ r := by omega) : C := (E.page r hr).X ()

/-- `d_r : E_r → E_r`. -/
@[phys_tier core]
abbrev d (r : ℤ) (hr : r₀ ≤ r := by omega) : E.X r ⟶ E.X r := (E.page r hr).d () ()

/-- `d_r ∘ d_r = 0`. -/
@[phys_tier core]
lemma d_comp_d (r : ℤ) (hr : r₀ ≤ r := by omega) : E.d r ≫ E.d r = 0 :=
  (E.page r hr).d_comp_d () () ()

/-- `E_{r+1} ≅ Ker(d_r)/Im(d_r)`: the homology of `E_r` is `E_{r+1}`. -/
@[phys_tier core]
abbrev homologyIso (r : ℤ) (hr : r₀ ≤ r := by omega) :
    (E.page r hr).homology () ≅ E.X (r + 1) :=
  E.iso r (r + 1) () rfl hr

variable {E} {E' : Ungraded C r₀}

/-- `f_r : E_r → E'_r`, the `r`-th component of a morphism of ungraded spectral sequences. -/
@[phys_tier core]
abbrev Hom.f (φ : E ⟶ E') (r : ℤ) (hr : r₀ ≤ r := by omega) : E.X r ⟶ E'.X r :=
  (φ.hom r hr).f ()

/-- `f_r` commutes with `d_r`. -/
@[phys_tier core]
lemma Hom.d_f (φ : E ⟶ E') (r : ℤ) (hr : r₀ ≤ r := by omega) :
    E.d r ≫ Hom.f φ r = Hom.f φ r ≫ E'.d r :=
  ((φ.hom r hr).comm () ()).symm

/-- `f_{r+1}` is the map induced by `f_r` on `Ker(d_r)/Im(d_r)`. -/
@[phys_tier core]
lemma Hom.homologyMap_comm (φ : E ⟶ E') (r : ℤ) (hr : r₀ ≤ r := by omega) :
    HomologicalComplex.homologyMap (φ.hom r hr) () ≫ (E'.homologyIso r).hom =
      (E.homologyIso r).hom ≫ Hom.f φ (r + 1) :=
  φ.comm r (r + 1) () rfl hr

end Ungraded

end UngradedSpectralSequence

/-! ## 3. Subobject Image Helper Lemmas (`StacksCore/CategoryTheory/Subobject/Limits.lean`) -/

section SubobjectHelpers

variable {C : Type*} [Category* C] {X Y : C}

@[phys_tier core]
lemma subobject_exists_mk_eq_imageSubobject [HasImages C] {A : C} (g : A ⟶ X) [Mono g]
    (f : X ⟶ Y) : (Subobject.exists f).obj (Subobject.mk g) = imageSubobject (g ≫ f) := by
  rfl

/-- `f(X)`, the image of the top subobject under `Subobject.exists f`, is `imageSubobject f`. -/
@[phys_tier core]
lemma subobject_exists_obj_top [HasImages C] (f : X ⟶ Y) :
    (Subobject.exists f).obj ⊤ = imageSubobject f := by
  rw [← Subobject.mk_eq_top_of_isIso (𝟙 X), subobject_exists_mk_eq_imageSubobject, Category.id_comp]

/-- `Im(x ≫ φ) = φ(Im x)`. -/
@[phys_tier core]
lemma subobject_imageSubobject_comp_eq_exists [HasImages C] [HasPullbacks C] {Z : C}
    (x : X ⟶ Y) (φ : Y ⟶ Z) :
    imageSubobject (x ≫ φ) = (Subobject.exists φ).obj (imageSubobject x) := by
  rw [← subobject_exists_obj_top, Subobject.exists_comp, subobject_exists_obj_top]

/-- `h⁻¹(Ker f) = Ker (h ≫ f)`, as subobjects of the source of `h`. -/
@[phys_tier core]
lemma subobject_pullback_kernelSubobject [HasZeroMorphisms C] (f : X ⟶ Y) [HasKernel f] {W : C}
    (h : W ⟶ X) [HasPullbacks C] [HasKernel (h ≫ f)] :
    (Subobject.pullback h).obj (kernelSubobject f) = kernelSubobject (h ≫ f) :=
  Subobject.pullback_kernelSubobject f h

end SubobjectHelpers

/-! ## 4. Exact Couples & the Derived Exact Couple Functor (Stacks 011Q & 011R) -/

section ExactCouple

variable {C : Type*} [Category* C] [Abelian C]

/-- **Stacks 011Q (1).** An exact couple `(A, E, α, f, g)` in an abelian category:
`Ker α = Im f`, `Ker f = Im g`, and `Ker g = Im α`.

Ported from `StacksCore/Algebra/Homology/ExactCouple.lean` (Apache-2.0). -/
@[phys_tier core "exact couple",
  phys_tag "011Q" "(1) exact couple",
  lit_ref STACKS "011Q" "(1) exact couple"]
structure ExactCouple (C : Type*) [Category* C] [Abelian C] where
  /-- The object `A` of the exact couple. -/
  A : C
  /-- The object `E` of the exact couple. -/
  E : C
  /-- The endomorphism `α : A ⟶ A`. -/
  α : A ⟶ A
  /-- The morphism `f : E ⟶ A`. -/
  f : E ⟶ A
  /-- The morphism `g : A ⟶ E`. -/
  g : A ⟶ E
  /-- `g ∘ α = 0`. -/
  α_g : α ≫ g = 0 := by cat_disch
  /-- `f ∘ g = 0`. -/
  g_f : g ≫ f = 0 := by cat_disch
  /-- `α ∘ f = 0`. -/
  f_α : f ≫ α = 0 := by cat_disch
  /-- Exactness at the target of `α`: `Ker g = Im α`. -/
  exact_α : (ShortComplex.mk α g α_g).Exact
  /-- Exactness at `E`: `Ker f = Im g`. -/
  exact_g : (ShortComplex.mk g f g_f).Exact
  /-- Exactness at the source of `α`: `Ker α = Im f`. -/
  exact_f : (ShortComplex.mk f α f_α).Exact

namespace ExactCouple

attribute [reassoc (attr := simp)] α_g g_f f_α

/-- **Stacks 011Q (2).** A morphism of exact couples `t = (t_A, t_E) : X ⟶ Y`: a pair of
morphisms commuting with `α`, `f` and `g`. -/
@[ext,
  phys_tier core "exact couple hom",
  phys_tag "011Q" "(2) morphism (t_A, t_E)",
  lit_ref STACKS "011Q" "(2) morphism (t_A, t_E)"]
structure Hom (X Y : ExactCouple C) where
  /-- The component `t_A : X.A ⟶ Y.A`. -/
  tA : X.A ⟶ Y.A
  /-- The component `t_E : X.E ⟶ Y.E`. -/
  tE : X.E ⟶ Y.E
  /-- `t_A` commutes with `α`. -/
  comm_α : X.α ≫ tA = tA ≫ Y.α := by cat_disch
  /-- `t` commutes with `f`. -/
  comm_f : X.f ≫ tA = tE ≫ Y.f := by cat_disch
  /-- `t` commutes with `g`. -/
  comm_g : X.g ≫ tE = tA ≫ Y.g := by cat_disch

attribute [reassoc (attr := simp)] Hom.comm_α Hom.comm_f Hom.comm_g

/-- Exact couples in `C` form a category, with `ExactCouple.Hom` as morphisms and componentwise
identities and composition. -/
@[simps id_tA id_tE comp_tA comp_tE, phys_tier core]
instance : Category (ExactCouple C) where
  Hom := Hom
  id _ := { tA := 𝟙 _, tE := 𝟙 _ }
  comp φ ψ := { tA := φ.tA ≫ ψ.tA, tE := φ.tE ≫ ψ.tE }

/-- Two morphisms of exact couples agreeing on both components are equal. -/
@[ext, phys_tier core]
lemma hom_ext {X Y : ExactCouple C} {φ ψ : X ⟶ Y} (hA : φ.tA = ψ.tA) (hE : φ.tE = ψ.tE) :
    φ = ψ :=
  Hom.ext hA hE

variable (X : ExactCouple C)

/-- The differential `d = g ∘ f : E ⟶ E` of an exact couple (in Lean's order, `f ≫ g`). -/
@[phys_tier core]
def d : X.E ⟶ X.E := X.f ≫ X.g

/-- Unfolding lemma for the differential: `d = f ≫ g`. -/
@[phys_tier core]
lemma d_def : X.d = X.f ≫ X.g := by
  unfold d; rfl

/-- **Stacks 011R.** `d ∘ d = 0`, since `f ∘ g = 0`. -/
@[reassoc (attr := simp),
  phys_tier core "d ∘ d = 0",
  phys_tag "011R" "d ∘ d = 0 for d = g ∘ f",
  lit_ref STACKS "011R" "d ∘ d = 0 for d = g ∘ f"]
lemma d_comp_d : X.d ≫ X.d = 0 := by
  rw [d_def, assoc, X.g_f_assoc, zero_comp, comp_zero]

/-- `d ∘ g = 0`. -/
@[reassoc (attr := simp), phys_tier core]
lemma g_d : X.g ≫ X.d = 0 := by
  rw [d_def, X.g_f_assoc, zero_comp]

/-- `f ∘ d = 0`. -/
@[reassoc (attr := simp), phys_tier core]
lemma d_f : X.d ≫ X.f = 0 := by
  rw [d_def, assoc, X.g_f, comp_zero]

/-- The short complex `E →d E →d E`, whose homology is `E' = Ker d / Im d`. -/
@[phys_tier core]
abbrev dComplex : ShortComplex C := ShortComplex.mk X.d X.d X.d_comp_d

/-- The first map of `X.dComplex` is `d`. -/
@[simp, phys_tier core] lemma dComplex_f : X.dComplex.f = X.d := rfl

/-- The second map of `X.dComplex` is `d`. -/
@[simp, phys_tier core] lemma dComplex_g : X.dComplex.g = X.d := rfl

/-- `Ker d ⊆ Ker (g ∘ f)`: the cycles of `X.dComplex` are killed by `f ≫ g`. -/
@[reassoc (attr := simp), phys_tier core]
lemma iCycles_f_g : X.dComplex.iCycles ≫ X.f ≫ X.g = 0 := by
  rw [← d_def, ← dComplex_g, ShortComplex.iCycles_g]

/-- `Ker d` is killed by `d`. -/
@[reassoc (attr := simp), phys_tier core]
lemma iCycles_d : X.dComplex.iCycles ≫ X.d = 0 := X.dComplex.iCycles_g

/-- `d` is killed by the projection to the opcycles. -/
@[reassoc (attr := simp), phys_tier core]
lemma d_pOpcycles : X.d ≫ X.dComplex.pOpcycles = 0 := X.dComplex.f_pOpcycles

/-- `α' : Im α ⟶ Im α`, the endomorphism of `A' = Im α` induced by `α`. -/
@[phys_tier core]
noncomputable def α' : Abelian.image X.α ⟶ Abelian.image X.α :=
  Abelian.image.ι X.α ≫ Abelian.factorThruImage X.α

private lemma factorThruImage_comp_eq_of_comp_ι {A B : C} {a : A ⟶ A} {b : B ⟶ B} {p : A ⟶ B}
    (h : a ≫ p = p ≫ b) {g : Abelian.image a ⟶ Abelian.image b}
    (hg : g ≫ Abelian.image.ι b = Abelian.image.ι a ≫ p) :
    Abelian.factorThruImage a ≫ g = p ≫ Abelian.factorThruImage b := by
  rw [← cancel_mono (Abelian.image.ι b), assoc, hg, ← assoc, Abelian.image.fac, assoc,
    Abelian.image.fac, h]

/-- `α'` followed by the inclusion `Im α ⊆ A` is the inclusion followed by `α`. -/
@[reassoc (attr := simp), phys_tier core]
lemma α'_ι : X.α' ≫ Abelian.image.ι X.α = Abelian.image.ι X.α ≫ X.α := by
  unfold α'; rw [assoc, Abelian.image.fac]

/-- The projection `A ↠ Im α` followed by `α'` is `α` followed by the projection. -/
@[reassoc (attr := simp), phys_tier core]
lemma factorThruImage_α' :
    Abelian.factorThruImage X.α ≫ X.α' = X.α ≫ Abelian.factorThruImage X.α := by
  exact factorThruImage_comp_eq_of_comp_ι rfl X.α'_ι

/-- `f` followed by the projection `A ↠ Im α` vanishes, since `α ∘ f = 0`. -/
@[reassoc (attr := simp), phys_tier core]
lemma f_factorThruImage : X.f ≫ Abelian.factorThruImage X.α = 0 := by
  rw [← cancel_mono (Abelian.image.ι X.α), assoc, Abelian.image.fac, X.f_α, zero_comp]

/-- `f` maps `Ker d` into `Im α = Ker (A ↠ Coker α)`, by exactness at the target of `α`. -/
@[phys_tier core]
lemma iCycles_f_comp_cokernelπ : (X.dComplex.iCycles ≫ X.f) ≫ cokernel.π X.α = 0 := by
  have h₁ : (X.dComplex.iCycles ≫ X.f) ≫ X.g = 0 := by
    rw [assoc, ← d_def, X.dComplex.iCycles_g]
  have h₂ := (ShortComplex.exact_iff_kernel_ι_comp_cokernel_π_zero _).1 X.exact_α
  rw [← kernel.lift_ι X.g _ h₁, assoc, h₂, comp_zero]

/-- `f' : Ker d / Im d ⟶ Im α`, the morphism induced by `f` on `E' = Ker d / Im d`. -/
@[phys_tier core]
noncomputable def f' : X.dComplex.homology ⟶ Abelian.image X.α :=
  X.dComplex.descHomology (kernel.lift (cokernel.π X.α) (X.dComplex.iCycles ≫ X.f)
    X.iCycles_f_comp_cokernelπ) (by
      rw [← cancel_mono (kernel.ι (cokernel.π X.α)), assoc, kernel.lift_ι, zero_comp,
        X.dComplex.toCycles_i_assoc, dComplex_f, d_f])

/-- `f'` composed with the quotient `Ker d ↠ E'` and the inclusion `Im α ⊆ A` is `f` on `Ker d`. -/
@[reassoc (attr := simp), phys_tier core]
lemma homologyπ_f'_ι :
    X.dComplex.homologyπ ≫ X.f' ≫ Abelian.image.ι X.α = X.dComplex.iCycles ≫ X.f := by
  unfold f'; rw [ShortComplex.π_descHomology_assoc]; exact kernel.lift_ι _ _ _

/-- `f'` on the class of a cycle `k` is `f ∘ k`, viewed in `A`. -/
@[reassoc, phys_tier core]
lemma liftCycles_homologyπ_f'_ι {T : C} (k : T ⟶ X.E) (hk : k ≫ X.dComplex.g = 0) :
    X.dComplex.liftCycles k hk ≫ X.dComplex.homologyπ ≫ X.f' ≫ Abelian.image.ι X.α =
      k ≫ X.f := by
  rw [homologyπ_f'_ι, ShortComplex.liftCycles_i_assoc]

/-- `g` lands in `Ker d`: `d ∘ g = 0`. -/
@[phys_tier core]
lemma g_dComplex_g : X.g ≫ X.dComplex.g = 0 := by
  rw [dComplex_g, g_d]

/-- `f` followed by `A →g Ker d ↠ E'` vanishes: `g ∘ f = d` is a boundary. -/
@[reassoc (attr := simp), phys_tier core]
lemma f_liftCycles_g_homologyπ :
    X.f ≫ X.dComplex.liftCycles X.g X.g_dComplex_g ≫ X.dComplex.homologyπ = 0 := by
  rw [ShortComplex.comp_liftCycles_assoc,
    X.dComplex.liftCycles_homologyπ_eq_zero_of_boundary _ (𝟙 _)
      (by rw [id_comp, dComplex_f, d_def])]

/-- `Ker α` is killed by `A →g Ker d ↠ E'`. Proved by refinements. -/
@[phys_tier core]
lemma kernelι_comp_liftCycles_homologyπ :
    kernel.ι (Abelian.factorThruImage X.α) ≫
      X.dComplex.liftCycles X.g X.g_dComplex_g ≫ X.dComplex.homologyπ = 0 := by
  have h : (kernel.ι (Abelian.factorThruImage X.α)) ≫ X.α = 0 := by
    have h' := kernel.condition (Abelian.factorThruImage X.α) =≫ Abelian.image.ι X.α
    rwa [assoc, Abelian.image.fac, zero_comp] at h'
  obtain ⟨T, π, _, x, hx⟩ := X.exact_f.exact_up_to_refinements _ h
  dsimp only at x hx
  rw [← cancel_epi π, comp_zero, reassoc_of% hx, ShortComplex.comp_liftCycles_assoc,
    ShortComplex.comp_liftCycles_assoc,
    X.dComplex.liftCycles_homologyπ_eq_zero_of_boundary _ x (by rw [dComplex_f, d_def])]

/-- `g' : Im α ⟶ Ker d / Im d`, Stacks' `g ∘ α⁻¹`: the descent of `A →g Ker d ↠ E'` along the
epimorphism `A ↠ Im α`. -/
@[phys_tier core]
noncomputable def g' : Abelian.image X.α ⟶ X.dComplex.homology :=
  Abelian.epiDesc (Abelian.factorThruImage X.α)
    (X.dComplex.liftCycles X.g X.g_dComplex_g ≫ X.dComplex.homologyπ)
    X.kernelι_comp_liftCycles_homologyπ

/-- `g'` on the class `α a` is the class of `g a` in `E'`. -/
@[reassoc (attr := simp), phys_tier core]
lemma factorThruImage_g' :
    Abelian.factorThruImage X.α ≫ X.g' =
      X.dComplex.liftCycles X.g X.g_dComplex_g ≫ X.dComplex.homologyπ := by
  unfold g'; exact Abelian.comp_epiDesc _ _ _

/-- **Stacks 011R (1).** `Ker d = f⁻¹(Ker g)`, as subobjects of `E`. -/
@[phys_tier core "Ker d = f⁻¹(Ker g)",
  phys_tag "011R" "(1) Ker d = f⁻¹(Ker g)",
  lit_ref STACKS "011R" "(1) Ker d = f⁻¹(Ker g)"]
lemma kernelSubobject_d_eq_pullback_kernelSubobject :
    kernelSubobject X.d = (Subobject.pullback X.f).obj (kernelSubobject X.g) := by
  rw [subobject_pullback_kernelSubobject, d_def]

/-- **Stacks 011R (1).** `Ker d = f⁻¹(Im α)`, as subobjects of `E`. -/
@[phys_tier core "Ker d = f⁻¹(Im α)",
  phys_tag "011R" "(1) Ker d = f⁻¹(Im α)",
  lit_ref STACKS "011R" "(1) Ker d = f⁻¹(Im α)"]
lemma kernelSubobject_d_eq_pullback_imageSubobject :
    kernelSubobject X.d = (Subobject.pullback X.f).obj (imageSubobject X.α) := by
  have h := (ShortComplex.exact_iff_image_eq_kernel _).1 X.exact_α
  dsimp only at h
  rw [kernelSubobject_d_eq_pullback_kernelSubobject, h]

/-- **Stacks 011R (2).** `Im d = g(Im f)`, as subobjects of `E`. -/
@[phys_tier core "Im d = g(Im f)",
  phys_tag "011R" "(2) Im d = g(Im f)",
  lit_ref STACKS "011R" "(2) Im d = g(Im f)"]
lemma imageSubobject_d_eq_exists_imageSubobject :
    imageSubobject X.d = (Subobject.exists X.g).obj (imageSubobject X.f) := by
  rw [d_def, subobject_imageSubobject_comp_eq_exists]

/-- **Stacks 011R (2).** `Im d = g(Ker α)`, as subobjects of `E`. -/
@[phys_tier core "Im d = g(Ker α)",
  phys_tag "011R" "(2) Im d = g(Ker α)",
  lit_ref STACKS "011R" "(2) Im d = g(Ker α)"]
lemma imageSubobject_d_eq_exists_kernelSubobject :
    imageSubobject X.d = (Subobject.exists X.g).obj (kernelSubobject X.α) := by
  have h := (ShortComplex.exact_iff_image_eq_kernel _).1 X.exact_f
  dsimp only at h
  rw [imageSubobject_d_eq_exists_imageSubobject, h]

/-- `g' ∘ α' = 0`. -/
@[reassoc (attr := simp), phys_tier core]
lemma α'_g' : X.α' ≫ X.g' = 0 := by
  rw [← cancel_epi (Abelian.factorThruImage X.α), factorThruImage_α'_assoc, factorThruImage_g',
    comp_zero, ShortComplex.comp_liftCycles_assoc,
    X.dComplex.liftCycles_homologyπ_eq_zero_of_boundary _ 0 (by rw [X.α_g, zero_comp])]

/-- `f' ∘ g' = 0`, since `f ∘ g = 0`. -/
@[reassoc (attr := simp), phys_tier core]
lemma g'_f' : X.g' ≫ X.f' = 0 := by
  rw [← cancel_mono (Abelian.image.ι X.α), ← cancel_epi (Abelian.factorThruImage X.α), assoc,
    factorThruImage_g'_assoc, liftCycles_homologyπ_f'_ι, X.g_f, zero_comp, comp_zero]

/-- `α' ∘ f' = 0`, since `α ∘ f = 0`. -/
@[reassoc (attr := simp), phys_tier core]
lemma f'_α' : X.f' ≫ X.α' = 0 := by
  rw [← cancel_mono (Abelian.image.ι X.α), ← cancel_epi X.dComplex.homologyπ, assoc, α'_ι,
    homologyπ_f'_ι_assoc, X.f_α, comp_zero, zero_comp, comp_zero]

/-- Exactness of the derived couple at `A' →α' A' →g' E'`, i.e. `Ker g' = Im α'`. -/
@[phys_tier core]
lemma exact_α' : (ShortComplex.mk X.α' X.g' X.α'_g').Exact := by
  rw [ShortComplex.exact_iff_exact_up_to_refinements]
  intro T a ha
  dsimp only at a ha ⊢
  obtain ⟨T₁, π₁, _, b, hb⟩ :=
    surjective_up_to_refinements_of_epi (Abelian.factorThruImage X.α) a
  have hb' : b ≫ X.dComplex.liftCycles X.g X.g_dComplex_g ≫ X.dComplex.homologyπ = 0 := by
    rw [← factorThruImage_g', ← reassoc_of% hb, ha, comp_zero]
  rw [ShortComplex.comp_liftCycles_assoc] at hb'
  obtain ⟨T₂, π₂, _, x, hx⟩ :=
    (X.dComplex.liftCycles_comp_homologyπ_eq_zero_iff_up_to_refinements _ _).1 hb'
  dsimp only at x hx
  have hsub : (π₂ ≫ b - x ≫ X.f) ≫ X.g = 0 := by
    rw [sub_comp, assoc, hx, d_def, assoc, sub_self]
  obtain ⟨T₃, π₃, _, y, hy⟩ := X.exact_α.exact_up_to_refinements _ hsub
  dsimp only at hy
  refine ⟨T₃, π₃ ≫ π₂ ≫ π₁, inferInstance, y ≫ Abelian.factorThruImage X.α, ?_⟩
  simp only [assoc]
  rw [factorThruImage_α', ← reassoc_of% hy, sub_comp, assoc, assoc, f_factorThruImage,
    comp_zero, sub_zero, hb]

/-- Exactness of the derived couple at `A' →g' E' →f' A'`, i.e. `Ker f' = Im g'`. -/
@[phys_tier core]
lemma exact_g' : (ShortComplex.mk X.g' X.f' X.g'_f').Exact := by
  rw [ShortComplex.exact_iff_exact_up_to_refinements]
  intro T e he
  dsimp only at e he ⊢
  obtain ⟨T₁, π₁, _, z, hz, hz'⟩ := X.dComplex.eq_liftCycles_homologyπ_up_to_refinements e
  have hzf : z ≫ X.f = 0 := by
    rw [← liftCycles_homologyπ_f'_ι X z hz, ← assoc, ← hz', assoc, reassoc_of% he, zero_comp,
      comp_zero]
  obtain ⟨T₂, π₂, _, y, hy⟩ := X.exact_g.exact_up_to_refinements _ hzf
  dsimp only at hy
  refine ⟨T₂, π₂ ≫ π₁, inferInstance, y ≫ Abelian.factorThruImage X.α, ?_⟩
  rw [assoc, hz', assoc, factorThruImage_g', ShortComplex.comp_liftCycles_assoc,
    ShortComplex.comp_liftCycles_assoc]
  congr 2

/-- Exactness of the derived couple at `E' →f' A' →α' A'`, i.e. `Ker α' = Im f'`. -/
@[phys_tier core]
lemma exact_f' : (ShortComplex.mk X.f' X.α' X.f'_α').Exact := by
  rw [ShortComplex.exact_iff_exact_up_to_refinements]
  intro T a ha
  dsimp only at a ha ⊢
  obtain ⟨T₁, π₁, _, b, hb⟩ :=
    surjective_up_to_refinements_of_epi (Abelian.factorThruImage X.α) a
  have hbα : (b ≫ X.α) ≫ X.α = 0 := by
    have h := (reassoc_of% hb) (X.α' ≫ Abelian.image.ι X.α)
    rw [reassoc_of% ha, zero_comp, comp_zero, factorThruImage_α'_assoc, Abelian.image.fac] at h
    rw [assoc]; exact h.symm
  obtain ⟨T₂, π₂, _, x, hx⟩ := X.exact_f.exact_up_to_refinements _ hbα
  dsimp only at x hx
  have hxd : x ≫ X.dComplex.g = 0 := by
    rw [dComplex_g, d_def, ← assoc, ← hx, assoc, assoc, X.α_g, comp_zero, comp_zero]
  refine ⟨T₂, π₂ ≫ π₁, inferInstance,
    X.dComplex.liftCycles x hxd ≫ X.dComplex.homologyπ, ?_⟩
  rw [← cancel_mono (Abelian.image.ι X.α)]
  simp only [assoc]
  rw [liftCycles_homologyπ_f'_ι, ← hx, reassoc_of% hb, Abelian.image.fac]

/-- **Stacks 011R (3).** The derived exact couple
`(A', E', α', f', g') = (Im α, Ker d / Im d, α', f', g')`. -/
@[simps,
  phys_tier core "derived exact couple",
  phys_tag "011R" "(3) derived couple",
  lit_ref STACKS "011R" "(3) derived couple"]
noncomputable abbrev derived : ExactCouple C where
  A := Abelian.image X.α
  E := X.dComplex.homology
  α := X.α'
  f := X.f'
  g := X.g'
  exact_α := X.exact_α'
  exact_g := X.exact_g'
  exact_f := X.exact_f'

/-! ### Functoriality of the Derived Couple (`derivedFunctor`) -/

section Hom

variable {X} {Y : ExactCouple C} (t : X ⟶ Y)

/-- A morphism of exact couples commutes with the differentials `d`. -/
@[reassoc (attr := simp), phys_tier core]
lemma Hom.comm_d : X.d ≫ t.tE = t.tE ≫ Y.d := by
  rw [d_def, d_def, assoc, t.comm_g, t.comm_f_assoc]

/-- `t_E` as a morphism of short complexes `X.dComplex ⟶ Y.dComplex`. -/
@[simps, phys_tier core]
def Hom.dHom : X.dComplex ⟶ Y.dComplex where
  τ₁ := t.tE
  τ₂ := t.tE
  τ₃ := t.tE
  comm₁₂ := t.comm_d.symm
  comm₂₃ := t.comm_d.symm

@[phys_tier core]
lemma Hom.image_ι_tA_cokernelπ :
    Abelian.image.ι X.α ≫ t.tA ≫ cokernel.π Y.α = 0 := by
  rw [← cancel_epi (Abelian.factorThruImage X.α), comp_zero, ← assoc, Abelian.image.fac,
    t.comm_α_assoc, cokernel.condition, comp_zero]

/-- `t_A' : Im α ⟶ Im α`, the restriction of `t_A` to the images of `α`. -/
@[phys_tier core]
noncomputable def Hom.tA' : Abelian.image X.α ⟶ Abelian.image Y.α :=
  kernel.lift (cokernel.π Y.α) (Abelian.image.ι X.α ≫ t.tA)
    (by rw [assoc, t.image_ι_tA_cokernelπ])

/-- `t_A'` followed by the inclusion `Im α ⊆ A` is the inclusion followed by `t_A`. -/
@[reassoc (attr := simp), phys_tier core]
lemma Hom.tA'_ι : t.tA' ≫ Abelian.image.ι Y.α = Abelian.image.ι X.α ≫ t.tA := by
  unfold tA'
  rw [kernel.lift_ι]

/-- The projection `A ↠ Im α` followed by `t_A'` is `t_A` followed by the projection. -/
@[reassoc (attr := simp), phys_tier core]
lemma Hom.factorThruImage_tA' :
    Abelian.factorThruImage X.α ≫ t.tA' = t.tA ≫ Abelian.factorThruImage Y.α := by
  exact factorThruImage_comp_eq_of_comp_ι t.comm_α t.tA'_ι

/-- `t_E' : Ker d / Im d ⟶ Ker d / Im d`, the morphism induced by `t_E` on homology. -/
@[phys_tier core]
noncomputable abbrev Hom.tE' : X.dComplex.homology ⟶ Y.dComplex.homology :=
  ShortComplex.homologyMap t.dHom

/-- The derived morphism `(t_A', t_E') : X' ⟶ Y'` of derived exact couples. -/
@[phys_tier core]
noncomputable def Hom.derived : X.derived ⟶ Y.derived where
  tA := t.tA'
  tE := t.tE'
  comm_α := by
    rw [← cancel_mono (Abelian.image.ι Y.α), ← cancel_epi (Abelian.factorThruImage X.α)]
    simp [t.comm_α_assoc]
  comm_f := by
    rw [← cancel_mono (Abelian.image.ι Y.α), ← cancel_epi X.dComplex.homologyπ]
    simp [assoc, homologyπ_f'_ι_assoc, tA'_ι, Hom.tE',
      ShortComplex.homologyπ_naturality_assoc, homologyπ_f'_ι, ShortComplex.cyclesMap_i_assoc,
      Hom.dHom_τ₂, t.comm_f]
  comm_g := by
    rw [← cancel_epi (Abelian.factorThruImage X.α)]
    simp [factorThruImage_g'_assoc, Hom.tE', ShortComplex.homologyπ_naturality,
      factorThruImage_tA'_assoc, factorThruImage_g', ShortComplex.comp_liftCycles_assoc]

@[simp, phys_tier core] lemma Hom.derived_tA : t.derived.tA = t.tA' := rfl
@[simp, phys_tier core] lemma Hom.derived_tE : t.derived.tE = t.tE' := rfl

@[phys_tier core]
lemma Hom.tA'_id (X : ExactCouple C) : Hom.tA' (𝟙 X) = 𝟙 _ := by
  rw [← cancel_mono (Abelian.image.ι X.α), tA'_ι, id_tA, comp_id, id_comp]

@[phys_tier core]
lemma Hom.tA'_comp {Z : ExactCouple C} (s : Y ⟶ Z) : Hom.tA' (t ≫ s) = t.tA' ≫ s.tA' := by
  rw [← cancel_mono (Abelian.image.ι Z.α), tA'_ι, comp_tA, assoc, tA'_ι, tA'_ι_assoc]

@[phys_tier core]
lemma Hom.dHom_id (X : ExactCouple C) : Hom.dHom (𝟙 X) = 𝟙 X.dComplex :=
  ShortComplex.hom_ext _ _ (by simp) (by simp) (by simp)

@[phys_tier core]
lemma Hom.dHom_comp {Z : ExactCouple C} (s : Y ⟶ Z) : Hom.dHom (t ≫ s) = t.dHom ≫ s.dHom :=
  ShortComplex.hom_ext _ _ (by simp) (by simp) (by simp)

@[simp, phys_tier core]
lemma derived_id (X : ExactCouple C) : Hom.derived (𝟙 X) = 𝟙 X.derived := by
  ext
  · rw [Hom.derived_tA, Hom.tA'_id, id_tA]
  · rw [Hom.derived_tE, id_tE]
    dsimp only [Hom.tE']
    rw [Hom.dHom_id, ShortComplex.homologyMap_id]

@[simp, phys_tier core]
lemma derived_comp {Z : ExactCouple C} (s : Y ⟶ Z) :
    Hom.derived (t ≫ s) = t.derived ≫ s.derived := by
  ext
  · rw [Hom.derived_tA, Hom.tA'_comp, comp_tA, Hom.derived_tA, Hom.derived_tA]
  · rw [Hom.derived_tE, comp_tE, Hom.derived_tE, Hom.derived_tE]
    dsimp only [Hom.tE']
    rw [Hom.dHom_comp, ShortComplex.homologyMap_comp]

end Hom

/-- The derived couple as an endofunctor of the category of exact couples. -/
@[implicit_reducible, simps obj map, phys_tier core "derived couple functor"]
noncomputable def derivedFunctor : ExactCouple C ⥤ ExactCouple C where
  obj := derived
  map := Hom.derived
  map_id := derived_id
  map_comp := fun t s ↦ derived_comp t s

end ExactCouple

end ExactCouple

-- Pure-kernel and concrete instantiation checks
verify_phys_tier_core
assert_pure_kernel DoubleComplex.equivHomologicalComplex₂
assert_pure_kernel Ungraded.d_comp_d
assert_pure_kernel Ungraded.Hom.d_f
assert_pure_kernel Ungraded.Hom.homologyMap_comm
assert_pure_kernel ExactCouple.d_comp_d
assert_pure_kernel ExactCouple.kernelSubobject_d_eq_pullback_kernelSubobject
assert_pure_kernel ExactCouple.kernelSubobject_d_eq_pullback_imageSubobject
assert_pure_kernel ExactCouple.imageSubobject_d_eq_exists_imageSubobject
assert_pure_kernel ExactCouple.imageSubobject_d_eq_exists_kernelSubobject
assert_pure_kernel ExactCouple.derived
assert_pure_kernel ExactCouple.derivedFunctor

#check @DoubleComplex.equivHomologicalComplex₂
#check @Ungraded.homologyIso
#check @ExactCouple.derived
#check @ExactCouple.derivedFunctor
#phys_tiers?
#phys_tags?
#lit_refs?

end PhysProof.CategoryTheory.StacksCoreSpectralSequence

#lint only vacuousDecl sorryInDef barePropField universeBumpWitness unusedPhysicsHyp
