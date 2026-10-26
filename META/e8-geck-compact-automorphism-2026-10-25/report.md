# The actual compact E8 algebra automorphism group

This leaf constructs all automorphisms of the actual compact E8 Lie algebra, proves that they form a compact Hausdorff topological group with no small subgroups, and exhibits a nonidentity automorphism of order two. It also proves that every genuine Lie equivalence gives an element of this carrier and that both constructions are inverse.

The earned negative Killing form defines an inner product on a named copy `Space` of the actual compact algebra. The copy is genuinely Lie equivalent to `E8GeckCompactDual.Compact`, and finite-dimensional continuity supplies a continuous linear equivalence to its existing matrix-subspace topology. Its real dimension is the previously proved 248. No existing norm or topology is replaced.

The carrier is the subgroup of units in the continuous-endomorphism algebra that preserves the actual Lie bracket. Preservation is a closed condition because finite-dimensional bilinearity makes the bracket continuous. Genuine Lie equivalences preserve the Killing form, so every carrier element and its inverse preserve the earned norm. The product of their closed operator unit balls is compact; the standard closed embedding of units into the product of an algebra and its opposite therefore proves compactness of the full subgroup. The faithful continuous inclusion into the endomorphism Banach algebra transfers the previously proved no-small-subgroups theorem.

The involution changes the sign of the actual symmetric component of the compact block construction. Its linear definition uses the real equivalence to the split carrier, but its Lie law is proved independently from the actual block bracket formula. It fixes the compact skew generators and negates the compact Cartan generators. Their established nonvanishing proves that this automorphism is not the identity; composing it with itself is the identity. A concrete Cartan vector has positive norm in the named copy.

## Scope and ownership

Task `e8-geck-compact-automorphism-2026-10-25`, assigned worker session 1024, owns only the new `E8GeckCompactAutomorphism.lean` and its matching META directory. Exact predecessor `24fe279315228ff08fb0fc87f55042e3e9e22e67` is the independently reviewed, signed and submitted compact-simplicity worker head. Submission of that predecessor is not a canonical full-build certificate; this worker target compiles the actual imported E8 and generic Banach-algebra NSS dependency union.

Root explicitly authorized one ordinary isolated worktree after live seats, registry and worktree observations plus exact path/branch absence checks. No managed creation request was issued, and no foreign checkout was removed. The atomic exact claim preceded source writes. The private `.lake` is a reflink copy of the submitted compact-simplicity cache with a distinct representative artifact inode. All 2,458 preexisting tracked Lean files, including historical META snapshots, and four baseline configuration files remain byte-identical, also checked against exact predecessor Git blobs.

## Validation

Final wrapper attempt 08 passed 3,057 jobs in 12.936807701014914 seconds:

```
LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckCompactAutomorphism
Build completed successfully (3057 jobs).
```

The harness sets hard CPU affinity to 20–21 before every unchanged wrapper invocation. The thread environment is recorded and is not a guarantee about internal thread allocation. All eight attempts retain exact source snapshots, complete raw logs and hashes, plus deterministic tracked log archives. Attempts 01–03 preserve the actual finite-dimensional topology and explicit-instance elaboration failures; 04 passed the compactness/NSS prefix; 05 preserves an intermediate involution-proof syntax error; 06–07 preserve the actual final norm-control type-inference errors; 08 checks the complete final source. Failed-attempt `sorryAx` diagnostics remain in their raw history and are not counted as successful closures. No heartbeat, recursion or memory allowance was increased, and the final leaf contains no `set_option` command.

All 41 public exports, including the carrier and its instances, have active strict guards. Eight complete printed closures contain only `propext`, `Classical.choice` and `Quot.sound`. Final raw output has zero new warnings, zero errors and zero PANIC headers, with 31 inherited style warnings from existing finite-root/simple-base certificates and no inherited admission warning in this target.

All eight scoped heuristic scans report zero findings. Their isolated source scope lacks global headline anchors and the durable registry; those limits are recorded in the raw JSON. Two definitional interface equations are explicitly recognized by the construction scan; they are the carrier/equivalence correspondence and are not represented as the substantive compactness or NSS proofs. The receipt pins all attempts, source, recursive PhysProof inputs, selected relevant Mathlib APIs, compiler artifacts, configuration, guard source, baseline, report, outcome and setup.

The historical base lacks the authored canonical session 1024 capsule, so `session-record.py check --session 1024` reports that exact limitation. This owned outcome records the worker result without modifying coordinator history. Root retains lifecycle, canonical integration and publication.

Connectedness, an identity component, connected-normal subgroup simplicity, the derivation bridge and a manifold structure are not claimed here. No original E8 carrier, property axiom or GUT interface is replaced. This is an incremental private targeted build with strict named declaration closures, not an independent clean full-environment replay or a canonical release.
