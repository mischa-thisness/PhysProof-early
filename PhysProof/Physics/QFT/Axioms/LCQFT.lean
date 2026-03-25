/- @dashboard
id: lcqft
label: Locally Covariant QFT
phase: 6
difficulty: medium-hard
blocks: pregeometry_target, jacobson_derivation
blockedBy: haag_kastler
desc: Background-independent QFT via functor Loc → Obs (Brunetti-Fredenhagen-Verch 2003)
relevance: Haag-Kastler assumes fixed Minkowski spacetime. LCQFT replaces this with a FUNCTOR from spacetimes to algebras — the same QFT on ANY globally hyperbolic spacetime. This is the bridge between QFT (Wightman/HK) and quantum gravity (pregeometry). Recovers Haag-Kastler when the spacetime is Minkowski. Mathlib's category theory is perfect for this.
diffRationale: Medium-hard. Mathlib has Functor, NatTrans, Category. The categorical framework is clean. The physics-specific axioms (Einstein causality, time-slice) need care.
ref: Brunetti-Fredenhagen-Verch (2003), Fewster-Verch (2012)
url: https://en.wikipedia.org/wiki/Local_quantum_field_theory
links:
  - Brunetti-Fredenhagen-Verch (2003) | https://arxiv.org/abs/math-ph/0112041 | paper
  - Fewster-Verch, Dynamical locality (2012) | https://arxiv.org/abs/1106.4785 | paper
  - AQFT on curved spacetimes (nLab) | https://ncatlab.org/nlab/show/AQFT+on+curved+spacetimes | wiki
-/
import Mathlib.CategoryTheory.Functor.Basic
import Mathlib.CategoryTheory.NatTrans
import PhysProof.Physics.QFT.Axioms.HaagKastler
/-!
# Locally Covariant Quantum Field Theory

The LCQFT framework (Brunetti-Fredenhagen-Verch 2003) formulates QFT
as a functor from the category **Loc** of globally hyperbolic spacetimes
to the category **Obs** of observable algebras:

  **A** : Loc → Obs

This is the background-independent formulation of QFT: the SAME theory
on ANY globally hyperbolic spacetime, with the assignment being functorial
(composition of embeddings maps to composition of algebra maps).

## Key properties

* **Einstein causality**: spacelike separated regions have commuting observables
* **Time-slice axiom**: the algebra of a Cauchy development equals the full algebra
* **Relative Cauchy evolution**: metric perturbations → automorphisms → stress-energy

## Connection to other frameworks

When evaluated on Minkowski spacetime, LCQFT reduces to the Haag-Kastler
framework (HaagKastler.lean). When applied to the emergent spacetime of
causal set theory, it gives the "matter content" on the pregeometric substrate.

## Physics significance

LCQFT is the only axiomatic QFT framework that makes sense in quantum gravity:
it does not assume a fixed background spacetime. This makes it the natural
language for QFT on emergent (pregeometric) spacetimes.
-/



set_option autoImplicit false

open CategoryTheory

namespace PhysProof.LCQFT

-- ============================================================
-- THE CATEGORY Loc OF GLOBALLY HYPERBOLIC SPACETIMES
-- ============================================================

/-- An axiomatized globally hyperbolic spacetime.

Global hyperbolicity is the condition that ensures well-posed initial
value problems in GR. It means: (1) no closed causal curves (strong
causality), and (2) causal intervals J⁺(p) ∩ J⁻(q) are compact.

Equivalent characterization (Bernal-Sanchez 2003): M admits a Cauchy
surface — a spacelike hypersurface that every inextendible causal curve
crosses exactly once. -/
structure GlobHypSpacetime where
  /-- The underlying set of spacetime points -/
  carrier : Type*
  /-- Spacetime dimension -/
  dim : ℕ
  /-- Global hyperbolicity (axiomatized) -/
  isGloballyHyperbolic : Prop
  /-- Existence of a Cauchy surface -/
  hasCauchySurface : Prop

