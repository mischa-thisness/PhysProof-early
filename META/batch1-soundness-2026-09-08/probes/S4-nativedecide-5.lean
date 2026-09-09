import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureNative

namespace S4Probe5
open PhysProof

/-- Spec-faithful `bfRun` with NO `implemented_by` — this is exactly what
    `bfRun` becomes under repair Option A. -/
def bfRunSpec : List BFInstruction → BFState → Nat → Option BFState
  | prog, s, 0        => if prog.isEmpty then some s else none
  | prog, s, fuel + 1 =>
    match bfExecOne prog s with
    | none => some s
    | some (prog', s') => bfRunSpec prog' s' fuel

def bfRunOnInputSpec (prog : List BFInstruction) (inp : List UInt8) (fuel : Nat) :
    Option (List UInt8) :=
  (bfRunSpec prog (BFState.initial inp) fuel).map BFState.outputBuf

def bitmapCheckByte0Spec (byte0 : UInt8) (tail : List UInt8) (fuel : Nat) : Bool :=
  let flagA := byte0 &&& 1
  let bit1 := (byte0 >>> 1) &&& 1
  let flagB : UInt8 := if bit1 == 0 then 1 else 0
  let byte0div4 := byte0 >>> 2
  let flagC : UInt8 := if byte0div4 != 0 || tail.any (· != 0) then 1 else 0
  let expected : List UInt8 := [if flagA != 0 && flagB != 0 && flagC != 0 then 1 else 0]
  match bfRunOnInputSpec gapDetectorBitmapAST (byte0 :: tail) fuel with
  | some output => output == expected
  | none => false

def scanBody_fullCheckSpec (c8 c9 : UInt8) : Bool :=
  ([0, 1] : List Nat).all (fun c10 =>
    (List.range 31).all (fun cIdx =>
      (List.range 256).all (fun v =>
        let counter := (cIdx + 1).toUInt8
        let s : BFState :=
          { tape := fun j =>
              if j == 8 then c8 else if j == 9 then c9
              else if j == 10 then c10.toUInt8 else if j == 11 then (0 : UInt8)
              else if j == 12 then 0 else if j == 13 then counter
              else 0,
            pointer := 13, inputBuf := [v.toUInt8], outputBuf := [] }
        match bfRunSpec scanBody s 600 with
        | some s' =>
          s'.tape 8 == c8 && s'.tape 9 == c9 &&
          s'.tape 10 == cell10Update c10.toUInt8 v.toUInt8 &&
          s'.tape 12 == (0 : UInt8) && s'.tape 13 == (counter - 1) &&
          s'.pointer == (13 : Int) && s'.outputBuf == ([] : List UInt8)
        | none => false)))

set_option maxRecDepth 100000

-- OPTION A simulation: native_decide over the SPEC (no implemented_by in sight).
theorem A_zero_tail :
    (List.range 256).all (fun n => bitmapCheckByte0Spec n.toUInt8
      (List.replicate 31 0) 22000) = true := by native_decide

theorem A_nonzero_tail :
    (List.range 256).all (fun n => bitmapCheckByte0Spec n.toUInt8
      (1 :: List.replicate 30 0) 22000) = true := by native_decide

theorem A_fullCheck_11 : scanBody_fullCheckSpec 1 1 = true := by native_decide

#print axioms A_zero_tail
#print axioms A_fullCheck_11

end S4Probe5
