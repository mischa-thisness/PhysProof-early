# Actual compact real E8 simplicity

The actual compact matrix Lie algebra `E8GeckCompactDual.Compact` is simple over the reals. Every Lie ideal is zero or the entire algebra, and the existing compact skew and Cartan generators have a nonzero bracket. This proof uses the actual complex Lie equivalence and does not transfer simplicity through the earlier real linear equivalence.

The first step extracts the real and imaginary coefficients of a complex adjoint-module endomorphism on `1 tensor x`. Each component is a real adjoint-module endomorphism of the actual split algebra, so the reviewed scalar-centroid theorem makes them real scalars. Tensor decomposition and complex linearity then make the original endomorphism a complex scalar. The existing nonzero root generator remains nonzero under faithful extension, so an idempotent such endomorphism has scalar zero or one.

For an actual compact Lie ideal, the proved compact Killing nondegeneracy gives a complementary Killing-orthogonal ideal. Projection onto the first ideal commutes with the adjoint action because both summands are ideals. Tensor induction proves the same identity after complexification. Conjugation by the proved complex Lie equivalence gives a split complex adjoint endomorphism. Its idempotence forces zero or identity; faithful extension reflects that dichotomy to the real projection and hence to the original ideal.

The controls prove that a genuine nonzero compact Cartan generator generates the entire Lie ideal, and that the actual compact skew/Cartan bracket is nonzero. The bottom and top ideal projections are explicitly zero and identity. The kernel of the first-factor map on two actual compact E8 factors is nonzero and proper, so their product is not simple.

## Scope and ownership

Task `e8-geck-compact-simplicity-2026-10-25`, assigned worker session1024, owns only the new `E8GeckCompactSimplicity.lean` and its matching META directory. Exact predecessor `127cf7fba409749a22d124da25164b7be83bf347` is the root integrator's signed joint assembly containing reviewed complexification `3caefc92708db213d058fc506cdae4c1851b5944` and scalar centroid `756e91bf9ba79d0e194de55dc6416702aead3590`. That private assembly is not a full-root-build certificate; this worker target checks its actual dependency union.

Root explicitly authorized one ordinary isolated worktree after the live seats, registry and worktree observations plus exact path/branch absence checks. No managed creation request was issued, and no partial or foreign checkout was removed. The atomic exact claim preceded source writes. The private `.lake` is a reflink copy of the submitted complexification cache with a distinct representative artifact inode. All 2,449 preexisting tracked Lean files, including historical META snapshots, and four baseline configuration files remain byte-identical, also checked against exact predecessor Git blobs.

## Validation

Final wrapper attempt08 passed 3,046 jobs in 15.95878145099 seconds:

```
LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckCompactSimplicity
Build completed successfully (3046 jobs).
```

The harness sets CPU affinity to20–21 before every unchanged wrapper invocation. The thread environment is recorded and is not a claim about internal thread allocation. All eight attempts retain exact source snapshots, complete raw logs and hashes, plus deterministic tracked log archives. Attempts01–03,05,07 preserve their actual intermediate elaboration failures; attempt04 is the centroid prefix pass,06 includes the actual simplicity endpoint,08 adds all final controls. Failed-attempt `sorryAx` diagnostics are retained and are not reported as successful closures. No heartbeat, recursion or memory allowance was increased. Nine declaration-local `backward.isDefEq.respectTransparency false` settings let the elaborator match canonical tensor instances; they add no axioms and do not bypass kernel checking.

All 28 public exports plus the two private coefficient-endomorphism helpers have active strict guards. Eight complete printed closures contain only `propext`, `Classical.choice` and `Quot.sound`. Final raw output has zero new warnings, zero errors and zero PANIC headers, with31 inherited style warnings from existing finite-root/simple-base certificates and no inherited admission warning in this target.

All eight scoped heuristic scans report zero findings. Their isolated source scope lacks global headline anchors and the durable registry; those limits are recorded in raw JSON. Two definitional interface equations are disclosed by the construction scan and are not represented as the substantive proof. The receipt pins all attempts, source, recursive PhysProof inputs, selected relevant Mathlib APIs, compiler artifacts, configuration, guard source, baseline, report, outcome and setup.

The historical base lacks the authored canonical session1024 capsule, so `session-record.py check --session1024` reports that exact limitation. This owned outcome records the worker result without modifying coordinator history. Root retains lifecycle, canonical integration and publication.

No compact Lie group, original E8 carrier replacement, GUT interface migration or original axiom removal is claimed. This is an incremental private targeted build with strict named declaration closures, not an independent clean full-environment replay or a canonical release.
