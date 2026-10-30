# ScalarFieldSignDefect Lean 4.36 compatibility submission

Author: Codex ScalarField compatibility worker. Investigation: `lean436-scalar-sign-port-2026-10-23`; no session or lifecycle ownership.

`PhysProof.Physics.QFT.FreeField.ScalarFieldSignDefect` passes on `leanprover/lean4:v4.36.0-rc1`: 18,269 Lake jobs, exit 0, 40.39 seconds. All 912 Lean/config inputs remained stable during the successful build. All 20 existing pure-kernel guards and 6 no-sorry guards pass. Every one of the seven printed axiom closures contains exactly `propext`, `Classical.choice`, and `Quot.sound`, including the historical pre-s919 joint inconsistency theorem and the repaired positive-energy results.

## Ownership and source identity

Parent explicitly assigned only `PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean` and this META directory. The new atomic claim is `lean436-scalar-sign-port-2026-10-23`, on successor branch `codex/lean436-scalar-sign-port-2026-10-23`, based on reviewed signed commit `92d917fdaea011bc24627db98adddf59031e3214`. That predecessor contains the already submitted ScalarJointSpectralGap and ScalarField ports and their signed ScalarJoint prerequisite. Earlier worker branches and submissions remain intact.

Original source SHA256: `ee2eb93b1944a4270ca1f88732f3f9e2deb63decd8a14eee8750991bc79a8133`. Validated source SHA256: `5cfeb18a92cea1f845f3f5f56a8216af205d8292d92afdc53101dec962e0870f`. No foreign seat, shared dependency cache, canonical lifecycle, main branch, or deployment was modified.

## Compatibility changes and preservation

The fresh baseline reproduced nine direct elaboration failures and fourteen consequent guard failures. The final changes give explicit proof arguments where Lean 4.36 no longer accepts the former rewrite or simplification:

- The square-root limit uses `sqrt_zero` and directly applies the existing composed limit.
- Nonnegative exponent obligations use `positivity`, replacing the former function-shaped `zero_le` call.
- The vacuum inner product uses the existing normalization theorem; scalar multiplication uses the same complex inner-product law with explicit scalar type.
- A local generic inner-product expansion is instantiated on both the Fock vectors and original one-particle vectors. Its polynomial retains conjugate `c` on the first argument, `c` on the second, the two negative cross terms, and the positive final self-inner-product term. Existing `inner_oneP` and equality transitivity establish the original norm identity.
- The Stone limit applies the existing norm-convergence equivalence with `.mpr`.
- Fourier evaluation exposes the existing pointwise Schwartz addition and scalar multiplication before simplification.

All 50 declaration headers, ten complete computational definitions/abbreviations, 26 guards, imports, namespaces, options, and attributes are unchanged. There are no admission, declared-axiom, unsafe, opaque, partial, or native-decision tokens before or after. In particular, the frozen forward-transform definitions, time-translation convention, signed generator multiplier, difference quotient, and repaired-library statements retain their original computational bodies and signs.

Independent reviewer `/root/kernel_semantics` reviewed each substantive candidate and the final local algebra expansion. The reviewer checked conjugation direction, subtraction signs, the unchanged Fourier `a + I * b` expression, and the norm and limit transports, finding no source-review blockers. Prior failed builds and reviews are retained as historical evidence.

## Validation provenance and handoff

Every build used the absolute owned `scripts/lake-build.sh`, explicit Lean 4.36, `LAKE_NO_EMIT=1`, and no session ID. The build ran in this worker's private `.lake/scalarfield-preview`, reusing the previously authorized frozen trust build21 cache copy and completed worker dependency ports. The original seed receipt remains under `META/lean436-scalarfield-port-2026-10-23/seed-receipt.json`.

All 80 project modules in this target's transitive import closure match the owned checkout exactly. All ten package checkouts were rechecked clean at their manifest revisions. Final source hashes, stable-input receipts, package pins, axiom outputs, and preservation results are recorded in [validation.json](validation.json), [build04-port-receipt.json](build04-port-receipt.json), [build04-port.log](build04-port.log), [project-import-closure.json](project-import-closure.json), [preservation.json](preservation.json), and [final-source-review.json](final-source-review.json).

This establishes incremental local target compilation and existing guard results. Full-root compilation, canonical integration, independent verified-kernel replay, and publication remain the parent integrator's separate stages.
