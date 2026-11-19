import «META».«s1062-w4-degenerate-landing-impact».LandingImpactCensus

/-!
# Control C1, mutant (must fail): the walk without the inductive-to-constructor edge

Runs `reverseWalk` from `LandingImpactCensus.lean` with `ctorEdges := false` over this
directory's planted constants (imported), seeded with `Planted.plantedAxiom` only, and claims
that it still reaches `Planted.PlantedCarrier` and `Planted.plantedUse`. Both reach the planted
axiom only through the inductive's constructor, so the claim is false and the file must fail
with the `C1:` error below. The passing twin is `C1TwinWithCtorEdge.lean`.
-/

open Lean Elab Command PhysProofMeta.DegenerateLandingImpact

run_cmd do
  let env := (← getEnv).setExporting false
  let pre := `PhysProofMeta.DegenerateLandingImpact.Planted
  let planted := pre ++ `plantedAxiom
  let consts := env.constants.map₁.toArray.filter (pre.isPrefixOf ·.1)
  let isNode (n : Name) : Bool := pre.isPrefixOf n
  let (walked, _, _) := reverseWalk consts isNode (· == planted) false
  for m in [`PlantedCarrier, `plantedUse] do
    unless (walked.getD (pre ++ m) #[]).contains planted do
      throwError "C1: the walk with ctorEdges := false does not reach {pre ++ m}"
