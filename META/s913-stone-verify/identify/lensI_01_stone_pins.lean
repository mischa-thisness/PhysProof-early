import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! identify lens, probe 01: the s913 Stone identifications compile and their axiom
closures are the kernel three. Plus: the all-sets group packaged as a
`StronglyContUnitaryGroup` (the very term inside `stones_theorem_forward_borel`) IS
`stoneGroupB` of the restriction. -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

#check @spectralUnitaryOp_eq_offDiagOpB
#check @spectralUnitaryGroup_eq_stoneUnitaryB
#check @stonesEquivB
#check @BorelPVM.generator_stoneGroupB
#check @stones_theorem_bijection_nontrivial_axiom

/-- The packaged all-sets group equals the Borel-grade Stone group of the restriction. -/
theorem lensI_spectralGroup_packaged_eq_stoneGroupB (E : SpectralMeasure A hsa) :
    ({ U := spectralUnitaryGroup E
       map_zero := spectralUnitaryGroup_map_zero E
       map_add := spectralUnitaryGroup_map_add E
       strong_continuity := spectralUnitaryGroup_strong_continuity E } :
        StronglyContUnitaryGroup H)
      = BorelPVM.stoneGroupB E.pvm.toBorelPVM := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  exact spectralUnitaryGroup_eq_stoneUnitaryB E t

#print axioms lensI_spectralGroup_packaged_eq_stoneGroupB
#print axioms spectralUnitaryOp_eq_offDiagOpB
#print axioms spectralUnitaryGroup_eq_stoneUnitaryB
#print axioms stonesEquivB
#print axioms BorelPVM.generator_stoneGroupB
#print axioms StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms stones_theorem_bijection_nontrivial_axiom
#print axioms stones_theorem_unconditional
#print axioms stones_theorem_forward_borel_unconditional

end PhysProof
