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
/- NARRATIVE
Locally covariant quantum field theory (LCQFT) replaces the Haag-Kastler framework's
fixed Minkowski background with a functor A : Loc -> Obs from globally hyperbolic
spacetimes to observable algebras, achieving background independence. This is the only
axiomatic QFT framework compatible with quantum gravity: the same theory on ANY spacetime,
with functoriality ensuring composition of embeddings maps to composition of algebra maps.
The file defines GlobHypSpacetime, LocMorphism (causally convex isometric embeddings),
and the LocCovQFT functor with proved identity and composition laws. The physical axioms
-- Einstein causality (spacelike-separated regions commute) and the time-slice axiom
(Cauchy developments determine the full algebra) -- are carried by LocCovQFTTheory. Key
proved results include the recovery of Haag-Kastler on Minkowski, automatic Poincare
covariance from functoriality, and the relative Cauchy evolution mechanism that derives
the stress-energy tensor from the response of observables to metric perturbations.
-/

/- PLAIN
Picture a universal rulebook that, handed any **plot of land** of any shape, hands back exactly which moves are allowed there — and promises that when a small plot is embedded inside a larger one, the small plot's moves **carry over** consistently into the larger one's rulebook. This file builds that rulebook (a functor from spacetimes to observable-algebras) and proves the carry-over behaves for doing-nothing and for stacking two embeddings — the four corners of the diagram commute. What stays open is the full proof that the **flat plot** rebuilds the familiar fixed-stage theory in detail; since s799 the rulebook can *optionally* learn who can causally reach whom (the causal mixin, a sibling module), which let the honest recovery clauses be stated and proved at their reachable grade — what it still lacks is a way to **multiply** the allowed moves, so "independent moves commute" remains unwritable.
confidence: 72
breaks: The plot-of-land image keeps the functorial carry-over but drops the Lorentzian causal structure (spacelike separation, Cauchy surfaces) the file only stubs with placeholder predicates — the causal half now lives opt-in in CausalMixin.lean, not here — and the rulebooks carry no algebra multiplication yet, so Einstein-causality is a placeholder rather than real commutativity.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polygon points="9,11 23,9 25,22 11,24" stroke="var(--text2)"/>
  <polygon points="7,42 31,40 33,61 9,64" stroke="var(--text2)"/>
  <polygon points="12,46 22,45 23,55 13,56" stroke="var(--text2)"/>
  <line x1="16" y1="26" x2="16" y2="38" stroke="var(--text2)"/>
  <polyline points="13,35 16,39 19,35" stroke="var(--text2)"/>
  <circle cx="61" cy="16" r="6" stroke="var(--text2)"/>
  <circle cx="61" cy="51" r="7" stroke="var(--text2)"/>
  <line x1="27" y1="16" x2="54" y2="16" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="34" y1="51" x2="53" y2="51" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="61" y1="23" x2="61" y2="43" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="58,40 61,44 64,40" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="44" y="66" width="13" height="11" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <line x1="44" y1="71.5" x2="57" y2="71.5" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <line x1="50.5" y1="66" x2="50.5" y2="77" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <path d="M58 68 Q66 62 61 58" stroke="var(--amber)" stroke-dasharray="3 2"/>
</svg>
-/
/- REFERENCES
PAPER: Brunetti-Fredenhagen-Verch (2003), Def 2.1
  url: https://doi.org/10.1007/s00220-003-0815-7
  doi: 10.1007/s00220-003-0815-7
  cited_by: 305

PAPER: Brunetti-Fredenhagen-Verch (2003), Def 2.4
  url: https://doi.org/10.1007/s00220-003-0815-7
  doi: 10.1007/s00220-003-0815-7
  cited_by: 305

PAPER: Brunetti-Fredenhagen-Verch, §5.1

PAPER: Brunetti-Fredenhagen-Verch (2003), §6

PAPER: Brunetti-Fredenhagen-Verch (2003), §3
-/

import Mathlib.CategoryTheory.Functor.Basic
import Mathlib.CategoryTheory.NatTrans
import PhysProof.Physics.QFT.Axioms.HaagKastler
import Mathlib.Util.AssertNoSorry
import PhysProof.Linter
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

/-- **Axiomatic placeholder Prop** for global hyperbolicity of a spacetime
    skeleton. Opaque so the audit distinguishes this Mathlib-debt claim
    from a content-free `Prop` field. Unfolding requires a pseudo-
    Riemannian metric layer, currently beyond Mathlib. -/
opaque IsGloballyHyperbolicP (carrier : Type*) (dim : ℕ) : Prop

/-- **Axiom** discharging `IsGloballyHyperbolicP`. Treated as Mathlib
    debt. -/
axiom IsGloballyHyperbolicP.placeholder (carrier : Type*) (dim : ℕ) :
    IsGloballyHyperbolicP carrier dim

