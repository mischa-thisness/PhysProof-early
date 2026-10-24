# Lean 4.36 bounded-transform compatibility port

Task: `lean436-bounded-transform-2026-10-23`. Worker: Codex kernel verification worker.
Reviewed predecessor: `bb6186ae3609cb431421eda2c88d4089e3f0a467`.
Dependency: coordinator task `lean436-upgrade-2026-10-23` and the explicitly handed-off geometry/analysis predecessor chain. No session number was assigned; all builds used `LAKE_NO_EMIT=1`.

## Change and preservation

The source path is `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean` (the initial handoff named the wrong directory). The patch repairs nine Lean 4.36 elaboration failures: explicitly unfold the bounded-transform record in two eigenvector arguments, discharge six equivalent presentations of a measure-zero complement by `convert ... using 1 <;> rfl`, and apply the existing continuous-symbol isometry directly after the companion-defect rewrite.

All 71 declaration headers, variables, namespace boundaries, options and all 60 `assert_no_sorry` commands are unchanged. The source contains no `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `partial`, or `native_decide` code tokens before or after. This is a proof-body compatibility change; it neither changes the spectral measure construction nor weakens its statements.

## Validation

`build02.log` records a successful targeted wrapper build: **6,247 jobs**, exit 0. It compiled the edited target and checked its existing guards on `leanprover/lean4:v4.36.0-rc1`. The command, environment, exact source hashes and evidence hashes are in `validation.json` and `preview-source-manifest.json`.

The build used a private ignored preview with independently copied caches and source prerequisites. Fifteen coordinator source files were checked against the successful build17 source hashes before copying. DiagonalFunctionalCalculus and BorelGradeCalculus were copied from the explicitly frozen trust-worker handoff. SpectralTheorem was copied from public checkpoint `0e6ad0bba1970b4ae175fd08f68c0da1a4b097d2`; the borrowed content hash matches that commit. These validation-only dependencies are recorded in `validation-dependencies.json` and are not included as source changes in this submission. Checked-in pins remain coordinator-owned; the tested pins are preserved with this evidence.

`build01.log` is the failed initial attempt, which stopped in the stale private SpectralTheorem prerequisite before reaching the owned target. It is retained as history, not counted as passing validation. Build02 uses the actual preview working directory and an explicit `ELAN_TOOLCHAIN`; all 906 recorded project source/pin files remained unchanged through the successful build. `git diff --check` passed.

## Boundary and handoff

This is a local, cached, targeted Lean build. It is not a full project build, clean source rebuild, strict multi-kernel certificate, integration, or publication. The coordinator must compose this worker commit with the exact prerequisite port/pin commits and run final migration validation. No main checkout, lifecycle, dashboard, catalogue, or publishing changes were made.
