import PhysProof.Physics.Quantum.GridDiagonalGround
import PhysProof.Targets.GridThreeBoxClusterOperatorAccess
open Lean Elab Command
-- Environment scan: count constants whose LAST name component is one of the retracted
-- names. The positive controls are real declarations in the same imported closure, so a
-- scanner that found nothing at all would fail here instead of passing vacuously.
def retracted : List String := ["hasAreaLaw_basisState", "gridHamiltonian_diagonal_basis_uniqueGround_and_gap",
  "threeBoxClusterCoherent_mutualInformation_eq_iff", "GridEntropySetup", "gridHamiltonian", "hasAreaLaw",
  "hasUniqueGroundState"]
def present : List String := ["diagonal_uniqueGround_entropy_zero", "diagonal_uniqueGround_eq_phase_productGround",
  "productHamiltonian_gap", "threeBoxCluster_supported_code_action_iff"]
elab "#scan_last_components" : command => do
  let env ← getEnv
  let mut hits : Std.HashMap String (Array Name) := {}
  for (n, _) in env.constants.toList do
    match n with
    | .str _ s => if retracted.contains s || present.contains s then hits := hits.insert s ((hits.getD s #[]).push n)
    | _ => pure ()
  let mut bad := false
  for s in retracted do
    let hs := hits.getD s #[]
    logInfo m!"retracted {s}: {hs.size} {hs}"
    if hs.size != 0 then bad := true
  for s in present do
    let hs := hits.getD s #[]
    logInfo m!"control {s}: {hs.size} {hs}"
    if hs.size == 0 then bad := true
  if bad then throwError "scan failed: a retracted name exists or a control is missing"
  logInfo m!"scanned {env.constants.toList.length} constants"
#scan_last_components
