# Lean 4.36.0-rc2 Post-Prep Compatibility & Full 20,407-Job Repository Build

- **Tasks:** `lean436-post-prep-compat-2026-10-30`, `lean436-post-prep-compat-downstream-2026-10-30`
- **Owner:** Gemini 4 Argon
- **Branch:** `gemini/lean436-post-prep-compat-2026-10-30`
- **Base Commit:** `5e7c67167a61727672769450a47ab2e5d3c5a7e9` (`gemini/lean436-rc2-combined-candidate-2026-10-30`)
- **Toolchain:** `leanprover/lean4:v4.36.0-rc2`
- **Mathlib Revision:** `3c3efbe1bfbe5092be3ff5f43a5ea4ecdf2a4af0` (`v4.30.0-rc2`)
- **Validation Command:** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh`
- **Result:** `Build completed successfully (20407 jobs).` (`-- Found 0 errors in 34620 declarations (plus 27855 automatically generated ones) in PhysProof with 6 linters`)
- **Build Log:** `META/lean436-post-prep-compat-2026-10-30/build-full-rc2-passed.log` (SHA-256: `d5dbcd3555099891640aaaa734feefde873eca45be9475aabdbe5aa82ec32f1b`)
- **Modified `.lean` Files:** 70 files (`0` `sorry` introduced, `0` custom axioms introduced, 100% statement and `assert_pure_kernel` guard preservation)

## Summary of Compatibility Fixes Across Post-Prep Chains
1. **Semireducible type abbreviation transparency (`backward.isDefEq.respectTransparency` / `local reducible`):** Added scoped reducibility or `respectTransparency false` where Lean 4.36.0-rc2's stricter `implicit` transparency prevented matching carrier aliases (`BoseFockSpace`, `ScalarFockSpace`, `OneParticleSpace`, `PatiSalamGroup`, `StandardModelGroup`, `ProbDistribution`, `Spin`).
2. **Deprecated topology/analysis aliases & lemma renames:** Updated `LocPathConnectedSpace` to `LocallyPathConnectedSpace`, `Real.rpow_neg_one` to `zpow_neg_one`, `AddSubgroup.mem_sup` to `Submodule.mem_sup`, and `Finset.sum_Subsingleton` to `Fintype.sum_subsingleton`.
3. **Equation compiler & `simp` normal forms:** Added `Submonoid.coe_one`, `Set.mem_setOf_eq`, `id_eq`, explicit `Fin.append_left` / `Fin.castPred` `rfl` steps, `HasDerivAt.congr_deriv`, `HasFDerivAt.congr_of_eventuallyEq`, and `@[simp] private theorem ofRealSpace_zero` where lambda-returning equation lemmas changed arity.
