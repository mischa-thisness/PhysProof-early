import PhysProof
open PhysProof
-- all-sets unbounded calculus (SpectralMeasure.lean s902)
#print axioms PhysProof.ProjectionValuedMeasure.cauchySeq_pvmBorelOp_symTrunc
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOperator
#print axioms PhysProof.ProjectionValuedMeasure.inner_pvmUnbOp_self
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOp_symmetric
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbDomain_dense
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOp_eq_pvmBorelOp
#print axioms PhysProof.PVMRepresentsBorel
-- Borel grade bounded calculus
#print axioms PhysProof.BorelPVM.norm_offDiagOpB_apply_sq
#print axioms PhysProof.BorelPVM.offDiagOpB_mul
#print axioms PhysProof.BorelPVM.integralBoundedB
#print axioms PhysProof.BorelPVM.tendsto_proj_Ico_to_id
#print axioms PhysProof.BorelPVM.scalarPVMMeasureB_proj
-- Borel grade spectral theorem
#print axioms PhysProof.BoundedTransformLift.spectral_theoremB
#print axioms PhysProof.BoundedTransformLift.RepresentsBW
#print axioms PhysProof.BoundedTransformLift.tendsto_stepApprox_id_of_representsBW
#print axioms PhysProof.BoundedTransformLift.integrable_id_of_representsB
#print axioms PhysProof.BoundedTransformLift.cauchySeq_cfcApply_truncGram
-- clamp route, Stone
#print axioms PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded
#print axioms PhysProof.integrable_sq_of_bddAbove_clampIntegrals
#print axioms PhysProof.tendsto_integral_sq_sub_clampId
#print axioms PhysProof.stones_theorem_forward_borel_unconditional
#print axioms PhysProof.functionalCalculus_polynomial_borel
#print axioms PhysProof.ProjectionValuedMeasure.toBorelPVM
-- concrete model: unbounded multiplication self-adjointness
#check @PhysProof.unbdMulOp_isSelfAdjoint
