# Submission Receipt: `gemini-arch-layers-and-lean-followups-2026-11-12`

- **Task ID**: `gemini-arch-layers-and-lean-followups-2026-11-12`
- **Branch**: `gemini/arch-layers-and-lean-followups-2026-11-12`
- **Base Commit (`origin/main`)**: `221e73044454f2a8a991b36c2a289ab453773d8f`
- **Owner / Seat**: `Gemini 4 Carbon (Antigravity worker)`
- **Worktree**: `/home/mischa/projects/PhysProof/.worktrees/gemini-arch-layers-and-lean-followups-2026-11-12`

## Owned Paths (13 Claimed Scopes)

1. `PhysProof/Axioms/MathLibDebt.lean`
2. `PhysProof/Axioms/LiveAxiomInventory.lean`
3. `PhysProof/Analysis/OrthogonalizingSpectralEvolution.lean`
4. `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean`
5. `PhysProof/Linter.lean`
6. `PhysProof/Util/AssertNotVacuous.lean`
7. `PhysProof/Validation/VericodingTest.lean`
8. `PhysProof/Physics/QFT/Axioms/SchwartzOSTheory.lean`
9. `PhysProof/Analysis/UnboundedOperator/BorelPVMBridge.lean`
10. `PhysProof/Physics/Quantum/QuantumInfoBridge.lean`
11. `PhysProof/Targets/GridIsoperimetry.lean`
12. `tests/test-lean-linter-robustness.lean`
13. `META/gemini-arch-layers-and-lean-followups-2026-11-12` (`receipt.md`)

## Summary of Changes

### 1. Eliminate Both `L0 -> L1` Architecture-Layer Violations (`2 -> 0` New Upward Edges)
- **`PhysProof/Axioms/MathLibDebt.lean` (`L0`)**:
  - Removed the two upward `L0 -> L1` imports (`import PhysProof.Analysis.MargolusLevitinBound` and `import PhysProof.Analysis.OrthogonalizingSpectralEvolution`) and added `import PhysProof.Util.AssertPureKernel` (`L0 -> L0`).
  - Retained `reducedPlanckJouleSeconds`, `reducedPlanckJouleSeconds_pos`, `piHbarHalfJouleSeconds`, `pi_mul_reducedPlanck_div_two`, and `margolus_levitin_bare_positivity_yields_false` (with `assert_no_sorry` and `assert_pure_kernel`), removing only the obsolete `assert_not_axiom margolus_levitin_bare_positivity_yields_false uses margolus_levitin_action_lower_bound_axiom` pin (vacuous since `margolus_levitin_action_lower_bound_axiom` became a theorem on 2026-10-22) and pointing readers to `PhysProof/Analysis/OrthogonalizingSpectralEvolution.lean`.
- **`PhysProof/Analysis/OrthogonalizingSpectralEvolution.lean` (`L1`)**:
  - Added `import PhysProof.Analysis.MargolusLevitinBound` (`L1 -> L1`) and `import PhysProof.Axioms.MathLibDebt` (`L1 -> L0`).
  - Placed `ArisesFromOrthogonalizingEvolution`, `OrthogonalizingEvolution`, `margolus_levitin_action_lower_bound_axiom`, `OrthogonalizingEvolution.twoLevel`, `OrthogonalizingEvolution.twoLevel_action`, `orthogonalizingEvolution_nonempty`, and their `example`s + `assert_pure_kernel` guards inside `namespace PhysProof.Axioms` at the bottom of `OrthogonalizingSpectralEvolution.lean` with 100% preserved names and type signatures.
- **`PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean` (`L2`)**:
  - Added `import PhysProof.Analysis.OrthogonalizingSpectralEvolution` (`L2 -> L1`) so `MargolusLevitin` and downstream modules (`QuantumSpeedLimitDatumTest`, `Wheeler.Thermodynamics`, etc.) continue to resolve `PhysProof.Axioms.OrthogonalizingEvolution` and `PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom` unchanged.

