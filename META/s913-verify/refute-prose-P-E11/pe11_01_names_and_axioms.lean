import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! P-E11 reproduction: which Stone-forward names are live, which are deleted,
and what the axiom closures of the pieces named by the ledger / the suggested fix are. -/

open PhysProof

-- (1) The name the suggested fix cites ("stones_theorem_forward_unconditional, s797")
--     must NOT resolve (deleted s905, road-001 step A).
#check_failure @PhysProof.stones_theorem_forward_unconditional
#check_failure @stones_theorem_forward_unconditional

-- (2) The live forward direction is Borel-grade already (s904), over the legacy
--     SpectralMeasure structure with a RepresentsBorel binder.
#check @PhysProof.stones_theorem_forward_borel_unconditional
#print axioms PhysProof.stones_theorem_forward_borel_unconditional

-- (3) The s913 bijection and the RepresentsBorel-is-a-theorem lemma.
#check @PhysProof.BorelPVM.spectral_correspondenceB
#print axioms PhysProof.BorelPVM.spectral_correspondenceB
#check @PhysProof.BorelPVM.spectral_theoremB_operator
#print axioms PhysProof.BorelPVM.spectral_theoremB_operator
#check @PhysProof.SpectralMeasure.representsBorel_of_structure
#print axioms PhysProof.SpectralMeasure.representsBorel_of_structure

-- (4) The axiom is still live and still carries stones_theorem_unconditional.
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional

-- (5) The port ingredient named by PLAN §4 / the suggested fix exists at bounded grade.
#check @PhysProof.BorelPVM.offDiagOpB
#check @PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB

-- (6) Direction of the PVM grade bridge: all-sets -> Borel exists; there is no
--     Borel -> all-sets constructor, so a BorelPVM from spectral_theoremB cannot be
--     fed to stones_theorem_forward_borel_unconditional (which wants SpectralMeasure A hsa).
#check @PhysProof.ProjectionValuedMeasure.toBorelPVM
#check_failure @PhysProof.BorelPVM.toProjectionValuedMeasure
