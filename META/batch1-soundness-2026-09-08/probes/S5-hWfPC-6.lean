import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Util.AssertPureKernel

namespace PhysProof

/-- **Refutation of the pre-repair `hWfPC` binder.** -/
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
  have hlt := hWfPC ⟨rm.instructions.length, fun _ => 0⟩ hstep
  simp at hlt

assert_pure_kernel hWfPC_unsatisfiable

#print axioms hWfPC_unsatisfiable

end PhysProof
