import PhysProof.Foundations.ItFromBit.Interpreter

namespace S4Probe
open PhysProof

/-- Three instructions: step left off the origin, increment, output. -/
def negProg : List BFInstruction :=
  [BFInstruction.moveLeft, BFInstruction.increment, BFInstruction.output]

-- What the COMPILED (implemented_by) path says:
#eval bfRunOnInput negProg [] 10

-- What the SPEC says, per the kernel:
theorem neg_spec : bfRunOnInput negProg [] 10 = some [1] := by decide +kernel

-- What native_decide says (routes through bfRunOnInputImplFast):
theorem neg_native : bfRunOnInput negProg [] 10 = some [0] := by native_decide

theorem inconsistent : False := by
  have h1 := neg_spec
  have h2 := neg_native
  rw [h1] at h2
  exact absurd h2 (by decide)

#print axioms neg_spec
#print axioms neg_native
#print axioms inconsistent

end S4Probe
