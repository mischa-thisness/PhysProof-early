import PhysProof.Physics.QFT.Axioms.CausalMixin
import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiCausalSet
import PhysProof.Util.AssertPureKernel

/-!
# s1063: the four LCQFT placeholders cannot be given their textbook readings

META evidence about the four Mathlib-debt placeholder pairs of
`PhysProof/Physics/QFT/Axioms/LCQFT.lean`:

* `IsGloballyHyperbolicP (carrier : Type*) (dim : ℕ) : Prop` (line 126) and its axiom
  `IsGloballyHyperbolicP.placeholder` (line 130), for EVERY carrier type and dimension;
* `HasCauchySurfaceP (carrier : Type*) (dim : ℕ) : Prop` (line 136) and its axiom (line 139);
* `CausallyConvexM {M N : GlobHypSpacetime} (map : M.carrier → N.carrier) : Prop`
  (line 166) and its axiom (line 170), for EVERY map;
* `PreservesOrientationM {M N} (map : M.carrier → N.carrier) : Prop` (line 175) and its
  axiom (line 179), for EVERY map.

`GlobHypSpacetime` (line 151) uses the first two as default proofs of its fields, and
`LocMorphism` (line 202) uses the last two. None of the four opaques takes a metric, a
causal order or a topology as an argument. So a definition of any of them cannot refer to
the particular causal structure that the tree attaches to a spacetime (`CausalOrderOn`,
`CausalGlobHyp.order`). It can only ignore that structure or quantify over all choices of
it. This file shows that this blindness is fatal for each textbook reading. The
counterexamples are either in-tree objects (`minkowskiGlobHyp`, `CausalGlobHyp.mink`, the
s793 order) or are built here by applying in-tree constructors (`minkowskiRegion`,
`minkowskiRegionEmbed`, `causalSymmetryMorphism`, `CausalOrderOn`, `CausalGlobHyp`,
`CausalEmbedding.regionEmbed`) to new arguments: the two-point set `{0, e₀}`, the puncture
`ℝ⁴ \ {e₀/2}`, the maps `x ↦ -x` and parity, and chaotic orders. The specific morphisms
(`pairEmbed`, `negMorphism`, `parityMorphism`, `negIsometric`, `parityIsometric`), parity
itself, `minkLorentzian` and the chaotic spacetimes are new in this file.

Every result has the form "every reading that entails X is refuted", never "the axiom is
false". With the opaques left opaque, the environment has the model in which each opaque is
`True` (the opaque census `META/s1062-opaque-placeholder-census` records that each opaque
stores the value `True`), so the axioms are consistent as they stand. What is refuted is the
plan to unfold an opaque into its textbook meaning while keeping its axiom.

## What is proved

Declarations marked (PK) are pure kernel: `#print axioms` shows at most `propext`,
`Classical.choice` and `Quot.sound`, and each carries an `assert_pure_kernel` guard. Every
other declaration mentions a concrete `GlobHypSpacetime` (`minkowskiGlobHyp`, a Minkowski
region, `chaoticGlobHyp`), and no such value can be written without the axioms
`IsGloballyHyperbolicP.placeholder` and `HasCauchySurfaceP.placeholder`, since the field
types are opaque. Those declarations disclose their project axioms, and Part G pins each
axiom list with `#guard_msgs` on `#print axioms`.

* **Part A (the s793 order is causal; causal convexity).** `minkowskiPrecedes_antisymm`
  (PK): `MinkowskiPrecedes` is antisymmetric. It is transported from the in-tree
  `PoissonMinkowskiCausalSet.precedes_antisymm`, which states it on
  `EuclideanSpace ℝ (Fin 4)`. It is not a new result. `IsAntisymmOrder` and
  `HasClosedCausalLoop` (two distinct points, each in the causal past of the other) are
  complementary (`isAntisymmOrder_iff_not_closedLoop`, PK). `IsCausallyConvex S` is the
  order form of causal convexity: whatever lies causally between two points of `S` is in
  `S`. The two-point set `pairAB = {0, e₀}` is not causally convex
  (`pairAB_not_causallyConvex`, PK): `midAB = e₀/2` lies between its points. Positive
  controls (PK): the slab `|t| < 1`, the whole space, and every singleton (the singleton
  case uses antisymmetry). Twins (PK): under a chaotic order a singleton is not convex, and
  the time-only relation `x₀ ≤ y₀` is not antisymmetric, so the Lorentz clause of
  `MinkowskiPrecedes` is what makes the order causal.
* **Part B (`CausallyConvexM`).** `pairEmbed := minkowskiRegionEmbed pairAB` is the
  `LocMorphism` that the in-tree constructor `minkowskiRegionEmbed` gives at the new argument
  `pairAB`. It carries `CausallyConvexM` by default, and its image is not causally
  convex (`pairEmbed_image_not_causallyConvex`). `convexityReading_not_universal`: no
  predicate `P` on maps into `minkowskiGlobHyp` can both entail causal convexity of the image
  and hold on every injective map, which is what the axiom asserts. Its only project axioms
  are the two `GlobHypSpacetime` ones. `causallyConvexM_convexityReading_false` is the
  instance at the opaque (it adds `CausallyConvexM.placeholder`). Also: the causal embedding
  that the in-tree constructor `CausalEmbedding.regionEmbed` gives at `pairAB` preserves and
  reflects the order, and its image is still not causally convex
  (`causalEmbedding_reflects_but_image_not_convex`). So order reflection, which
  `LCQFTCausalLocality` calls the "shadow" of convexity, is strictly weaker than convexity.
* **Part C (`PreservesOrientationM`, time orientation).** `x ↦ -x` reverses
  `MinkowskiPrecedes` for every pair (`neg_precedes_iff`, PK). It is an injective Lorentz map
  (in-tree `isLorentzMap_neg`), hence a `LocMorphism` (`negMorphism`, built here) and an
  `IsometricLocMorphism` of the in-tree type, also built here (`negIsometric`, over
  `minkLorentzian`, Minkowski space with interval `⟪x - y, x - y⟫`). Both carry
  `PreservesOrientationM`. The time-orientation reading ("preserves `MinkowskiPrecedes`") is
  refuted for every `P` that holds on all injective Lorentz maps
  (`timeOrientationReading_not_universal`, PK) and at the opaque
  (`preservesOrientationM_timeReading_false`).
* **Part D (`PreservesOrientationM`, spacetime orientation (determinant sign)).** The sign
  of the determinant is the total, spacetime orientation, which is what the BFV morphism
  condition (cited below) calls "orientation". It is not spatial handedness: `x ↦ -x` (PT)
  keeps the determinant sign while it reverses both time orientation and spatial
  handedness (prose; this file proves the determinant and time facts, not handedness).
  Parity `(x₀, x₁, x₂, x₃) ↦ (x₀, -x₁, x₂, x₃)` is an orthochronous Lorentz map and a causal
  symmetry (PK), so it preserves `MinkowskiPrecedes`, but its matrix has determinant `-1`.
  The determinant reading `DetSignReading` (every affine representation `x ↦ A x + a` has
  `0 < det A`) is refuted for every `P` that holds on all Lorentz causal symmetries
  (`detSignReading_not_universal`, PK) and at the opaque
  (`preservesOrientationM_detReading_false`). The two readings are independent
  (`orientation_readings_independent`, PK): `x ↦ -x` has determinant `+1` in dimension 4
  but reverses time, and parity keeps time but has determinant `-1`. So the conjunction,
  the `BFVOrientationReading`, fails for both maps. Controls (PK): the identity and every
  translation satisfy both readings.
* **Part E (`IsGloballyHyperbolicP`, `HasCauchySurfaceP`, causality).** `chaoticOrder α`
  makes every point precede every other. On `chaoticGlobHyp` (carrier `Bool`, dimension 2)
  it gives a closed causal loop `true ≼ false ≼ true`, while both placeholder Props hold.
  `carrierDimReading_refuted` (PK): no `P : Type → ℕ → Prop` with `P Bool 2` can entail
  antisymmetry of every causal order on its carrier. `globHypReading_not_universal`: the
  same with the order attached through `CausalOrderOn`, and its instances at
  `IsGloballyHyperbolicP` and `HasCauchySurfaceP`. Order blindness on Minkowski space
  itself: `minkowskiGlobHyp` admits the s793 order, which is antisymmetric, and a chaotic
  `CausalOrderOn`, and a predicate of `(carrier, dim)` cannot tell them apart
  (`minkowskiGlobHyp_order_blind`). For the order-carrying objects of
  `LCQFTCausalLocality`: `CausalGlobHyp.mink` and `minkChaotic` have the same underlying
  skeleton but are different objects, and no predicate of `(carrier, dim)` decides
  antisymmetry of `CausalGlobHyp.order` (`noCarrierDimPredicate_decides_antisymm`).
