import PhysProof.Foundations.Complexity.CookLevin.NPTableau
import PhysProof.Util.AssertPureKernel

/-! Local tableau satisfiability is equivalent to machine acceptance.
The actual polynomial-time reduction from PhysProof's original InNP definition
to encoded CNF satisfiability is constructed separately in `TimedTableau`. -/
namespace PhysProof.CookLevin
/-- A small satisfiable system that rejects the all-false assignment. -/
def xorCSP : LocalCSP Bool (Fin 2) Unit (Fin 2) where
  query _ i := i
  accepts _ bits := Bool.xor (bits 0) (bits 1)

example : xorCSP.Satisfiable := by
  refine ⟨fun i => decide (i = 0), ?_⟩
  intro e
  rfl

example : xorCSP.accepts () (fun _ => false) = false := rfl

#check tableau_satisfiable_iff
#check NPTableau.tests_satisfiable_iff
assert_pure_kernel tableau_satisfiable_iff
assert_pure_kernel NPTableau.tests_satisfiable_iff
assert_pure_kernel LocalCSP.booleanize_satisfiable_iff
end PhysProof.CookLevin