### 2. Compile-Time Environment-Backed Axiom Verification (`MathLibDebt.lean` & `LiveAxiomInventory.lean`)
- **`PhysProof/Axioms/MathLibDebt.lean`**:
  - Added a compile-time `run_elab` check over `Lean.getEnv` verifying that zero `ConstantInfo.axiomInfo` declarations under `PhysProof.*` are introduced locally in `MathLibDebt.lean` or its L0 imports outside `activeMathlibDebtItems` (`MathLibDebt.lean` is a pure-kernel L0 catalog declaring `0` `axiom` constants itself; all `17` live axioms in `activeMathlibDebtItems` are declared in L1–L3 domain modules) and that zero environment axioms appear in `retiredMathlibDebtItems`.
- **`PhysProof/Axioms/LiveAxiomInventory.lean`**:
  - Corrected the `degenerateStatementItems_subset_allLive` docstring for the `11` entries of `degenerateStatementItems` on `main` and proved the exact per-stratum count split via `decide` in `degenerateStatementItems_stratum_counts` (`assert_no_sorry` + `assert_pure_kernel`): `4` in `activeMathlibDebtItems`, `0` in `activeFrontierResearchItems`, and `7` in `unlistedLiveAxiomItems` (`4 + 0 + 7 = 11`).
  - Implemented `canonShortAxiomName`, `collectEnvPhysProofAxioms` (filtering out compiler-generated `native_decide` axioms via `PhysProof.NativeCount.isGeneratedNativeAxiom` and unwrapping `private axiom`s via `Lean.privateToUserName?`, capturing all `96` live axioms = `93` non-private + `3` private), `elab "assert_imported_axioms_in_live_inventory" : command` (executed at the bottom of `LiveAxiomInventory.lean`), and `elab "assert_live_axiom_inventory_matches_env" : command` / `elab "assert_live_axiom_inventory_synced" : command` verifying exact two-sided bijection (`96 == 96`, `17 + 57 + 22`) and zero retired overlap once `PhysProof` is imported.
  - Preserved Claude's `## Scope note (integration review, 2026-11-12)` verbatim and appended `Update (2026-11-12)`.

### 3. Linter Robustness, `AssertNotVacuous`, and `VericodingTest` Docstring Fix
- **`PhysProof/Linter.lean`**:
  - **`unusedPhysicsHyp` (`findUnusedExplicitPropHyps`)**: Bounded outer lambda peeling from unbounded `lambdaTelescope` to `lambdaBoundedTelescope val ty.getNumHeadForalls` (made `findUnusedExplicitPropHyps` `public def`). Inner lambdas belonging to `def`-wrapped quantified conclusions (such as `PhysProof.CookLevin.BoundedExpr.Expr.correct_lit`) remain inside `body` without unfolding the `def` or misclassifying inner binders, while `body.containsFVar` continues to see occurrences of outer hypotheses in inner binder types and proof terms. Added an inline `withoutModifyingEnv` `run_elab` check in `PhysProof/Linter.lean`.
  - **`barePropField` (`checkBarePropField` & `findBarePropFields`)**: Documented accurately why `checkBarePropField`'s raw `(← whnf fieldInfo.type).isProp` test on projection functions is a pre-existing no-op (kept non-breaking for root `#lint`, because `PhysProof.Metatheory.SheafOfSorries.SheafOfSorriesAgenda` in unclaimed `SheafOfSorries.lean` carries bare `Prop` fields `H0_claim`, `H1_claim`, `H2_claim` without `@[nolint barePropField]`), and added `public def findBarePropFields` peeling `indVal.numParams + 1` binders for MetaM inspection.
- **`PhysProof/Util/AssertNotVacuous.lean`**:
  - Removed the 3 no-op `@[nolint vacuousDecl]` attributes on `_anv_vacuous_exists`, `_anv_vacuous_true`, and `_anv_vacuous_nested`, documenting why root-namespace `_anv_*` fixtures are skipped by `PhysProof.Linter`.
