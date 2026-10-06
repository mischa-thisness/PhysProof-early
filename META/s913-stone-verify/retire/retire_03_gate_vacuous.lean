import PhysProof.Util.AxiomCarriers

/-! retire lens, probe 03 (VACUITY DEMONSTRATION — expected to PASS in a leaf that does not import
StonesTheorem): shows the gate is only as strong as the file's import closure, hence why the root
placement in PhysProof.lean matters. -/

assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"
