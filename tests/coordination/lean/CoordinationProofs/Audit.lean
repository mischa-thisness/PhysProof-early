import CoordinationProofs
import Lean

/- Fail closed on every axiom beyond Lean's three standard logical axioms. -/
open Lean in
#eval show Lean.CoreM Unit from do
  for name in [``CoordinationProofs.totalCost_append,
               ``CoordinationProofs.totalCost_replicate,
               ``CoordinationProofs.totalCost_map_double,
               ``CoordinationProofs.totalCost_map_add,
               ``CoordinationProofs.totalCost_two_batches] do
    let axioms ← Lean.collectAxioms name
    let extra := axioms.filter fun a =>
      !(a == ``propext || a == ``Classical.choice || a == ``Quot.sound)
    unless extra.isEmpty do
      throwError "Unexpected axioms for {name}: {extra}"
    IO.println s!"KERNEL_OK {name}: {axioms}"
