import PhysProof.Physics.QFT.Axioms.LCQFT
set_option autoImplicit false

/-! SKEPTIC 2, probe S1: the verdict's universe sentence "At u = 1 the canonical net does not fit,
so there only constant or empty witnesses can inhabit it". Check: (a) the verdict's own CONSTANT
witness `subalg := fun _ => A.algebra M_Mink` ALSO fails at u = 1; (b) a NON-constant, NON-empty
witness does fit at u = 1 (whenever the global algebra is inhabited), so the "only constant or
empty" phrasing is inaccurate — what is excluded at u ≥ 1 is every witness built from A's algebras. -/

open PhysProof.LCQFT

namespace S920HKSk1

abbrev LiveConcl (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) : Prop :=
  Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink))

-- (a) the constant witness does not fit at universe 1
#check_failure (fun (A : LocCovQFTTheory.{1}) (M : GlobHypSpacetime.{1}) =>
  (⟨⟨fun _ => A.algebra M, fun _ _ _ x => x, fun _ x => x⟩⟩ : LiveConcl A M))

/-- (b) a non-constant witness at universe 1: `subalg O := PLift O.Nonempty`. -/
theorem live_nonconstant_witness_u1 (A : LocCovQFTTheory.{1}) (M : GlobHypSpacetime.{1})
    (a₀ : A.algebra M) : LiveConcl A M :=
  ⟨⟨fun O => PLift O.Nonempty, fun _ _ h x => ⟨x.down.mono h⟩, fun _ _ => a₀⟩⟩

/-- Concrete universe-1 instances, to show (b) is not vacuous and the witness is non-constant. -/
def unitTheory1 : LocCovQFTTheory.{1} where
  algebra := fun _ => PUnit.{2}
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ => Function.surjective_id

def boolSpace1 : GlobHypSpacetime.{1} where
  carrier := ULift.{1} Bool
  dim := 1

example : LiveConcl unitTheory1 boolSpace1 :=
  live_nonconstant_witness_u1 _ _ PUnit.unit

/-- Non-constancy: the family is empty at `∅` and inhabited at `univ`. -/
theorem nonconstant_family :
    IsEmpty (PLift (∅ : Set boolSpace1.carrier).Nonempty) ∧
      Nonempty (PLift (Set.univ : Set boolSpace1.carrier).Nonempty) :=
  ⟨⟨fun h => by simpa using h.down⟩, ⟨⟨⟨ULift.up true, trivial⟩⟩⟩⟩

end S920HKSk1

#print axioms S920HKSk1.live_nonconstant_witness_u1
#print axioms S920HKSk1.unitTheory1
#print axioms S920HKSk1.nonconstant_family