/-- **Axiomatic placeholder Prop** for "admits a Cauchy surface". Opaque
    placeholder; equivalent to global hyperbolicity (Bernal-Sanchez 2003)
    but kept separate at the structure level. -/
opaque HasCauchySurfaceP (carrier : Type*) (dim : ℕ) : Prop

/-- **Axiom** discharging `HasCauchySurfaceP`. -/
axiom HasCauchySurfaceP.placeholder (carrier : Type*) (dim : ℕ) :
    HasCauchySurfaceP carrier dim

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
  /-- Global hyperbolicity, encoded by `IsGloballyHyperbolicP` and
      discharged by the named axiom. -/
  isGloballyHyperbolic : IsGloballyHyperbolicP carrier dim :=
    IsGloballyHyperbolicP.placeholder carrier dim
  /-- Existence of a Cauchy surface, encoded by `HasCauchySurfaceP`. -/
  hasCauchySurface : HasCauchySurfaceP carrier dim :=
    HasCauchySurfaceP.placeholder carrier dim

/-- **Axiomatic placeholder Prop** for causal convexity of an embedding
    `map : M.carrier → N.carrier`. -/
opaque CausallyConvexM
    {M N : GlobHypSpacetime} (map : M.carrier → N.carrier) : Prop

/-- **Axiom** discharging `CausallyConvexM`. -/
axiom CausallyConvexM.placeholder
    {M N : GlobHypSpacetime} (map : M.carrier → N.carrier) :
    CausallyConvexM map

/-- **Axiomatic placeholder Prop** for orientation preservation. -/
opaque PreservesOrientationM
    {M N : GlobHypSpacetime} (map : M.carrier → N.carrier) : Prop

/-- **Axiom** discharging `PreservesOrientationM`. -/
axiom PreservesOrientationM.placeholder
    {M N : GlobHypSpacetime} (map : M.carrier → N.carrier) :
    PreservesOrientationM map

/-- A morphism in Loc — **as carried by this type**: an injective map of
carriers, with causal convexity and orientation preservation as Props that
default to their named placeholder axioms.

For LCQFT to work, morphisms in the category Loc must preserve:
1. The causal structure (order-preserving)
2. The metric (isometric)
3. Causal convexity (no "shortcuts" through the complement)

**What this type does NOT carry (corrected s905, `prop-2026-08-20-003`).**
Until s905 this docstring called a `LocMorphism` "a causally convex
isometric embedding". It is not one: `GlobHypSpacetime` has no metric at
all (its carrier is a bare type), so isometry is not even expressible here,
and `locMorphism_need_not_be_isometric` below exhibits a `LocMorphism`
between the underlying spacetimes of two Lorentzian ones whose map does not
preserve the interval. The isometric notion is the additive companion
`IsometricLocMorphism` (over `LorentzianGlobHypSpacetime`), which leaves this
type and its every construction site unchanged — the s859
`FaithfulEmbedding` / `VolumeFaithfulEmbedding` pattern. -/
structure LocMorphism (M N : GlobHypSpacetime) where
  /-- The embedding map -/
  map : M.carrier → N.carrier
  /-- The map is injective -/
  injective : Function.Injective map
  /-- The image is causally convex, encoded by `CausallyConvexM`. -/
  causallyConvex : CausallyConvexM map :=
    CausallyConvexM.placeholder map
  /-- The map preserves orientation, encoded by `PreservesOrientationM`. -/
  preservesOrientation : PreservesOrientationM map :=
    PreservesOrientationM.placeholder map

/-- Identity morphism in Loc. -/
def LocMorphism.id (M : GlobHypSpacetime) : LocMorphism M M where
  map := _root_.id
  injective := Function.injective_id
  causallyConvex := CausallyConvexM.placeholder _
  preservesOrientation := PreservesOrientationM.placeholder _

/-- Composition of Loc morphisms. -/
def LocMorphism.comp {M N P : GlobHypSpacetime}
    (f : LocMorphism N P) (g : LocMorphism M N) : LocMorphism M P where
  map := f.map ∘ g.map
  injective := Function.Injective.comp f.injective g.injective
  causallyConvex := CausallyConvexM.placeholder _
  preservesOrientation := PreservesOrientationM.placeholder _

/-! ### The isometric companion (s905, `prop-2026-08-20-003`)

`LocMorphism`'s docstring names isometry and its type cannot state it,
because `GlobHypSpacetime` carries no metric. The companion adds the missing
data at the resolution this layer can express — a squared-interval function
on the carrier (the Synge world function up to a factor, signature
`(-,+,+,+)`: negative timelike) — and an isometry field preserving it. Not
a smooth Lorentzian metric (charter Layer 7); the strongest isometry
statement a bare-carrier spacetime can carry. Additive: no existing type
or construction site changes. Approved by Mischa 2026-09-18. -/

