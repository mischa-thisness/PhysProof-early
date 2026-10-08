import PhysProof.Physics.QFT.Constructive.ClusterExpansion
set_option autoImplicit false

/-! P1 — PolymerModel: inhabitation at every parameter, not a subsingleton,
    and the Prop fields genuinely constrain the relation. -/

namespace S920PolymerModel
open PhysProof.ClusterExpansion

/-- Q1: inhabited at EVERY polymer type (incl. empty γ): empty relation, zero activity. -/
def emptyModel (γ : Type) [PolymerType γ] (z : γ → ℝ) : PolymerModel γ where
  incompatible := fun _ _ => False
  incomp_symm := fun _ _ h => h
  incomp_irrefl := fun _ h => h
  activity := z

theorem polymerModel_nonempty_all (γ : Type) [PolymerType γ] :
    Nonempty (PolymerModel γ) := ⟨emptyModel γ (fun _ => 0)⟩

/-- Every type carries a PolymerType (size ≡ 1), so Q1 has no hidden parameter obstruction. -/
def anyPolymerType (γ : Type) : PolymerType γ := ⟨fun _ => 1, fun _ => Nat.one_pos⟩

/-- Q2/Q4: two inhabitants on Fin 2 that differ in `activity` (exp(-1) vs exp(-2)),
    with the same hard-core relation as the library witness. -/
noncomputable def hardCore2 : PolymerModel (Fin 2) where
  incompatible := fun p q => p ≠ q
  incomp_symm := fun _ _ h => h.symm
  incomp_irrefl := fun _ h => h rfl
  activity := fun _ => Real.exp (-2)

theorem activity_differs : trivialPolymerModel ≠ hardCore2 := by
  intro h
  have h0 := congrArg (fun M : PolymerModel (Fin 2) => M.activity 0) h
  simp only [trivialPolymerModel, hardCore2] at h0
  have := Real.exp_injective h0
  norm_num at this

/-- Q4: two inhabitants that differ in `incompatible` (hard-core edge vs no edge). -/
theorem incompatibility_differs :
    trivialPolymerModel ≠ emptyModel (Fin 2) (fun _ => Real.exp (-1)) := by
  intro h
  have h01 := congrArg (fun M : PolymerModel (Fin 2) => M.incompatible 0 1) h
  simp only [trivialPolymerModel, emptyModel] at h01
  exact (h01 ▸ (by decide : (0 : Fin 2) ≠ 1))

theorem not_subsingleton : ¬ Subsingleton (PolymerModel (Fin 2)) := by
  intro hs
  exact activity_differs (Subsingleton.elim _ _)

/-- Fields constrain: `incomp_irrefl` rejects the full relation on any inhabited γ. -/
theorem no_model_with_full_relation (γ : Type) [PolymerType γ] [Nonempty γ] :
    ¬ ∃ M : PolymerModel γ, ∀ p q, M.incompatible p q := by
  rintro ⟨M, hM⟩
  obtain ⟨p⟩ := ‹Nonempty γ›
  exact M.incomp_irrefl p (hM p p)

/-- Fields constrain: `incomp_symm` rejects a one-directional edge on Fin 2. -/
theorem no_model_with_directed_edge :
    ¬ ∃ M : PolymerModel (Fin 2), ∀ p q, M.incompatible p q ↔ (p = 0 ∧ q = 1) := by
  rintro ⟨M, hM⟩
  have h01 : M.incompatible 0 1 := (hM 0 1).2 ⟨rfl, rfl⟩
  have h10 := (hM 1 0).1 (M.incomp_symm 0 1 h01)
  exact absurd h10.1 (by decide)

/-- Activity is unconstrained data: every real function is the activity of some model. -/
theorem activity_surjective (γ : Type) [PolymerType γ] (z : γ → ℝ) :
    ∃ M : PolymerModel γ, M.activity = z := ⟨emptyModel γ z, rfl⟩

end S920PolymerModel

open S920PolymerModel in
#print axioms polymerModel_nonempty_all
open S920PolymerModel in
#print axioms activity_differs
open S920PolymerModel in
#print axioms incompatibility_differs
open S920PolymerModel in
#print axioms not_subsingleton
open S920PolymerModel in
#print axioms no_model_with_full_relation
open S920PolymerModel in
#print axioms no_model_with_directed_edge
open S920PolymerModel in
#print axioms activity_surjective