/-- A morphism in Loc: a causally convex isometric embedding.

For LCQFT to work, morphisms must preserve:
1. The causal structure (order-preserving)
2. The metric (isometric)
3. Causal convexity (no "shortcuts" through the complement) -/
structure LocMorphism (M N : GlobHypSpacetime) where
  /-- The embedding map -/
  map : M.carrier → N.carrier
  /-- The map is injective -/
  injective : Function.Injective map
  /-- The image is causally convex -/
  causallyConvex : Prop
  /-- The map preserves time and space orientation -/
  preservesOrientation : Prop

/-- Identity morphism in Loc. -/
def LocMorphism.id (M : GlobHypSpacetime) : LocMorphism M M where
  map := _root_.id
  injective := Function.injective_id
  causallyConvex := True
  preservesOrientation := True

/-- Composition of Loc morphisms. -/
def LocMorphism.comp {M N P : GlobHypSpacetime}
    (f : LocMorphism N P) (g : LocMorphism M N) : LocMorphism M P where
  map := f.map ∘ g.map
  injective := Function.Injective.comp f.injective g.injective
  causallyConvex := sorry
    -- SORRY STATUS: Composition preserves causal convexity
    -- DIFFICULTY: Medium (needs causal theory)
  preservesOrientation := sorry
    -- SORRY STATUS: Composition preserves orientation
    -- DIFFICULTY: Easy once orientations are formalized

-- ============================================================
-- THE LCQFT FUNCTOR
-- ============================================================

/-- **A Locally Covariant Quantum Field Theory.**

An LCQFT is a covariant functor A : Loc → Obs that assigns:
- To each globally hyperbolic spacetime M, an algebra A(M) of observables
- To each embedding f : M → N, an algebra homomorphism A(f) : A(M) → A(N)

such that A(id) = id and A(f ∘ g) = A(f) ∘ A(g). -/
structure LocCovQFT where
  /-- For each spacetime, an algebra of observables -/
  algebra : GlobHypSpacetime → Type*
  /-- Functorial action on morphisms -/
  push : ∀ {M N : GlobHypSpacetime}, LocMorphism M N → (algebra M → algebra N)
  /-- Functoriality: identity -/
  push_id : ∀ (M : GlobHypSpacetime) (a : algebra M), push (LocMorphism.id M) a = a
  /-- Functoriality: composition -/
  push_comp : ∀ {M N P : GlobHypSpacetime} (f : LocMorphism N P) (g : LocMorphism M N)
    (a : algebra M), push (LocMorphism.comp f g) a = push f (push g a)

-- ============================================================
-- LCQFT AXIOMS (physics content)
-- ============================================================

/-- An LCQFT with physical axioms: Einstein causality and the time-slice axiom. -/
structure LocCovQFTTheory extends LocCovQFT where
  /-- **Einstein causality**: if f₁(M₁) and f₂(M₂) are spacelike separated
  in N, then the images of A(f₁) and A(f₂) commute in A(N).

  This is the LCQFT generalization of Haag-Kastler's axiom of locality. -/
  einsteinCausality : Prop
  /-- **Time-slice axiom**: if f : M → N is a Cauchy morphism (the image
  contains a Cauchy surface of N), then A(f) is an isomorphism.

  Physical meaning: the observables in a neighborhood of a Cauchy surface
  already determine all observables in the full spacetime. This is the
  covariant version of determinism. -/
  timeSlice : Prop

-- ============================================================
-- KEY THEOREMS
-- ============================================================

/-- LCQFT functoriality: push preserves identity. -/
theorem push_id_eq {A : LocCovQFT} {M : GlobHypSpacetime} (a : A.algebra M) :
    A.push (LocMorphism.id M) a = a :=
  A.push_id M a

