import PhysProof.Foundations.Metatheory.SheafOfSorries

set_option autoImplicit false

/-!
s919 targets-meta: the two paper-§6 falsifier "axioms" in SheafOfSorries.lean
are Prop-valued constants (axiom-schemas returning `Prop`), not propositions.
Their types are inhabited, so they assert nothing.
-/

namespace S919.TargetsMeta

open PhysProof.Metatheory.SheafOfSorries

/-- The falsifier-1 declaration's type is inhabited (by the constant `True` family). -/
def falsifier1Model : type_of% @correspondence_falsifier_specified_to_H1 :=
  fun _ _ _ => True

/-- The falsifier-2 declaration's type is inhabited. -/
def falsifier2Model : type_of% @correspondence_falsifier_axiom_discharged_to_H2 :=
  fun _ _ _ => True

/-- In the `True` model the two sorry'd `_unconditional` companions
    (`Nonempty (falsifier ...)`) would hold; in the `False` model they fail.
    So the companions are independent, and the axioms constrain nothing. -/
theorem falsifier1_companion_in_true_model
    (G : ModuleDAG) (classify : ClassifierRestriction)
    (h : ∃ m : Module, ∃ thm : String × PhysProof.Awareness.ProofKind,
        thm ∈ classify m ∧ thm.2 = PhysProof.Awareness.ProofKind.specified) :
    Nonempty (falsifier1Model G classify h) := ⟨trivial⟩

end S919.TargetsMeta

#check @PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_specified_to_H1
#check @PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_axiom_discharged_to_H2
#print axioms S919.TargetsMeta.falsifier1Model
#print axioms S919.TargetsMeta.falsifier2Model
#print axioms S919.TargetsMeta.falsifier1_companion_in_true_model
