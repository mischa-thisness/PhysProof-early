# refute-identify-CFC-01 — progress
- [x] dir created; cited probe copied as lensR_01_cfc_rerun.lean and RE-RUN: rc=0, axioms [propext, Classical.choice, Quot.sound] (kernel-checked)
- [x] cited lines re-read: PVMBridge.lean cfcApply def (~296) = cfc (R := ℝ) f T.toClm; RMK:2494 def spectralBorelPVM : BorelPVM H
- [x] tree-wide grep: cfc appears in only 5 files (RMK 145, BoundedTransformLift 93, PVMBridge 66, NeuralGapDetection 2, MassGapFromLattice 1); no line pairs cfc with offDiagOpB/integralBoundedB/pvmBorelOp/offDiagIntegralB/unbOperatorB
- [ ] check for a formIntegral(Of) <-> offDiagIntegralB / offDiagOpB bridge without the token cfc on the line
- [ ] check the "only diagonal identities" wording against formIntegral_eq_inner (off-diagonal form identity exists in RMK spelling)
- [ ] import direction BorelGradeCalculus vs RMK; boundedTransform uses cfcApply?
