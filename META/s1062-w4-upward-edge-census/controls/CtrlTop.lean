/-!
# s1062 upward-edge census: synthetic control, top module

Plays a layer-4 module in `ControlPair.lean`. Imports nothing but `Init`. `CtrlUpper` imports it
and `CtrlLower` reaches it only through `CtrlUpper`, so `topConst`, which `CtrlLower` uses,
crosses the edge `CtrlLower → CtrlUpper` without being declared in `CtrlUpper`. Toy
definitions, no mathematics.
-/

set_option autoImplicit false

namespace PhysProofMeta.UpwardEdgeCensus.Ctrl

/-- Used by `CtrlUpper.upHelper` and, two modules down, by `CtrlLower.lowC`. -/
def topConst : Nat := 7

/-- Used by nothing. -/
def topUnused : Nat := 8

end PhysProofMeta.UpwardEdgeCensus.Ctrl
