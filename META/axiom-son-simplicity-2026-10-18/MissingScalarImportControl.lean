import PhysProof.Util.AxiomCarriers
import PhysProof.Algebra.LieGroup.SOConnectivity

/- Deliberately omit ScalarField. This negative fixture must fail because the
expected live-axiom diagnostic is absent; an import-only false green is rejected. -/
/-- error: assert_axiom_retired failed: an axiom matching 'PhysProof.freeScalarField_covariance_axiom' IS declared in this environment. -/
#guard_msgs (whitespace := lax, substring := true) in
assert_axiom_retired "PhysProof.freeScalarField_covariance_axiom"
