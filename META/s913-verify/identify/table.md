# s913 identification sweep — spellings of `∫ f dE` / `∫ λ dE` and their status

Lens: identification completeness (anti-duplicate-spelling). Commit 000be0c94, 2026-09-25.
Method: python multi-line scan of every `def`/`abbrev` under PhysProof/ whose signature returns
`UnboundedOperator _`, `_ →L[ℂ] _`, `_ →ₗ.[ℂ] _` or `BoundedSelfAdjoint _` AND mentions spectral
data (ProjectionValuedMeasure / BorelPVM / SpectralMeasure / HilbertBasis / diagPVM / eigenvalue
sequence), plus the named legacy list from the task; then grep for the identifying theorem.
"KC" = kernel-checked in a probe under META/s913-verify/identify/ (rc=0, no sorry, axioms
= propext/Classical.choice/Quot.sound). "chain" = no single theorem, but a chain of tree
theorems closes it (named). "MISSING" = no theorem and no chain in the tree at HEAD.

## A. Unbounded spellings (`UnboundedOperator`-valued)

| # | Spelling | File:line | Grade / class | Identified with | Theorem (file:line) | Status |
|---|----------|-----------|---------------|-----------------|---------------------|--------|
| A1 | `BorelPVM.unbOperatorB E f hf` | BorelGradeUnbounded.lean:482 | Borel, measurable f | — (the pivot) | — | NEW (s913) |
| A2 | `ProjectionValuedMeasure.pvmUnbOperator E f hf` | SpectralMeasure.lean:4220 | all-sets, measurable f | A1 at `E.toBorelPVM` | `pvmUnbOperator_eq_unbOperatorB` BorelGradeUnbounded.lean:808 | landed |
| A3 | `ProjectionValuedMeasure.clampedIntegralUnbounded E` | ClampedIntegral.lean:638 | all-sets, f = idℂ | A2 at idℂ; A1 | `clampedIntegralUnbounded_eq_pvmUnbOperator` :980, `_eq_unbOperatorB` :1004 | landed |
| A4 | `pvmUnbFunctionalCalculus T hsa E f` | SpectralTheorem.lean:1793 | all-sets wrapper of A2 | A1; lift PVM | `pvmUnbFunctionalCalculus_eq_unbOperatorB` :1079, `_eq_lift` :1086 | landed |
| A5 | `UnboundedOperator.diagOpMax lam` | DiagonalOperatorMaximal.lean:134 | ℓ² model, unbounded symbol | A1 at diagPVM std | `diagOpMax_eq_unbOperatorB` :1109 | landed |
| A6 | `UnboundedOperator.diagOp lam` (core) | DiagonalOperator.lean:202 | ℓ² core; its CLOSURE is a spelling | A5 | `closure_diagOp_eq_diagOpMax` DiagonalOperatorSpectrum.lean:346 (+A5) | chain |
| A7 | `UnboundedOperator.diagGapOperator b lam M hM` | DiagonalMassGap.lean:183 | general HilbertBasis ι, bounded real symbol; the HasMassGap witness | A1 at (diagPVM b lam).toBorelPVM idℂ | **none in tree** | **MISSING → KC** lensI_04_diaggap.lean `diagGapOperator_eq_unbOperatorB` (4 lines). Finding DIAG-01 |
| A8 | `ofContinuousLinearMap (offDiagOpB E f)` (bounded f, as UnboundedOperator) | composition, no def | Borel, bounded f | A1 (operator level; tree has only value-level `unbOpB_eq_offDiagOpB` :325) | **none** | **MISSING → KC** lensI_02_bounded_lift.lean `unbOperatorB_eq_ofContinuousLinearMap`; all-sets twin `pvmUnbOperator_eq_ofContinuousLinearMap`. Finding LIFT-01 |
| A9 | `unbdMulOp φ` (L² multiplication) | UnboundedMultiplicationOnL2.lean:313 | L²(μ) model | — no PVM for it exists in the tree (grep: no `pvm`/`represents` mention in its 4 modules) | n/a | separate model, not a spelling of ∫ f dE (no spectral data) |
| A10 | `SpectralMeasure.ofBorelCalculus E` (data, not operator) | BorelGradeUnbounded.lean:1060 | all-sets model of A2 | — | `ofBorelCalculus_pvm` :1067 | landed |

## B. Bounded spellings (`H →L[ℂ] H`-valued)

