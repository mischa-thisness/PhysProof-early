import PhysProof
/-! Orchestrator-seat check on the merged tree (s913 Mac-seat merge, 2026-10-04):
the headline results of both seats and of the Codex branch, by axiom closure. -/
open PhysProof
-- the two retired axioms (theorems of the same name) and what rests on them
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional
-- Linux seat's route
#print axioms PhysProof.stonesEquivB
#print axioms PhysProof.BorelPVM.generator_stoneGroupB
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms PhysProof.BorelPVM.spectral_theoremB_operator
-- Mac seat's route, kept under its own names
#print axioms PhysProof.stones_theorem_forward_nativeBorel
#print axioms PhysProof.BorelPVM.unitaryGroup_generator
#print axioms PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
#print axioms PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum
#print axioms PhysProof.BorelPVM.proj_Ioo_eq_zero_of_off_spectrum
#print axioms PhysProof.diag_representsBW
-- identifications made at the merge
#print axioms PhysProof.BorelPVM.expOp_eq_stoneOpB
#print axioms PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB
-- Codex branch
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_strong
-- the two seats' groups are one object, and the Mac alias is main's theorem
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : BorelPVM H) : BorelPVM.unitaryGroup E = BorelPVM.stoneGroupB E := rfl
example : @PhysProof.diag_representsBW = @PhysProof.diagOpMax_representsBW := rfl
