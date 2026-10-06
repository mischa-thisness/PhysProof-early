import PhysProof.Analysis.SpectralTheory.PVMBridge
set_option autoImplicit false

namespace PhysProof
open private spectralPVM_exists_axiom from PhysProof.Analysis.SpectralTheory.PVMBridge
-- exact elaborated statement (universe-polymorphic in H; instantiable at L²([0,1]) : Type)
#check @spectralPVM_exists_axiom
#print ProjectionValuedMeasure
#print ProjectionValuedMeasure.stepApprox
-- every proj commutes with every other (proj_inter on arbitrary sets, both orders):
example {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : ProjectionValuedMeasure H) (S T : Set ℝ) :
    (E.proj S).toClm.comp (E.proj T).toClm = (E.proj T).toClm.comp (E.proj S).toClm := by
  rw [← E.proj_inter, ← E.proj_inter, Set.inter_comm]
end PhysProof
