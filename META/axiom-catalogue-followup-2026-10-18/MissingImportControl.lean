import PhysProof.Util.AxiomCarriers

/- Deliberately failing mutation: omit SOConnectivity. The retirement assertion
would pass without the live axiom in its environment, so the expected-error
check must reject this fixture. It is not a default target. -/
/-- error: assert_axiom_retired failed: an axiom matching 'PhysProof.son_simple_axiom' IS declared in this environment. -/
#guard_msgs (whitespace := lax, substring := true) in
assert_axiom_retired "PhysProof.son_simple_axiom"
