# Wave 5B Receipt — `gemini-smooth-lift-and-qft-controls-2026-11-12`

- **Task ID:** `gemini-smooth-lift-and-qft-controls-2026-11-12`
- **Branch:** `gemini/smooth-lift-and-qft-controls-2026-11-12`
- **Base Commit (`origin/main`):** `221e73044454f2a8a991b36c2a289ab453773d8f`
- **Owner / Seat:** `Gemini 4 Carbon (Antigravity worker)`
- **Worktree:** `/home/mischa/projects/PhysProof/.worktrees/gemini-smooth-lift-and-qft-controls-2026-11-12`
- **Owned Paths:**
  - `PhysProof/Geometry/FiberBundle/SmoothHorizontalLift.lean`
  - `PhysProof/Physics/QFT/Axioms/TemperedWightman.lean`
  - `PhysProof/Physics/QFT/Axioms/SchwartzMassiveControl.lean`
  - `META/gemini-smooth-lift-and-qft-controls-2026-11-12`

## 1. Summary of Integration-Review Findings Closed (`0 sorry`, `0` custom axioms)

Every `## Scope note (integration review, 2026-11-12)` block added in `89233e600` is preserved
verbatim across all three modules, with an `Update (2026-11-12): ...` bullet appended immediately
beneath each block.

### 1A. `PhysProof/Geometry/FiberBundle/SmoothHorizontalLift.lean` (`948` lines, `48300` bytes)
- **SHA256:** `39e286241dfa841aa2fc11e3f3015c31a7e40200522af1c43210877615c8a677`
- **Preserved Scope Note:** Lines `87–93` preserved verbatim; `* Update (2026-11-12): ...` appended
  at lines `94–102`.
- **Deduplication & Delegation to `PhysProof.MatrixHorizontalLift`
  (`PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean`):**
  - Imported `PhysProof.Geometry.FiberBundle.MatrixHorizontalLift` (`L1 -> L1`, no cycles, `0`
    nuclear imports added) and `Mathlib.Analysis.Calculus.ContDiff.Deriv`.
  - Delegated `matrix_entry_nnnorm_le` (line `132`) to
    `PhysProof.MatrixHorizontalLift.linftyOp_nnnorm_entry_le`, `matrixEntryCLM` (line `138`) to
    `PhysProof.MatrixHorizontalLift.entryL`, and `hasDerivAt_matrix_entry` (line `148`) to
    `PhysProof.MatrixHorizontalLift.hasDerivWithinAt_entry` while preserving all existing public
    names and type signatures.
  - Added `intervalHorizontalLift_zero_unique_of_bounded` (line `331`) delegating `[0, T]`
    Gronwall uniqueness directly to `PhysProof.MatrixHorizontalLift.matrixLift_unique`.
- **Genuine $C^1$ (`ContDiff ℝ 1` / `ContDiffOn ℝ 1`) Regularity Upgrades & Time-Varying `SU(2)`
  Witness:**
  - Clarified docstrings throughout to distinguish pointwise `HasDerivAt` / `HasDerivWithinAt`
    horizontality (valid for arbitrary `A`) from `ContDiff ℝ 1` ($C^1$) regularity.
  - Proved `contDiff_one_of_horizontalLift_continuous` (line `181`),
    `contDiff_one_of_vectorHorizontalLift_continuous` (line `200`), and
    `contDiffOn_one_of_horizontalLift_continuousOn` (line `225`) via `HasDerivAt.continuousAt` and
    `contDiffOn_one_iff_derivWithin`.
  - Instantiated $C^1$ regularity on both `su2RotationLift` (`contDiff_one_su2RotationLift`, line
    `553`) and a concrete non-constant time-varying skew-Hermitian connection
    `su2SinConnection` (line `571`) / `su2SinLift` (line `577`), proving
    `su2SinConnection_nonconstant` (line `583`), `continuous_su2SinConnection` (line `591`),
    `isSkewHermitian_su2SinConnection` (line `602`), `isSmoothMatrixHorizontalLift_su2SinLift`
    (line `610`), `contDiff_one_su2SinLift` (line `649`), and `su2SinLift_nontrivial` (line `656`).

### 1B. `PhysProof/Physics/QFT/Axioms/TemperedWightman.lean` (`754` lines, `39607` bytes)
- **SHA256:** `9693711952c49908b4f8e42636b6dedc2c6737038a4696969281260aeb2ff457`
- **Preserved Scope Note:** Lines `65–72` preserved verbatim; `* Update (2026-11-12): ...` appended
  at lines `73–80`.
- **Strong Vector-Norm Schwartz-Seminorm Temperedness (`fieldMap_seminorm_bound`):**
  - Replaced the redundant `fieldMap_add` / `fieldMap_smul` structure fields on
    `TemperedWightmanEnhancement` (line `93`) — which restated domain `ℂ`-linearity already encoded
    in `commonDomain →ₗ[ℂ] commonDomain` — with `fieldMap_seminorm_bound`, keeping
    `TemperedWightmanEnhancement.fieldMap_add` (line `144`) and
    `TemperedWightmanEnhancement.fieldMap_smul` (line `153`) as derived `@[simp]` lemmas.
  - Upgraded `f ↦ (qft.fieldMap α f ψ : H)` via `SchwartzMap.mkCLMtoNormedSpace` to a continuous
    linear map `TemperedWightmanEnhancement.fieldMapVectorCLM : SchwartzSpace4 →L[ℝ] H` (line
    `213`, with `fieldMapVectorCLM_apply` at line `226` and `fieldMap_vector_continuous` at line
    `232`).
