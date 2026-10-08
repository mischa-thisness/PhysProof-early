import PhysProof
import Lean.Util.FoldConsts

/-!
Read-only declaration dependency census for the proposed statement migration.
Run after the full build:
  flock -w 600 .lake-build.lock lake env lean META/s920-statement-repairs/ConsumerInventory.lean
The output is JSON. Edges include both types and bodies, including opaque values.
Generated declarations are retained. Reachability is not proof-quality assessment.
-/
open Lean Elab Command
set_option maxRecDepth 100000
set_option maxHeartbeats 0
run_cmd do
  let env ← getEnv
  let roots : Array Name := #[`PhysProof.horizontalLift_exists_unconditional,
    `PhysProof.horizontalLift_unique, `PhysProof.OSTheory, `PhysProof.SchwingerFunction]
  for root in roots do
    unless env.contains root do throwError "Missing inventory root: {root}"
  let edges := env.constants.fold (init := #[]) fun rows name ci =>
    if name.components.any (· == `PhysProof) then
      rows.push (name, ci.getUsedConstantsAsSet.toList)
    else rows
  let mut reports : Array Json := #[]
  for root in roots do
    let mut reached : NameSet := ({} : NameSet).insert root
    let mut changed := true
    while changed do
      changed := false
      for (name, deps) in edges do
        if !reached.contains name && deps.any reached.contains then
          reached := reached.insert name
          changed := true
    let direct := edges.filterMap fun (name, deps) =>
      if name != root && deps.contains root then some name.toString else none
    let transitive := reached.toList.filterMap fun name =>
      if name != root then some name.toString else none
    reports := reports.push <| Json.mkObj [
      ("root", toJson root.toString),
      ("direct", toJson (direct.qsort (· < ·))),
      ("transitive", toJson (transitive.toArray.qsort (· < ·)))]
  liftIO <| IO.println <| (Json.mkObj [
    ("scope", toJson "PhysProof declarations in the root environment; types and bodies"),
    ("scanned", toJson edges.size), ("roots", toJson reports)]).compress
