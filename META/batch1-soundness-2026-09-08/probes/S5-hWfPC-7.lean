import PhysProof.Foundations.ItFromBit.TuringComplete

namespace S5Probe7
open PhysProof

theorem hWfPC_unsatisfiable (rm : RegisterMachine)
    (hWfPC : ∀ (s : RMState rm.numRegisters),
      rmStep rm s = none → s.pc < rm.instructions.length) :
    False := by
  have hoob : rm.instructions[rm.instructions.length]? = none := by simp
  have hstep : rmStep rm ⟨rm.instructions.length, fun _ => 0⟩ = none := by
    show (match rm.instructions[rm.instructions.length]? with
      | none => none
      | some RMInstruction.halt => none
      | some (RMInstruction.inc r) => _
      | some (RMInstruction.decBranch r target) => _) = none
    rw [hoob]
  exact absurd (hWfPC ⟨rm.instructions.length, fun _ => 0⟩ hstep) (by simp)

/-- The vacuity is total: under the SHIPPED hypothesis the conclusion holds
    for an arbitrary BF program in place of `compile rm`, so the shipped
    theorem carries no compiler-correctness content whatsoever. -/
theorem capstone_conclusion_for_any_program
    (rm : RegisterMachine)
    (anyProg : List BFInstruction)
    (anyStart : BFState)
    (hWfPC : ∀ (s : RMState rm.numRegisters),
      rmStep rm s = none → s.pc < rm.instructions.length) :
    ∃ (n : Nat) (bfFinal : BFState), BFMultiStep n (anyProg, anyStart) ([], bfFinal) :=
  absurd hWfPC (fun h => hWfPC_unsatisfiable rm h)

#print axioms hWfPC_unsatisfiable
#print axioms capstone_conclusion_for_any_program

end S5Probe7