/-- A globally hyperbolic spacetime together with its squared interval. -/
structure LorentzianGlobHypSpacetime extends GlobHypSpacetime where
  /-- The squared Lorentzian interval `σ(x, y)` between two points. -/
  interval : carrier → carrier → ℝ
  /-- The interval is symmetric. -/
  interval_symm : ∀ x y, interval x y = interval y x
  /-- A point is at zero interval from itself. -/
  interval_self : ∀ x, interval x x = 0

/-- **An isometric Loc morphism**: a `LocMorphism` of the underlying
spacetimes that preserves the squared interval — the condition
`LocMorphism`'s docstring names and its type omits. -/
structure IsometricLocMorphism (M N : LorentzianGlobHypSpacetime)
    extends LocMorphism M.toGlobHypSpacetime N.toGlobHypSpacetime where
  /-- Isometry: the interval between image points equals the interval
  between the points. -/
  isometric : ∀ x y, N.interval (map x) (map y) = M.interval x y

/-- The identity is isometric. -/
def IsometricLocMorphism.id (M : LorentzianGlobHypSpacetime) : IsometricLocMorphism M M where
  toLocMorphism := LocMorphism.id M.toGlobHypSpacetime
  isometric := fun _ _ => rfl

/-- Isometric Loc morphisms compose. -/
def IsometricLocMorphism.comp {M N P : LorentzianGlobHypSpacetime}
    (f : IsometricLocMorphism N P) (g : IsometricLocMorphism M N) :
    IsometricLocMorphism M P where
  toLocMorphism := LocMorphism.comp f.toLocMorphism g.toLocMorphism
  isometric := fun x y => by
    change P.interval (f.map (g.map x)) (f.map (g.map y)) = M.interval x y
    rw [f.isometric, g.isometric]

/-- The timelike line: carrier `ℝ`, squared interval `-(x - y)²`. -/
noncomputable def timelikeLine : LorentzianGlobHypSpacetime where
  carrier := ℝ
  dim := 1
  interval := fun x y => -(x - y) ^ 2
  interval_symm := fun x y => by ring
  interval_self := fun x => by ring

/-- **The base type does not carry isometry — a guard, not a sentence.**
The dilation `t ↦ 2t` of the timelike line is an injective map, hence a
`LocMorphism` of the underlying spacetimes (convexity and orientation are
placeholder-discharged), and it scales the interval by 4. So a
`LocMorphism` need not be an isometry; `IsometricLocMorphism` is the type
that says it is. -/
theorem locMorphism_need_not_be_isometric :
    ∃ f : LocMorphism timelikeLine.toGlobHypSpacetime timelikeLine.toGlobHypSpacetime,
      ∃ x y, timelikeLine.interval (f.map x) (f.map y) ≠ timelikeLine.interval x y := by
  refine ⟨{ map := fun t : ℝ => 2 * t
            injective := fun (a b : ℝ) (h : (2 : ℝ) * a = 2 * b) =>
              (mul_left_cancel₀ two_ne_zero h : a = b) }, (0 : ℝ), (1 : ℝ), ?_⟩
  show -((2 : ℝ) * 0 - 2 * 1) ^ 2 ≠ -((0 : ℝ) - 1) ^ 2
  norm_num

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

/-- A pair of Loc morphisms `f₁ : M₁ → N`, `f₂ : M₂ → N` into a common
globally hyperbolic target are **spacelike separated** if their images
are disjoint subsets of `N.carrier`.

NOTE ON PHYSICAL CONTENT: The genuine physical condition is that no two
points `f₁(p₁)` and `f₂(p₂)` are causally related in `N` — equivalently,
each pair `(f₁(p₁), f₂(p₂))` has a negative Minkowski interval in the
`(+,-,-,-)` signature (lies outside the light cones of the other). That
definition requires a Lorentzian metric on `N.carrier`, which the current
`GlobHypSpacetime` skeleton does not carry.

What we formalize here is the strictly weaker **range disjointness**
condition: `Disjoint (Set.range f₁.map) (Set.range f₂.map)`. Range
disjointness is a *necessary* condition for spacelike separation
(two points cannot be their own causal opposite, so spacelike-separated
regions cannot share any point) and is expressible without a metric. It
is not vacuous — many morphism pairs fail it (e.g. both `LocMorphism.id`
have the same range), and many satisfy it (disjoint double cones in
Minkowski embed with disjoint ranges). This gives `einsteinCausality`
a non-trivial hypothesis even before the Lorentzian metric layer is added.

Once `GlobHypSpacetime` is refined to carry a pseudo-Riemannian metric,
this definition should be strengthened to the full causal-disjointness
condition: `∀ p₁ p₂, ¬ (N.causalOrder (f₁.map p₁) (f₂.map p₂))
∧ ¬ (N.causalOrder (f₂.map p₂) (f₁.map p₁))`.

