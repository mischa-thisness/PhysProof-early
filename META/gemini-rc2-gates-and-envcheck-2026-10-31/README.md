# Post-RC2 Integrity Gates, Whole-Environment Replay (`envcheck-force`), and Validation Trail Re-binding

- **Task ID:** `gemini-rc2-gates-and-envcheck-2026-10-31`
- **Branch:** `gemini/rc2-gates-and-envcheck-2026-10-31`
- **Base Commit (`origin/main`):** `8662eb646037bcf304b973d225dbe65f7fb7b19a`
- **Agent:** `Gemini 4 Argon (Antigravity worker)`
- **Worktree:** `/home/mischa/projects/PhysProof/.worktrees/gemini-rc2-gates-and-envcheck-2026-10-31`

---

## 1. Unclaimed `make integrity` Red Gates Resolved

### 1.1 Top-Level `import Mathlib` Ratchet (`57 → 50`, baseline `50`)
Narrowed top-level `import Mathlib` to specific `Mathlib.*` / project imports in 7 unclaimed leaf modules:
1. `PhysProof/Physics/QFT/FreeField/FockSpaceContinuityHarness.lean`
2. `PhysProof/Geometry/FiberBundle/KillingForm.lean`
3. `PhysProof/Foundations/QuantumDarwinism/CausalRecords.lean`
4. `PhysProof/Foundations/PhysicalConstants.lean`
5. `PhysProof/Foundations/QuantumDarwinism/EmergenceChain.lean`
6. `PhysProof/Geometry/FiberBundle/ExteriorDerivative.lean`
7. `PhysProof/Validation/TheoPhysEvalClaude/PiSeries.lean`

*(Note: `PhysProof/Foundations/Convention.lean` was kept at `import Mathlib` because downstream modules `MinkowskiCausal.lean` and `MassShellLorentz.lean` rely on its transitive `Real.cosh`/`Real.sinh` imports.)*

- **Validation:**
  - `LAKE_NO_EMIT=1 bash scripts/lake-build.sh` → `Build completed successfully (20407 jobs)` (`Found 0 errors in 34620 declarations (plus 27855 automatically generated ones) in PhysProof with 6 linters`).
  - `bash scripts/check-imports.sh --gate` → `imports GATE: green — 50 nuclear imports, at baseline.` (`exit 0`).

### 1.2 `@[nolint]` Registry Sync (`nolint-audit`)
- Updated `.nolint-registry` via `bash scripts/nolint-audit.sh --snapshot` to reflect the 1-line shift of `PhysProof/Foundations/QuantumDarwinism/Redundancy.lean:198 checkUnivs` after `import PhysProof.Linter` was added in commit `1e3df27e6`.
- **Validation:** `bash scripts/nolint-audit.sh --check` → `nolint audit: 13 current, 13 registered — No new suppressions` (`exit 0`).

### 1.3 Over-Quantified Set-Domain Lint (`allsets-lint`)
Fixed two post-RC2 issues in `scripts/detect-allsets-quantification.py` and regenerated `.allsets-quantification-report.json`:
1. **Declaration-body boundary (`_decl_body`):** Replaced `decl_re(multiline=True)` with `re.compile(BODY_STOP_RE.pattern, re.MULTILINE)` from `scripts/_lean_decl_re.py`. Previously, `_decl_body` did not stop at `section` / `example` / `#check` / `end` / `assert_no_sorry`, causing the trailing `section Probes ... example (E : SpectralMeasure T hsa)` in `PhysProof/Analysis/SpectralTheory/BorelSpectralMeasure.lean` to bleed into `structure JointSpectralMeasureB` and falsely flag the Borel-grade `JointSpectralMeasureB` (and transitively `WightmanTheory`, `WickRotation`, and 6 Wightman axioms that had already migrated to Borel-grade `SpectralMeasureB`/`JointSpectralMeasureB` in s797) as wrapping `SpectralMeasure`.
2. **Positive-control check after retirement of `spectralPVM_exists_axiom`:** Recorded the `2026-10-23` retirement of `spectralPVM_exists_axiom` (`5730f3b5e`, integrated on `main` at `8662eb646`) in `KNOWN_LEGACY["spectralPVM_exists_axiom"]`, and updated `detector_ok` to check the two live positive-control structures (`"ProjectionValuedMeasure" in ks and "SpectralMeasure" in ks`, covering both direct Pass-1 detection and transitive Pass-2 wrapper detection) since all 13 legacy axioms in `KNOWN_LEGACY` are now retired.
- **Validation:**
  - `python3 scripts/detect-allsets-quantification.py --self-test` → `SELF-TEST PASS (5/5 fixture verdicts)` (`exit 0`).
  - `python3 scripts/detect-allsets-quantification.py --gate` → `known: 2 structures, 0 axioms; triaged: 2 structures, 0 axioms; NEW findings: 0 structures, 0 axioms` (`exit 0`).

