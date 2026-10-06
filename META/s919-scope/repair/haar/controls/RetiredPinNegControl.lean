import PhysProof.Targets.MassGapFromLattice
import PhysProof.Util.AxiomCarriers
set_option autoImplicit false
-- NEGATIVE control: the live library (HEAD olean) still declares the private axiom,
-- so this pin MUST fail and must name the mangled `_private....` constant.
assert_axiom_retired "PhysProof.transferMatrix_contraction_axiom"
