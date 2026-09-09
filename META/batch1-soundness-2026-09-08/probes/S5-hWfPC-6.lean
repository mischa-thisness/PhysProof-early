import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Util.AssertPureKernel

namespace PhysProofS5

open PhysProof

/-- Exactly the declaration proposed for TuringComplete.lean, in the
    `unfold rmStep` form (simpler than the `show`-match form). -/
theorem hWfPC_unsatisfiable (rm : RegisterMachine)
    (hWfPC : ∀ (s : RMState rm.numRegisters),
      rmStep rm s = none → s.pc < rm.instructions.length) :
    False := by
  have hoob : rm.instructions[rm.instructions.length]? = none := by simp
  have hstep : rmStep rm ⟨rm.instructions.length, fun _ => 0⟩ = none := by
    unfold rmStep
    rw [hoob]
  have hlt := hWfPC ⟨rm.instructions.length, fun _ => 0⟩ hstep
  simp at hlt

assert_pure_kernel hWfPC_unsatisfiable

#print axioms hWfPC_unsatisfiable

end PhysProofS5