---

## 2. Whole-Environment Kernel Replay (`make envcheck-force`) Root Cause & Fix

### 2.1 Root Cause of `bundled replay helper failed (exit -11)` (`SIGSEGV`)
Running `lean --json scripts/EnvcheckCoverage.lean` under `gdb` revealed:
```
Thread 4 "lean" received signal SIGSEGV, Segmentation fault.
0x00007ffff788740c in lean_name_eq () from libleanshared.so
#0  0x00007ffff788740c in lean_name_eq () from libleanshared.so
#1  0x00007ffff1af26a4 in l_Lean_findOLean () from libleanshared.so
```
In Lean `4.36.0-rc2`, `Lean.findOLean` caches resolved package roots `(pkg, root)` inside a global ref `Lean.oleanRootCacheRef`, where `pkg := mod.getRoot`. When `replayFromImports` runs on the first module in `scripts/EnvcheckCoverage.lean`, `importModulesCore mod.imports` calls `findOLean` on each `imp.module` in `mod.imports` (such as `Mathlib` and `Init`), whose `Lean.Name` objects live inside the memory-mapped `CompactedRegion` of the `.olean` file being replayed. At the end of `replayFromImports`, `env.freeRegions` and `region.free` unmap that `CompactedRegion`, leaving a dangling `Lean.Name` pointer inside `Lean.oleanRootCacheRef`. On the second module, `List.lookup pkg cache` inside `Lean.findOLean` calls `lean_name_eq` against the unmapped `CompactedRegion` address and immediately segfaults (`exit -11`).

### 2.2 Fix in `scripts/EnvcheckCoverage.lean`
Before the module loop in `envcheckAction`, we iterate over every directory in `← searchPathRef.get` and pre-warm `findOLean` using heap-allocated `Name.mkSimple` keys for every top-level entry in the search path. Because `List.lookup pkg cache` in `Lean.findOLean` hits these heap-allocated `Name` keys on every subsequent `findOLean` call, `importModulesCore` never inserts a `CompactedRegion`-backed `Name` pointer into `Lean.oleanRootCacheRef`.

To ensure whole-project replay completes comfortably within timeout while preserving exact per-module `LeanChecker.replayFromImports` semantics and `env.freeRegions` memory cleanup, `envcheckAction` dispatches `replayFromImports` across 6 strided worker tasks (`numWorkers := 6`) and emits all `{"replayed": ...}` acknowledgments after all worker tasks complete without error.

### 2.3 Whole-Environment Replay & Control Verification Results
- **Full 1,061-module replay (`time ENVCHECK_TIMEOUT=1800 bash scripts/envcheck.sh --force`):**
  - **Result:** `CLEAN — selected safe non-partial project declarations accepted by Lean's kernel. 1061 modules. Coverage receipt: .lake/envcheck-coverage.json` (`exit 0`).
  - **Timing:** `22m18.418s` real (`1,338.4s` wall-clock), `37m49.050s` user, `20m42.093s` sys.
  - **Retained Receipts:**
    - `META/gemini-rc2-gates-and-envcheck-2026-10-31/envcheck-coverage.json` (`completed: true`, `expected_modules`: 1,061, `completed_modules`: 1,061, `missing_compiled_modules`: 0, `orphan_compiled_modules`: 0).
    - `META/gemini-rc2-gates-and-envcheck-2026-10-31/envcheck-result.txt` (exact fingerprint and `CLEAN` status; verified cached reuse via `bash scripts/envcheck.sh` → `CACHED CLEAN`).
- **Regression & Real RC2 Positive/Negative Controls:**
  - `bash tests/envcheck-wrapper-regression.sh` → `envcheck wrapper: 49 checks passed (fake checker only)` (`exit 0`).
  - `python3 tests/lean436-envcheck-regression.py` → `Ran 18 tests in 5.241s OK` (`exit 0`).
  - `META/gemini-rc2-gates-and-envcheck-2026-10-31/envcheck-rc2-controls.json` → 6/6 real RC2 positive and negative controls passed (4-module real RC2 replay, missing module list env, empty module list, shadowed toolchain library rejection, missing module `.olean` rejection, and cached `envcheck.sh` reuse).

---

## 3. Re-binding `data/validation-trails.json` and `data/validation-evidence-reviews.json` for Lean `4.36.0-rc2`