- **Non-Zero Pure-Kernel `WightmanTheory` + `TemperedWightmanEnhancement` Witness:**
  - Proved full `PoincareCover` invariance of Lebesgue integration on `SchwartzSpace4`
    (`schwartzIntegral_poincareActTestFn`, line `457`) via `MeasureTheory.addHaar_image_linearMap`
    and `lorentzMatrix_det` (`det Λ = 1`).
  - Constructed `meanFieldWightmanTheory : WightmanTheory Unit ℂ` (line `499`, with
    `fieldMap () f = ((schwartzIntegral f : ℝ) : ℂ) • LinearMap.id`) and
    `meanFieldTemperedWightmanEnhancement : TemperedWightmanEnhancement meanFieldWightmanTheory`
    (line `526`, bounding `|schwartzIntegral f|` by Schwartz seminorms via
    `SchwartzMap.norm_toLp_le_seminorm ℝ ℝ 1 volume`).
  - Proved `meanFieldWightmanTheory_fieldMap_ne_zero` (line `572`),
    `meanFieldWightmanTheory_twoPoint_unitBump` (`= 1`, line `585`),
    `meanFieldTemperedWightmanEnhancement_matrixElement_ne_zero` (line `595`),
    `meanFieldWightmanTheory_isNonGaussian` (line `613`), `temperedWightman_nonzero_inhabited`
    (line `645`), and the honest 1D scope boundary `not_isNontrivial_meanFieldWightmanTheory`
    (line `627`).

### 1C. `PhysProof/Physics/QFT/Axioms/SchwartzMassiveControl.lean` (`1637` lines, `86045` bytes)
- **SHA256:** `df7aa586076e91dcabcb3c55f7550e22bf0114c63d85033dd483e948d6cc4d89`
- **Preserved Scope Note:** Lines `88–97` preserved verbatim; `* Update (2026-11-12): ...` appended
  at lines `98–102`.
- **Explicit Non-$O(4)$ Documentation & Pure-Kernel Negative Controls:**
  - Documented explicitly in the module docstring, `massiveGaussianKernel` (line `367`), and
    `massiveGaussianSchwartzTwoPoint` (line `876`) why the factorized time-exponential $\times$
    spatial-Gaussian kernel satisfies `SchwartzEuclideanTwoPoint` (4D translations + Euclidean time
    reflection) while breaking full 4D $O(4)$ Euclidean rotation invariance (`OS1`).
  - Constructed the orthogonal coordinate swap `swapTimeSpace01 : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4`
    (`x₀ ↔ x₁`, line `1093`, with coordinate simp lemmas at lines `1128–1158`) and Schwartz
    pullback `pullbackSwap01 : SchwartzSpace4 →L[ℝ] SchwartzSpace4` (line `1167`).
  - Proved kernel-level $O(4)$ non-invariance `massiveGaussianKernel_not_O4_invariant` (line `1177`)
    for all `m > 0`, change-of-variables `massiveGaussianPairing_pullbackSwap01` (line `1192`),
    strict smeared symmetry breaking `massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt` (line
    `1233`), and `massiveGaussianSchwartzTwoPoint_not_O4_invariant` (line `1353`).

## 2. Validation Commands and Literal Evidence

All builds were executed inside the isolated worktree with `LAKE_NO_EMIT=1`:

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh \
  PhysProof.Geometry.FiberBundle.SmoothHorizontalLift \
  PhysProof.Physics.QFT.Axioms.TemperedWightman \
  PhysProof.Physics.QFT.Axioms.SchwartzMassiveControl \
  PhysProof
bash scripts/check-imports.sh --gate
bash scripts/dashboard-yaml-lint.sh --summary
python3 scripts/detect-conditional-form.py --gate
```

- **Full & Targeted Build Result:**
  - `-- All linting checks passed!`
  - `Build completed successfully (20823 jobs).` (exit code `0`, `0` errors, `0` module linter
    warnings, all `assert_no_sorry` and `assert_pure_kernel` checks passed across all three files).
- **Gate Outputs:**
  - `imports GATE: green — 22 nuclear imports, at baseline.` (exit code `0`)
  - `dashboard-yaml-lint: 630/630 valid, 0 errors, 49 warnings` (exit code `0`)
  - `detect-conditional-form.py --gate`: `SUMMARY: 26 conditional-form, 4 tautological / 26994 total theorems`
    (`0` findings in any modified file; exit code `0`; worktree `.conditional-form-report.json`
    restored untouched after gate run).

## 3. Integrator Notes & Remaining Dependencies

- **Integrator Paths Needed:** None required for `PhysProof.lean` (all three modules are already
  imported in `PhysProof.lean` at lines `282`, `599`, and `605`). Canonical report/store
  regeneration remains with the integrator at merge time.
- **Dependencies:** None (branched directly from `origin/main` at
  `221e73044454f2a8a991b36c2a289ab453773d8f`).