* **Part F (`IsGloballyHyperbolicP`, `HasCauchySurfaceP`, compact diamonds).** This part
  needs no chaotic order. The punctured region `ℝ⁴ \ {e₀/2}`, with its in-tree restricted
  order and the subspace topology, has a causal diamond (between `0` and `e₀`) that is not
  compact (`punctured_diamond_not_compact`, PK): `e₀/2` is a limit of diamond points along
  the time axis. Positive control: every causal diamond of Minkowski space is compact
  (`minkowski_diamond_compact`, PK, transported from the in-tree
  `PoissonMinkowskiCausalSet.diamond_compact`). `compactDiamondReading_not_universal`: no
  `P` of `(carrier, dim)` that holds on the punctured region can entail compactness of the
  diamonds of every Minkowski region. Instances at both opaques follow.

## What is NOT proved

* Neither the axioms nor the opaques are shown inconsistent or false. Each result refutes
  a class of readings: the ones that entail the stated property on the stated objects
  (in-tree objects, or in-tree constructors applied to new arguments).
* The textbook definitions themselves are not formalized. The tree has no causal curves,
  no Lorentzian manifolds and no Cauchy surfaces. The link from each textbook notion to the
  order-theoretic or topological property refuted here is standard but is prose, not
  checked in Lean: curve-causal-convexity implies the order form `IsCausallyConvex` (a
  broken causal line through the middle point); global hyperbolicity implies causality, and
  causality implies antisymmetry of `J⁺` (a closed causal curve through two distinct
  mutually related points); global hyperbolicity implies compact diamonds; a Cauchy surface
  implies global hyperbolicity (Geroch 1970); the BFV morphism condition is "preserves
  orientation and time orientation" (Brunetti-Fredenhagen-Verch 2003, §2.1, cited from the
  in-tree `MathLibDebt.lean` entry, not re-read here). In the punctured spacetime the
  restricted ambient order may differ from the intrinsic `J⁺`; for the two endpoints used
  here they agree, by a prose argument in the README.
* Every concrete causal order the tree itself attaches is antisymmetric: the s793 instance
  (`minkowski_isAntisymmOrder`) and its restrictions to regions through
  `HasCausalOrder.instSubtype` (a restriction of an antisymmetric relation is antisymmetric;
  immediate, not stated as a separate lemma here). So Part E's causality refutation rests on
  a newly attached chaotic order. That order is type-legal (`CausalOrderOn` and
  `CausalGlobHyp` accept any preorder, and `HasCausalOrder`'s docstring allows closed causal
  curves), but no in-tree spacetime carries it. Part F is the global-hyperbolicity refutation
  that uses the tree's own order and topology.
* Part E refutes readings that constrain the ATTACHED order. A reading of
  `IsGloballyHyperbolicP` in terms of some structure that the tree does not attach (say, a
  canonical order chosen per carrier type) is not covered. Such a reading would constrain
  nothing the LCQFT layer uses.
* Readings are compared at universe 0, where all the counterexamples live. A
  universe-polymorphic reading restricts to universe 0, so it is covered. The opaques are
  never instantiated at other universes here.
* Compactness (Part F) needs a topology on the carrier. It is stated only for Minkowski
  regions, which carry the subspace topology. The opaques see no topology either.
* No in-tree statement, axiom, sorry or count changes. Nothing is retired or relabelled.
-/

set_option autoImplicit false

namespace PhysProof.S1063LCQFTReadings

open PhysProof.LCQFT
open PhysProof.LCQFT.TraceModel (ptA ptB ptA_precedes_ptB ptB_ne_ptA timeSlab
  timeSlab_causallyConvex)
open scoped Matrix
open Filter Topology

/-! ## Part A — the s793 order is causal; causal convexity -/

/-- **`MinkowskiPrecedes` is antisymmetric**: two events in each other's causal past are
equal. Equal time components follow from the time clauses, and then the Lorentz clause makes
the spatial separation zero. This is the in-tree `PoissonMinkowskiCausalSet.precedes_antisymm`
(stated on `EuclideanSpace ℝ (Fin 4)`), transported to `MinkowskiSpace = Fin 4 → ℝ` along
`WithLp.toLp`. It is not a new result. -/
theorem minkowskiPrecedes_antisymm {x y : MinkowskiSpace} (hxy : MinkowskiPrecedes x y)
    (hyx : MinkowskiPrecedes y x) : x = y :=
  (WithLp.toLp_injective 2)
    (PoissonMinkowskiCausalSet.precedes_antisymm (x := WithLp.toLp 2 x)
      (y := WithLp.toLp 2 y) hxy hyx)

/-- A causal order (in the in-tree `HasCausalOrder` sense, a preorder) is **antisymmetric**:
mutually related points are equal. `HasCausalOrder`'s docstring says that antisymmetry is
deliberately not required. -/
def IsAntisymmOrder {α : Type*} (o : HasCausalOrder α) : Prop :=
  ∀ x y : α, @causallyPrecedes α o x y → @causallyPrecedes α o y x → x = y

/-- A **closed causal loop**: two distinct points, each in the causal past of the other. In a
Lorentzian manifold, concatenating the two causal curves gives a closed causal curve (prose,
not formalized: the tree has no curves). -/
def HasClosedCausalLoop {α : Type*} (o : HasCausalOrder α) : Prop :=
  ∃ x y : α, x ≠ y ∧ @causallyPrecedes α o x y ∧ @causallyPrecedes α o y x

/-- (PK) Antisymmetry is exactly the absence of closed causal loops. -/
theorem isAntisymmOrder_iff_not_closedLoop {α : Type*} (o : HasCausalOrder α) :
    IsAntisymmOrder o ↔ ¬ HasClosedCausalLoop o := by
  constructor
  · rintro h ⟨x, y, hne, hxy, hyx⟩
    exact hne (h x y hxy hyx)
  · intro h x y hxy hyx
    by_contra hne
    exact h ⟨x, y, hne, hxy, hyx⟩

/-- (PK) The s793 causal order on Minkowski space is antisymmetric, so it has no closed
causal loop. -/
theorem minkowski_isAntisymmOrder :
    IsAntisymmOrder (inferInstance : HasCausalOrder MinkowskiSpace) :=
  fun _ _ hxy hyx => minkowskiPrecedes_antisymm hxy hyx

/-- (PK, twin of mutant M2) **The time clause alone is not antisymmetric.** `0` and
`(0, 1, 0, 0)` have equal time components and are different. So the Lorentz clause of
`MinkowskiPrecedes` is what makes the s793 order causal. -/
theorem timeOnly_not_antisymm :
    ¬ ∀ x y : MinkowskiSpace, x 0 ≤ y 0 → y 0 ≤ x 0 → x = y := by
  intro h
  have := congrFun (h 0 ![0, 1, 0, 0] (by simp) (by simp)) 1
  simp at this

/-- **Causal convexity, order form.** Every point that lies causally between two points of
`S` is in `S`. For a curve-based definition of causal convexity, a broken causal line from
`x` through `z` to `y` shows that curve-convexity implies this order form (prose, not
formalized). So refuting the order form refutes the curve form too. -/
def IsCausallyConvex {α : Type*} [HasCausalOrder α] (S : Set α) : Prop :=
  ∀ ⦃x y z : α⦄, x ∈ S → y ∈ S → causallyPrecedes x z → causallyPrecedes z y → z ∈ S

/-- The two-point region `{0, e₀}`: the origin and the event one time unit later
(`TraceModel.ptA`, `TraceModel.ptB`). -/
def pairAB : Set MinkowskiSpace := {ptA, ptB}

/-- The midpoint `e₀/2 = (1/2, 0, 0, 0)`. -/
noncomputable def midAB : MinkowskiSpace := ![1 / 2, 0, 0, 0]

