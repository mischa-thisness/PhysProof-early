import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks

namespace S4Probe2
open PhysProof

/-- Instrumented SPEC-level trace: `bfExecOne` carries NO `implemented_by`,
    so this compiles honestly.  Returns (minPtr, maxPtr, stepsTaken). -/
def ptrRange : List BFInstruction → BFState → Nat → (Int × Int × Nat) → (Int × Int × Nat)
  | _,    _, 0,        acc => acc
  | prog, s, fuel + 1, (lo, hi, n) =>
    match bfExecOne prog s with
    | none => (lo, hi, n)
    | some (prog', s') =>
        ptrRange prog' s' fuel (min lo s'.pointer, max hi s'.pointer, n + 1)

def rangeOn (prog : List BFInstruction) (inp : List UInt8) (fuel : Nat) :
    Int × Int × Nat :=
  ptrRange prog (BFState.initial inp) fuel (0, 0, 0)

-- the bitmap detector, both canonical tails, several byte0 values
#eval (List.map (fun b => (b, rangeOn gapDetectorBitmapAST
        (b :: List.replicate 31 0) 22000)) [(0:UInt8), 1, 3, 7, 255])
#eval (List.map (fun b => (b, rangeOn gapDetectorBitmapAST
        (b :: (1 :: List.replicate 30 0)) 22000)) [(0:UInt8), 1, 3, 7, 255])

-- the unary detector for comparison (pure-kernel chain)
#eval rangeOn gapDetectorUnaryAST [0, 0, 0] 5000
#eval rangeOn gapDetectorUnaryAST [1, 1, 1] 5000

-- the scan body, from its own frame state
def scanState (c8 c9 c10 c11 counter : UInt8) (v : UInt8) : BFState :=
  { tape := fun j =>
      if j == 8 then c8 else if j == 9 then c9
      else if j == 10 then c10 else if j == 11 then c11
      else if j == 12 then 0 else if j == 13 then counter
      else 0,
    pointer := 13, inputBuf := [v], outputBuf := [] }

#eval ptrRange scanBody (scanState 1 1 1 0 31 255) 600 (13, 13, 0)
#eval ptrRange scanBody (scanState 0 0 0 0 1 0) 600 (13, 13, 0)

end S4Probe2