| # | Spelling | File:line | Grade / class | Identified with | Theorem | Status |
|---|----------|-----------|---------------|-----------------|---------|--------|
| B1 | `BorelPVM.offDiagOpB E f` | BorelGradeCalculus.lean:685 | Borel, bounded measurable | — (bounded pivot) | — | — |
| B2 | `BorelPVM.integralBoundedB E f C` | BoundedBorelIntegration.lean:1307 | Borel, unif. continuous bounded | B1 | `integralBoundedB_eq_offDiagOpB` BorelGradeCalculus.lean:2150 | landed (s913) |
| B3 | `BorelPVM.stepApprox E f n` | BorelPVM.lean:918 | Borel, = ∫ stepSymbol f n dE | B1 at `stepSymbol f n` | **none at B grade** (all-sets twin `pvmBorelOp_stepSymbol` SpectralMeasure.lean:4360 exists) | **MISSING → KC** lensI_07_stepB.lean `offDiagOpB_simpleSymbol`, `stepApprox_eq_offDiagOpB`. Finding STEPB-01 |
| B4 | `BorelPVM.pvmSumB E f n x y` (scalar sampling sum) | BoundedBorelIntegration.lean:1373 | Borel matrix element of B3 | B3 | `inner_stepApprox_eq_pvmSumB` :1386 | landed (scalar, not an operator) |
| B5 | `ProjectionValuedMeasure.pvmBorelOp E f` | SpectralMeasure.lean:2559 | all-sets, bounded measurable | B1 at toBorelPVM | `pvmBorelOp_eq_offDiagOpB` BorelGradeUnbounded.lean:789 | landed (s913) |
| B6 | `ProjectionValuedMeasure.pvmBorelOpB E f` | SpectralMeasure.lean:2607 | all-sets, ∃-bound wrapper | B5 | definitional (`:= pvmBorelOp E f hf_meas hf_bdd.choose_spec`) | trivially identified |
| B7 | `ProjectionValuedMeasure.offDiagOp E f` | OffDiagOperator.lean:590 | all-sets, bounded measurable | B5 | `pvmBorelOp_eq_offDiagOp` CalculusIdentification.lean:76 | landed (s906). NOTE: module NOT in the new module's import closure |
| B8 | `ProjectionValuedMeasure.integralBoundedContinuous E f` | PVMIntegration.lean:3278 | all-sets, bounded continuous | B5, B7 | `pvmBorelOp_eq_integralBoundedContinuous` PVMIntegration.lean:3614; `offDiagOp_eq_integralBoundedContinuous` CalculusIdentification.lean:119 | landed |
| B9 | `ProjectionValuedMeasure.pvmIntegralOp E f hconv` | PVMIntegration.lean:158 | all-sets, bounded, hypothesis-gated | B8 | `integralBoundedContinuous_eq_pvmIntegralOp` PVMIntegration.lean:3515 | landed (under hconv) |
| B10 | `ProjectionValuedMeasure.stepApprox E f n` | SpectralMeasure.lean:429 | all-sets sampling | B5 at stepSymbol; B3 at toBorelPVM | `pvmBorelOp_stepSymbol` :4360; `rfl` probe BorelPVM.lean:1196 | landed |
| B11 | `ProjectionValuedMeasure.clampIntegral E N` | ClampedIntegral.lean:301 | all-sets, clampId N | B8, B5 | def via B8; `clampIntegral_eq_pvmBorelOp` BorelGradeUnbounded.lean:846 | landed (s913) |
| B12 | `spectralUnitaryOp E t` | StonesTheorem.lean:772 | all-sets, expFun t; consumed by Stone forward | B8 (def), B5, B1 | def via B8; no theorem to B5/B1 | **chain → KC** lensI_05_stone_unitary.lean `spectralUnitaryOp_eq_pvmBorelOp`, `_eq_offDiagOpB`. Finding STONE-01 (low) |
| B13 | `UnboundedOperator.diagOnBasis b (f∘lam)` | DiagonalOnHilbertBasis.lean:98 | HilbertBasis model, bounded | B8 at diagPVM; B1 | `integralBoundedContinuous_diagPVM` DiagonalFunctionalCalculus.lean:548; to B1: none | **chain → KC** lensI_04_diaggap.lean `diagOnBasis_eq_offDiagOpB` |
| B14 | `mulLp c`, `mulℓ2 c` | BoundedMultiplication.lean:107, DiagonalOperatorSpectrum.lean:562 | ℓ² coordinate multiplication | B13 (diagOnBasis := repr.symm ∘ mulLp ∘ repr, `diagOnBasis_apply` rfl) | definitional | identified through B13 (mulℓ2 is a separate ℕ-indexed def; identification with `mulLp` not stated — cosmetic, both bounded multiplication on ℓ²) |
| B15 | `BoundedSelfAdjoint.cfcApply T g` (Mathlib cfc) | PVMBridge.lean:296 | bounded SA T, continuous real g | B1 at `RMKSpectral.spectralBorelPVM T` | **none in tree** | **MISSING → KC** lensI_08_cfc.lean `cfcApply_eq_offDiagOpB_spectralBorelPVM` (C_c class). Finding CFC-01 (medium) |
| B16 | `RMKSpectral.specProj T S` | RMKSpectralConstruction.lean:972 | Borel, indicator symbol | B1 at indicator | `spectralBorelPVM_proj` :2506 + `offDiagOpB_indicator` BorelGradeCalculus.lean:844 | chain (2 rewrites) |
| B17 | `offsetApprox`, `onePointApprox`, `lebesgueAvgApprox` | DyadicAveragedSampling.lean:394/536/671 | all-sets refutation candidates | — (kill theorems only; they are NOT calculi: each is refuted as an approximation scheme) | n/a | not spellings (documented counterexamples) |
| B18 | `IbW E f` | PVMIntegration.lean:4905 | H = ℂ toy inside IndicatorBddRefutation | — | n/a | non-vacuity witness, not a calculus |
| B19 | `T.resolvent z hz` (Spectrum.lean:202) vs `integralBoundedB E (t−z)⁻¹` | SpectralUniqueness.lean:894 | Borel, RepresentsBW | left-inverse only (`resolvent_left_inverse_of_representsBW`); operator equality `T.resolvent z hz = integralBoundedB E …` not stated | partial | reasoned, not probed: two-sided identification would need the right-inverse; out of this lens's <60-line budget. LOW |
| B20 | `boundedTransformClm T hsa` (PVMBridge.lean:1668) vs `offDiagOpB (spectralBorelPVMUnbounded T hsa) ψ`, ψ = λ/√(1+λ²) | — | Borel, the lift symbol | — | **MISSING** | reasoned, not probed: needs B15 + pushforward change of variables (`integral_scalarPVMMeasureB_lift`, BoundedTransformLift.lean:385). LOW, follows CFC-01 |

