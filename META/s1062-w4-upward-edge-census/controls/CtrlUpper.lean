import «META».«s1062-w4-upward-edge-census».controls.CtrlTop

/-!
# s1062 upward-edge census: synthetic control, upper module

Plays a layer-3 module in `ControlPair.lean`. `upHelper` is a dependency of a used constant
that the lower module never names, so it is in the move set and not in the crossing set.
`upUnused` is used by nothing. Toy definitions, no mathematics.
-/

set_option autoImplicit false

namespace PhysProofMeta.UpwardEdgeCensus.Ctrl

/-- Named only by `upDep`'s body. -/
def upHelper : Nat := topConst

/-- Named by `upPred`, by `upFact`, and by the lower module. -/
def upDep : Nat := upHelper + 1

/-- A predicate the lower module uses in a statement. -/
def upPred (n : Nat) : Prop := n = upDep

/-- A fact the lower module uses only inside a proof. -/
theorem upFact : upDep = upDep := rfl

/-- Used by nothing. -/
def upUnused : Nat := 0

end PhysProofMeta.UpwardEdgeCensus.Ctrl
