import PhysProof.Foundations.ItFromBit.TuringComplete

namespace S5Probe
open PhysProof

/-- `hWfPC` exactly as it appears at TuringComplete.lean:4294 and :4392. -/
def hWfPCStatement (rm : RegisterMachine) : Prop :=
  ∀ (s : RMState rm.numRegisters),
    rmStep rm s = none → s.pc < rm.instructions.length

/-- The hypothesis is unsatisfiable for EVERY register machine. -/
theorem hWfPC_unsat (rm : RegisterMachine) : ¬ hWfPCStatement rm := by
  intro h
  have hoob : rm.instructions[rm.instructions.length]? = none := by
    simp
  have hstep : rmStep rm ⟨rm.instructions.length, fun _ => 0⟩ = none := by
    show (match rm.instructions[rm.instructions.length]? with
      | none => none
      | some RMInstruction.halt => none
      | some (RMInstruction.inc r) => _
      | some (RMInstruction.decBranch r target) => _) = none
    rw [hoob]
  have hlt := h ⟨rm.instructions.length, fun _ => 0⟩ hstep
  simp at hlt

/-- Consequence: nothing can ever discharge `hWfPC`, so both binders are dead. -/
theorem no_rm_satisfies_hWfPC : ¬ ∃ rm : RegisterMachine, hWfPCStatement rm := by
  rintro ⟨rm, h⟩
  exact hWfPC_unsat rm h

#print axioms hWfPC_unsat
#print axioms no_rm_satisfies_hWfPC

end S5Probe
