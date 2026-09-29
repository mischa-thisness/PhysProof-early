# refute-identify-CFC-01 — findings

## R-01 reproduction of the cited probe (kernel-checked)
Copied META/s913-verify/identify/lensI_08_cfc.lean verbatim to META/s913-verify/refute-identify-CFC-01/lensR_01_cfc_rerun.lean and compiled with
`timeout 600 lake env lean -DmaxHeartbeats=500000 ...`: rc=0, no sorry warning,
`cfcApply_eq_offDiagOpB_spectralBorelPVM` depends on [propext, Classical.choice, Quot.sound].
The identification (T.cfcApply g).toClm = offDiagOpB (spectralBorelPVM T) (g : C_c) is TRUE and provable in 10 lines
from landed lemmas (eq_offDiagOpB_of_inner BorelGradeCalculus:707, inner_eq_offDiagIntegralB_of_diag BorelGradeCalculus:2130,
scalarPVMMeasureB_spectralBorelPVM RMK:3598, diagMeasure_integral RMK:247, inner_cfc_conj RMK:488).

## R-02 cited locations re-read
PVMBridge.lean:296 `noncomputable def cfcApply (f : ℝ → ℝ) : BoundedSelfAdjoint H := { toClm := cfc (R := ℝ) f T.toClm, ... }` — correct.
RMKSpectralConstruction.lean:2494 `def spectralBorelPVM : BorelPVM H` — correct.

## R-03 tree-wide grep (beyond the 5 files the finding grepped)
`cfc` occurs in exactly 5 modules: RMKSpectralConstruction (145), BoundedTransformLift (93), PVMBridge (66), NeuralGapDetection (2), MassGapFromLattice (1).
No line in the tree pairs cfc with offDiagOpB / integralBoundedB / pvmBorelOp / offDiagIntegralB / unbOperatorB.
`formIntegral`/`formIntegralOf` (RMK own polarised form) is used ONLY inside RMK; no theorem links it to BorelPVM.offDiagIntegralB.
Import direction: BorelGradeCalculus imports only BorelPVM + BoundedBorelIntegration (not RMK); RMK imports PVMBridge + BorelPVM (not BorelGradeCalculus). The two spellings first coexist in BoundedTransformLift/SpectralUniqueness/BorelGradeUnbounded import closures.
