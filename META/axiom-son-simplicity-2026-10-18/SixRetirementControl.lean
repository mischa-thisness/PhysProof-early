import PhysProof.Util.AxiomCarriers
import PhysProof.Analysis.Measure.Cylindrical
import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Algebra.LieGroup.SOConnectivity

/- Live control following the sixth retirement. Historical Minlos and SO(n)
negative controls remain unchanged in their original META directories. -/
assert_axiom_retired "PhysProof.minlos_extension_axiom"
assert_axiom_retired "PhysProof.freeScalarField_poincareRep_one_axiom"
assert_axiom_retired "PhysProof.freeScalarField_momentum_selfAdjoint_axiom"
assert_axiom_retired "PhysProof.SpecialUnitaryGroup.su_n_simply_connected_axiom"
assert_axiom_retired "PhysProof.psu_simple_axiom"
assert_axiom_retired "PhysProof.son_simple_axiom"

/-- error: assert_axiom_retired failed: an axiom matching 'PhysProof.freeScalarField_covariance_axiom' IS declared in this environment. -/
#guard_msgs (whitespace := lax, substring := true) in
assert_axiom_retired "PhysProof.freeScalarField_covariance_axiom"