- **`PhysProof/Validation/VericodingTest.lean`**:
  - Fixed malformed `/-/--` on line 1804 to `/--` (`+1/-1` lines; all line numbers preserved).
- **`tests/test-lean-linter-robustness.lean`**:
  - Imported `PhysProof`, `PhysProof.Axioms.LiveAxiomInventory`, and `PhysProof.Foundations.Complexity.CookLevin.ExprCompiler`.
  - Executed top-level `assert_live_axiom_inventory_matches_env` and `assert_live_axiom_inventory_synced` (`96 == 96`), plus a negative `withoutModifyingEnv` check injecting a 97th unlisted `PhysProof.*` axiom.
  - Added `unusedPhysicsHyp` tests on `thmWrappedClean`, `PhysProof.CookLevin.BoundedExpr.Expr.correct_lit` (confirming clean pass without `@[nolint]`), `thmWrappedWithUnusedOuter`, `thmOuterUsedInInnerDepType`, and `thmFewerLamsUnused`, plus `findBarePropFields` tests on `StructWithBareProp` (`#[smooth]`) and `StructWithoutBareProp` (`#[]`).

### 4. Module Follow-Ups (`SchwartzOSTheory`, `BorelPVMBridge`, `QuantumInfoBridge`, `GridIsoperimetry`)
- **`PhysProof/Physics/QFT/Axioms/SchwartzOSTheory.lean`**:
  - Renamed `trivial_twoPoint_blocks_positive_wightman_limit` to `zero_on_Ioi_tendsto_nhdsWithin_zero` with an accurate real-analysis docstring.
  - Added `zeroSchwartzTwoPoint_semigroup_tendsto_zero`, `exp_neg_mul_energy_tendsto_nhdsWithin_zero`, and `exp_neg_mul_energy_pos_limit_iff`, all guarded by `assert_no_sorry` and `assert_pure_kernel`.
  - Preserved Claude's `## Scope note (integration review, 2026-11-12)` verbatim and appended `Update (2026-11-12)`.
- **`PhysProof/Analysis/UnboundedOperator/BorelPVMBridge.lean`**:
  - Imported `PhysProof.Analysis.SpectralTheory.SpectralUniqueness` (`L1 -> L1`) and replaced the duplicate bodies of `BorelPVM.offDiagIntegralB_diag` and `BorelPVM.diracBorelPVM` with 1-line delegations to `BorelPVM.offDiagIntegralB_self` (`BorelGradeCalculus.lean`) and `BorelPVM.dirac` (`SpectralUniqueness.lean`).
  - Added `BorelPVM.norm_offDiagIntegralB_exp_neg_mul_le` alias (`assert_no_sorry` + `assert_pure_kernel`) and updated `SupportedOnIci` and Laplace-decay docstrings to state explicitly that `SupportedOnIci E Δ` with `0 < Δ` applies to spectral resolutions on a vacuum-subtracted / positive-energy sector `(Ω)⊥`.
  - Preserved Claude's `## Scope note (integration review, 2026-11-12)` verbatim and appended `Update (2026-11-12)`.
- **`PhysProof/Physics/Quantum/QuantumInfoBridge.lean`**:
  - Fixed the `toMState_ofMState` docstring (`toMState b (ofMState b σ) = σ`, right inverse on `MState ι`), clarified `ofMState_toMState`, cross-referenced `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean` (`PhysProof.QuantumInfoBridge.densityOperator_equiv_MState`) and `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean` (`PhysProof.QuantumDarwinism.toMState`), and preserved Claude's `## Scope note (integration review, 2026-11-12)` verbatim.
