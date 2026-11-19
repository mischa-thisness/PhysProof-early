import «META».«s1062-w4-degenerate-landing-impact».LandingImpactCensus

/-!
# Control C3, mutant (must fail): the landing arithmetic without the subtraction

`LandingImpactCensus.lean` predicts a landed declaration's closure as its walk closure minus the
landed axioms, and requires the prediction to equal the kernel closure of the landed twin. This
mutant drops the subtraction and claims the walk closure of `Planted.plantedVal` itself equals
the closure of `Landed.plantedVal`. It is false (the walk closure names `plantedAxiom`, the
landed twin rests only on `Classical.choice`), so the file must fail with the `C3:` error.
-/

open Lean Elab Command PhysProofMeta.DegenerateLandingImpact

run_cmd do
  let env := (← getEnv).setExporting false
  let pre := `PhysProofMeta.DegenerateLandingImpact
  let planted := pre ++ `Planted.plantedAxiom
  let consts := env.constants.map₁.toArray.filter ((pre ++ `Planted).isPrefixOf ·.1)
  let isNode (n : Name) : Bool := (pre ++ `Planted).isPrefixOf n
  let (walked, _, _) := reverseWalk consts isNode (· == planted) true
  let predicted := walked.getD (pre ++ `Planted.plantedVal) #[]
  let axs ← liftCoreM <| collectAxioms (pre ++ `Landed.plantedVal)
  let landed := (axs.filter (!isKernelThree ·)).qsort Name.lt
  unless predicted == landed do
    throwError "C3: unsubtracted walk closure {predicted} differs from landed twin {landed}"
