# Derivations of the actual compact E8 algebra

Every derivation of the actual compact E8 Lie algebra is uniquely an adjoint action. The adjoint map is a genuine Lie algebra equivalence from the named Killing-normed copy `Space` to its derivation algebra. Its real dimension is therefore 248. The continuous adjoint representation respects the Lie bracket; every derivation, viewed as a continuous operator, has operator adjoint equal to its negative. Actual automorphisms transport these operators by conjugation.

The proof transfers the already earned Killing nondegeneracy through the actual compact-algebra Lie equivalence. Nondegeneracy and finite dimension discharge the hypotheses of Mathlib's theorem that every derivation is inner. The proved zero center gives injectivity of the adjoint map. The resulting Lie equivalence, rather than a dimension assumption, transports the actual dimension 248. No arbitrary endomorphism is mistaken for a derivation.

Finite-dimensional continuity converts each derivation to a continuous linear operator. The continuous bilinear bracket from the predecessor is the actual adjoint representation. Killing invariance proves the skew inner-product identity, and the Hilbert adjoint characterization upgrades this to literal operator-adjoint equality. Both pointwise equivariance and the full continuous-operator conjugation formula follow from the existing genuine Lie equivalences of the actual automorphism group.

The controls use the actual compact skew and Cartan generators, transported through the named-copy identification. Their bracket is nonzero, so the corresponding inner derivation is nonzero and acts nontrivially. The identity linear endomorphism cannot be a derivation: its Leibniz rule would equate this bracket with twice itself, contradicting that nonzero control.

## Scope and ownership

Task `e8-geck-compact-derivation-2026-10-25`, assigned worker session 1024, owns only `PhysProof/Algebra/LieGroup/E8GeckCompactDerivation.lean` and its matching META directory. Exact predecessor `d50927bc27ff0c8873b8356b4f97c571dd3cf393` is the independently reviewed, signed and submitted automorphism worker head. Its submission is not a canonical full-build certificate; the new worker target compiles the actual derivation and automorphism dependency union.

Root explicitly authorized one ordinary isolated worktree after fresh seats, registry and path/branch/scope absence checks. The atomic exact claim preceded source/META writes. No managed request or foreign cleanup occurred. The private `.lake` is a reflink of the submitted automorphism cache, with a verified distinct representative inode. All 2,467 preexisting tracked Lean files, including historical attempt snapshots, and four baseline configurations remain byte-identical; the baseline is also checked against exact predecessor Git blobs.

## Validation

Final wrapper attempt 03 passed 3,058 jobs in 7.009818668011576 seconds:

```
LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckCompactDerivation
Build completed successfully (3058 jobs).
```

Every attempt inherited hard CPU affinity 20–21 and used the unchanged project wrapper, private cache and noemit environment. The thread environment is recorded without claiming an internal-thread cap. All three complete attempts retain source snapshots, raw logs, hashes and deterministic tracked gzip copies. Attempt 01 exposed a Lie-equivalence coercion mismatch and an unqualified map_lie name, with one unused binder warning; attempt 02 retained the remaining coercion mismatch; attempt 03 uses the proved inverse equivalence identity and passes the complete source. No run was interrupted, no budget was increased, and the final source contains no set_option command.

All 27 public exports and instances have active strict guards. Six complete printed closures contain only propext, Classical.choice and Quot.sound. The final raw log has zero own warnings/errors/PANIC and 31 inherited style warnings from existing finite-root/simple-base certificates, with no inherited admission warning in this target. Failed-attempt sorryAx output remains in the attempt history and is not counted as a successful closure.

All eight scoped heuristic scans report zero findings. Two definitional evaluation lemmas are correctly classified as unfolding lemmas; they do not substitute for the actual innerness, dimension or skew-adjoint proofs. The isolated scan root lacks global headline anchors and the durable registry; the raw JSON retains those limits. The receipt pins recursive PhysProof inputs, relevant Mathlib APIs, compiler artifacts, toolchain/configuration, strict guard source, all attempts, baseline and final authored documents. Ten dependency repositories are clean at the manifest revisions.

The exact historical base lacks the coordinator-authored session 1024 capsule; the read-only session-record check discloses that limitation and the owned outcome records the worker result. No coordinator history was modified.

This leaf does not construct an exponential, identify a manifold tangent algebra, establish connected group simplicity, replace the original E8 carrier or remove an original axiom. The evidence is a private incremental targeted build with named strict closure checks, not independent cache-free replay, canonical integration or publication.
