import PhysProof.Physics.QFT.Axioms.CausalMixin
set_option autoImplicit false

/-! P3 (s920 wall re-verify): a restatement sketch, kernel-checked in a
probe-local structure (NOT a library proposal by itself — owner decision).

(a) The TODO on `LocCovQFTTheory.einsteinCausality` plans to make the field
    `push f₁ a₁ * push f₂ a₂ = push f₂ a₂ * push f₁ a₁` under the EXISTING
    hypothesis `LCQFT.SpacelikeSeparated` (= range disjointness). We show that
    hypothesis holds for a CAUSALLY RELATED (timelike) pair of Minkowski
    regions, so that planned field would force timelike-related observables to
    commute.
(b) The causally-keyed version (hypothesis: `PhysProof.SpacelikeSeparatedRegions`
    of the ranges, through `CausalOrderOn N`) — the BFV Axiom 3 shape — makes the
    honest HK-locality recovery for the canonical net stateable and provable in
    a few lines.
(c) Load-bearing check (mutant control): drop the causal axiom and the HK-locality
    conclusion is FALSE for a multiplicative functor that satisfies every other
    field (constant `FreeMonoid Bool`, identity push).
(d) Non-vacuity: the extended structure is inhabited (constant `ℕ` under `+`). -/

open PhysProof PhysProof.LCQFT

namespace S920HK

/-! ### (a) range disjointness does not imply causal disjointness -/

def ptA : MinkowskiSpace := 0
def ptB : MinkowskiSpace := ![1, 0, 0, 0]

