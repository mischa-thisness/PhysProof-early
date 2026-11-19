import «META».«s1062-w4-degenerate-landing-impact».LandingImpactCensus

/-!
# Control C1, twin (must pass): the same claim with the inductive-to-constructor edge

The same run as `C1MutantNoCtorEdge.lean` with `ctorEdges := true`: the walk reaches
`Planted.PlantedCarrier` and `Planted.plantedUse`. Here the planted constants are imported, so
`collectAxioms` answers them from this directory's exported per-module axiom table (the path the
main file cannot exercise on its own constants); the file also requires the walk to agree with
it on every planted constant.
-/

open Lean Elab Command PhysProofMeta.DegenerateLandingImpact

run_cmd do
  let env := (← getEnv).setExporting false
  let pre := `PhysProofMeta.DegenerateLandingImpact.Planted
  let planted := pre ++ `plantedAxiom
  let consts := env.constants.map₁.toArray.filter (pre.isPrefixOf ·.1)
  let isNode (n : Name) : Bool := pre.isPrefixOf n
  let (walked, _, _) := reverseWalk consts isNode (· == planted) true
  for m in [`PlantedCarrier, `plantedUse] do
    unless (walked.getD (pre ++ m) #[]).contains planted do
      throwError "C1 twin: the walk with ctorEdges := true does not reach {pre ++ m}"
  let mut agreed : Nat := 0
  for (n, _) in consts do
    let axs ← liftCoreM <| collectAxioms n
    let cached := (axs.filter (!isKernelThree ·)).qsort Name.lt
    unless cached == walked.getD n #[] do
      throwError "C1 twin: walk {walked.getD n #[]} and exported table {cached} disagree on {n}"
    agreed := agreed + 1
  logInfo m!"C1 twin: walk = exported-table collectAxioms on {agreed} planted constants"
