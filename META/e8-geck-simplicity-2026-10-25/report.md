# Simplicity of the actual split E8 algebra

The actual generated real Geck matrix Lie algebra is simple. The proof expands the root reflections on the full weight space and uses the earned root equivalence's root, coroot and transpose identities to prove that its weight map intertwines every reflection. An invariant subspace of the actual Cartan root system pulls back to an invariant subspace of the already proved irreducible E8 root pairing. The actual linear equivalence preserves nontriviality and transports equality with the whole space. This earns actual root irreducibility, after which Mathlib's Killing-algebra criterion applies over ℝ using the previously proved real Cartan triangularizability and nondegenerate Killing form.

The leaf proves that every actual Lie ideal is zero or the whole algebra and that every nonzero element generates the whole algebra as a Lie ideal. The actual generator h₀ supplies a concrete instance, and [e₀,f₀]=h₀≠0 witnesses noncommutativity. A separate negative control constructs the actual kernel of the first projection from Algebra×Algebra: (0,h₀) is a nonzero member, while (h₀,0) is excluded. This kernel is a proper nonzero Lie ideal, so the product is not simple. These are statements about the constructed matrix algebras, not empty interfaces.

## Frozen validation

- Exact predecessor: `1cb639452a89e0483a34f2bf4999816beaf521d2`, the signed and independently reviewed root-identification/dimension worker submission. Canonical integration remains separate.
- Source: 156 lines, SHA256 `f932aef1009348be4ef34ac0fa4cc87d795f88379ce29f4164a106dc2e56cee7`.
- Private `bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckSimplicity`, with `LAKE_NO_EMIT=1`, passed 3037 jobs. Final attempt03 took 11.060 seconds, with 9.2 seconds reported for the leaf.
- All ten public theorem closures pass strict `assert_pure_kernel`. Six complete printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`.
- Final raw SHA256: `3329f3f7fcbca6b499d271786eb56c45b59e6853197d6632a21a2ccbfaa5886e`. The log contains zero own warnings/errors/PANIC and 31 inherited style warnings from finite-root and finite-certificate leaves. No admission warning occurs in the final target log.
- Eight scoped advisory scans report zero findings. Missing headline/registry fields reflect the intentionally isolated scope; no whole-environment purity is inferred from those scans.
- All 2382 preexisting tracked Lean files, including historical META snapshots, and four build/configuration files remain byte-identical. The receipt pins 33 selected input sources, including the recursively found PhysProof import closure and selected Mathlib APIs, five config/guard hashes, eight compiler artifacts and ten clean manifest-pinned dependency repositories. It is not a hash of every Mathlib source in the import closure.
- All three attempts retain source snapshots and original raw logs plus tracked deterministic gzip copies. Attempt01 exposed local-notation field syntax and the direction of nontriviality transport. Attempt02 required explicit theorem arguments when invoking invariant-subspace membership and bottom membership. Attempt03 passes the full target; no statement was weakened.
- Every attempt inherited hard CPU affinity 20–21 before the unchanged wrapper and set `LEAN_NUM_THREADS=2`. The environment variable alone is not evidence of an OS thread cap.
- One managed-worktree request failed with a terminal `thread/read` timeout. One subsequent artifact inspection found no matching attachment; exact paths, branch and Git worktree inventory were absent. Root then authorized the ordinary isolated fallback. No partial checkout was deleted or reset. Exact claims preceded writes. The private cache was reflink-copied from the exact reviewed predecessor with distinct inodes checked.
- `session-record.py check --session 1023` passes on the predecessor's history. It is not this worker's lifecycle completion; the owned outcome attributes this task and root retains canonical lifecycle ownership.

## Scope and handoff

The conclusion is simplicity of the actual split real matrix Lie algebra. No compact-form or group simplicity is asserted. A real linear equivalence with a compact dual would transfer dimension but would not transport this Lie-algebra simplicity theorem; no such invalid transfer occurs here. The separate compact-dual lane is not an input. Original E8/GUT interfaces and axioms remain unchanged.

This is a private incremental targeted build with explicit named declaration-closure checks, not an independent clean kernel replay. Independent review, signed submission, canonical integration and publication remain separate. The report and validation freeze the source/build evidence before peer review; a peer receipt may be added verbatim without changing these historical records.
