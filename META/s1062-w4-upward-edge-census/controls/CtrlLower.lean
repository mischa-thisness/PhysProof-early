import «META».«s1062-w4-upward-edge-census».controls.CtrlUpper

/-!
# s1062 upward-edge census: synthetic control, lower module

Plays a layer-2 module in `ControlPair.lean`; its one import, `CtrlUpper`, is the synthetic
upward edge. The three declarations use the upper modules in the three ways the kernel-term scan
must see: in a statement (`lowA`), only inside a proof (`lowB`), and through a constant declared
one module further up (`lowC`). The closing `example` and `#check` use `upUnused` and
`topUnused` in commands only, which add no constant: the kernel-term scan must not see them and
the `.ilean` source scan must. Toy definitions, no mathematics.
-/

set_option autoImplicit false

namespace PhysProofMeta.UpwardEdgeCensus.Ctrl

/-- Names `upPred` and `upDep` in its statement. -/
theorem lowA : upPred upDep := rfl

/-- Names `upFact` (and `upDep`) only in its proof; its statement mentions nothing from above. -/
theorem lowB : (2 : Nat) = 2 := (fun (_ : upDep = upDep) => rfl) upFact

/-- Names `topConst`, declared in `CtrlTop`, which this module reaches only through
`CtrlUpper`. -/
def lowC : Nat := topConst

-- Command-level uses only (no constant is added).
example : upUnused = 0 := rfl

#check topUnused

end PhysProofMeta.UpwardEdgeCensus.Ctrl