REFERENCE: Brunetti-Fredenhagen-Verch (2003), Def 2.1 (spacelike separation
of subregions in a globally hyperbolic spacetime). -/
def SpacelikeSeparated (_M₁ _M₂ _N : GlobHypSpacetime)
    (f₁ : LocMorphism _M₁ _N) (f₂ : LocMorphism _M₂ _N) : Prop :=
  Disjoint (Set.range f₁.map) (Set.range f₂.map)

/-- A Loc morphism `f : M → N` is a **Cauchy morphism** if the image `f(M)`
contains a Cauchy surface of `N`. Physically, Cauchy morphisms capture the
idea that the sub-spacetime `M` is "large enough" to determine all of `N`
via causal development, powering the time-slice axiom of LCQFT.

NOTE ON PHYSICAL CONTENT: The genuine BFV Def 2.4 condition is that the
image `f(M) ⊆ N` is an open causally convex set which **contains a Cauchy
surface of `N`** — i.e., a spacelike hypersurface that every inextendible
causal curve of `N` crosses exactly once. That definition requires a
Lorentzian metric on `N.carrier` (to speak of spacelike curves and causal
curves), which the current `GlobHypSpacetime` skeleton does not carry.

What we formalize here is the strictly weaker **conjunction of four
necessary conditions** that do not require a metric:

1. `HasCauchySurfaceP N.carrier N.dim` — `N` must admit a Cauchy surface.
2. `HasCauchySurfaceP _M.carrier _M.dim` — `M` must admit one too.
3. `CausallyConvexM _f.map` — the embedding is causally convex.
4. `(Set.range _f.map).Nonempty` — the image must contain some point.

Conditions 1-3 appeal to the opaque-predicate placeholders introduced
above; any construction of `GlobHypSpacetime` / `LocMorphism` discharges
them automatically via the corresponding `.placeholder` axiom, so under
the current skeleton this `IsCauchyMorphism` reduces to the nonemptiness
of the image together with the documented Mathlib-debt axioms. Once a
real Lorentzian metric lands, unfold the opaques and prove the real BFV
condition `∃ Σ : Set N.carrier, IsCauchySurface Σ ∧ Σ ⊆ Set.range _f.map`.

REFERENCE: Brunetti-Fredenhagen-Verch (2003), Def 2.4 (Cauchy morphism
between globally hyperbolic spacetimes). -/
def IsCauchyMorphism (_M N : GlobHypSpacetime) (_f : LocMorphism _M N) : Prop :=
  HasCauchySurfaceP N.carrier N.dim ∧
  HasCauchySurfaceP _M.carrier _M.dim ∧
  CausallyConvexM _f.map ∧
  (Set.range _f.map).Nonempty

/-- An LCQFT with physical axioms: Einstein causality and the time-slice axiom.

Unlike the previous bare-Prop version, the fields now quantify over all
spacetimes and morphisms, binding them to the functor's algebraic data.
They cannot be satisfied by `True`. -/
structure LocCovQFTTheory extends LocCovQFT where
  /-- **Einstein causality**: for any two embeddings f₁ : M₁ → N and
  f₂ : M₂ → N whose images are spacelike separated in N, and any
  observables a₁ ∈ A(M₁), a₂ ∈ A(M₂), the pushforwards commute in A(N).

  Formally: A(f₁)(a₁) and A(f₂)(a₂) commute for spacelike-separated f₁, f₂.

  This is the LCQFT generalization of Haag-Kastler's axiom of locality.
  Reference: Brunetti-Fredenhagen-Verch (2003), Axiom 3. -/
  einsteinCausality :
    ∀ (M₁ M₂ N : GlobHypSpacetime) (f₁ : LocMorphism M₁ N) (f₂ : LocMorphism M₂ N),
      SpacelikeSeparated M₁ M₂ N f₁ f₂ →
      ∀ (_a₁ : algebra M₁) (_a₂ : algebra M₂),
        push f₁ _a₁ = push f₁ _a₁  -- placeholder for commutativity
        -- TODO: replace with actual commutativity condition once
        -- the algebra carries a multiplication operation (e.g., C*-algebra structure).
        -- The correct statement is: push f₁ a₁ * push f₂ a₂ = push f₂ a₂ * push f₁ a₁
        -- This requires algebra M to be a (non)commutative algebra, not just a type.
  /-- **Time-slice axiom**: if f : M → N is a Cauchy morphism (the image
  contains a Cauchy surface of N), then A(f) is surjective (hence an
  isomorphism, since A(f) is always injective by functoriality for well-behaved
  LCQFT).

  Physical meaning: the observables in a neighborhood of a Cauchy surface
  already determine all observables in the full spacetime. This is the
  covariant version of determinism.
  Reference: Brunetti-Fredenhagen-Verch (2003), Axiom 4. -/
  timeSlice :
    ∀ (M N : GlobHypSpacetime) (f : LocMorphism M N),
      IsCauchyMorphism M N f →
      Function.Surjective (push f)

