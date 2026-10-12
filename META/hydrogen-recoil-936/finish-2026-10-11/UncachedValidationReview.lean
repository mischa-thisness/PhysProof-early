import PhysProof
set_option maxHeartbeats 0
open Lean
namespace ValidationClosureControl
axiom premise : True
theorem carrier : True := premise
end ValidationClosureControl
def validationClosureWalk (env : Kernel.Environment) (roots : Array Name) : Except String (Array String) := do
    let mut todo := roots
    let mut seen : Std.HashSet Name := {}
    let mut axs : Array String := #[]
    while !todo.isEmpty do
      let n := todo.back!
      todo := todo.pop
      if seen.contains n then continue
      seen := seen.insert n
      let some ci := env.find? n | throw s!"missing constant {n}"
      let deps := match ci with
        | .axiomInfo v => v.type.getUsedConstants
        | .defnInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .thmInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .quotInfo _ => #[]
        | .ctorInfo v => v.type.getUsedConstants
        | .recInfo v => v.type.getUsedConstants
        | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray
      if ci matches .axiomInfo _ then
        unless n == ``propext || n == ``Classical.choice || n == ``Quot.sound do
          axs := axs.push n.toString
      todo := todo ++ deps
    return axs
#eval show Lean.CoreM Unit from do
  let env := (← getEnv).checked.get
  unless validationClosureWalk env #[``ValidationClosureControl.carrier] ==
      Except.ok #["ValidationClosureControl.premise"] do
    throwError "positive axiom closure control failed"
  unless validationClosureWalk env #[``True.intro] == Except.ok #[] do
    throwError "pure axiom closure control failed"
  let roots : Array String := #["PhysProof.CoulombFiniteMass.angular_centroid_cancels","PhysProof.CoulombFiniteMass.quadraticEnergy_eq_binding","PhysProof.CoulombFiniteMass.transitionRatio_bounds","PhysProof.CoulombFiniteMass.transitionRatio_lt_dirac","PhysProof.hydrogen_excludes_displayed_mass_model","PhysProof.hydrogen_finite_mass_certificate","PhysProof.hydrogen_omitted_terms_must_meet_budget","PhysProof.unified_validation_with_finite_mass"]
  let .ok unionAxioms := validationClosureWalk env (roots.map String.toName)
    | throwError "missing constant in validation dependency graph"
  for root in roots do
    -- If the UNION has no nonkernel axioms, every constituent has none.
    -- Otherwise inspect each root separately; no partial-cycle memo is used.
    let .ok axs := if unionAxioms.isEmpty then Except.ok #[]
                  else validationClosureWalk env #[root.toName]
      | throwError "missing constant in validation dependency graph"
    IO.println ("VALIDATION_AX\t" ++ root ++ "\t" ++ ",".intercalate axs.toList)