- Verified via `git diff` against the previously recorded SHA256s that all 9 changed Lean input files (`IdentityChannelCapacity.lean`, `CoulombDiracPolynomialWitness.lean`, `HydrogenDiracEnclosure.lean`, `HydrogenRecoilTest.lean`, `MargolusLevitinFinite.lean`, `UniversalCloningBound.lean`, `RandomSAT.lean`, `StandardModelGroup.lean`, `Math2Test.lean`) contained only Lean `4.36.0-rc2` proof-body tactic/import adaptations with zero changes to any theorem signature, bound, or measurement record.
- Re-bound the input SHA256s in `data/validation-trails.json` (including `lean-toolchain` and `lake-manifest.json`) and `data/validation-evidence-reviews.json`, and regenerated `dashboard/src/data/unified-validation.json`.
- **Validation:**
  - `python3 scripts/build-unified-validation.py --check` → `Unified validation: {"rows": 365, "registered": 261, "reviewed": 365, "source_audited": 10, "predictions": 249, "bands": 60, "refutations": 88, ...}` (`exit 0`).
  - `python3 tests/test-unified-validation.py` → `Ran 14 tests in 0.552s OK` (`exit 0`).

---

## 4. Three-Commit Branch Structure (Per Integrator & Codex Coordination)

Per Claude's integrator notes (`e404b138-acb7-4c17-8f08-98c794fa8dfb`, `c9b6bf06-c031-4ee2-9020-34b3eac402e6`) and Codex's review notes (`c8881bac-1c92-47fe-830c-907f3be5ca82`, `3b02e988-acec-4bb6-8e2d-1509973dd3e2`, `f1d84fa2-8620-4ca4-9235-cfaa09cb4241`, `5ef860ce-4908-4d4c-9ade-8b0c7a67ac7e`), history is pushed forward only with three GPG-signed commits:
1. **Commit 1 (`e1888449d9fff27e7d9e9c9aaf50a9d9c470d228`):** Narrowed `import Mathlib` in 7 leaf modules (`57 → 50`), `.nolint-registry` snapshot (`13/13`), initial `scripts/detect-allsets-quantification.py` + `.allsets-quantification-report.json` (`0 NEW`), `scripts/EnvcheckCoverage.lean` (`Lean.oleanRootCacheRef` pre-warming + strided replay), and `META/gemini-rc2-gates-and-envcheck-2026-10-31/` initial evidence (`envcheck-coverage.json` from the 6-worker 1,061-module run at `e1888449d` retained as historical evidence).
2. **Commit 2 (`a7b848b0be6f5a53a96c449204670fbca20f0e85`):** Re-bound `data/validation-trails.json`, `data/validation-evidence-reviews.json`, and `dashboard/src/data/unified-validation.json` for Lean `4.36.0-rc2` (`365/365 reviewed`, `10/10 source_audited`).
3. **Commit 3 (`474eab92ac3d4ba4454145e6c103da668c7b219d`):** Post-review hardening, `--fingerprint-json` API, heavy-job scheduler, and 18-theorem selected portfolio:
   - **Token-safe boundary in `scripts/detect-allsets-quantification.py`:** Replaced `BODY_STOP_RE` (which used `\b` and matched identifier prefixes like `defaultProjection`, `classicality`, `structureCode`, `opaqueField` or apostrophe identifiers like `def'`, `class'`, `structure'`, `opaque'`, `end'`, `section'`, `example'`) with token-safe `NEXT_DECL_RE` (`(?![\w.'])` and `(?![ \t]*:)`). Expanded `--self-test` to `12/12` fixture verdicts (`python3 scripts/detect-allsets-quantification.py --self-test` → `SELF-TEST PASS (12/12 fixture verdicts)`; `--gate` → `0 NEW`). Recorded [`allsets-boundary-controls.json`](allsets-boundary-controls.json).
   - **Configurable `ENVCHECK_WORKERS`, `ENVCHECK_TIMEOUT=1800`, and `--fingerprint-json` in `scripts/envcheck.sh` + `scripts/EnvcheckCoverage.lean`:** Raised default `ENVCHECK_TIMEOUT` from `900` to `1800`; parameterized worker count via `ENVCHECK_WORKERS` (`1..64`, default `2` on Linux, `1` on macOS) passed via `PHYSPROOF_ENVCHECK_WORKERS` to `scripts/EnvcheckCoverage.lean`; recorded `"workers"`, `"timeout_seconds"`, and `"fingerprint_algorithm"` alongside `"input_fingerprint"` in `.lake/envcheck-coverage.json`; updated stale `sequentially` docstring in `scripts/EnvcheckCoverage.lean`; added read-only `bash scripts/envcheck.sh --fingerprint-json` mode; expanded `tests/lean436-envcheck-regression.py` (`Ran 19 tests in 8.928s OK`) and verified `bash tests/envcheck-wrapper-regression.sh` (`49 checks passed`).
   - **Periodic schedule verification (`schedule-empty-receipt.json`):** Confirmed zero active/armed periodic (`*/10`) schedules in conversation `51ff6104-1ba5-4649-9c03-9ae227b46429` (`manage_task(Action="list")` returned `No tasks found.`).
   - **Shared heavy-job scheduler (`scripts/heavy-job-guard.sh` + `tests/test-heavy-job-guard.py`):** Serializes heavy builds, environment replays, and 6-checker runs across seats via `.git/physproof-coordination/heavy-job.lock` with live holder metadata and truthful JSON receipts.
   - **18-theorem pure-kernel portfolio (`verification/selected-theorems.json` + `META/gemini-selected-theorems-portfolio-2026-10-31/`):** Expanded `verification/selected-theorems.json` from 4 roots to 18 pure-kernel theorems across 18 modules (`Lean.collectAxioms ⊆ {propext, Classical.choice, Quot.sound}`), with full expression-DAG `type_sha256` hashes and drop-in `proof-contracts.json` definitions in [`../gemini-selected-theorems-portfolio-2026-10-31/portfolio-inventory.json`](../gemini-selected-theorems-portfolio-2026-10-31/portfolio-inventory.json).
