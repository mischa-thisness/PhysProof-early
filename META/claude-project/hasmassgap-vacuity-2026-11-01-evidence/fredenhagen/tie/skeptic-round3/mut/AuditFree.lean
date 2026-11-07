import WightmanTieFinal

/-! skeptic-round3: checks on `freeWightman` and on what `open private` reaches. -/

open PhysProof PhysProof.WightmanTie

namespace PhysProof
open private freeScalarField_locality_axiom from PhysProof.Physics.QFT.FreeField.ScalarField

/-- The proved locality theorem has literally the private axiom's statement (checked by the elaborator's
defeq at the ascription; `type_of%` leaves no reference to the axiom in the term). -/
theorem locality_statement_match (m : ℝ) (hm : 0 < m) :
    type_of% (freeScalarField_locality_axiom m hm) :=
  freeScalarField_locality_constructed m hm

/-- The data of `freeWightman` and `freeScalarField` agree field by field (each `rfl`, axiom-free where the
statement does not mention the axiom-carrying constant... these statements do mention it). -/
example (m : ℝ) (hm : 0 < m) : (freeWightman m hm).fieldMap = (freeScalarField m hm).fieldMap := rfl
example (m : ℝ) (hm : 0 < m) : (freeWightman m hm).poincareRep = (freeScalarField m hm).poincareRep := rfl
example (m : ℝ) (hm : 0 < m) : (freeWightman m hm).spectralMeasureH = (freeScalarField m hm).spectralMeasureH := rfl
example (m : ℝ) (hm : 0 < m) : (freeWightman m hm).commonDomain = (freeScalarField m hm).commonDomain := rfl

end PhysProof

#print axioms PhysProof.locality_statement_match
#print axioms PhysProof.WightmanTie.freeWightman
#print axioms PhysProof.WightmanTie.free_realization_all_clauses
