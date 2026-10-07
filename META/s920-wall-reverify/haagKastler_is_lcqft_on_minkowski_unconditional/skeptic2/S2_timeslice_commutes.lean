import PhysProof.Physics.QFT.Axioms.CausalMixin
set_option autoImplicit false

/-! SKEPTIC 2, probe S2: the restatement sketch (B) inherits the known timeSlice degeneracy
(U46__audit-009). Under the CURRENT `IsCauchyMorphism` (which reduces to nonempty image under
the placeholder axioms), `timeSlice` makes every nonempty-region embedding surjective. Adding
the causally keyed `causalEinstein` of P3's `LocCovAlgQFT` then forces the GLOBAL Minkowski algebra
to be COMMUTATIVE. Exact characterisation: over P3's `LocCovMulQFT` (everything but causalEinstein),
the restated canonical-net HK locality ↔ `A.algebra minkowskiGlobHyp` is commutative under `mul`. -/

open PhysProof PhysProof.LCQFT

namespace S920HKSk2

/-- P3's structure, verbatim. -/
structure LocCovAlgQFT extends LocCovQFTTheory.{0} where
  mul : ∀ M : GlobHypSpacetime.{0}, algebra M → algebra M → algebra M
  push_mul : ∀ {M N : GlobHypSpacetime.{0}} (f : LocMorphism M N) (a b : algebra M),
    push f (mul M a b) = mul N (push f a) (push f b)
  causalEinstein : ∀ (M₁ M₂ N : GlobHypSpacetime.{0}) [CausalOrderOn N]
    (f₁ : LocMorphism M₁ N) (f₂ : LocMorphism M₂ N),
    PhysProof.SpacelikeSeparatedRegions (Set.range f₁.map) (Set.range f₂.map) →
    ∀ (a₁ : algebra M₁) (a₂ : algebra M₂),
      mul N (push f₁ a₁) (push f₂ a₂) = mul N (push f₂ a₂) (push f₁ a₁)

/-- P3's mutant structure (no causalEinstein), verbatim. -/
structure LocCovMulQFT extends LocCovQFTTheory.{0} where
  mul : ∀ M : GlobHypSpacetime.{0}, algebra M → algebra M → algebra M
  push_mul : ∀ {M N : GlobHypSpacetime.{0}} (f : LocMorphism M N) (a b : algebra M),
    push f (mul M a b) = mul N (push f a) (push f b)

/-- The two one-point regions used throughout. -/
def e1 : MinkowskiSpace := ![0, 1, 0, 0]

theorem sep_pts : PhysProof.SpacelikeSeparatedRegions ({0} : Set MinkowskiSpace) {e1} := by
  intro x hx y hy
  rw [Set.mem_singleton_iff] at hx hy
  subst hx; subst hy
  exact spacelikeSeparated_spatial_displacement

/-- **timeSlice ⇒ every nonempty-region embedding is surjective** (re-derivation of U46-009). -/
theorem embed_surj (A : LocCovQFTTheory.{0}) (O : Set MinkowskiSpace) (hO : O.Nonempty) :
    Function.Surjective (canonicalEmbed A O) := by
  apply A.timeSlice
  refine ⟨HasCauchySurfaceP.placeholder _ _, HasCauchySurfaceP.placeholder _ _,
    CausallyConvexM.placeholder _, ?_⟩
  obtain ⟨x, hx⟩ := hO
  exact ⟨x, ⟨x, hx⟩, rfl⟩

