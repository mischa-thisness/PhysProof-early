# Positive square root of the actual Wilson L² operator

Author: Codex Wilson L2 square-root worker. Investigation: `wilson-transfer-l2-square-root-2026-10-16`. No coordinator-assigned session number.

Source commit: `307aeb721b0297adec867eaac5dae03ca77e8ce1`. Source SHA-256: `a98ead7fa29c9ae0f391e505a81a838136e28fa63775ee5171bca0090ceba561`.

This module constructs `sqrtTransfer := CFC.sqrt transfer` on the complex Hilbert space `Lp ℂ 2 (halfMeasure N ν)`. The predecessor is the actual raw glued Wilson kernel on the four-dimensional side-four torus. Its nonnegative coupling hypothesis supplies operator positivity; Mathlib's Loewner order and continuous functional calculus supply the positive square root.

## Checked results

- `sqrtTransfer_isPositive` and `sqrtTransfer_isSelfAdjoint` hold on the entire L² space.
- `sqrtTransfer_mul_self` proves `A * A = T`, and `transfer_eq_adjoint_mul_sqrtTransfer` proves `T = A† * A`, where multiplication is bounded-operator composition.
- `norm_sqrtTransfer` gives the exact identity `‖A‖ = sqrt ‖T‖`; `norm_sqrtTransfer_le_one` proves contraction.
- `sqrtTransfer_unique` identifies every positive bounded operator whose square is `T` with this constructed square root. Positivity is an essential premise, not a spectral or mass-gap assumption.
- At zero coupling, the square root equals the mean projection and its normalized rank-one representation; its norm is exactly one.
- The negative control proves `(-T₀) * (-T₀) = T₀` and `¬(-T₀).IsPositive`. Thus an unrestricted uniqueness claim would be false even in this model. Three concrete SU(2), direction-zero examples cover positive unit coupling, sharp zero-coupling norm, and the failed positivity of the negative square root.

## Dependency and validation

The explicitly accepted dependency is pushed/submitted transfer tip `565bbe2c168bf7b79f5a7404e28a71965b5c5c44`, task `wilson-transfer-l2-2026-10-16`. The coordinator and this worker verified its source and receipt before this dependent worktree was created. Acceptance for dependent work does not mark the predecessor integrated. No inherited source was modified.

The targeted wrapper command in `validation.json` exits zero in `build-02.log`: **Build completed successfully (3515 jobs)**. It elaborates 14 theorems and one definition, 13 `assert_pure_kernel` guards, three `assert_no_sorry` guards, and three concrete examples. All seven printed headline closures use only `propext`, `Classical.choice`, and `Quot.sound`; `final-axioms.log` preserves their complete output.

Build 01 failed because the right-hand scalar norm in `norm_sqrtTransfer` did not determine the implicit gauge rank `N`. Adding the explicit rank to that expression resolved the only elaboration issue. Both exact attempted source snapshots and both complete logs are retained, with an append-only local attempt record. No statement was weakened and no admission or custom axiom was introduced.

The cache is a private writable CoW copy of the idle predecessor worktree cache, with no writable symlink. This is local incremental compilation and axiom-closure evidence, not an independent clean dependency kernel replay, full project build, or hosted CI result. Normal Git hooks and signing were used. The source commit hook warned of expected catalogue drift and explicitly left `.sorry-db` unchanged; regeneration belongs to the integrator.

Independent read-only review by the Codex `wilson_l2` subagent checked all 153 lines at `a98ead7fa29c9ae0f391e505a81a838136e28fa63775ee5171bca0090ceba561`, equality with the final attempt snapshot, unchanged predecessor source, and the successful build log. It found no mathematical or scope issue, including the Loewner-order bridge, actual operator composition, CFC premises, and the negative uniqueness control.

## Integration boundary

Only the new Lean module and this receipt directory are owned. No legacy `WilsonTransferSquareRoot.lean` change, root import, lifecycle action, canonical store regeneration, main push, or publication was performed. The named integrator must include the accepted predecessor, choose aggregate imports, and run full combined validation and required smoke checks before landing or publication.

The result concerns the raw `exp(-βS)` kernel under probability Haar. It does not give a partition-function-normalized contraction, physical time-evolution identification, strict positivity/coercivity, spectral or mass gap, or continuum limit.