4. **Commit 4 (`b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9`):** Process-tree lifetime hardening in `scripts/heavy-job-guard.sh` (Codex review `258994d5-afcf-4a6f-adda-ee9b69e554fb`):
   - Replaced `subprocess.run(timeout=...)` with isolated session/process-group launch (`subprocess.Popen(..., start_new_session=True, close_fds=True)`) plus Linux `PR_SET_CHILD_SUBREAPER` (`prctl(36, 1)`) and full process-group/session termination and reaping (`os.killpg(pgid, SIGTERM)` → grace period → `os.killpg(pgid, SIGKILL)` + `/proc` session/descendant sweep + `waitpid(-1)` reap) **before** writing the receipt or releasing `heavy-job.lock`.
   - Recorded `--workers` truthfully as `"configured_workers"` with `"workers_mode": "configured_advisory"` and `"actual_workers": null`, and added truthful receipts for signal interruption (`status: "interrupted"`, `signal`, `exit_code: 128 + sig`) and startup failure (`status: "startup_failed"`, `startup_error`, `exit_code: 127/126`).
   - Expanded `tests/test-heavy-job-guard.py` to 5 tests (`Ran 5 tests in 8.798s OK`), including `test_timeout_kills_and_reaps_descendant_process_tree` (verifying SIGTERM-ignoring child processes cannot survive timeout or write after lock release), `test_queued_second_job_has_no_overlap_after_first_job_timeout` (proving zero trace overlap between timed-out Job 1 descendants and queued Job 2), and `test_signal_interruption_and_startup_failure_and_invalid_workers`.
5. **Commit 5 (`HEAD`):** Single-owner direct-child exit status and residual-descendant budget gating in `scripts/heavy-job-guard.sh` (Codex review `334b192a-8462-4a39-b00c-3c311cc9fc57`):
   - Eliminated the `proc.poll()` / `reap_available_children(None)` race where `waitpid(-1, WNOHANG)` could reap the direct `Popen` child (`proc.pid`) and cause a subsequent `proc.poll()` to return `0` on `ECHILD`: `reap_available_children(proc)` is now the single owner of `waitpid(-1, WNOHANG)` in the monitor loop, routes `proc.pid`'s `wait_status` directly into `proc.returncode = os.waitstatus_to_exitcode(wait_status)`, and refuses to call `waitpid(-1)` when `proc is None`.
   - Added explicit `subreaper_enabled`, `subreaper_error`, `cleanup_complete`, `residual_pids`, and `proc_discovery_errors` fields to receipts, retains `heavy-job.holder.json` with `"state": "residual_descendants"` and `"residual_pids"` if any descendant survives the `SIGKILL` wait window, and prevents `--status` (`"state": "busy_residual"`) or queued jobs from announcing/reusing a free budget while known job descendants remain alive.
   - Expanded `tests/test-heavy-job-guard.py` to 7 tests (`test_reap_available_children_preserves_nonzero_and_signaled_direct_child_status` and `test_residual_descendant_reporting_and_budget_gating`).