- **`PhysProof/Targets/GridIsoperimetry.lean`**:
  - Updated the re-export hub docstring to map all five shard submodules (`Core.lean`, `CircuitAndFamilies.lean`, `SeparateBoxUnions.lean`, `PerturbationStability.lean` containing Sections 47–48, and `AbsorptionAndTests.lean` containing Sections 49–52) for citations in `Papers/cluster-area-law/paper.md`.

## Validation Evidence

1. **Full Root Build (`PhysProof`)**:
   ```
   $ LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof
   info: PhysProof.lean:1829:0: -- Found 0 errors in 40485 declarations (plus 31424 automatically generated ones) in PhysProof with 6 linters
   -- All linting checks passed!
   Build completed successfully (20823 jobs).
   ```
   (Exit code `0`.)

2. **Targeted Downstream & `ExprCompiler` Verification**:
   - `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Axioms.MathLibDebt PhysProof.Analysis.OrthogonalizingSpectralEvolution PhysProof.Foundations.InformationThermodynamics.MargolusLevitin PhysProof.Axioms.LiveAxiomInventory PhysProof.Validation.QuantumSpeedLimitDatumTest PhysProof.Wheeler.Thermodynamics` -> exit `0` (`7637 jobs`).
   - `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Foundations.Complexity.CookLevin.ExprCompiler` -> exit `0`.

3. **Standalone Regression Suite (`tests/test-lean-linter-robustness.lean`)**:
   ```
   $ LAKE_NO_EMIT=1 lake env lean tests/test-lean-linter-robustness.lean
   ```
   Exited `0` with zero errors/warnings (including `assert_live_axiom_inventory_matches_env`, `assert_live_axiom_inventory_synced`, 97th-axiom negative check, `unusedPhysicsHyp` on `PhysProof.CookLevin.BoundedExpr.Expr.correct_lit`, and `findBarePropFields`).

4. **Repository Integrity Gates**:
   - `python3 scripts/generate-validation-omnibus.py --check` -> `OMNIBUS IN SYNC: 250 predictions, 88 refutations, 263/373 benchmark rows covered` (exit `0`)
   - `bash scripts/check-imports.sh --gate` -> `imports GATE: green — 22 nuclear imports, at baseline.` (exit `0`)
   - `bash scripts/dashboard-yaml-lint.sh --summary` -> `dashboard-yaml-lint: 630/630 valid, 0 errors, 49 warnings` (exit `0`)
   - `python3 scripts/detect-conditional-form.py --gate` -> `SUMMARY: 26 conditional-form, 4 tautological / 26964 total theorems` (exit `0`; canonical `.conditional-form-report.json` left untouched in worktree)
   - `bash scripts/nolint-audit.sh --check` -> `nolint audit: 13 current, 16 registered / 3 suppressions removed (good — run --snapshot to update)` (exit `0`)
   - Scratch in-memory architecture-layer gate (`scripts/export-module-import-graph.py` + `scripts/check-architecture-layers.py` against `.architecture-layers-baseline.json`, leaving `.module-import-graph.json` untouched):
     `{"live_count": 16, "baseline_count": 16, "new": [], "healed": []}` (exit `0`; `0` new upward edges).

## Integrator Requests at Merge Time

Because canonical generated files and root hub files sit outside worker scope:
1. Regenerate `.module-import-graph.json` (`python3 scripts/export-module-import-graph.py`) so `python3 scripts/check-architecture-layers.py --gate` sees the `0` new upward edges on `main`.
2. Refresh `.nolint-registry` (`bash scripts/nolint-audit.sh --snapshot`) to record the 3 removed no-op `@[nolint vacuousDecl]` entries from `PhysProof/Util/AssertNotVacuous.lean` (`16 -> 13`).
3. Optionally add `assert_live_axiom_inventory_synced` in `PhysProof.lean` (which already imports `PhysProof.Axioms.LiveAxiomInventory` at `PhysProof.lean:913`) to enforce full-tree `96 == 96` axiom inventory sync on every root build.