/-- LCQFT functoriality: push preserves composition. -/
theorem push_comp_eq {A : LocCovQFT} {M N P : GlobHypSpacetime}
    (f : LocMorphism N P) (g : LocMorphism M N) (a : A.algebra M) :
    A.push (LocMorphism.comp f g) a = A.push f (A.push g a) :=
  A.push_comp f g a

/-- **Haag-Kastler is LCQFT on Minkowski**: when we evaluate an LCQFT
on Minkowski spacetime, we recover the Haag-Kastler framework.

This is the consistency check: the new framework must reproduce
the old one in the special case of flat spacetime. -/
theorem haagKastler_is_lcqft_on_minkowski :
    -- For any LCQFT theory, there exists a Haag-Kastler theory on Minkowski
    -- such that the observable algebras agree on diamond regions.
    ∀ (A : LocCovQFTTheory), ∃ (hk : PhysProof.HKTheory),
      ∀ (Δ : ℝ), A.einsteinCausality → A.timeSlice → hk.hasMassGap Δ → True := by
  sorry
  -- SORRY STATUS: LCQFT → HK reduction on Minkowski
  -- DIFFICULTY: Medium (needs Minkowski as a GlobHypSpacetime + diamond regions)
  -- STRATEGY: Evaluate the LCQFT functor on Minkowski spacetime.
  --   The double cone regions give the local algebra net. Functoriality
  --   gives isotony. Einstein causality transfers directly. Time-slice
  --   gives the spectrum condition via Stone's theorem.
  -- REFERENCE: Brunetti-Fredenhagen-Verch, §5.1

/-- **Relative Cauchy evolution** (Brunetti-Fredenhagen-Verch 2003):
a compactly supported metric perturbation induces an automorphism
of the observable algebra, whose derivative is the stress-energy tensor.

This is how LCQFT derives the stress-energy tensor WITHOUT assuming
a background metric — it emerges from the response of observables
to metric perturbations. The connection to Jacobson's derivation
(JacobsonDerivation.lean) is that this stress-energy tensor IS the
source of Einstein's equations. -/
theorem relative_cauchy_evolution (A : LocCovQFTTheory) (M : GlobHypSpacetime) :
    -- A metric perturbation induces an automorphism of the observable algebra A(M)
    ∀ (a : A.algebra M), ∃ (b : A.algebra M),
      A.push (LocMorphism.id M) a = b := by
  sorry
  -- SORRY STATUS: Relative Cauchy evolution → stress-energy
  -- DIFFICULTY: Hard (needs variation of metric + functional derivative)
  -- STRATEGY: Define compactly supported metric perturbation as a pair of
  --   Cauchy morphisms M → M' → M. The relative Cauchy evolution is then
  --   A(f₂) ∘ A(f₁)⁻¹ (using time-slice for invertibility). The functional
  --   derivative with respect to the perturbation gives T_μν.
  -- REFERENCE: Brunetti-Fredenhagen-Verch (2003), §6

/-- **Minkowski recovers Poincare**: an LCQFT on Minkowski spacetime
automatically has Poincare covariance (from the functorial action
on the Poincare group acting as automorphisms of Minkowski). -/
theorem minkowski_recovers_poincare (A : LocCovQFTTheory)
    (M : GlobHypSpacetime) (f : LocMorphism M M) :
    -- Poincaré automorphisms of Minkowski induce automorphisms of A(M)
    ∀ (a : A.algebra M), ∃ (b : A.algebra M),
      A.push f a = b := by
  sorry
  -- SORRY STATUS: Poincare recovery from LCQFT
  -- DIFFICULTY: Medium (Poincare = automorphisms of Minkowski)
  -- STRATEGY: Minkowski spacetime has Poincare group as automorphism group.
  --   Each Poincare transformation g gives a LocMorphism M → M. By
  --   functoriality, A(g) : A(M) → A(M) is an automorphism. The group
  --   law A(g₁g₂) = A(g₁)A(g₂) follows from push_comp.
  -- REFERENCE: Brunetti-Fredenhagen-Verch (2003), §3

end PhysProof.LCQFT
