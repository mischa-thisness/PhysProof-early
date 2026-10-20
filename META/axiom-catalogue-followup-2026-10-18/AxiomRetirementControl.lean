import PhysProof.Util.AxiomCarriers
import PhysProof.Analysis.Measure.Cylindrical
import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Algebra.LieGroup.SOConnectivity

/- Live retirement-gate control, 2026-10-18. The historical Minlos control 4
is preserved unchanged. All five completed retirements must pass; the still-live
SO(n) simplicity axiom must trigger the exact diagnostic below. The private-name
suffix is intentionally not pinned: the semantic rejection and logical name are. -/
assert_axiom_retired "PhysProof.minlos_extension_axiom"
assert_axiom_retired "PhysProof.freeScalarField_poincareRep_one_axiom"
assert_axiom_retired "PhysProof.freeScalarField_momentum_selfAdjoint_axiom"
assert_axiom_retired "PhysProof.SpecialUnitaryGroup.su_n_simply_connected_axiom"
assert_axiom_retired "PhysProof.psu_simple_axiom"

/-- error: assert_axiom_retired failed: an axiom matching 'PhysProof.son_simple_axiom' IS declared in this environment. -/
#guard_msgs (whitespace := lax, substring := true) in
assert_axiom_retired "PhysProof.son_simple_axiom"
