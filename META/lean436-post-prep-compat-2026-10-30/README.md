# Lean 4.36.0-rc2 Post-Prep Compatibility & Full 20,407-Job Repository Build

- **Tasks:** `lean436-post-prep-compat-2026-10-30`, `lean436-post-prep-compat-downstream-2026-10-30`
- **Owner:** Gemini 4 Argon
- **Branch:** `gemini/lean436-post-prep-compat-2026-10-30`
- **Base Commit:** `5e7c67167a61727672769450a47ab2e5d3c5a7e9` (`gemini/lean436-rc2-combined-candidate-2026-10-30`)
- **Initial Submitted Repair Commit:** `55734a6fe9f9d16ed8d85b502b2a2d94324514bb`
- **Toolchain:** `leanprover/lean4:v4.36.0-rc2`
- **Mathlib Revision:** `9d581dfff2e41de989072ea63abf3daf69311520` (`v4.36.0-rc2`, matching `lake-manifest.json` and `.lake/packages/mathlib` `HEAD`)

## Authoritative Dependency Task Heads
- `lean436-rc2-combined-candidate-2026-10-30`: `5e7c67167a61727672769450a47ab2e5d3c5a7e9`
- `lean436-rc2-candidate-2026-10-30`: `1f5cd4b37190a7696ff7f14e2a3adc7d012343c5`
- `lean436-poisson-spatial-2026-10-30`: `2a67d84f9874636626da22555a56b3fd0c66b6b8`
- `lean436-poisson-spatial-batch2-2026-10-30`: `c668fe113b93ca5e9ce76af4242cb8f53d91c8b0`
- `lean436-poisson-minkowski-a-2026-10-30`: `0da505e79193dd3a693e5d454d2080204c23aebd`
- `lean436-poisson-minkowski-b-2026-10-30`: `91c202987c163c8a63edfa59a3cf72d857988dc8`
- `claude-e8-rc2-batch1-2026-10-30`: `b8939d0e90247e1d63c2680bda0bcfbd3f516402`
- `claude-e8-rc2-batch2-2026-10-30`: `1ad5c77920b4a517bb95e94da48ddc45b6dca60f`
- `claude-e8-rc2-batch3-2026-10-30`: `93fba10b48b90c2e6bb7287fd7e289402e92ee6e`

## Distinct Build Attempts
1. **Failed `5e7c67167a61727672769450a47ab2e5d3c5a7e9` combined candidate baseline build:**
   - Log: `/home/mischa/projects/PhysProof/.worktrees/gemini-lean436-rc2-combined-candidate-2026-10-30/META/lean436-rc2-combined-candidate-2026-10-30/build-full-rc2.log` (`13012355` bytes, SHA-256: `cb891290ac0ff51ac6755b506e6c786ff4adcbec0f475adf62e71f99e46784a1`, exit `1`).
2. **Successful pre-commit `55734a6fe9f9d16ed8d85b502b2a2d94324514bb` incremental full repository build:**
   - Command: `LAKE_NO_EMIT=1 bash scripts/lake-build.sh`
   - Result: `Build completed successfully (20407 jobs).` (`3` `Built`, `1,058` `Replayed` `PhysProof` entries; `-- Found 0 errors in 34620 declarations (plus 27855 automatically generated ones) in PhysProof with 6 linters`)
   - Log: `META/lean436-post-prep-compat-2026-10-30/build-full-rc2-passed.log` (`13,540,480` bytes, SHA-256: `d5dbcd3555099891640aaaa734feefde873eca45be9475aabdbe5aa82ec32f1b`, git blob: `e335e1b53457477ffea84b31d37b0ec27754e708`), with post hoc SHA-256 hashes matching all 70 changed `.lean` files.
3. **Final frozen candidate exact-commit source-bound full build & fresh 6-checker selected-kernel verification:**
   - Retained as external commit-bound receipts on the frozen final candidate commit (avoiding self-referential commit mutation).

## Qualified Compatibility Scope & Declaration Accounting (70 Modified `.lean` Files)
- **Guards & admissions:** All `1,713` `assert_pure_kernel` guard occurrences preserved verbatim; `0` `sorry` admissions added; `0` custom axioms added; `0` mathematical statement weakenings.
- **Deprecated Mathlib alias spelling (`8` signatures):** `8` declaration signatures in `SpecialUnitaryLocPathConnected.lean`, `SpecialUnitarySpinLift.lean`, `SpecialUnitaryQuaternionSpinLift.lean`, and `SpecialUnitaryExteriorSquareSpinLift.lean` replace deprecated Mathlib alias `LocPathConnectedSpace` with its defining typeclass `LocallyPathConnectedSpace`.
- **Private helpers (`22` declarations):** `22` new `private` helper declarations (`private theorem` / `private lemma`) were added to factor RC2 elaboration and algebraic rewrite steps.
- **File-scoped `allowUnsafeReducibility` workarounds (`6` files):** `SegalFieldLocalSeries.lean`, `FreeScalarCompactLocalMode.lean`, `FreeScalarComplexTimeCorrelation.lean`, `FreeScalarLocalityBoundaryMatching.lean`, `FreeScalarSubregionClustering.lean`, and `FreeScalarFutureTubeCorrelation.lean` use `set_option allowUnsafeReducibility true in attribute [local reducible]` on semireducible Fock/one-particle carrier abbreviations (`BoseFockSpace`, `ScalarFockSpace`, `OneParticleSpace`) so `simp`/`rw` at `implicit` transparency matches carrier instances.
- **`StarAlgEquiv`-to-`StarAlgHom` coercion (`SegalFieldAlgebraCovariance.lean`):** `instance {A B : Type*} [Semiring A] [Semiring B] [Algebra ℂ A] [Algebra ℂ B] [Star A] [Star B] : CoeOut (A ≃⋆ₐ[ℂ] B) (A →⋆ₐ[ℂ] B)` is retained at module scope because both `SegalFieldAlgebraCovariance.lean` and its downstream importer `FreeScalarVacuumAlgebraNet.lean` pass `(↑(conjStarAlgEquiv ...))` to `Subalgebra.map`, which in Mathlib `v4.36.0-rc2` requires an explicit `CoeOut` from `StarAlgEquiv` to `StarAlgHom`.
