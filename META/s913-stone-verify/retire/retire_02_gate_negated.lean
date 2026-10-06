import PhysProof.Util.AxiomCarriers

/-! retire lens, probe 02 (NEGATED CONTROL — must FAIL): re-declare the retired name as an axiom
in a leaf and check that `assert_axiom_retired` objects. -/

namespace PhysProof
axiom stones_theorem_bijection_nontrivial_axiom : True
end PhysProof

assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"
