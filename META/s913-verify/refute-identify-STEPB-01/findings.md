# refute-identify-STEPB-01 — verdict: NOT REFUTED (finding stands; two small wording corrections)

## STEPB-01-R1 — grep evidence reproduced
`grep -rn 'stepSymbol\|simpleSymbol' PhysProof --include='*.lean'` outside SpectralMeasure.lean hits ONLY
PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:3603-3630 (all-sets grade, uses `pvmBorelOp_stepSymbol`).
Zero hits in BorelGradeCalculus.lean, BorelPVM.lean, BorelGradeUnbounded.lean and
PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean (note: the finding's path for the latter
omits the `SpectralTheory/` directory; it is NOT under UnboundedOperator/).

## STEPB-01-R2 — cited lines reproduced
- BorelPVM.lean:918 is `def stepApprox (E : BorelPVM H) ...` inside `namespace PhysProof / namespace BorelPVM` (lines 91, 133) — i.e. `PhysProof.BorelPVM.stepApprox`. Confirmed.
- SpectralMeasure.lean:4360 is `theorem pvmBorelOp_stepSymbol (E : ProjectionValuedMeasure H) ... pvmBorelOp E (stepSymbol f n) _ _ = stepApprox E f n`. Confirmed (all-sets grade).
- BoundedBorelIntegration.lean:1307 `integralBoundedB` is `LinearMap.mkContinuous` over `(exists_stepApprox_limit ...).choose`, i.e. the strong limit of `BorelPVM.stepApprox`. Confirmed.
- "no all-sets parent": BorelPVM.lean:14 docstring "All-sets PVMs restrict via toBorelPVM; no map goes back"; grep finds `ProjectionValuedMeasure.toBorelPVM` (BorelPVM.lean:1156) and no inverse. Confirmed (reasoned from grep, not kernel-checked).
- Restriction case: BorelPVM.lean:1199 `example : BorelPVM.stepApprox E.toBorelPVM f n = ProjectionValuedMeasure.stepApprox E f n := rfl` and BorelGradeUnbounded.lean:789 `pvmBorelOp_eq_offDiagOpB`. Confirmed.
- s913 block BorelGradeCalculus.lean:2114-2167 identifies only the LIMIT (`integralBoundedB_eq_offDiagOpB`, 2150); `stepApprox` appears there only in docstrings (2117, 2124, 2140). `stepApprox` does not appear in BorelGradeUnbounded.lean at all (0 hits). Confirmed.
- No theorem in the tree relates `stepApprox` to `offDiagOpB`/`integralBoundedB`/`offDiagIntegralB` in a statement (grep on the four names: 0 code hits, 2 docstring hits). No name clash for `offDiagOpB_simpleSymbol` / `stepApprox_eq_offDiagOpB`.

## STEPB-01-R3 — cited probe re-run (KERNEL-CHECKED)
Copied META/s913-verify/identify/lensI_07_stepB.lean -> META/s913-verify/refute-identify-STEPB-01/stepB_01_rerun.lean and compiled with
`timeout 600 lake env lean -DmaxHeartbeats=500000 ...`: rc=0, no sorry warnings,
`offDiagOpB_simpleSymbol` and `stepApprox_eq_offDiagOpB` both depend on [propext, Classical.choice, Quot.sound].
Statement is on a general `E : BorelPVM H` (not a restriction), so the fix genuinely lives at the Borel grade.

## STEPB-01-R4 — wording corrections (do not change verdict)
1. "which SpectralUniqueness reads through pvmSumB" understates: SpectralUniqueness.lean consumes `BorelPVM.stepApprox` DIRECTLY at ~30 sites (lines 604-991, `tendsto_stepApprox_id_of_representsBW` at 712, the resolvent leg) and uses `pvmSumB` only via `tendsto_pvmSumB_self_integral` (~line 1221). If anything this strengthens the case that the approximants are live objects.
2. File path: BoundedBorelIntegration.lean is PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean.
3. Severity: medium is fair. The rubric's "unidentified spelling of the calculus" (high) does not quite apply — `stepApprox E f n` is a finite-level approximant, and its limit IS identified by the s913 block; no landed statement is false or mis-stated. Not a defect of the s913 landing; a missing convenience identification.