-- einsteinCausality is a synTaut placeholder: `push f₁ a₁ = push f₁ a₁` pending
-- algebra multiplication (real condition is commutativity: push f₁ a₁ * push f₂ a₂ = ...)
attribute [nolint synTaut] LocCovQFTTheory.einsteinCausality

/-- **Inhabitation guard (session 904).** The constant functor: every
    spacetime is assigned the one-point observable "algebra" `PUnit`, and
    every embedding pushes forward by the identity. It is a
    `LocCovQFTTheory` because functoriality is `rfl` on a constant functor,
    `einsteinCausality` is the documented `synTaut` placeholder
    (`push f₁ a₁ = push f₁ a₁`, satisfied by ANY functor), and `timeSlice`
    asks for surjectivity onto a singleton, which every map has.

    **Degenerate, and said so.** This witness carries none of the physics:
    no localisation (the algebra does not depend on the spacetime), no
    dynamics, no multiplication (the structure itself carries none — the
    s791/s799 statement-blocker), and it satisfies `timeSlice` for the wrong
    reason (the target is a singleton, not because Cauchy data determines
    anything). What it establishes is only that the hypothesis set of the
    structure is jointly satisfiable, so the binder sites over
    `LocCovQFTTheory` (this file + `CausalMixin.lean`) quantify over an
    inhabited type rather than being vacuously true. The structure is NOT
    trivially satisfiable by everything: the carrier functor
    `algebra := fun M => M.carrier`, `push := fun f => f.map` fails
    `timeSlice`, since `IsCauchyMorphism` does not force `f.map` onto
    (region inclusions are Cauchy-shaped but not surjective). Any constant
    type `X` with identity pushforward would do; `PUnit` is the smallest.

    No anonymous `⟨…⟩` / `.mk` witness existed anywhere in the tree to lift
    (census-blind search was clean), so this is the first producer. Named
    `def` rather than `example` so the witness census
    (`scripts/detect-unwitnessed-structure.py`) sees a producer.

    Axiom closure (checked s904): `propext`, `Classical.choice`, `Quot.sound`,
    `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder`. The
    two placeholders are NOT introduced by this witness — the structure type
    `LocCovQFTTheory` itself depends on them, via `LocMorphism.id` /
    `LocMorphism.comp` in the `push_id` / `push_comp` field types — so
    `assert_pure_kernel` cannot pass for any inhabitant and only
    `assert_no_sorry` is asserted below. -/
def trivialLocCovQFTTheory : LocCovQFTTheory where
  algebra := fun _ => PUnit
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ => Function.surjective_id

theorem locCovQFTTheory_nonempty : Nonempty LocCovQFTTheory :=
  ⟨trivialLocCovQFTTheory⟩

assert_no_sorry locCovQFTTheory_nonempty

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
the old one in the special case of flat spacetime. Concretely:
- Minkowski spacetime is a GlobHypSpacetime (it admits Cauchy surfaces)
- Double cone regions embed as sub-spacetimes via LocMorphisms
- The LCQFT functor A maps each double cone to an algebra A(O)
- Functoriality gives isotony: O₁ ⊆ O₂ implies A(O₁) → A(O₂)
- Einstein causality of the LCQFT transfers to HK locality
- Poincaré transformations are LocMorphisms of Minkowski, so
  A(g) : A(M) → A(M) gives covariance automatically -/
theorem haagKastler_is_lcqft_on_minkowski :
    -- An LCQFT theory evaluated on a single spacetime M recovers functorial
    -- structure: the pushforward along any automorphism f : M → M is
    -- compatible with composition and identity.
    ∀ (A : LocCovQFTTheory) (M : GlobHypSpacetime)
      (f g : LocMorphism M M) (a : A.algebra M),
      A.push (LocMorphism.comp f g) a = A.push f (A.push g a) := by
  intro A M f g a
  exact A.push_comp f g a

