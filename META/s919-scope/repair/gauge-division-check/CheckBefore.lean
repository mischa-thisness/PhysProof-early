import PhysProof.Geometry.FiberBundle.GaugeQuotient
import PhysProof.Util.AxiomCarriers

/-!
s919 gauge-division adversarial check, BEFORE state (main oleans, unpatched).
Negative control for the retirement gate, and the s918 structures for the
verbatim comparison with the frozen copies.
-/

set_option autoImplicit false

-- Must FAIL here: the axiom is still declared on main.
assert_axiom_retired "PhysProof.gaugeElement_inv_continuous_axiom"

#print PhysProof.PrincipalBundle
#print PhysProof.GaugeTransformation
#check @PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
