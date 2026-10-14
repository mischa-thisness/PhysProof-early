# HOM measurement bridge checkpoint

Task `validation-unification-proof-2026-10-13`; worker `codex-unification-proof` (Codex); branch `codex/validation-unification-proof`; base `6e6a59ec36c05874dc43829382b87d164657e56e`. No session was borrowed. The named integrator remains “Choose a work topic.” Source and evidence commits are pinned by the registry submission; the exact source commit is in `validation.json`.

## Completed proof

`PhysProof/Physics/Quantum/HOMMeasurementBridge.lean` converts arbitrary normalized finite amplitude vectors to `Ket` and `MState.pure`, constructs a normalized two-outcome `POVM`, and proves the same event Born probabilities. The HOM lossless unitary is a `CPTPMap`; `coincidence_after_channel` identifies its operational coincidence probability with the earlier amplitude calculation. `polarized_coincidence_after_channel` treats joint coordinates as internal-pair × spatial-pair and traces the internal factor with `traceLeft`. `operational_visibility` recovers the squared internal overlap, with an actual nonzero distinguishable baseline. Concrete outputs are 0 for balanced identical bosons, 1/2 for distinguishable photons, 3/8 for a complex partially distinguishable input, and 1 for transmitting and antisymmetric controls.

The frozen source SHA-256 is `efc14130d2638d163dfb384ef0ca18b58d104c4e66891b815beacaef225baece`. All 18 `assert_pure_kernel` guards passed when this final module compiled successfully in the last aggregate-target run. An independent read-only semantic review by `/root/validation_inventory` accepted this exact source, including the partial-trace ordering, channel action, nonzero visibility baseline and falsifying controls. That review did not run a separate build.

## Exact validation boundary

Final command: `PHYSPROOF_AGENT=codex-unification-proof PHYSPROOF_INVESTIGATION_ID=validation-unification-proof-2026-10-13 LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Validation.Unified`.

**The final HOM bridge built successfully; the requested aggregate target failed.** The aggregate omitted `ComplexOrder` scope in the superdense certificate, causing a missing complex partial-order instance and consequent rejected sorry-contaminated aggregate guards. The one-line repair is saved only in `unified-pending.patch`. No successful build of that repair or full repository build is claimed. At the integrator's scheduling request and the user's wrap-up instruction, no further build was run. Active `PhysProof/Validation/Unified.lean` is restored byte-for-byte to the base.

`build-binding.json`, the original `build-status-original.json`, `wrapper-output.log` and `unified-build-input.lean.txt` preserve the exact failed-run source identity. Its 745-input fingerprint was reproduced using the original build-time Unified text; it matches the original wrapper status. The log records `Built PhysProof.Physics.Quantum.HOMMeasurementBridge` and all final checks before the separate aggregate failure. Earlier iteration logs are retained as history; `build-bridge-4.log` passed an earlier, smaller bridge and does not certify the final source. Private writable `.lake` was a copy-on-write seed from a completed worker cache; this is not a clean dependency bootstrap.

## Continue from here

1. Keep this fixed submission queued; the integrator requested no milestone integration/publication or new session during this checkpoint. Preserve the worker worktree and claim until explicit handoff/integration.
2. In an authorized claimed checkout containing this bridge, check and apply `META/validation-unification-proof-2026-10-13/unified-pending.patch`. The source-reviewed candidate SHA-256 is `85c7f52c79ae275ba384a33bc65d06ce610af573beac20a85f77077af3ea20a9`; its extra `ComplexOrder` scope has not been compiled. It appends explicit teleportation, superdense, HOM interference and shared measurement certificates while retaining every previous namespace declaration byte-for-byte.
3. Once a build slot is granted, run `bash scripts/lake-build.sh PhysProof.Validation.Unified` with the explicit worker identity and `LAKE_NO_EMIT=1`; inspect all aggregate and bridge guards. The existing Unified root import will then make the new bridge reachable. The present bridge-only checkpoint is not yet imported by the root module.
4. Before landing, the named integrator must run the combined full build, regenerate the relevant canonical stores, and reconcile the separately submitted paper/modal milestone. Keep its pending labels accurate until verified integration. Submission, integration, deployment and public readback remain distinct.

## Scope

This proves agreement between two adopted finite Born representations. It does not derive the Born rule from nonquantum premises, authenticate experiment citations, predict the stored .83/.99 intervals, cover spectral/time-delay wavepackets or lossy apparatus, or establish a universal classical-field visibility ceiling. All existing validation declarations, measurements, intervals and experiment records remain untouched. Shared state/channel/measurement semantics connect this HOM model to the finite quantum-information framework; no unqualified physical unification is claimed. Physical convention: Brańczyk, *Hong–Ou–Mandel Interference*, https://arxiv.org/html/1711.00080, sections 2–3 (checked earlier in this investigation).
