import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse

/-!
# Control M3 (must FAIL): the "wall is still open" gate fires on a closed theorem

`ExactTypeBothWays.lean` requires each wall's axiom closure to contain `sorryAx`. This mutant
runs the same gate on `OSTheoryCollapse.exists_hasMassGap_iff`, which is sorry-free, so the gate
must stop the build with its own message ("no longer depends on sorryAx").
-/

open Lean Meta Elab Command in
run_cmd do
  let w := ``PhysProof.OSTheoryCollapse.exists_hasMassGap_iff
  let axW ← collectAxioms w
  unless axW.contains ``sorryAx do
    throwError "{w} no longer depends on sorryAx: the wall is closed or restated"
  logInfo m!"{w} still open"
