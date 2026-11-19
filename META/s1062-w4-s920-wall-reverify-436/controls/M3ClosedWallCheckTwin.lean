import PhysProof.Physics.QFT.Axioms.Reconstruction

/-!
# Control M3 twin (must PASS): the same gate on a live wall
-/

open Lean Meta Elab Command in
run_cmd do
  let w := ``PhysProof.Wightman_massGap_implies_OS_massGap
  let axW ← collectAxioms w
  unless axW.contains ``sorryAx do
    throwError "{w} no longer depends on sorryAx: the wall is closed or restated"
  logInfo m!"{w} still open"
