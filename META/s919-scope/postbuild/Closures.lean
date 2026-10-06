import PhysProof

set_option autoImplicit false

/-! s919 post-build closure measurements (root olean). Decides which `assert_no_sorry` pins can be
upgraded to `assert_pure_kernel`, and re-measures the landing/repair predictions. -/

open private freeScalarField_fieldMap_map_smul_axiom segalFieldFn_smul creation_smul_full annihilation_smul_full from PhysProof.Physics.QFT.FreeField.ScalarField

#print axioms PhysProof.FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent
#print axioms PhysProof.FreeScalarSignDefect.repaired_oneParticle_energy_ge
#print axioms PhysProof.FreeScalarSignDefect.stone_oneParticle
#print axioms segalFieldFn_smul
#print axioms PhysProof.segalFieldFn_map_add
#print axioms PhysProof.segalFieldFn_mem_fp
#print axioms PhysProof.segalFieldFn_vacuum
#print axioms creation_smul_full
#print axioms annihilation_smul_full
#print axioms PhysProof.freeScalarField_fieldMap_map_add_yields_false
#print axioms freeScalarField_fieldMap_map_smul_axiom
#print axioms PhysProof.freeScalarField
#print axioms PhysProof.freeScalarField_massGap
#print axioms PhysProof.OS_reconstruction_unconditional
#print axioms PhysProof.free_scalar_has_mass_gap
#print axioms PhysProof.neural_extends_bf_gap_detection_unconditional
#print axioms PhysProof.FermiFockSpace.car
#print axioms PhysProof.BoseFockSpace.ccr
#print axioms PhysProof.QuantumDarwinism.vonNeumannEntropy_subadditivity
#print axioms PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional
#print axioms PhysProof.cameron_martin
#print axioms PhysProof.instGroupGaugeTransformation
#print axioms PhysProof.ml_axiom_predicts_action_datum_in_Ici