theorem ptA_precedes_ptB : MinkowskiPrecedes ptA ptB := by
  refine ⟨by simp [ptA, ptB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptA, ptB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

theorem ptA_ne_ptB : ptA ≠ ptB := by
  intro h
  have := congrFun h 0
  simp [ptA, ptB] at this

/-- The two one-point regions ARE `LCQFT.SpacelikeSeparated` (range-disjoint) … -/
theorem timelike_pair_is_LCQFT_spacelike :
    LCQFT.SpacelikeSeparated (minkowskiRegion {ptA}) (minkowskiRegion {ptB}) minkowskiGlobHyp
      (minkowskiRegionEmbed {ptA}) (minkowskiRegionEmbed {ptB}) := by
  change Disjoint (Set.range (minkowskiRegionEmbed {ptA}).map)
      (Set.range (minkowskiRegionEmbed {ptB}).map)
  have h₁ : Set.range (minkowskiRegionEmbed {ptA}).map = {ptA} := Subtype.range_val
  have h₂ : Set.range (minkowskiRegionEmbed {ptB}).map = {ptB} := Subtype.range_val
  rw [h₁, h₂, Set.disjoint_singleton]
  exact ptA_ne_ptB

/-- … but NOT causally spacelike-separated: ptA can signal ptB. -/
theorem timelike_pair_not_causally_spacelike :
    ¬ PhysProof.SpacelikeSeparatedRegions ({ptA} : Set MinkowskiSpace) {ptB} := by
  intro h
  exact (h ptA rfl ptB rfl).1 ptA_precedes_ptB

/-! ### (b) the causally-keyed multiplicative extension and the honest recovery -/

/-- Probe-local multiplicative LCQFT with the BFV-shaped Einstein causality. -/
structure LocCovAlgQFT extends LocCovQFTTheory.{0} where
  mul : ∀ M : GlobHypSpacetime.{0}, algebra M → algebra M → algebra M
  push_mul : ∀ {M N : GlobHypSpacetime.{0}} (f : LocMorphism M N) (a b : algebra M),
    push f (mul M a b) = mul N (push f a) (push f b)
  causalEinstein : ∀ (M₁ M₂ N : GlobHypSpacetime.{0}) [CausalOrderOn N]
    (f₁ : LocMorphism M₁ N) (f₂ : LocMorphism M₂ N),
    PhysProof.SpacelikeSeparatedRegions (Set.range f₁.map) (Set.range f₂.map) →
    ∀ (a₁ : algebra M₁) (a₂ : algebra M₂),
      mul N (push f₁ a₁) (push f₂ a₂) = mul N (push f₂ a₂) (push f₁ a₁)

/-- **Restated honest HK locality for the canonical net** (clause (ii) at full grade):
causally spacelike-separated Minkowski regions have commuting embedded observables. -/
theorem canonical_net_HK_locality (A : LocCovAlgQFT) (O₁ O₂ : Set MinkowskiSpace)
    (h : PhysProof.SpacelikeSeparatedRegions O₁ O₂)
    (x₁ : canonicalNet A.toLocCovQFTTheory O₁) (x₂ : canonicalNet A.toLocCovQFTTheory O₂) :
    A.mul minkowskiGlobHyp (canonicalEmbed A.toLocCovQFTTheory O₁ x₁)
        (canonicalEmbed A.toLocCovQFTTheory O₂ x₂)
      = A.mul minkowskiGlobHyp (canonicalEmbed A.toLocCovQFTTheory O₂ x₂)
        (canonicalEmbed A.toLocCovQFTTheory O₁ x₁) := by
  have h₁ : Set.range (minkowskiRegionEmbed O₁).map = O₁ := Subtype.range_val
  have h₂ : Set.range (minkowskiRegionEmbed O₂).map = O₂ := Subtype.range_val
  exact A.causalEinstein _ _ minkowskiGlobHyp (minkowskiRegionEmbed O₁)
    (minkowskiRegionEmbed O₂) (by rw [h₁, h₂]; exact h) x₁ x₂

/-! ### (c) mutant control: without `causalEinstein` the conclusion is false -/

/-- Every field of `LocCovAlgQFT` EXCEPT `causalEinstein`. -/
structure LocCovMulQFT extends LocCovQFTTheory.{0} where
  mul : ∀ M : GlobHypSpacetime.{0}, algebra M → algebra M → algebra M
  push_mul : ∀ {M N : GlobHypSpacetime.{0}} (f : LocMorphism M N) (a b : algebra M),
    push f (mul M a b) = mul N (push f a) (push f b)

def freeMonoidConst : LocCovMulQFT where
  algebra := fun _ => FreeMonoid Bool
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ => Function.surjective_id
  mul := fun _ a b => a * b
  push_mul := fun _ _ _ => rfl

/-- The HK-locality conclusion FAILS for `freeMonoidConst` on a genuinely
spacelike-separated pair of nonempty regions ({0} and the spatial displacement). -/
theorem HK_locality_fails_without_axiom :
    ¬ (∀ (O₁ O₂ : Set MinkowskiSpace), PhysProof.SpacelikeSeparatedRegions O₁ O₂ →
        ∀ (x₁ : canonicalNet freeMonoidConst.toLocCovQFTTheory O₁)
          (x₂ : canonicalNet freeMonoidConst.toLocCovQFTTheory O₂),
        freeMonoidConst.mul minkowskiGlobHyp (canonicalEmbed _ O₁ x₁) (canonicalEmbed _ O₂ x₂)
          = freeMonoidConst.mul minkowskiGlobHyp (canonicalEmbed _ O₂ x₂)
              (canonicalEmbed _ O₁ x₁)) := by
  intro hall
  have hsep : PhysProof.SpacelikeSeparatedRegions ({0} : Set MinkowskiSpace)
      {![0, 1, 0, 0]} := by
    intro x hx y hy
    rw [Set.mem_singleton_iff] at hx hy
    subst hx; subst hy
    exact spacelikeSeparated_spatial_displacement
  have := hall _ _ hsep (FreeMonoid.of true) (FreeMonoid.of false)
  -- canonicalEmbed is `id`; [true] ++ [false] ≠ [false] ++ [true]
  exact absurd (congrArg FreeMonoid.toList this) (by decide)

/-! ### (d) non-vacuity of the extended structure -/

def natConstAlg : LocCovAlgQFT where
  algebra := fun _ => ℕ
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ => Function.surjective_id
  mul := fun _ a b => a + b
  push_mul := fun _ _ _ => rfl
  causalEinstein := fun _ _ _ _ _ _ _ a₁ a₂ => Nat.add_comm a₁ a₂

example : Nonempty LocCovAlgQFT := ⟨natConstAlg⟩


/-! ### SKEPTIC 1 addition (S2): the probe-local `causalEinstein` collapses to the
range-disjointness-keyed field that P3(a) calls physically too strong.

`causalEinstein` binds `[CausalOrderOn N]` UNIVERSALLY (it is a ∀-bound instance argument,
not structure carried by `N`), and `HasCausalOrder` asks only refl + trans. So it may be
instantiated at the DISCRETE causal order (x ≼ y ↔ x = y), under which region spacelike
separation is exactly disjointness. -/

/-- The discrete causal order: a valid `HasCausalOrder` (refl + trans). -/
def discreteCausalOrder (α : Type*) : HasCausalOrder α where
  causallyPrecedes := fun x y => x = y
  refl := fun _ => rfl
  trans := fun h₁ h₂ => h₁.trans h₂

/-- Under the discrete order, region spacelike separation ↔ disjointness. -/
theorem spacelikeRegions_discrete_iff {α : Type*} (O₁ O₂ : Set α) :
    @PhysProof.SpacelikeSeparatedRegions α (discreteCausalOrder α) O₁ O₂ ↔ Disjoint O₁ O₂ := by
  constructor
  · intro h
    rw [Set.disjoint_left]
    intro x hx hx2
    exact (h x hx x hx2).1 (show x = x from rfl)
  · intro h x hx y hy
    refine ⟨fun hxy => ?_, fun hyx => ?_⟩
    · change x = y at hxy
      subst hxy
      exact Set.disjoint_left.mp h hx hy
    · change y = x at hyx
      subst hyx
      exact Set.disjoint_left.mp h hx hy

/-- **The collapse.** Every `LocCovAlgQFT` (P3's structure, verbatim) satisfies
commutativity keyed on the EXISTING range-disjointness `LCQFT.SpacelikeSeparated` —
the very field shape P3(a) rejects. -/
theorem causalEinstein_implies_rangeDisjoint_commute (A : LocCovAlgQFT)
    (M₁ M₂ N : GlobHypSpacetime.{0}) (f₁ : LocMorphism M₁ N) (f₂ : LocMorphism M₂ N)
    (h : LCQFT.SpacelikeSeparated M₁ M₂ N f₁ f₂)
    (a₁ : A.algebra M₁) (a₂ : A.algebra M₂) :
    A.mul N (A.push f₁ a₁) (A.push f₂ a₂) = A.mul N (A.push f₂ a₂) (A.push f₁ a₁) :=
  @LocCovAlgQFT.causalEinstein A M₁ M₂ N ⟨discreteCausalOrder N.carrier⟩ f₁ f₂
    ((spacelikeRegions_discrete_iff _ _).mpr h) a₁ a₂

/-- **Timelike-related observables forced to commute** in EVERY `LocCovAlgQFT`: the
canonical-net observables of {ptA} and {ptB} commute in the Minkowski algebra although
ptA causally precedes ptB. -/
theorem timelike_observables_commute (A : LocCovAlgQFT)
    (x₁ : canonicalNet A.toLocCovQFTTheory {ptA}) (x₂ : canonicalNet A.toLocCovQFTTheory {ptB}) :
    A.mul minkowskiGlobHyp (canonicalEmbed A.toLocCovQFTTheory {ptA} x₁)
        (canonicalEmbed A.toLocCovQFTTheory {ptB} x₂)
      = A.mul minkowskiGlobHyp (canonicalEmbed A.toLocCovQFTTheory {ptB} x₂)
        (canonicalEmbed A.toLocCovQFTTheory {ptA} x₁) :=
  causalEinstein_implies_rangeDisjoint_commute A _ _ minkowskiGlobHyp
    (minkowskiRegionEmbed {ptA}) (minkowskiRegionEmbed {ptB})
    timelike_pair_is_LCQFT_spacelike x₁ x₂

/-- Packaged: the pair is causally related, NOT causally spacelike, and yet every
`LocCovAlgQFT` makes its observables commute. -/
theorem sketch_B_is_range_disjointness_in_disguise :
    MinkowskiPrecedes ptA ptB ∧
    ¬ PhysProof.SpacelikeSeparatedRegions ({ptA} : Set MinkowskiSpace) {ptB} ∧
    (∀ (A : LocCovAlgQFT) (x₁ : canonicalNet A.toLocCovQFTTheory {ptA})
        (x₂ : canonicalNet A.toLocCovQFTTheory {ptB}),
      A.mul minkowskiGlobHyp (canonicalEmbed A.toLocCovQFTTheory {ptA} x₁)
          (canonicalEmbed A.toLocCovQFTTheory {ptB} x₂)
        = A.mul minkowskiGlobHyp (canonicalEmbed A.toLocCovQFTTheory {ptB} x₂)
          (canonicalEmbed A.toLocCovQFTTheory {ptA} x₁)) :=
  ⟨ptA_precedes_ptB, timelike_pair_not_causally_spacelike, timelike_observables_commute⟩

/-- Non-vacuity of the collapse theorem's binders: `natConstAlg` inhabits `LocCovAlgQFT`
and the timelike pair is range-disjoint (`timelike_pair_is_LCQFT_spacelike`). -/
example : (0 : ℕ) + 1 = 1 + 0 :=
  timelike_observables_commute natConstAlg (0 : ℕ) (1 : ℕ)

end S920HK

#print axioms S920HK.ptA_precedes_ptB
#print axioms S920HK.timelike_pair_is_LCQFT_spacelike
#print axioms S920HK.timelike_pair_not_causally_spacelike
#print axioms S920HK.canonical_net_HK_locality
#print axioms S920HK.HK_locality_fails_without_axiom
#print axioms S920HK.natConstAlg

#print axioms S920HK.discreteCausalOrder
#print axioms S920HK.spacelikeRegions_discrete_iff
#print axioms S920HK.causalEinstein_implies_rangeDisjoint_commute
#print axioms S920HK.timelike_observables_commute
#print axioms S920HK.sketch_B_is_range_disjointness_in_disguise
