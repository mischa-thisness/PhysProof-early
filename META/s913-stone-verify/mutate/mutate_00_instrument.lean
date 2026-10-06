import PhysProof.Analysis.UnboundedOperator.StonesTheorem
-- INSTRUMENT CHECK: a planted-false statement must FAIL to compile (rc != 0),
-- and a sorry must be reported as "declaration uses 'sorry'".
namespace PhysProof
theorem mutate_instrument_planted_false : (1 : ℕ) = 2 := by decide
theorem mutate_instrument_sorry : (1 : ℕ) = 1 := by sorry
#print axioms StronglyContUnitaryGroup.eq_of_generator_eq
end PhysProof