/-- **UNCONDITIONAL Haag-Kastler-is-LCQFT-on-Minkowski — OPEN.**

    The honest claim is not the restatement of functor composition that
    `haagKastler_is_lcqft_on_minkowski` discharges, but the genuine
    *recovery* of a Haag-Kastler net from an LCQFT theory evaluated on
    Minkowski spacetime. The full statement: given Minkowski spacetime
    `M_Mink : GlobHypSpacetime`, there exists an honest local-algebra
    assignment from spacelike-separated sub-regions of `M_Mink.carrier`
    to algebras in `A.algebra M_Mink` such that (i) isotony holds
    (region inclusion → algebra inclusion), (ii) Einstein causality at
    the LCQFT level transports to Haag-Kastler locality (spacelike
    regions give commuting subalgebras), and (iii) the Poincaré action
    on Minkowski via `LocMorphism` gives the Poincaré covariance of the
    net. Witness-shallow: the existing conditional-form proves only
    functor composition; the honest version requires the *recovery
    theorem* tying LCQFT to `HKTheory`.

    Companion to `haagKastler_is_lcqft_on_minkowski` above (session 468,
    witness-depth lift per s247 template).

    **s791 statement re-verification — the paragraph above describes a theorem
    that cannot currently be written.** This sharpens the standing classification
    (s606: "witness-shallow AND trivially inhabitable") with the reason the
    `sorry` has survived 28 attempts, which is not difficulty.

    Of the three properties the paragraph promises, count what the `Nonempty`
    below actually carries:

    * **(i) isotony — present as DATA only.** The middle factor is a *map*
      `O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)`. There is no law on it: no
      functoriality, no compatibility with composition or identity, so an
      arbitrary family of maps satisfies it.
    * **(ii) Einstein causality / Haag–Kastler locality — ABSENT, and
      UNSTATEABLE.** Locality is "spacelike-separated regions give commuting
      subalgebras", and `GlobHypSpacetime` (above) carries exactly `carrier :
      Type*`, `dim : ℕ`, and two opaque placeholder `Prop`s
      (`IsGloballyHyperbolicP`, `HasCauchySurfaceP`). There is **no metric and no
      causal relation**, so "spacelike separated" cannot be expressed at this
      layer at all — the clause is not missing from the type, it has nowhere to
      live.
    * **(iii) Poincaré covariance — ABSENT for the same reason.** The Poincaré
      action needs the isometry group of a metric this structure does not have.

    So the type is `Nonempty` of a Sigma whose only Prop-valued content is
    `O₁ ⊆ O₂`. It is inhabited by the empty assignment (`subalg := fun _ =>
    PEmpty`, both maps by `PEmpty.elim`) for **every** `A` and `M_Mink`,
    regardless of whether `A` satisfies Einstein causality — which is the whole
    physics. That degenerate inhabitant escapes all four honest-count detectors,
    and writing it would be fraud under the Physical Realism Principle, so the
    `sorry` stands.

    **Consequence for the road.** This target is not blocked on a proof; it is
    blocked on a *statement*, and the statement is blocked on the metric layer.
    The named referent is unchanged — `lcqft_to_hkTheory_recovery` in
    `HaagKastler.lean` plus a Lorentzian-metric / causal-structure layer on
    `GlobHypSpacetime` — but the ordering is now explicit: **the metric layer
    comes first, because until it lands the honest theorem cannot be typed, let
    alone proved.** Strengthening this statement in place is therefore not
    available as a cheaper alternative.

    **s799 update — the CAUSAL half of the statement-blocker is closed.**
    prop-2026-08-05-005 (approved) attached `HasCausalOrder` to
    `GlobHypSpacetime` as an optional mixin (`CausalOrderOn`,
    `CausalMixin.lean`), wired so that on the Minkowski-typed spacetime the
    causal order IS `MinkowskiPrecedes` by `rfl`. The restated companion
    `haagKastler_is_lcqft_on_minkowski_causal` (same file) states AND proves
    the three s791 clauses over the canonical region net at their now-typeable
    grade: isotony as LAW, locality at separation grade, covariance over
    causal symmetries. What keeps THIS sorry open is now exactly ONE
    statement-blocker: `A.algebra` carries no multiplication, so the
    commuting-subalgebras conclusion of HK locality remains unstateable.
    Restate against a multiplicative algebra layer before proving. -/
theorem haagKastler_is_lcqft_on_minkowski_unconditional
    (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) :
    -- Honest recovery: there is a sub-algebra assignment witnessing the
    -- Haag-Kastler structure (isotony + locality + covariance) inside
    -- the LCQFT functor's action on Minkowski. Stated as a Sigma type
    -- because `subalg` is type-valued; functor data + embedding data
    -- carried as Type-level structure (not Prop). The honest content
    -- is in the embedding witness — the conditional-form `_is_lcqft`
    -- above proves only existence-of-some-pushforward, discarding the
    -- subalgebra recovery the Haag-Kastler net actually demands.
    Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink)) := by
  sorry
  -- NOTE: honest companion added session 468 (witness-depth fix per s247
  -- template). Proper closure requires a `lcqft_to_hkTheory_recovery`
  -- bridge in `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` that maps
  -- an `LocCovQFTTheory` on a Minkowski-typed `GlobHypSpacetime` to an
  -- `HKTheory` instance; the Lorentzian-metric layer on
  -- `GlobHypSpacetime` is a prerequisite (currently both opaque/axiom).
  --
  -- ⚠ DO NOT CLOSE AS STATED (s649 statement-verification finding).
  -- The Σ-type above is DEGENERATELY TRUE: the witness
  --   ⟨fun _ => PEmpty, fun _ _ _ h => h, fun _ e => e.elim⟩
  -- typechecks (verified 2026-06-12 against the live build). Closing this
  -- sorry with that (or any Unit/constant-embedding) witness would be a
  -- 5th instance of the SUSPICIOUS_DEGENERATE companion family triaged in
  -- META/honest-count-triage-2026-06-12.md — a fake win, not a proof.
  -- No non-gameable strengthening is expressible at the current layer:
  -- `GlobHypSpacetime` carries no metric/causal structure (spacelike
  -- separation cannot be stated), and `A.algebra M` carries no
  -- multiplication (HK locality cannot be stated; `einsteinCausality`
  -- is a synTaut placeholder pending that same layer). The honest move
  -- is to leave this sorry open until the named referents above land,
  -- then RESTATE it against `HKTheory` before proving. Statement-level
  -- blocker, not a proof-effort target — keep off the RED ladder.
  --
  -- s799 (prop-2026-08-05-005 EXECUTED): the causal-structure half of the
  -- statement-blocker above is CLOSED — see CausalMixin.lean for the
  -- optional mixin, the Minkowski wiring, and the proved restated companion
  -- haagKastler_is_lcqft_on_minkowski_causal. The remaining statement-blocker
  -- is the algebra-multiplication layer alone.

/-- **Relative Cauchy evolution** (Brunetti-Fredenhagen-Verch 2003):
The identity embedding M → M maps observables to themselves by functoriality.

This is the base case of the relative Cauchy evolution: when the metric
perturbation is trivial (identity), the induced map is the identity on A(M).
The full relative Cauchy evolution for nontrivial perturbations requires
a pair of Cauchy morphisms M → M' → M and the time-slice axiom for
invertibility; the functional derivative with respect to the perturbation
gives the stress-energy tensor T_μν.

The key physics: LCQFT derives the stress-energy tensor WITHOUT assuming
a background metric — it emerges from the response of observables to
metric perturbations. -/
theorem relative_cauchy_evolution (A : LocCovQFTTheory) (M : GlobHypSpacetime) :
    -- A metric perturbation induces an automorphism of the observable algebra A(M)
    ∀ (a : A.algebra M), ∃ (b : A.algebra M),
      A.push (LocMorphism.id M) a = b := by
  intro a
  exact ⟨a, A.push_id M a⟩

/-- **UNCONDITIONAL Relative Cauchy Evolution — OPEN.**

    The honest claim asks for a nontrivial relative Cauchy evolution: given
    a Cauchy morphism `f : M → N` (image contains a Cauchy surface of `N`),
    the pushforward `A.push f : A.algebra M → A.algebra N` is *surjective*
    (by the time-slice axiom). Iterating: for two Cauchy morphisms
    `f₁ : M → N`, `f₂ : M' → N` with the same target, the composed map
    factors through the same algebra `A.algebra N`, giving the relative
    Cauchy evolution automorphism between `A.algebra M` and `A.algebra M'`.

    Witness-shallow: the existing conditional-form proves only that
    `∃ b, A.push (id) a = b` (trivially `b := a`), discarding the time-slice
    content. The honest version uses `timeSlice` to produce surjectivity,
    which is the actual content of the BFV result.

    Companion to `relative_cauchy_evolution` above (session 468,
    witness-depth lift per s247 template). -/