/-- (PK) The origin causally precedes the midpoint. -/
theorem ptA_precedes_midAB : MinkowskiPrecedes ptA midAB := by
  refine ⟨by norm_num [ptA, midAB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptA, midAB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

/-- (PK) The midpoint causally precedes `e₀`. -/
theorem midAB_precedes_ptB : MinkowskiPrecedes midAB ptB := by
  refine ⟨by norm_num [ptB, midAB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptB, midAB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

/-- (PK) The midpoint is not in the two-point region. -/
theorem midAB_notMem_pairAB : midAB ∉ pairAB := by
  rintro (h | h)
  · have := congrFun h 0
    norm_num [midAB, ptA] at this
  · have := congrFun h 0
    norm_num [midAB, ptB] at this

/-- (PK) **The two-point region is not causally convex**: `e₀/2` lies causally between `0`
and `e₀` and is not in it. -/
theorem pairAB_not_causallyConvex : ¬ IsCausallyConvex pairAB := fun h =>
  midAB_notMem_pairAB (h (Set.mem_insert ptA {ptB}) (Set.mem_insert_of_mem ptA rfl)
    ptA_precedes_midAB midAB_precedes_ptB)

/-- (PK, positive control) The slab `|t| < 1` is causally convex. This is the in-tree
`TraceModel.timeSlab_causallyConvex`, restated in the `IsCausallyConvex` form. -/
theorem timeSlab_isCausallyConvex : IsCausallyConvex timeSlab :=
  fun _ _ _ hx hy hxz hzy => timeSlab_causallyConvex hx hy hxz hzy

/-- (PK, positive control) The whole of Minkowski space is causally convex. -/
theorem univ_isCausallyConvex : IsCausallyConvex (Set.univ : Set MinkowskiSpace) :=
  fun _ _ _ _ _ _ _ => Set.mem_univ _

/-- (PK, positive control) Every singleton of Minkowski space is causally convex. The proof
uses antisymmetry: `p ≼ z ≼ p` forces `z = p`. -/
theorem singleton_isCausallyConvex (p : MinkowskiSpace) :
    IsCausallyConvex ({p} : Set MinkowskiSpace) := by
  intro x y z hx hy hxz hzy
  rw [Set.mem_singleton_iff] at hx hy ⊢
  subst hx hy
  exact (minkowskiPrecedes_antisymm hxz hzy).symm

/-! ## Part B — `CausallyConvexM` -/

/-- The two-point region as a spacetime skeleton: the in-tree constructor `minkowskiRegion`
at the new argument `pairAB`. -/
abbrev pairRegion : GlobHypSpacetime.{0} := minkowskiRegion pairAB

/-- The inclusion of the two-point region into Minkowski space, as a `LocMorphism`: the
in-tree constructor `minkowskiRegionEmbed` at the new argument `pairAB`.
Its `causallyConvex` field is filled by the default `CausallyConvexM.placeholder`. -/
def pairEmbed : LocMorphism pairRegion minkowskiGlobHyp := minkowskiRegionEmbed pairAB

/-- The image of `pairEmbed` is the two-point region. -/
theorem pairEmbed_range : Set.range pairEmbed.map = pairAB := Subtype.range_val

/-- `pairEmbed` carries `CausallyConvexM`. It is the morphism's own field. -/
theorem pairEmbed_causallyConvexM : CausallyConvexM pairEmbed.map :=
  pairEmbed.causallyConvex

/-- **A `LocMorphism` from the in-tree constructor `minkowskiRegionEmbed` whose image is not
causally convex** in the s793 order (the order `minkowskiGlobHyp` carries through
`CausalOrderOn`), although it carries `CausallyConvexM`. -/
theorem pairEmbed_image_not_causallyConvex :
    ¬ IsCausallyConvex (Set.range pairEmbed.map) := by
  rw [pairEmbed_range]
  exact pairAB_not_causallyConvex

/-- **Order reflection does not give causal convexity.** The causal embedding that the
in-tree constructor `CausalEmbedding.regionEmbed` (`LCQFTCausalLocality`) gives at `pairAB`
preserves and reflects the causal order, which that file's docstring calls "the
order-theoretic shadow of causal convexity". Its image `{0, e₀}` is still not causally
convex in `CausalGlobHyp.mink`'s order. So the shadow is strictly weaker than convexity.
This does not contradict the docstring, which claims no equivalence. -/
theorem causalEmbedding_reflects_but_image_not_convex :
    (∀ x y, CausalGlobHyp.mink.Prec ((CausalEmbedding.regionEmbed pairAB).map x)
        ((CausalEmbedding.regionEmbed pairAB).map y) →
      (CausalGlobHyp.region pairAB).Prec x y) ∧
    ¬ @IsCausallyConvex CausalGlobHyp.mink.carrier CausalGlobHyp.mink.order
        (Set.range (CausalEmbedding.regionEmbed pairAB).map) := by
  refine ⟨(CausalEmbedding.regionEmbed pairAB).reflect_prec, ?_⟩
  have hr : Set.range (CausalEmbedding.regionEmbed pairAB).map = pairAB := Subtype.range_val
  rw [hr]
  exact pairAB_not_causallyConvex

/-- Existential packaging: some `LocMorphism` into Minkowski space carries
`CausallyConvexM` and has a causally non-convex image. -/
theorem exists_locMorphism_causallyConvexM_not_causallyConvex :
    ∃ (M : GlobHypSpacetime.{0}) (f : LocMorphism M minkowskiGlobHyp),
      CausallyConvexM f.map ∧ ¬ IsCausallyConvex (Set.range f.map) :=
  ⟨pairRegion, pairEmbed, pairEmbed_causallyConvexM, pairEmbed_image_not_causallyConvex⟩

/-- **The convexity reading cannot hold on every injective map.** Let `P` be any predicate
on maps from universe-0 skeletons into `minkowskiGlobHyp` that entails causal convexity of
the image. Then `P` fails on some injective map. The failing map is the inclusion of
`{0, e₀}`. `CausallyConvexM.placeholder` asserts the opaque on EVERY map, so any `P` that
reads `CausallyConvexM` as causal convexity is refuted.

Project axioms: only `IsGloballyHyperbolicP.placeholder` and `HasCauchySurfaceP.placeholder`,
used to build the skeletons. `CausallyConvexM.placeholder` is not used. -/
theorem convexityReading_not_universal
    (P : ∀ M : GlobHypSpacetime.{0}, (M.carrier → minkowskiGlobHyp.carrier) → Prop)
    (hread : ∀ (M : GlobHypSpacetime.{0}) (f : M.carrier → minkowskiGlobHyp.carrier),
      P M f → IsCausallyConvex (Set.range f)) :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (f : M.carrier → minkowskiGlobHyp.carrier),
      Function.Injective f → P M f := by
  intro hall
  have h := hread pairRegion Subtype.val (hall pairRegion Subtype.val Subtype.val_injective)
  rw [Subtype.range_val] at h
  exact pairAB_not_causallyConvex h

/-- **Incompatibility at the opaque, without its axiom.** "`CausallyConvexM` holds on every
injective map into `minkowskiGlobHyp`" and "`CausallyConvexM` entails causal convexity of
the image" are jointly refutable. So a future PROOF of the first (which is what the axiom
currently asserts) cannot coexist with the convexity reading. Project axioms: the two
`GlobHypSpacetime` ones only. -/
theorem causallyConvexM_universal_reading_incompatible
    (hall : ∀ (M : GlobHypSpacetime.{0}) (f : M.carrier → minkowskiGlobHyp.carrier),
      Function.Injective f → CausallyConvexM f) :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (f : M.carrier → minkowskiGlobHyp.carrier),
      CausallyConvexM f → IsCausallyConvex (Set.range f) := fun hread =>
  convexityReading_not_universal (fun _ f => CausallyConvexM f) hread hall

/-- **With the current axiom, `CausallyConvexM` does not entail causal convexity.** Adds
`CausallyConvexM.placeholder` to the two `GlobHypSpacetime` axioms. -/
theorem causallyConvexM_convexityReading_false :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (f : M.carrier → minkowskiGlobHyp.carrier),
      CausallyConvexM f → IsCausallyConvex (Set.range f) :=
  causallyConvexM_universal_reading_incompatible
    (fun _ f _ => CausallyConvexM.placeholder f)

/-! ## Part C — `PreservesOrientationM`: time orientation -/

/-- **Time-orientation reading** of orientation preservation for a self-map of Minkowski
space: it carries causal pairs to causal pairs, so the causal future goes to the causal
future. -/
def TimeOrientationReading (f : MinkowskiSpace → MinkowskiSpace) : Prop :=
  ∀ x y, MinkowskiPrecedes x y → MinkowskiPrecedes (f x) (f y)

/-- (PK) **`x ↦ -x` reverses the causal order, for every pair**: `-x ≼ -y` iff `y ≼ x`. -/
theorem neg_precedes_iff (x y : MinkowskiSpace) :
    MinkowskiPrecedes (-x) (-y) ↔ MinkowskiPrecedes y x := by
  have hd : (-y) - (-x) = x - y := by abel
  unfold MinkowskiPrecedes
  rw [hd]
  simp only [Pi.neg_apply, neg_le_neg_iff]

/-- (PK) `x ↦ -x` fails the time-orientation reading. The failing pair is `0 ≼ e₀`, the
in-tree `timeReversal_preserves_form_but_reverses_order`. -/
theorem neg_not_timeOrientation : ¬ TimeOrientationReading (fun x => -x) := fun h =>
  timeReversal_preserves_form_but_reverses_order.2 (h ptA ptB ptA_precedes_ptB)

/-- (PK, control) The identity satisfies the time-orientation reading
(in-tree `isCausalSymmetry_id`). -/
theorem id_timeOrientation : TimeOrientationReading id :=
  isCausalSymmetry_id.map_precedes

/-- (PK, control) Every translation satisfies the time-orientation reading
(in-tree `isCausalSymmetry_translation`). -/
theorem translation_timeOrientation (c : MinkowskiSpace) :
    TimeOrientationReading (fun x => x + c) :=
  (isCausalSymmetry_translation c).map_precedes

/-- `x ↦ -x` as a `LocMorphism` of Minkowski space (it is injective). Its
`preservesOrientation` field is filled by the default `PreservesOrientationM.placeholder`. -/
def negMorphism : LocMorphism minkowskiGlobHyp minkowskiGlobHyp where
  map := fun x => -x
  injective := neg_injective

/-- `negMorphism` carries `PreservesOrientationM`. It is the morphism's own field. -/
theorem negMorphism_preservesOrientationM : PreservesOrientationM negMorphism.map :=
  negMorphism.preservesOrientation

/-- (PK) `negMorphism` is a Lorentz map (in-tree `isLorentzMap_neg`). -/
theorem negMorphism_isLorentzMap : IsLorentzMap negMorphism.map :=
  isLorentzMap_neg

/-- Minkowski space as a `LorentzianGlobHypSpacetime` (an in-tree type; this value is new):
squared interval `σ(x, y) = ⟪x - y, x - y⟫`, signature `(-,+,+,+)`, negative for timelike
separation. The tree's only `LorentzianGlobHypSpacetime` is the one-dimensional
`timelikeLine`. This one is built here so that the isometric companion
`IsometricLocMorphism` can be tested on Minkowski space. -/
abbrev minkLorentzian : LorentzianGlobHypSpacetime.{0} where
  toGlobHypSpacetime := minkowskiGlobHyp
  interval x y := lorentzInner (x - y) (x - y)
  interval_symm x y := by simp only [lorentzInner_apply, Pi.sub_apply]; ring
  interval_self x := by simp [lorentzInner_apply]

/-- `x ↦ -x` is an **isometric** Loc morphism: it preserves the squared interval. So the
isometric companion (approved 2026-09-18) admits time reversal as well. -/
def negIsometric : IsometricLocMorphism minkLorentzian minkLorentzian where
  toLocMorphism := negMorphism
  isometric x y := by
    change lorentzInner (-x - -y) (-x - -y) = lorentzInner (x - y) (x - y)
    simp only [lorentzInner_apply, Pi.sub_apply, Pi.neg_apply]
    ring

/-- (PK) **The time-orientation reading cannot hold on every injective Lorentz map.** If a
predicate `P` on self-maps of Minkowski space entails the time-orientation reading, then `P`
fails on some injective Lorentz map. The failing map is `x ↦ -x`. `PreservesOrientationM`
holds on every map by its axiom, so this reading is refuted at the opaque below. -/
theorem timeOrientationReading_not_universal (P : (MinkowskiSpace → MinkowskiSpace) → Prop)
    (hread : ∀ f, P f → TimeOrientationReading f) :
    ¬ ∀ f, Function.Injective f → IsLorentzMap f → P f := fun hall =>
  neg_not_timeOrientation (hread _ (hall _ neg_injective isLorentzMap_neg))

/-- **With the current axiom, `PreservesOrientationM` does not entail preservation of time
orientation**, even on self-maps of Minkowski space. Project axioms:
`PreservesOrientationM.placeholder` and the two `GlobHypSpacetime` ones. -/
theorem preservesOrientationM_timeReading_false :
    ¬ ∀ f : minkowskiGlobHyp.carrier → minkowskiGlobHyp.carrier,
      PreservesOrientationM f → TimeOrientationReading f := fun hread =>
  timeOrientationReading_not_universal
    (fun f => PreservesOrientationM (M := minkowskiGlobHyp) (N := minkowskiGlobHyp) f)
    hread (fun f _ _ =>
      PreservesOrientationM.placeholder (M := minkowskiGlobHyp) (N := minkowskiGlobHyp) f)

/-! ## Part D — `PreservesOrientationM`: spacetime orientation (determinant sign) -/

/-- The parity matrix `diag(1, -1, 1, 1)`. -/
def parityMatrix : Matrix (Fin 4) (Fin 4) ℝ := Matrix.diagonal ![1, -1, 1, 1]

/-- **Parity** `(x₀, x₁, x₂, x₃) ↦ (x₀, -x₁, x₂, x₃)`, the reflection of the `x¹` axis. -/
def parity (x : MinkowskiSpace) : MinkowskiSpace := parityMatrix *ᵥ x

/-- (PK) Parity in coordinates. -/
theorem parity_apply (x : MinkowskiSpace) : parity x = ![x 0, -x 1, x 2, x 3] := by
  funext i
  fin_cases i <;> simp [parity, parityMatrix, Matrix.mulVec_diagonal]

/-- (PK) The parity matrix has determinant `-1`. -/
theorem parityMatrix_det : parityMatrix.det = -1 := by
  simp [parityMatrix, Matrix.det_diagonal, Fin.prod_univ_four]

/-- (PK) Parity is an involution. -/
theorem parity_involutive : Function.Involutive parity := by
  intro x
  rw [parity_apply, parity_apply]
  funext i
  fin_cases i <;> simp

/-- (PK) Parity is a Lorentz map: it preserves differences and the Lorentz form. -/
theorem parity_isLorentzMap : IsLorentzMap parity where
  map_sub x y := by simp [parity, Matrix.mulVec_sub]
  map_inner x y := by
    simp only [lorentzInner_apply, parity_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.head_cons, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons]
    ring

/-- (PK) Parity is orthochronous: it leaves the time component unchanged. -/
theorem parity_isOrthochronous : IsOrthochronous parity := by
  intro u hu
  rw [parity_apply]
  simpa using hu.1

/-- (PK) **Parity is a causal symmetry**, by the in-tree `IsLorentzMap.isCausalSymmetry`,
with itself as inverse. So it preserves `MinkowskiPrecedes` for every pair. -/
theorem parity_isCausalSymmetry : IsCausalSymmetry parity :=
  IsLorentzMap.isCausalSymmetry parity_isLorentzMap parity_isOrthochronous
    parity_isLorentzMap parity_isOrthochronous parity_involutive.leftInverse
    parity_involutive.rightInverse

/-- (PK) Parity satisfies the time-orientation reading. -/
theorem parity_timeOrientation : TimeOrientationReading parity :=
  parity_isCausalSymmetry.map_precedes

/-- **Determinant-sign reading** of orientation preservation for a self-map of Minkowski
space: every affine representation `f x = A x + a` has `0 < det A`. Maps with no affine
representation satisfy it vacuously. That only makes the reading more lenient, and so its
refutation stronger. -/
def DetSignReading (f : MinkowskiSpace → MinkowskiSpace) : Prop :=
  ∀ (A : Matrix (Fin 4) (Fin 4) ℝ) (a : MinkowskiSpace), (∀ x, f x = A *ᵥ x + a) → 0 < A.det

/-- (PK) An affine representation determines its matrix. -/
theorem affineRep_unique {A B : Matrix (Fin 4) (Fin 4) ℝ} {a b : MinkowskiSpace}
    (h : ∀ x, A *ᵥ x + a = B *ᵥ x + b) : A = B := by
  have hab : a = b := by simpa using h 0
  subst hab
  ext i j
  have := congrFun (h (Pi.single j 1)) i
  simpa [Matrix.mulVec_single_one] using this

/-- (PK) Parity fails the determinant reading: its representation `parityMatrix x + 0` has
determinant `-1`. -/
theorem parity_not_detSign : ¬ DetSignReading parity := by
  intro h
  have := h parityMatrix 0 (fun x => by simp [parity])
  rw [parityMatrix_det] at this
  norm_num at this

/-- (PK) `x ↦ -x` satisfies the determinant reading: its matrix is `-1`, and
`det (-1) = (-1)⁴ = 1` in dimension 4. -/
theorem neg_detSign : DetSignReading (fun x => -x) := by
  intro A a hrep
  have hA : A = -1 := affineRep_unique (a := a) (b := 0) (fun x => by
    rw [← hrep x]; simp [Matrix.neg_mulVec])
  subst hA
  norm_num [Matrix.det_neg]

/-- (PK, control) The identity satisfies the determinant reading. -/
theorem id_detSign : DetSignReading id := by
  intro A a hrep
  have hA : A = 1 := affineRep_unique (a := a) (b := 0) (fun x => by rw [← hrep x]; simp)
  subst hA
  simp

/-- (PK, control) Every translation satisfies the determinant reading. -/
theorem translation_detSign (c : MinkowskiSpace) : DetSignReading (fun x => x + c) := by
  intro A a hrep
  have hA : A = 1 := affineRep_unique (a := a) (b := c) (fun x => by rw [← hrep x]; simp)
  subst hA
  simp

/-- (PK) **The two orientation readings are independent.** `x ↦ -x` satisfies the
determinant reading and fails the time-orientation reading. Parity satisfies the
time-orientation reading and fails the determinant reading. -/
theorem orientation_readings_independent :
    (DetSignReading (fun x => -x) ∧ ¬ TimeOrientationReading (fun x => -x)) ∧
    (TimeOrientationReading parity ∧ ¬ DetSignReading parity) :=
  ⟨⟨neg_detSign, neg_not_timeOrientation⟩, ⟨parity_timeOrientation, parity_not_detSign⟩⟩

/-- (PK) **The determinant reading cannot hold on every Lorentz causal symmetry.** If a
predicate `P` on self-maps of Minkowski space entails the determinant reading, then `P`
fails on some map that is both a Lorentz map and a causal symmetry. The failing map is
parity. -/
theorem detSignReading_not_universal (P : (MinkowskiSpace → MinkowskiSpace) → Prop)
    (hread : ∀ f, P f → DetSignReading f) :
    ¬ ∀ f, IsLorentzMap f → IsCausalSymmetry f → P f := fun hall =>
  parity_not_detSign (hread _ (hall _ parity_isLorentzMap parity_isCausalSymmetry))

/-- Parity as a `LocMorphism` of Minkowski space, through the in-tree constructor
`causalSymmetryMorphism`, which `canonical_covariance` quantifies over. -/
def parityMorphism : LocMorphism minkowskiGlobHyp minkowskiGlobHyp :=
  causalSymmetryMorphism parity_isCausalSymmetry

/-- `parityMorphism` carries `PreservesOrientationM`. It is the morphism's own field. -/
theorem parityMorphism_preservesOrientationM : PreservesOrientationM parityMorphism.map :=
  parityMorphism.preservesOrientation

/-- Parity is an isometric Loc morphism of `minkLorentzian`. -/
def parityIsometric : IsometricLocMorphism minkLorentzian minkLorentzian where
  toLocMorphism := parityMorphism
  isometric x y := by
    change lorentzInner (parity x - parity y) (parity x - parity y) = lorentzInner (x - y) (x - y)
    rw [← parity_isLorentzMap.map_sub, parity_isLorentzMap.map_inner]

/-- **With the current axiom, `PreservesOrientationM` does not entail a positive
determinant.** Project axioms: `PreservesOrientationM.placeholder` and the two
`GlobHypSpacetime` ones. -/
theorem preservesOrientationM_detReading_false :
    ¬ ∀ f : minkowskiGlobHyp.carrier → minkowskiGlobHyp.carrier,
      PreservesOrientationM f → DetSignReading f := fun hread =>
  detSignReading_not_universal
    (fun f => PreservesOrientationM (M := minkowskiGlobHyp) (N := minkowskiGlobHyp) f)
    hread (fun f _ _ =>
      PreservesOrientationM.placeholder (M := minkowskiGlobHyp) (N := minkowskiGlobHyp) f)

/-- The BFV-style reading: preserve both time orientation and orientation (determinant
sign). -/
def BFVOrientationReading (f : MinkowskiSpace → MinkowskiSpace) : Prop :=
  TimeOrientationReading f ∧ DetSignReading f

/-- **Both halves of the BFV reading are violated by isometric Loc morphisms that carry
`PreservesOrientationM`**: `negIsometric` violates time orientation and `parityIsometric`
violates the determinant sign. Both are built in this file (over the new `minkLorentzian`;
`parityIsometric` goes through the in-tree constructor `causalSymmetryMorphism`). -/
theorem isometric_orientation_readings_violated :
    PreservesOrientationM negIsometric.map ∧ ¬ TimeOrientationReading negIsometric.map ∧
    PreservesOrientationM parityIsometric.map ∧ ¬ DetSignReading parityIsometric.map :=
  ⟨negIsometric.preservesOrientation, neg_not_timeOrientation,
   parityIsometric.preservesOrientation, parity_not_detSign⟩

/-- **With the current axiom, `PreservesOrientationM` does not entail the BFV reading.** -/
theorem preservesOrientationM_bfvReading_false :
    ¬ ∀ f : minkowskiGlobHyp.carrier → minkowskiGlobHyp.carrier,
      PreservesOrientationM f → BFVOrientationReading f := fun h =>
  preservesOrientationM_timeReading_false (fun f hf => (h f hf).1)

/-- (PK, control) The identity and every translation satisfy the BFV reading. -/
theorem id_translation_bfv (c : MinkowskiSpace) :
    BFVOrientationReading id ∧ BFVOrientationReading (fun x => x + c) :=
  ⟨⟨id_timeOrientation, id_detSign⟩, ⟨translation_timeOrientation c, translation_detSign c⟩⟩

/-- The in-tree covariance theorem `canonical_covariance` applies to parity: the canonical net
of every `LocCovQFTTheory` is transported along a spatial reflection. This instantiates an
existing theorem. It is not a new claim about it. -/
example (A : LocCovQFTTheory) (O : Set MinkowskiSpace) (x : canonicalNet A O) :
    canonicalEmbed A (parity '' O) (A.push (causalSymmetryOnRegion parity_isCausalSymmetry O) x)
      = A.push (causalSymmetryMorphism parity_isCausalSymmetry) (canonicalEmbed A O x) :=
  canonical_covariance A parity_isCausalSymmetry O x

/-! ## Part E — `IsGloballyHyperbolicP`, `HasCauchySurfaceP`: causality -/

/-- The **chaotic causal order**: every point precedes every point. It is a legitimate
`HasCausalOrder` (reflexive and transitive), which the interface's docstring allows on
purpose. -/
@[instance_reducible] def chaoticOrder (α : Type*) : HasCausalOrder α where
  causallyPrecedes _ _ := True
  refl _ := trivial
  trans _ _ := trivial

/-- (PK) Any two distinct points form a closed causal loop under the chaotic order. -/
theorem chaoticOrder_closedLoop {α : Type*} {x y : α} (hxy : x ≠ y) :
    HasClosedCausalLoop (chaoticOrder α) :=
  ⟨x, y, hxy, trivial, trivial⟩

/-- (PK) On a type with two distinct points the chaotic order is not antisymmetric. -/
theorem chaoticOrder_not_antisymm {α : Type*} {x y : α} (hxy : x ≠ y) :
    ¬ IsAntisymmOrder (chaoticOrder α) :=
  (isAntisymmOrder_iff_not_closedLoop _).not_left.2 (chaoticOrder_closedLoop hxy)

/-- (PK, twin of mutant M1) Under the chaotic order on `Bool` the singleton `{true}` is not
causally convex, since `false` lies between `true` and `true`. So antisymmetry is what the
positive control `singleton_isCausallyConvex` rests on. -/
theorem chaotic_singleton_not_causallyConvex :
    ¬ @IsCausallyConvex Bool (chaoticOrder Bool) {true} := fun h => by
  have := @h true true false rfl rfl trivial trivial
  simp at this

/-- The skeleton `(Bool, 2)`. Both placeholder fields are filled by their default axioms. -/
abbrev chaoticGlobHyp : GlobHypSpacetime.{0} where
  carrier := Bool
  dim := 2

/-- `chaoticGlobHyp` with the chaotic order attached through the in-tree mixin. -/
@[instance_reducible] def chaoticOn : CausalOrderOn chaoticGlobHyp := ⟨chaoticOrder Bool⟩

/-- **A skeleton carrying both placeholder Props whose attached order has a closed causal
loop** `true ≼ false ≼ true`. -/
theorem chaoticGlobHyp_props_and_loop :
    IsGloballyHyperbolicP chaoticGlobHyp.carrier chaoticGlobHyp.dim ∧
    HasCauchySurfaceP chaoticGlobHyp.carrier chaoticGlobHyp.dim ∧
    HasClosedCausalLoop chaoticOn.order :=
  ⟨chaoticGlobHyp.isGloballyHyperbolic, chaoticGlobHyp.hasCauchySurface,
   chaoticOrder_closedLoop (x := (true : Bool)) (y := false) (by decide)⟩

/-- (PK) **No predicate of (carrier, dimension) that holds at `(Bool, 2)` can entail
antisymmetry of every causal order on the carrier.** The chaotic order on `Bool` is the
counterexample. -/
theorem carrierDimReading_refuted (P : Type → ℕ → Prop) (hP : P Bool 2) :
    ¬ ∀ (α : Type) (d : ℕ) (o : HasCausalOrder α), P α d → IsAntisymmOrder o := fun h =>
  chaoticOrder_not_antisymm (x := true) (y := false) (by decide) (h Bool 2 _ hP)

/-- (PK, twin of mutant M5) Without `hP` the conclusion fails. The predicate `False`
entails anything, so a reading that holds nowhere is not refuted. The hypothesis `hP` of
`carrierDimReading_refuted` and `globHypReading_not_universal` does real work. -/
theorem falseReading_entails_antisymm :
    ∀ (α : Type) (d : ℕ) (o : HasCausalOrder α),
      (fun _ _ => False : Type → ℕ → Prop) α d → IsAntisymmOrder o :=
  fun _ _ _ h => h.elim

/-- **Same, with the order attached through `CausalOrderOn`.** If `P` holds at
`chaoticGlobHyp`, then `P M.carrier M.dim` does not entail antisymmetry of the attached
order. -/
theorem globHypReading_not_universal (P : Type → ℕ → Prop)
    (hP : P chaoticGlobHyp.carrier chaoticGlobHyp.dim) :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (c : CausalOrderOn M), P M.carrier M.dim →
      IsAntisymmOrder c.order := fun h =>
  (isAntisymmOrder_iff_not_closedLoop _).1 (h chaoticGlobHyp chaoticOn hP)
    chaoticGlobHyp_props_and_loop.2.2

/-- **`IsGloballyHyperbolicP` does not entail causality of the attached order.** -/
theorem isGloballyHyperbolicP_antisymmReading_false :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (c : CausalOrderOn M),
      IsGloballyHyperbolicP M.carrier M.dim → IsAntisymmOrder c.order :=
  globHypReading_not_universal _ chaoticGlobHyp.isGloballyHyperbolic

/-- **`HasCauchySurfaceP` does not entail causality of the attached order.** -/
theorem hasCauchySurfaceP_antisymmReading_false :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (c : CausalOrderOn M),
      HasCauchySurfaceP M.carrier M.dim → IsAntisymmOrder c.order :=
  globHypReading_not_universal _ chaoticGlobHyp.hasCauchySurface

/-- The chaotic order attached to Minkowski space itself. This is a `def`, not an instance:
the global instance stays the s793 one. -/
@[instance_reducible] def minkowskiChaoticOn : CausalOrderOn minkowskiGlobHyp :=
  ⟨chaoticOrder MinkowskiSpace⟩

/-- **Order blindness on `minkowskiGlobHyp`.** The s793 order (the global `CausalOrderOn`
instance) is antisymmetric, and the chaotic one is not. For EVERY predicate `P` of
(carrier, dimension) that holds for Minkowski space, `P` does not entail antisymmetry of
every attached order. -/
theorem minkowskiGlobHyp_order_blind (P : Type → ℕ → Prop)
    (hP : P minkowskiGlobHyp.carrier minkowskiGlobHyp.dim) :
    IsAntisymmOrder (inferInstance : CausalOrderOn minkowskiGlobHyp).order ∧
    ¬ IsAntisymmOrder minkowskiChaoticOn.order ∧
    ¬ ∀ c : CausalOrderOn minkowskiGlobHyp,
      P minkowskiGlobHyp.carrier minkowskiGlobHyp.dim → IsAntisymmOrder c.order := by
  have hchaos : ¬ IsAntisymmOrder minkowskiChaoticOn.order :=
    chaoticOrder_not_antisymm (x := ptB) (y := ptA) ptB_ne_ptA
  exact ⟨minkowski_isAntisymmOrder, hchaos, fun h => hchaos (h minkowskiChaoticOn hP)⟩

/-- The order-carrying object of `LCQFTCausalLocality` with the chaotic order on Minkowski
space. -/
def minkChaotic : CausalGlobHyp where
  toGlobHypSpacetime := minkowskiGlobHyp
  order := chaoticOrder MinkowskiSpace

/-- `minkChaotic` and `CausalGlobHyp.mink` have the same underlying skeleton, so the same
placeholder Props. -/
theorem minkChaotic_same_skeleton :
    minkChaotic.toGlobHypSpacetime = CausalGlobHyp.mink.toGlobHypSpacetime :=
  rfl

/-- `minkChaotic` and `CausalGlobHyp.mink` are different objects, because their orders
differ in antisymmetry. -/
theorem mink_ne_minkChaotic : CausalGlobHyp.mink ≠ minkChaotic := by
  intro h
  have hm : IsAntisymmOrder CausalGlobHyp.mink.order := minkowski_isAntisymmOrder
  rw [h] at hm
  exact chaoticOrder_not_antisymm (x := ptB) (y := ptA) ptB_ne_ptA hm

/-- **No predicate of (carrier, dimension) decides antisymmetry of `CausalGlobHyp.order`.**
`CausalGlobHyp.mink` and `minkChaotic` share carrier and dimension, and they disagree on
antisymmetry. This holds for every `P`, in particular for every reading of
`IsGloballyHyperbolicP` or `HasCauchySurfaceP` as causality. -/
theorem noCarrierDimPredicate_decides_antisymm :
    ¬ ∃ P : Type → ℕ → Prop,
      ∀ M : CausalGlobHyp, P M.carrier M.dim ↔ IsAntisymmOrder M.order := by
  rintro ⟨P, hP⟩
  have h1 : IsAntisymmOrder CausalGlobHyp.mink.order := minkowski_isAntisymmOrder
  exact chaoticOrder_not_antisymm (x := ptB) (y := ptA) ptB_ne_ptA
    ((hP minkChaotic).1 ((hP CausalGlobHyp.mink).2 h1))

/-- **`IsGloballyHyperbolicP` does not entail causality of a `CausalGlobHyp`'s own order.** -/
theorem causalGlobHyp_antisymmReading_false :
    ¬ ∀ M : CausalGlobHyp, IsGloballyHyperbolicP M.carrier M.dim → IsAntisymmOrder M.order :=
  fun h => chaoticOrder_not_antisymm (x := ptB) (y := ptA) ptB_ne_ptA
    (h minkChaotic minkChaotic.isGloballyHyperbolic)

/-! ## Part F — `IsGloballyHyperbolicP`, `HasCauchySurfaceP`: compact diamonds -/

/-- The time-axis point `(s, 0, 0, 0)`, written as `s • e₀`. -/
def timeAxis (s : ℝ) : MinkowskiSpace := s • ptB

/-- (PK) Time component of `timeAxis s`. -/
theorem timeAxis_apply_zero (s : ℝ) : timeAxis s 0 = s := by
  simp [timeAxis, ptB]

/-- (PK) Later points of the time axis are in the causal future of earlier ones. -/
theorem timeAxis_precedes {s s' : ℝ} (h : s ≤ s') :
    MinkowskiPrecedes (timeAxis s) (timeAxis s') := by
  refine ⟨by simpa [timeAxis_apply_zero] using h, ?_⟩
  rw [lorentzInner_apply]
  simp [timeAxis, ptB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]
  nlinarith [sq_nonneg (s' - s)]

/-- (PK) The time axis is injective. -/
theorem timeAxis_injective : Function.Injective timeAxis := by
  intro s s' h
  have := congrFun h 0
  simpa [timeAxis_apply_zero] using this

/-- (PK) The time axis is continuous. -/
theorem continuous_timeAxis : Continuous timeAxis :=
  continuous_id.smul continuous_const

/-- (PK) `0 = timeAxis 0`. -/
theorem ptA_eq_timeAxis : ptA = timeAxis 0 := by
  simp [timeAxis, ptA]

/-- (PK) `e₀ = timeAxis 1`. -/
theorem ptB_eq_timeAxis : ptB = timeAxis 1 := by
  simp [timeAxis]

/-- **Punctured Minkowski space** `ℝ⁴ \ {e₀/2}`, the textbook example of a spacetime that is
not globally hyperbolic. -/
noncomputable def punctured : Set MinkowskiSpace := {timeAxis (1 / 2)}ᶜ

/-- The punctured region as a spacetime skeleton: the in-tree constructor `minkowskiRegion`
at the new argument `punctured`. Its placeholder fields are filled by the default axioms,
and its causal order is the in-tree restricted order. -/
noncomputable abbrev puncturedRegion : GlobHypSpacetime.{0} := minkowskiRegion punctured

/-- (PK) `0` is in the punctured region. -/
theorem ptA_mem_punctured : ptA ∈ punctured := by
  rw [ptA_eq_timeAxis]
  intro h
  have := timeAxis_injective h
  norm_num at this

/-- (PK) `e₀` is in the punctured region. -/
theorem ptB_mem_punctured : ptB ∈ punctured := by
  rw [ptB_eq_timeAxis]
  intro h
  have := timeAxis_injective h
  norm_num at this

/-- (PK) **A causal diamond of the punctured region is not compact.** Take the diamond
between `0` and `e₀` in the restricted order, with the subspace topology. If it were
compact, its image in `ℝ⁴` would be closed. But `e₀/2` is the limit of the diamond points
`timeAxis (1/2 + t)`, `0 < |t| < 1/2`, and it is not in the image. -/
theorem punctured_diamond_not_compact :
    ¬ IsCompact {z : ↥punctured | MinkowskiPrecedes ptA z.val ∧ MinkowskiPrecedes z.val ptB} := by
  intro hK
  set K := {z : ↥punctured | MinkowskiPrecedes ptA z.val ∧ MinkowskiPrecedes z.val ptB}
  have hclosed : IsClosed (Subtype.val '' K) := (hK.image continuous_subtype_val).isClosed
  have hmem : ∀ t : ℝ, t ≠ 0 → |t| < 1 / 2 → timeAxis (1 / 2 + t) ∈ Subtype.val '' K := by
    intro t ht0 ht
    rw [abs_lt] at ht
    have hp : timeAxis (1 / 2 + t) ∈ punctured := by
      intro hq
      have := timeAxis_injective hq
      exact ht0 (by linarith)
    refine ⟨⟨timeAxis (1 / 2 + t), hp⟩, ⟨?_, ?_⟩, rfl⟩
    · change MinkowskiPrecedes ptA (timeAxis (1 / 2 + t))
      rw [ptA_eq_timeAxis]
      exact timeAxis_precedes (by linarith)
    · change MinkowskiPrecedes (timeAxis (1 / 2 + t)) ptB
      rw [ptB_eq_timeAxis]
      exact timeAxis_precedes (by linarith)
  have htend : Tendsto (fun t : ℝ => timeAxis (1 / 2 + t)) (𝓝[≠] 0)
      (𝓝 (timeAxis (1 / 2))) := by
    have hc : Continuous (fun t : ℝ => timeAxis (1 / 2 + t)) :=
      continuous_timeAxis.comp (continuous_const.add continuous_id)
    have := hc.tendsto 0
    simp only [add_zero] at this
    exact this.mono_left nhdsWithin_le_nhds
  have hev : ∀ᶠ t in 𝓝[≠] (0 : ℝ), timeAxis (1 / 2 + t) ∈ Subtype.val '' K := by
    have h1 : ∀ᶠ t in 𝓝[≠] (0 : ℝ), t ≠ 0 := self_mem_nhdsWithin
    have h2' : ∀ᶠ t in 𝓝 (0 : ℝ), |t| < 1 / 2 := by
      filter_upwards [Metric.ball_mem_nhds (0 : ℝ) (by norm_num : (0 : ℝ) < 1 / 2)] with t ht
      simpa [Real.dist_eq] using ht
    have h2 : ∀ᶠ t in 𝓝[≠] (0 : ℝ), |t| < 1 / 2 := nhdsWithin_le_nhds h2'
    filter_upwards [h1, h2] with t ht0 ht
    exact hmem t ht0 ht
  have hcl : timeAxis (1 / 2) ∈ closure (Subtype.val '' K) := mem_closure_of_tendsto htend hev
  rw [hclosed.closure_eq] at hcl
  obtain ⟨z, -, hz⟩ := hcl
  exact z.property hz

/-- (PK, positive control) **Every causal diamond of Minkowski space is compact.** This is the
in-tree `PoissonMinkowskiCausalSet.diamond_compact` (on `EuclideanSpace ℝ (Fin 4)`),
transported along the continuous map `WithLp.ofLp`. -/
theorem minkowski_diamond_compact (x y : MinkowskiSpace) :
    IsCompact {z : MinkowskiSpace | MinkowskiPrecedes x z ∧ MinkowskiPrecedes z y} := by
  have himg : {z : MinkowskiSpace | MinkowskiPrecedes x z ∧ MinkowskiPrecedes z y} =
      WithLp.ofLp '' PoissonMinkowskiCausalSet.diamond (WithLp.toLp 2 x) (WithLp.toLp 2 y) := by
    ext z
    constructor
    · intro hz
      exact ⟨WithLp.toLp 2 z, hz, rfl⟩
    · rintro ⟨w, hw, rfl⟩
      exact hw
  rw [himg]
  exact (PoissonMinkowskiCausalSet.diamond_compact _ _).image
    (PiLp.continuous_ofLp 2 (fun _ : Fin 4 => ℝ))

/-- **Compact-diamond reading.** Every causal diamond of the attached order is compact in
the carrier's topology. -/
def DiamondsCompact (M : GlobHypSpacetime.{0}) [CausalOrderOn M] [TopologicalSpace M.carrier] :
    Prop :=
  ∀ x y : M.carrier, IsCompact {z | causallyPrecedes x z ∧ causallyPrecedes z y}

/-- (positive control) Minkowski space satisfies the compact-diamond reading. -/
theorem minkowskiGlobHyp_diamondsCompact : DiamondsCompact minkowskiGlobHyp :=
  fun x y => minkowski_diamond_compact x y

/-- **The punctured region fails the compact-diamond reading**, although it carries both
placeholder Props. -/
theorem puncturedRegion_not_diamondsCompact : ¬ DiamondsCompact puncturedRegion := fun h =>
  punctured_diamond_not_compact (h ⟨ptA, ptA_mem_punctured⟩ ⟨ptB, ptB_mem_punctured⟩)

/-- **No predicate of (carrier, dimension) that holds on the punctured region can entail
compact diamonds on every Minkowski region.** Here the regions carry the in-tree restricted
causal order and the subspace topology. No chaotic order is involved. -/
theorem compactDiamondReading_not_universal (P : Type → ℕ → Prop)
    (hP : P puncturedRegion.carrier puncturedRegion.dim) :
    ¬ ∀ O : Set MinkowskiSpace,
      P (minkowskiRegion O).carrier (minkowskiRegion O).dim →
        DiamondsCompact (minkowskiRegion O) := fun h =>
  puncturedRegion_not_diamondsCompact (h punctured hP)

/-- **`IsGloballyHyperbolicP` does not entail compact causal diamonds**, even on Minkowski
regions with their canonical order and topology. -/
theorem isGloballyHyperbolicP_compactDiamondReading_false :
    ¬ ∀ O : Set MinkowskiSpace,
      IsGloballyHyperbolicP (minkowskiRegion O).carrier (minkowskiRegion O).dim →
        DiamondsCompact (minkowskiRegion O) :=
  compactDiamondReading_not_universal _ puncturedRegion.isGloballyHyperbolic

/-- **`HasCauchySurfaceP` does not entail compact causal diamonds.** That a Cauchy surface
gives global hyperbolicity, hence compact diamonds (Geroch 1970), is cited, not formalized. -/
theorem hasCauchySurfaceP_compactDiamondReading_false :
    ¬ ∀ O : Set MinkowskiSpace,
      HasCauchySurfaceP (minkowskiRegion O).carrier (minkowskiRegion O).dim →
        DiamondsCompact (minkowskiRegion O) :=
  compactDiamondReading_not_universal _ puncturedRegion.hasCauchySurface

/-! ## Inline checks and concrete instances -/

#check @convexityReading_not_universal
#check @timeOrientationReading_not_universal
#check @detSignReading_not_universal
#check @globHypReading_not_universal
#check @compactDiamondReading_not_universal

/-- The reflection is genuinely not the identity: it moves `(0, 1, 0, 0)`. -/
example : parity ![0, 1, 0, 0] ≠ ![0, 1, 0, 0] := by
  intro h
  have := congrFun h 1
  rw [parity_apply] at this
  norm_num at this

/-- `negMorphism` sends `e₀` to `-e₀`, which is in the causal PAST of the image of `0`. -/
example : MinkowskiPrecedes (negMorphism.map ptB) (negMorphism.map ptA) :=
  (neg_precedes_iff ptB ptA).2 ptA_precedes_ptB

/-- The generic convexity theorem applied to the reading "the image is causally convex"
itself: no such universal property of injective maps. -/
example : ¬ ∀ (M : GlobHypSpacetime.{0}) (f : M.carrier → minkowskiGlobHyp.carrier),
    Function.Injective f → IsCausallyConvex (Set.range f) :=
  convexityReading_not_universal (fun _ f => IsCausallyConvex (Set.range f)) (fun _ _ h => h)

/-- The carrier-level theorem applied at `IsGloballyHyperbolicP` itself, through its axiom. -/
example : ¬ ∀ (α : Type) (d : ℕ) (o : HasCausalOrder α),
    IsGloballyHyperbolicP α d → IsAntisymmOrder o :=
  carrierDimReading_refuted _ (IsGloballyHyperbolicP.placeholder Bool 2)

/-! ## Part G — kernel guards

Pure-kernel declarations: `assert_pure_kernel` (fails to compile on any project axiom or
`sorryAx`). Declarations that build a `GlobHypSpacetime` or `LocMorphism` value: the exact
axiom list is pinned by `#guard_msgs` on `#print axioms`, so a further axiom entering or a
listed one leaving breaks the build. -/

assert_pure_kernel PhysProof.S1063LCQFTReadings.minkowskiPrecedes_antisymm
assert_pure_kernel PhysProof.S1063LCQFTReadings.IsAntisymmOrder
assert_pure_kernel PhysProof.S1063LCQFTReadings.HasClosedCausalLoop
assert_pure_kernel PhysProof.S1063LCQFTReadings.isAntisymmOrder_iff_not_closedLoop
assert_pure_kernel PhysProof.S1063LCQFTReadings.minkowski_isAntisymmOrder
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeOnly_not_antisymm
assert_pure_kernel PhysProof.S1063LCQFTReadings.IsCausallyConvex
assert_pure_kernel PhysProof.S1063LCQFTReadings.pairAB
assert_pure_kernel PhysProof.S1063LCQFTReadings.midAB
assert_pure_kernel PhysProof.S1063LCQFTReadings.ptA_precedes_midAB
assert_pure_kernel PhysProof.S1063LCQFTReadings.midAB_precedes_ptB
assert_pure_kernel PhysProof.S1063LCQFTReadings.midAB_notMem_pairAB
assert_pure_kernel PhysProof.S1063LCQFTReadings.pairAB_not_causallyConvex
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeSlab_isCausallyConvex
assert_pure_kernel PhysProof.S1063LCQFTReadings.univ_isCausallyConvex
assert_pure_kernel PhysProof.S1063LCQFTReadings.singleton_isCausallyConvex
assert_pure_kernel PhysProof.S1063LCQFTReadings.TimeOrientationReading
assert_pure_kernel PhysProof.S1063LCQFTReadings.neg_precedes_iff
assert_pure_kernel PhysProof.S1063LCQFTReadings.neg_not_timeOrientation
assert_pure_kernel PhysProof.S1063LCQFTReadings.id_timeOrientation
assert_pure_kernel PhysProof.S1063LCQFTReadings.translation_timeOrientation
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeOrientationReading_not_universal
assert_pure_kernel PhysProof.S1063LCQFTReadings.parityMatrix
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_apply
assert_pure_kernel PhysProof.S1063LCQFTReadings.parityMatrix_det
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_involutive
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_isLorentzMap
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_isOrthochronous
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_isCausalSymmetry
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_timeOrientation
assert_pure_kernel PhysProof.S1063LCQFTReadings.DetSignReading
assert_pure_kernel PhysProof.S1063LCQFTReadings.affineRep_unique
assert_pure_kernel PhysProof.S1063LCQFTReadings.parity_not_detSign
assert_pure_kernel PhysProof.S1063LCQFTReadings.neg_detSign
assert_pure_kernel PhysProof.S1063LCQFTReadings.id_detSign
assert_pure_kernel PhysProof.S1063LCQFTReadings.translation_detSign
assert_pure_kernel PhysProof.S1063LCQFTReadings.orientation_readings_independent
assert_pure_kernel PhysProof.S1063LCQFTReadings.detSignReading_not_universal
assert_pure_kernel PhysProof.S1063LCQFTReadings.BFVOrientationReading
assert_pure_kernel PhysProof.S1063LCQFTReadings.id_translation_bfv
assert_pure_kernel PhysProof.S1063LCQFTReadings.chaoticOrder
assert_pure_kernel PhysProof.S1063LCQFTReadings.chaoticOrder_closedLoop
assert_pure_kernel PhysProof.S1063LCQFTReadings.chaoticOrder_not_antisymm
assert_pure_kernel PhysProof.S1063LCQFTReadings.chaotic_singleton_not_causallyConvex
assert_pure_kernel PhysProof.S1063LCQFTReadings.carrierDimReading_refuted
assert_pure_kernel PhysProof.S1063LCQFTReadings.falseReading_entails_antisymm
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeAxis
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeAxis_apply_zero
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeAxis_precedes
assert_pure_kernel PhysProof.S1063LCQFTReadings.timeAxis_injective
assert_pure_kernel PhysProof.S1063LCQFTReadings.continuous_timeAxis
assert_pure_kernel PhysProof.S1063LCQFTReadings.ptA_eq_timeAxis
assert_pure_kernel PhysProof.S1063LCQFTReadings.ptB_eq_timeAxis
assert_pure_kernel PhysProof.S1063LCQFTReadings.punctured
assert_pure_kernel PhysProof.S1063LCQFTReadings.ptA_mem_punctured
assert_pure_kernel PhysProof.S1063LCQFTReadings.ptB_mem_punctured
assert_pure_kernel PhysProof.S1063LCQFTReadings.punctured_diamond_not_compact
assert_pure_kernel PhysProof.S1063LCQFTReadings.minkowski_diamond_compact
assert_pure_kernel PhysProof.S1063LCQFTReadings.DiamondsCompact

/-! Declarations that build a `GlobHypSpacetime` (and, where listed, a `LocMorphism`)
value. Their project axioms are exactly the placeholders below. -/

/--
info: 'PhysProof.S1063LCQFTReadings.pairRegion' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.pairRegion

/--
info: 'PhysProof.S1063LCQFTReadings.pairEmbed' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.pairEmbed

/--
info: 'PhysProof.S1063LCQFTReadings.pairEmbed_range' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.pairEmbed_range

/--
info: 'PhysProof.S1063LCQFTReadings.pairEmbed_causallyConvexM' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.pairEmbed_causallyConvexM

/--
info: 'PhysProof.S1063LCQFTReadings.pairEmbed_image_not_causallyConvex' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.pairEmbed_image_not_causallyConvex

/--
info: 'PhysProof.S1063LCQFTReadings.exists_locMorphism_causallyConvexM_not_causallyConvex' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.exists_locMorphism_causallyConvexM_not_causallyConvex

/--
info: 'PhysProof.S1063LCQFTReadings.causalEmbedding_reflects_but_image_not_convex' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.causalEmbedding_reflects_but_image_not_convex

/--
info: 'PhysProof.S1063LCQFTReadings.convexityReading_not_universal' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.convexityReading_not_universal

/--
info: 'PhysProof.S1063LCQFTReadings.causallyConvexM_universal_reading_incompatible' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.causallyConvexM_universal_reading_incompatible

/--
info: 'PhysProof.S1063LCQFTReadings.causallyConvexM_convexityReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.causallyConvexM_convexityReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.negMorphism' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.negMorphism

/--
info: 'PhysProof.S1063LCQFTReadings.negMorphism_preservesOrientationM' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.negMorphism_preservesOrientationM

/--
info: 'PhysProof.S1063LCQFTReadings.negMorphism_isLorentzMap' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.negMorphism_isLorentzMap

/--
info: 'PhysProof.S1063LCQFTReadings.minkLorentzian' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.minkLorentzian

/--
info: 'PhysProof.S1063LCQFTReadings.negIsometric' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.negIsometric

/--
info: 'PhysProof.S1063LCQFTReadings.preservesOrientationM_timeReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.preservesOrientationM_timeReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.parityMorphism' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.parityMorphism

/--
info: 'PhysProof.S1063LCQFTReadings.parityMorphism_preservesOrientationM' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.parityMorphism_preservesOrientationM

/--
info: 'PhysProof.S1063LCQFTReadings.parityIsometric' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.parityIsometric

/--
info: 'PhysProof.S1063LCQFTReadings.preservesOrientationM_detReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.preservesOrientationM_detReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.isometric_orientation_readings_violated' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 CausallyConvexM.placeholder,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.isometric_orientation_readings_violated

/--
info: 'PhysProof.S1063LCQFTReadings.preservesOrientationM_bfvReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder,
 PreservesOrientationM.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.preservesOrientationM_bfvReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.chaoticGlobHyp' depends on axioms: [HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.chaoticGlobHyp

/--
info: 'PhysProof.S1063LCQFTReadings.chaoticOn' depends on axioms: [HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.chaoticOn

/--
info: 'PhysProof.S1063LCQFTReadings.chaoticGlobHyp_props_and_loop' depends on axioms: [HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.chaoticGlobHyp_props_and_loop

/--
info: 'PhysProof.S1063LCQFTReadings.globHypReading_not_universal' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.globHypReading_not_universal

/--
info: 'PhysProof.S1063LCQFTReadings.isGloballyHyperbolicP_antisymmReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.isGloballyHyperbolicP_antisymmReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.hasCauchySurfaceP_antisymmReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.hasCauchySurfaceP_antisymmReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.minkowskiChaoticOn' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.minkowskiChaoticOn

/--
info: 'PhysProof.S1063LCQFTReadings.minkowskiGlobHyp_order_blind' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.minkowskiGlobHyp_order_blind

/--
info: 'PhysProof.S1063LCQFTReadings.minkChaotic' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.minkChaotic

/--
info: 'PhysProof.S1063LCQFTReadings.minkChaotic_same_skeleton' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.minkChaotic_same_skeleton

/--
info: 'PhysProof.S1063LCQFTReadings.mink_ne_minkChaotic' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.mink_ne_minkChaotic

/--
info: 'PhysProof.S1063LCQFTReadings.noCarrierDimPredicate_decides_antisymm' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.noCarrierDimPredicate_decides_antisymm

/--
info: 'PhysProof.S1063LCQFTReadings.causalGlobHyp_antisymmReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.causalGlobHyp_antisymmReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.puncturedRegion' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.puncturedRegion

/--
info: 'PhysProof.S1063LCQFTReadings.minkowskiGlobHyp_diamondsCompact' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.minkowskiGlobHyp_diamondsCompact

/--
info: 'PhysProof.S1063LCQFTReadings.puncturedRegion_not_diamondsCompact' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.puncturedRegion_not_diamondsCompact

/--
info: 'PhysProof.S1063LCQFTReadings.compactDiamondReading_not_universal' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.compactDiamondReading_not_universal

/--
info: 'PhysProof.S1063LCQFTReadings.isGloballyHyperbolicP_compactDiamondReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.isGloballyHyperbolicP_compactDiamondReading_false

/--
info: 'PhysProof.S1063LCQFTReadings.hasCauchySurfaceP_compactDiamondReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.hasCauchySurfaceP_compactDiamondReading_false

end PhysProof.S1063LCQFTReadings
