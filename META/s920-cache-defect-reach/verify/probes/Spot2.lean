import PhysProof

set_option autoImplicit false

/-! s920 VERIFY: hand check of the witness chains of the three random discrepancies that had no
one-step certificate. `#print axioms` on each link; then each edge `x -> y` of the chain is checked
to be a real `collect` edge (y occurs in x's type/value, or y is a constructor of inductive x). -/

#print axioms TopologicalAddGroup.IsSES.isClosedEmbedding
#print axioms Topology.IsClosedEmbedding
#print axioms Topology.IsClosedEmbedding.mk
#print axioms CategoryTheory.ShortComplex.RightHomologyData.H
#print axioms CategoryTheory.ShortComplex.RightHomologyData
#print axioms CategoryTheory.ShortComplex.RightHomologyData.mk
#print axioms Aesop.GlobalRuleSet.modifyBaseM
#print axioms Aesop.GlobalRuleSet
#print axioms Aesop.GlobalRuleSet.mk
#print axioms Lean.Meta.Simp.Simprocs
#print axioms Lean.Meta.Simp.Simprocs.mk

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let kenv := (← getEnv).checked.get
  let chains : List (List Name) := [
    [`TopologicalAddGroup.IsSES.isClosedEmbedding, `Topology.IsClosedEmbedding, `Topology.IsClosedEmbedding.mk],
    [`CategoryTheory.ShortComplex.RightHomologyData.H, `CategoryTheory.ShortComplex.RightHomologyData,
     `CategoryTheory.ShortComplex.RightHomologyData.mk],
    [`Aesop.GlobalRuleSet.modifyBaseM, `Aesop.GlobalRuleSet, `Aesop.GlobalRuleSet.mk,
     `Lean.Meta.Simp.Simprocs, `Lean.Meta.Simp.Simprocs.mk]]
  for ch in chains do
    for (x, y) in ch.zip ch.tail! do
      match kenv.find? x with
      | none => logInfo m!"{x} missing"
      | some ci =>
        let inType : Bool := ci.type.getUsedConstants.contains y
        let inValue : Bool := (ci.value? (allowOpaque := true)).any (·.getUsedConstants.contains y)
        let isCtor : Bool := match ci with
          | .inductInfo v => v.ctors.contains y
          | _ => false
        logInfo m!"edge {x} -> {y}: in type {inType}, in value {inValue}, ctor-of {isCtor}"
