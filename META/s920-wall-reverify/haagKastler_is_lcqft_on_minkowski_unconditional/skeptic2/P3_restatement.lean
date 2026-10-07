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

end S920HK

#print axioms S920HK.ptA_precedes_ptB
#print axioms S920HK.timelike_pair_is_LCQFT_spacelike
#print axioms S920HK.timelike_pair_not_causally_spacelike
#print axioms S920HK.canonical_net_HK_locality
#print axioms S920HK.HK_locality_fails_without_axiom
#print axioms S920HK.natConstAlg