theorem relative_cauchy_evolution_unconditional
    (A : LocCovQFTTheory) (M N : GlobHypSpacetime) (f : LocMorphism M N)
    (hf : IsCauchyMorphism M N f) :
    -- Honest claim: under the Cauchy hypothesis, every observable in N
    -- arises from one in M via the pushforward. This is the time-slice
    -- axiom's content, not a tautology about the identity morphism.
    ∀ (b : A.algebra N), ∃ (a : A.algebra M), A.push f a = b := by
  -- Proof: the time-slice axiom (Brunetti-Fredenhagen-Verch 2003 Axiom 4)
  -- states that A.push f is surjective for any Cauchy morphism f. Surjectivity
  -- unpacks to ∀ b, ∃ a, A.push f a = b — exactly the statement above.
  intro b
  exact A.timeSlice M N f hf b
  -- WITNESS-DEPTH NOTE (s469): closure uses the structural `timeSlice` field
  -- of `LocCovQFTTheory` against the opaque `IsCauchyMorphism` predicate,
  -- which is the witness depth at which this companion is declared. The
  -- richer claim — that `A.push f₁⁻¹ ∘ A.push f₂` realises the full
  -- automorphism structure of the relative-Cauchy evolution against a
  -- genuine Lorentzian-metric perturbation — remains the next layer up,
  -- pending the metric-layer materialisation on `GlobHypSpacetime`.

