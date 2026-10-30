# Lean 4.36.0-rc1 migration checkpoint

This is an in-progress, isolated migration candidate. It is not a completed full-project build, a strict whole-project certificate, or a canonical release.

## Source and dependency scope

- Combined branch: `codex/handoff/upgrade/lean436-combined-2026-10-23`.
- Canonical source frontier retained: `d51a094084613af61f0ade24dea61fe793e8312c`.
- Parent before this source checkpoint: `3d2b506fc8e7c8040150e55483bb263f3e513832`.
- Lean: `leanprover/lean4:v4.36.0-rc1`.
- Mathlib: `625d8914199bc567cca9b91f90e8e5afafa5ae51` (`v4.36.0-rc1`).
- Public QuantumInfo compatibility fork: `abd2e3686654ea4790e44209f53e0404e7414c1e`.
- Every dependency checkout was checked against the manifest. Each build uses a private cache and the project wrapper with `LAKE_NO_EMIT=1`.

## Validation completed at this checkpoint

- `build37-fourteen-followers`: all fourteen selected analysis, geometry and free-field prerequisite targets passed; source and HEAD stayed fixed.
- `build39-recovered-validation`: Math2Test, MetrologyConfidenceBridge, CasimirEnergyBridge and CasimirPotentialBridge passed together; source and HEAD stayed fixed.
- Signed worker submissions retain their own targeted receipts: QuantumInfo, trust/replay tooling, computation, Fock space and continuations, geometry, quantum/Wilson followers, and Poincare Fourier action. Exact accepted commits and remote/signature evidence are in `accepted-worker-tips.json` and `merge-results*.json`.
- Tooling regressions passed: kernel wrapper 28, repository maintenance 17, bundled environment wrapper 15, native-trust scanner 7, and shell replay wrapper 39. See `tooling-regressions.json`. AXLE exact-version and failed-probe checks are recorded separately.
- Passing private-preview receipts for the root proof batches are copied here with source hashes. `retained-preview-receipts.json` binds full local logs and retained tails. These are cached, scoped builds, not exact-commit certificates.

## Preserved mathematical scope

No new admissions or axioms are introduced. Existing intentional admissions and physical axioms stay explicit. Lexical audits and independent source reviews complement, but do not replace, compilation and kernel checking.

The named-header exceptions are an added private pairwise-commutation helper, five formerly local Schur/Hadamard lemmas now supplied by pinned Mathlib, and two fundamental-group wrappers adapted to Mathlib's explicit `fromPath`/`toPath` representation. Public mathematical content is preserved. Proof-local compatibility options are separately counted; no global transparency relaxation is introduced. `preservation-working.json` is a dated intermediate snapshot, not the final audit.

The user explicitly authorized recovery of the unavailable Gemini metrology and Casimir reservations. `ownership-recovery-authorized.json` records the authorization and fresh absence checks; the recovery preserves all registry history and Git objects. A new exact-path claim covers the four necessary upgrade files.

## Outstanding work

- Continue through downstream errors from the broad build, then finish a full combined wrapper build.
- Complete the original expensive native ScanChecks execution; its source checkpoint is merged but its full run remains pending.
- Run fresh source-built, selected theorem exports through all six bundled checkers. The manifest is intentionally selective; custom axioms/native evaluation/admissions prevent a blanket strict whole-project claim.
- Finish the ordinary bundled replay, preserve the coverage receipt, and run integration/integrity/dashboard checks.
- Refresh the reviewed materials-paper dependency that currently blocks the normal glossary/dashboard hook. Preserve original paper reviews and authored claims.
- Submit an exact signed source/evidence result to the named canonical integrator. No main push or publication is performed by this worker.

Earlier diagnostic build06 is excluded from final verification: an accidental dependency-resolution command temporarily changed inherited dependency checkouts during that run. All original revisions were restored and recorded in the old investigation evidence; final verification must use the later frozen combined source and fresh selected-source receipts.