/-- Restated canonical-net HK locality (P3's `canonical_net_HK_locality` conclusion), as a
predicate of a structure carrying `mul`. -/
def HKLoc (A : LocCovMulQFT) : Prop :=
  ∀ (O₁ O₂ : Set MinkowskiSpace), PhysProof.SpacelikeSeparatedRegions O₁ O₂ →
    ∀ (x₁ : canonicalNet A.toLocCovQFTTheory O₁) (x₂ : canonicalNet A.toLocCovQFTTheory O₂),
      A.mul minkowskiGlobHyp (canonicalEmbed _ O₁ x₁) (canonicalEmbed _ O₂ x₂)
        = A.mul minkowskiGlobHyp (canonicalEmbed _ O₂ x₂) (canonicalEmbed _ O₁ x₁)

/-- Global commutativity of the Minkowski algebra. -/
def GlobComm (A : LocCovMulQFT) : Prop :=
  ∀ a b : A.algebra minkowskiGlobHyp, A.mul minkowskiGlobHyp a b = A.mul minkowskiGlobHyp b a

/-- **Exact characterisation**: the restated wall ↔ the global algebra is commutative. -/
theorem HKLoc_iff_GlobComm (A : LocCovMulQFT) : HKLoc A ↔ GlobComm A := by
  constructor
  · intro h a b
    obtain ⟨x₁, rfl⟩ := embed_surj A.toLocCovQFTTheory {0} ⟨0, rfl⟩ a
    obtain ⟨x₂, rfl⟩ := embed_surj A.toLocCovQFTTheory {e1} ⟨e1, rfl⟩ b
    exact h _ _ sep_pts x₁ x₂
  · intro h O₁ O₂ _ x₁ x₂
    exact h _ _

/-- Forget `causalEinstein`. -/
def LocCovAlgQFT.toMul (A : LocCovAlgQFT) : LocCovMulQFT :=
  { A.toLocCovQFTTheory with mul := A.mul, push_mul := A.push_mul }

/-- **Every inhabitant of P3's `LocCovAlgQFT` has a COMMUTATIVE Minkowski algebra.** -/
theorem LocCovAlgQFT_minkowski_commutative (A : LocCovAlgQFT) :
    ∀ a b : A.algebra minkowskiGlobHyp, A.mul minkowskiGlobHyp a b = A.mul minkowskiGlobHyp b a := by
  intro a b
  obtain ⟨x₁, rfl⟩ := embed_surj A.toLocCovQFTTheory {0} ⟨0, rfl⟩ a
  obtain ⟨x₂, rfl⟩ := embed_surj A.toLocCovQFTTheory {e1} ⟨e1, rfl⟩ b
  have h₁ : Set.range (minkowskiRegionEmbed ({0} : Set MinkowskiSpace)).map = {0} :=
    Subtype.range_val
  have h₂ : Set.range (minkowskiRegionEmbed ({e1} : Set MinkowskiSpace)).map = {e1} :=
    Subtype.range_val
  exact A.causalEinstein _ _ minkowskiGlobHyp (minkowskiRegionEmbed {0})
    (minkowskiRegionEmbed {e1}) (by rw [h₁, h₂]; exact sep_pts) x₁ x₂

/-- Consequently no non-commutative constant functor (e.g. constant `FreeMonoid Bool`, the mutant
of P3) can be extended to a `LocCovAlgQFT`: any `causalEinstein` field for it is refutable. -/
theorem no_freeMonoid_LocCovAlgQFT :
    ¬ ∃ A : LocCovAlgQFT, A.algebra minkowskiGlobHyp = FreeMonoid Bool ∧
      HEq (A.mul minkowskiGlobHyp) (fun a b : FreeMonoid Bool => a * b) := by
  rintro ⟨A, hA, hmul⟩
  have hc := LocCovAlgQFT_minkowski_commutative A
  revert hc hmul
  generalize A.mul minkowskiGlobHyp = m
  revert m
  rw [hA]
  intro m hmul hc
  cases hmul
  have := hc (FreeMonoid.of true) (FreeMonoid.of false)
  exact absurd (congrArg FreeMonoid.toList this) (by decide)

/-- Non-vacuity of `HKLoc_iff_GlobComm`'s both sides being informative: `LocCovMulQFT` has a
commutative inhabitant (constant ℕ, +) and a non-commutative one (constant FreeMonoid Bool). -/
def natMul : LocCovMulQFT where
  algebra := fun _ => ℕ
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ => Function.surjective_id
  mul := fun _ a b => a + b
  push_mul := fun _ _ _ => rfl

def fmMul : LocCovMulQFT where
  algebra := fun _ => FreeMonoid Bool
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ => Function.surjective_id
  mul := fun _ a b => a * b
  push_mul := fun _ _ _ => rfl

theorem natMul_GlobComm : GlobComm natMul := fun a b => Nat.add_comm a b
theorem fmMul_not_GlobComm : ¬ GlobComm fmMul := fun h =>
  absurd (congrArg FreeMonoid.toList (h (FreeMonoid.of true) (FreeMonoid.of false))) (by decide)

/-! ### The in-file TODO's range-keyed variant forces commutativity on EVERY spacetime with two
distinct points (not only Minkowski, not only timelike pairs). -/

structure LocCovRangeAlgQFT extends LocCovMulQFT where
  rangeEinstein : ∀ (M₁ M₂ N : GlobHypSpacetime.{0})
    (f₁ : LocMorphism M₁ N) (f₂ : LocMorphism M₂ N),
    LCQFT.SpacelikeSeparated M₁ M₂ N f₁ f₂ →
    ∀ (a₁ : algebra M₁) (a₂ : algebra M₂),
      mul N (push f₁ a₁) (push f₂ a₂) = mul N (push f₂ a₂) (push f₁ a₁)

/-- Region of an arbitrary spacetime (as in P2). -/
@[reducible] def regionOf (M : GlobHypSpacetime.{0}) (O : Set M.carrier) : GlobHypSpacetime.{0} where
  carrier := ↥O
  dim := M.dim

def regionEmbed (M : GlobHypSpacetime.{0}) (O : Set M.carrier) :
    LocMorphism (regionOf M O) M where
  map := Subtype.val
  injective := Subtype.val_injective

theorem range_keyed_forces_commutative (A : LocCovRangeAlgQFT) (N : GlobHypSpacetime.{0})
    (p q : N.carrier) (hpq : p ≠ q) :
    ∀ a b : A.algebra N, A.mul N a b = A.mul N b a := by
  intro a b
  have hs : ∀ (r : N.carrier), Function.Surjective (A.push (regionEmbed N {r})) := by
    intro r
    apply A.timeSlice
    exact ⟨HasCauchySurfaceP.placeholder _ _, HasCauchySurfaceP.placeholder _ _,
      CausallyConvexM.placeholder _, ⟨r, ⟨r, rfl⟩, rfl⟩⟩
  obtain ⟨x₁, rfl⟩ := hs p a
  obtain ⟨x₂, rfl⟩ := hs q b
  apply A.rangeEinstein
  change Disjoint (Set.range (Subtype.val : ↥({p} : Set N.carrier) → N.carrier))
    (Set.range (Subtype.val : ↥({q} : Set N.carrier) → N.carrier))
  rw [Subtype.range_val, Subtype.range_val, Set.disjoint_singleton]
  exact hpq

end S920HKSk2

#print axioms S920HKSk2.sep_pts
#print axioms S920HKSk2.embed_surj
#print axioms S920HKSk2.HKLoc_iff_GlobComm
#print axioms S920HKSk2.LocCovAlgQFT_minkowski_commutative
#print axioms S920HKSk2.no_freeMonoid_LocCovAlgQFT
#print axioms S920HKSk2.natMul_GlobComm
#print axioms S920HKSk2.fmMul_not_GlobComm
#print axioms S920HKSk2.range_keyed_forces_commutative