## C. Symbol-level duplicates (not operators, but feed the calculi)

| Spelling | File:line | Identified | Status |
|----------|-----------|-----------|--------|
| `ProjectionValuedMeasure.symTrunc` (live) | SpectralMeasure.lean:3725 | pivot | — |
| `ProjectionValuedMeasure.truncFun` (legacy) | PVMIntegration.lean:4549 | `rfl` | KC lensI_06_trunc_symbols.lean; no tree lemma. TRUNC-01 (info) |
| `PhysProof.tfc` (legacy) | SpectralTheorem.lean:1156 | `rfl` | KC lensI_06; no tree lemma. TRUNC-01 (info) |
| `ProjectionValuedMeasure.stepSymbol` | SpectralMeasure.lean:4345 | reused at B grade by lensI_07 (no B twin needed) | ok |

## D. PVM-level spellings (data, checked because operators are built from them)

| Spelling | File:line | Identified | Status |
|----------|-----------|-----------|--------|
| `BoundedTransformLift.spectralBorelPVMUnbounded T hsa` | BoundedTransformLift.lean:175 | THE Borel spectral measure (`spectral_theoremB` unique) | pivot |
| `SpectralMeasure T hsa` (legacy all-sets structure) → `.pvm.toBorelPVM` | ClampedIntegral.lean:779 | `SpectralMeasure.toBorelPVM_eq_lift` BorelGradeUnbounded.lean:1049 | landed (s913) |
| `canonicalSpectralMeasureB` / `SpectralMeasureB` | BorelSpectralMeasure.lean:154/127 | subsingleton over RepresentsBW | landed (pre-s913) |
| `RMKSpectral.spectralBorelPVM T` (bounded SA) | RMKSpectralConstruction.lean:2494 | base of the lift (pushforward, rfl) | ok |
| `spectralPVM T` (all-sets, bounded SA, rides `spectralPVM_exists_axiom`) | PVMBridge.lean:592 | NOT identified with `spectralBorelPVM T` (restriction); only live consumer is the private `constructSpectralPVM` and the refutation theorems in SpectralTheorem.lean:970-982 | info: axiom-riding, refutation-only consumer; cannot be identified without the axiom |
| `constructSpectralPVM T hsa` (private) | SpectralTheorem.lean:344 | none; its former ties were refuted/deleted | info: dead spelling, refutation fixture only |
| `HasMassGap` (clamp/all-sets) vs `HasMassGapB` | ClampedIntegral.lean:810 / BorelSpectralMeasure.lean:144 | no bridge theorem (grep empty) | info, predicate-level, outside operator lens; now provable via `SpectralMeasure.toBorelPVM_eq_lift` |

## Header claim assessment
BorelGradeUnbounded.lean:17-18 says `unbOperatorB` is "identified with every other spelling of `∫ λ dE` in the tree". At HEAD this is FALSE by exactly one live `UnboundedOperator`-valued def, `diagGapOperator` (A7, DiagonalMassGap.lean:183, inside the module's own import closure), and true for A2–A6, A10. The remaining gaps in this table (A8, B3, B12, B13, B15) are bounded-grade or operator-level packaging gaps, each now kernel-checked in a probe; B19/B20 are reasoned only.
