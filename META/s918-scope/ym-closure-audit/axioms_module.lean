import PhysProof.Targets.YangMillsMassGap

/-! s918 ym-closure-audit: union of kernel axiom closures over every declaration
    whose defining module is PhysProof.Targets.YangMillsMassGap, plus per-theorem lists
    for the theorems that carry a non-kernel axiom. Measurement only. -/

open Lean Meta in
#eval show MetaM Unit from do
  let env ← getEnv
  let some modIdx := env.getModuleIdx? `PhysProof.Targets.YangMillsMassGap
    | IO.println "module not found"
  let kernel : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut union : NameSet := {}
  let mut rows : Array String := #[]
  for (n, ci) in env.constants.map₁.toList do
    if env.getModuleIdxFor? n != some modIdx then continue
    if n.isInternal then continue
    match ci with
    | .thmInfo _ | .defnInfo _ | .axiomInfo _ | .opaqueInfo _ =>
      let axs ← collectAxioms n
      let extra := axs.filter (fun a => !kernel.contains a)
      for a in extra do union := union.insert a
      if !extra.isEmpty then
        rows := rows.push s!"{n}: {extra.toList}"
    | _ => pure ()
  for r in rows.qsort (· < ·) do IO.println r
  IO.println s!"UNION ({union.size}): {union.toList}"
