import Lean
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import Mathlib.Util.AssertNoSorry
import VerifyScratch.C

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 VERIFY control probe: own scratch modules VerifyScratch.B / .C (tools/gen_vcontrol.py),
own instrument (tools/V.inc.lean). -/