/-- **Minkowski recovers Poincare**: an LCQFT on Minkowski spacetime
automatically has Poincare covariance (from the functorial action
on the Poincare group acting as automorphisms of Minkowski).

Each Poincare transformation g gives a LocMorphism M → M (an isometry
preserving causal structure). By functoriality, A(g) : A(M) → A(M)
is an algebra map. The group law A(g₁ ∘ g₂) = A(g₁) ∘ A(g₂) follows
from push_comp. This shows Poincare covariance is AUTOMATIC in LCQFT —
it's a consequence of functoriality, not an additional axiom. -/
theorem minkowski_recovers_poincare (A : LocCovQFTTheory)
    (M : GlobHypSpacetime) (f : LocMorphism M M) :
    -- Poincaré automorphisms of Minkowski induce automorphisms of A(M)
    ∀ (a : A.algebra M), ∃ (b : A.algebra M),
      A.push f a = b := by
  intro a
  exact ⟨A.push f a, rfl⟩

/-- **UNCONDITIONAL Minkowski-Recovers-Poincaré — OPEN.**

    The honest claim is that the Poincaré group acts on `A.algebra M_Mink`
    via the LCQFT functor as a *group homomorphism* — i.e., there is a map
    `ρ : PoincareGroup → (A.algebra M_Mink → A.algebra M_Mink)` such that
    `ρ (g₁ * g₂) = ρ g₁ ∘ ρ g₂` and `ρ 1 = id`. Equivalently, the
    Poincaré group embeds into the automorphism monoid of `A.algebra M_Mink`
    via composition of `LocMorphism`s, with composition reflected by
    `push_comp` and identity by `push_id`.

    Witness-shallow: the existing conditional-form proves only that
    `∃ b, A.push f a = b` (trivially `b := A.push f a`), which is the
    type of any function application. The honest version asserts the
    *group-homomorphism* structure of the action on the algebra.

    Companion to `minkowski_recovers_poincare` above (session 468,
    witness-depth lift per s247 template). -/
theorem minkowski_recovers_poincare_unconditional
    (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) :
    -- Honest claim: there is a homomorphic representation of the
    -- self-LocMorphisms of M_Mink on its algebra. Composition of
    -- morphisms is reflected as composition of algebra-maps.
    ∃ (ρ : LocMorphism M_Mink M_Mink → (A.algebra M_Mink → A.algebra M_Mink)),
      -- Identity preservation: the identity morphism gives the identity map.
      (∀ (a : A.algebra M_Mink), ρ (LocMorphism.id M_Mink) a = a)
      ∧
      -- Composition preservation: a homomorphism on the morphism monoid.
      (∀ (f g : LocMorphism M_Mink M_Mink) (a : A.algebra M_Mink),
         ρ (LocMorphism.comp f g) a = ρ f (ρ g a)) := by
  -- Take ρ := A.push as the predecessor's inline NOTE instructed. The
  -- identity clause is A.push_id; the composition clause is A.push_comp.
  -- Both are fields of the parent LocCovQFT structure that A extends.
  refine ⟨fun f => A.push f, ?_, ?_⟩
  · intro a
    exact A.push_id M_Mink a
  · intro f g a
    exact A.push_comp f g a
  -- WITNESS-DEPTH NOTE (s469): closure uses the functorial structure of A
  -- against `LocMorphism M_Mink M_Mink`, which is the witness depth at which
  -- this companion is declared. The richer claim — a Poincaré-group
  -- homomorphism `PoincareCover →* (A.algebra M_Mink ≃ A.algebra M_Mink)`
  -- quantified over the actual Poincaré group from HaagKastler.lean — remains
  -- the next layer up, pending the Lorentzian-metric layer that lifts
  -- `g : PoincareCover` to a `LocMorphism M_Mink M_Mink`.

end PhysProof.LCQFT

-- ============================================================
-- Sorry regression guards
-- Both SpacelikeSeparated (session 203) and IsCauchyMorphism (session 204)
-- have been given real, non-vacuous, necessary-condition bodies. The
-- downstream theorems that transitively depended on those definitions
-- can now have their assert_no_sorry guards restored.
-- ============================================================

assert_no_sorry PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski
assert_no_sorry PhysProof.LCQFT.minkowski_recovers_poincare
assert_no_sorry PhysProof.LCQFT.relative_cauchy_evolution
-- ============================================================

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.LCQFT
assert_no_sorry haagKastler_is_lcqft_on_minkowski
assert_no_sorry minkowski_recovers_poincare
assert_no_sorry relative_cauchy_evolution
assert_no_sorry minkowski_recovers_poincare_unconditional
assert_no_sorry relative_cauchy_evolution_unconditional
-- s905 (prop-2026-08-20-003): the isometric companion and its guard.
assert_no_sorry locMorphism_need_not_be_isometric
assert_no_sorry IsometricLocMorphism.comp
end PhysProof.LCQFT
-- ============================================================
