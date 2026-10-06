# refute-identify-I1-c — findings (refuter of identify F-I1-c, landing b17079352)

## R1 (info, REASONED — locations reproduced)
- `timeEvolution` at PhysProof/Physics/Quantum/HilbertSpaceQM.lean:355 = `NormedSpace.exp ((-Complex.I * ↑t) • H_op.op)`, `H_op : Observable H` (op + Mathlib IsSelfAdjoint, :154). CONFIRMED.
- `SchrodingerSolution` (SchrodingerEquation.lean:208-210) is `fun t => timeEvolution T t ψ₀.1`. CONFIRMED. `MandelstamTammConstant.lean` names `timeEvolution_speed`/`_projective_speed` ONLY in prose (:66-67), no code use — the finding's "used by ... MandelstamTammConstant" is a prose citation, not a dependency (minor overstatement).
- META/s913-land-verify/identify/findings.md (I1-SCAN paragraph) removed `timeEvolution` as "`NormedSpace.exp` of a bounded observable" from its scan. CONFIRMED.
- `BoundedSelfAdjoint` is at PhysProof/Analysis/SpectralTheory/PVMBridge.lean:219 (the finding says PVMBridge.lean:219 without dir — correct line). No def converting `Observable` ↔ `BoundedSelfAdjoint` (grep obsToBSA/toBoundedSelfAdjoint/toObservable/both names on a line: none). CONFIRMED.
- `cfcApply_eq_offDiagOpB_spectralBorelPVM` (BorelGradeUnbounded.lean:1816) takes `g : C(ℝ, ℝ)`; `cfcApply` (PVMBridge.lean:296) is `cfc (R := ℝ)`. Real-symbol only. CONFIRMED.
- `stoneOpB E t = offDiagOpB E (expFun t)` (StonesTheorem.lean:3019), `expFun t s = exp(I * t * s)` (:698): e^{+itλ}. Sign opposite to timeEvolution. CONFIRMED.
- `spectralBorelPVM : BorelPVM H` on a `BoundedSelfAdjoint` (RMKSpectralConstruction.lean:2494); `spectralBorelPVMUnbounded T hsa := pushforward (spectralBorelPVM (boundedTransform T hsa)) fwd` (BoundedTransformLift.lean:175). No statement mentions both. CONFIRMED.
- NOTE on the finding's route step (4): the suggested-fix target `timeEvolution O t = stoneOpB (spectralBorelPVM (obsToBSA O)) (−t)` takes `stoneOpB` at an arbitrary `BorelPVM`, so NO tie to `spectralBorelPVMUnbounded` is needed for that identification; step (4) is only needed to reach `stonesEquivB`/`stoneSpectralPVMB`. Route overstated by one step.

## R2 (medium→ corrects the finding, KERNEL-CHECKED) The "UNCHECKABLE" `cfc_comp_smul` step closes; the identify probe's rc=1 was an argument-order slip
- Recompiled a copy of identify `lensI_04_timeEvolution.lean` (`lensR_02_timeEvolution_repro.lean`): the error is `failed to synthesize CommSemiring H` at `cfc_comp_smul (-I*t) O.op Complex.exp` — Mathlib's `cfc_comp_smul (s : S) (f : R → R) (a : A)` takes `(s) (f) (a)`; the probe passed `(s) (a) (f)`. Route-sensitivity kill, not a mathematical obstruction.
- `lensR_03_timeEvolution_close.lean`: `lensR_timeEvolution_eq_cfc (O : Observable H) (t : ℝ) : timeEvolution O t = cfc (fun z : ℂ => Complex.exp ((-I * t) * z)) O.op` — `#print axioms` = [propext, Classical.choice, Quot.sound] (rc of the file ≠ 0 for LATER declarations; this declaration is sorry-free and kernel three). Proof: `CFC.complex_exp_eq_normedSpace_exp` + `cfc_comp_smul (-I*t) Complex.exp O.op Complex.continuous_exp.continuousOn hsa.isStarNormal` + `rfl`.
- Compile time of a probe importing HilbertSpaceQM + StonesTheorem: ~4.5 s (oleans warm).
