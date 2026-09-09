import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureNative

namespace S4Probe6
open PhysProof

set_option maxRecDepth 1000000

-- GROUP A: the five closure members that never mention bfRun.
theorem A1 : bitmapPhases14 = [.input] ++ bitmapPhases24 := by decide
theorem A2 : gapDetectorBitmapAST = bitmapPhases14 ++ bitmapScanLoop ++ bitmapPhase6 := by decide
theorem A3 : bitmapScanLoop = [.loop scanBody] := by decide
theorem A4 : BFProg.noInput bitmapPhases24 := by apply BFProg.noInputBool_imp; decide
theorem A5 : BFProg.noInput scanBodySuffix := by apply BFProg.noInputBool_imp; decide

#print axioms A1
#print axioms A2
#print axioms A3
#print axioms A4
#print axioms A5

end S4Probe6
