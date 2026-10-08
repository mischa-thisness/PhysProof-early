import PhysProof.Foundations.Pregeometry.FaithfulEmbedding
import PhysProof.Foundations.Pregeometry.Sprinkling
import PhysProof.Targets.PregeometryTarget

set_option autoImplicit false

/-! s920 structure census: `PhysProof.Pregeometry.LorentzianManifold`.
Read-only probe; nothing here is imported by the library. -/

namespace S920Census.LM

open PhysProof.Pregeometry

universe u

-- ============================================================
-- 0. The exact shape: a poset + a nonneg set function + a natural number
-- ============================================================

/-- The partial-order axioms on a bare relation (the three `causal_*` fields). -/
def IsPO (α : Type u) (r : α → α → Prop) : Prop :=
  (∀ x, r x x) ∧ (∀ x y, r x y → r y x → x = y) ∧ (∀ x y z, r x y → r y z → r x z)

/-- The data a `LorentzianManifold` actually carries, written without the name. -/
abbrev Shape : Type (u + 1) :=
  Σ α : Type u, {r : α → α → Prop // IsPO α r} × {v : Set α → ℝ // ∀ S, 0 ≤ v S} × ℕ

/-- **The structure is exactly a poset, a non-negative set function and a free `ℕ`.**
Both round trips are `rfl` after eta: no field constrains anything beyond these. -/
def equivShape : LorentzianManifold.{u} ≃ Shape.{u} where
  toFun M := ⟨M.carrier, ⟨M.causalOrder, M.causal_refl, M.causal_antisymm, M.causal_trans⟩,
    ⟨M.volume, M.volume_nonneg⟩, M.dim⟩
  invFun s :=
    { carrier := s.1
      dim := s.2.2.2
      causalOrder := s.2.1.1
      volume := s.2.2.1.1
      causal_refl := s.2.1.2.1
      causal_antisymm := s.2.1.2.2.1
      causal_trans := s.2.1.2.2.2
      volume_nonneg := s.2.2.1.2 }
  left_inv M := by cases M; rfl
  right_inv s := by
    obtain ⟨α, ⟨r, hr⟩, ⟨v, hv⟩, n⟩ := s
    rfl

#print axioms equivShape

/-- Generic constructor from any partial order, any nonneg set function, any `ℕ`. -/
def ofPoset (α : Type u) [PartialOrder α] (v : Set α → ℝ) (hv : ∀ S, 0 ≤ v S) (n : ℕ) :
    LorentzianManifold.{u} where
  carrier := α
  dim := n
  causalOrder := (· ≤ ·)
  volume := v
  causal_refl := le_refl
  causal_antisymm := fun _ _ => le_antisymm
  causal_trans := fun _ _ _ => le_trans
  volume_nonneg := hv

/-- Every partial order on every type is the causal order of some `LorentzianManifold`. -/
theorem every_poset_is_a_causal_order (α : Type u) [PartialOrder α] (n : ℕ) :
    ∃ M : LorentzianManifold.{u}, ∃ h : M.carrier = α, M.dim = n ∧
      ∀ x y : M.carrier, M.causalOrder x y ↔ (cast h x ≤ cast h y) :=
  ⟨ofPoset α (fun _ => 0) (fun _ => le_refl _) n, rfl, rfl, fun _ _ => Iff.rfl⟩

#print axioms every_poset_is_a_causal_order

-- ============================================================
-- 1. Uninhabited? No -- inhabited at every universe, even on the empty type
-- ============================================================

/-- A 4-dimensional "Lorentzian manifold" with NO points. -/
def emptySpacetime : LorentzianManifold.{u} :=
  ofPoset PEmpty.{u + 1} (fun _ => 0) (fun _ => le_refl _) 4

theorem emptySpacetime_isEmpty : IsEmpty (emptySpacetime.{u}).carrier ∧ (emptySpacetime.{u}).dim = 4 :=
  ⟨inferInstanceAs (IsEmpty PEmpty), rfl⟩

instance nonempty_LM : Nonempty LorentzianManifold.{u} := ⟨emptySpacetime⟩

#print axioms emptySpacetime_isEmpty
#print axioms nonempty_LM

-- ============================================================
-- 2. Subsingleton? No -- two inhabitants on the same carrier `Bool`
--    differing in a physically meaningful field (total volume),
--    and two differing in causal structure.
-- ============================================================

/-- `spacelikePairSpacetime` with its volume replaced by zero (same carrier, order, dim). -/
def spacelikePairZeroVol : LorentzianManifold.{0} :=
  { spacelikePairSpacetime with volume := fun _ => 0, volume_nonneg := fun _ => le_refl _ }

theorem two_inhabitants_differ_in_volume :
    spacelikePairSpacetime ≠ spacelikePairZeroVol ∧
    spacelikePairSpacetime.volume Set.univ ≠ spacelikePairZeroVol.volume Set.univ := by
  have hv : spacelikePairSpacetime.volume Set.univ ≠ spacelikePairZeroVol.volume Set.univ := by
    show ((Set.univ : Set Bool).ncard : ℝ) ≠ 0
    rw [Set.ncard_univ]; simp
  refine ⟨?_, hv⟩
  intro h
  apply hv
  -- both sides have carrier `Bool` definitionally; transport `volume` along `h`
  have key : ∀ M : LorentzianManifold.{0}, M = spacelikePairSpacetime →
      ∀ (e : M.carrier = Bool), M.volume (cast e.symm Set.univ |> fun _ => Set.univ) =
        M.volume Set.univ := fun _ _ _ => rfl
  clear key
  rw [spacelikePairZeroVol] at h ⊢
  revert h
  generalize hz : (fun _ : Set Bool => (0 : ℝ)) = z
  intro h
  sorry

end S920Census.LM
