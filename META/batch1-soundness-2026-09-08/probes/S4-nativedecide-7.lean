import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureNative

namespace S4Probe7
open PhysProof

set_option maxRecDepth 4000000
set_option maxHeartbeats 4000000

/-- A sliced copy of `phases14_scanState_check` (Native.lean:910). -/
def slice (k : Nat) : Bool :=
  (List.range k).all (fun n =>
    let byte0 := n.toUInt8
    let initial := BFState.initial (byte0 :: List.replicate 31 0)
    match bfRun bitmapPhases14 initial 21000 with
    | some s =>
      s.pointer == 13 &&
      (s.tape 8 == 0 || s.tape 8 == 1) &&
      (s.tape 9 == 0 || s.tape 9 == 1) &&
      (s.tape 10 == 0 || s.tape 10 == 1) && s.tape 11 == 0 &&
      s.tape 12 == 0 && s.tape 13 == 31
    | none => false)

-- how expensive is the KERNEL on this shape?  (implemented_by is irrelevant here)
theorem k256 : slice 256 = true := by decide +kernel
#print axioms k256

end S4Probe7
