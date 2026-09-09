import PhysProof.Targets.DigitalPhysicsBootstrap
open PhysProof
-- Public claim under test (DigitalPhysicsBootstrap.lean:756 + the live glossary,
-- twice): "the axiom trace of universe_is_typechecker ALSO contains
-- Lean.ofReduceBool".
#print axioms PhysProof.universe_is_typechecker
