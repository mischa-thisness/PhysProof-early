# Actual E8 roots and dimension

The actual generated real Geck matrix Lie algebra has 240 nonzero roots and dimension 248. This leaf first proves that its Cartan adjoint operators are self-adjoint for the positive weighted trace inner product. The real spectral theorem then proves triangularizability over the actual scalar field ℝ. The construction does not assume algebraic closure of ℝ, the dimension of the algebra, or the root identification being proved.

The existing simple-root generators and their actual Cartan matrix identify the explicit E8 root system with the Killing root system of this Cartan subalgebra. This equivalence gives exactly 240 nonzero roots. Each actual nonzero root space has dimension one, while the zero-weight space is the actual eight-dimensional Cartan subalgebra. The proof explicitly indexes these spaces by `Option Cartan.root`, proves independence and spanning, and constructs an internal direct-sum linear equivalence with the actual algebra. The dimension computation is consequently 8 + 240 = 248. Concrete simple-root pairing controls give the expected values 2, −1, and 0; the nonzero-root condition excludes the Cartan summand from the count 240.

## Frozen validation

- Exact predecessor: `be4eede697d762d49201a177999e0d06ef5fa212`, the signed, independently reviewed E8 Killing-form worker submission. A worker dependency is not canonical integration or full-build certification.
- Source: 190 lines, SHA256 `c18f96010979f1a545925f7add40c18d6134b3f6561a82fde59c57d54a7e64f0`.
- Private `bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckRootIdentification`, with `LAKE_NO_EMIT=1`, passed 3034 jobs. Final attempt04 took 73.185 seconds, with 71 seconds reported for the leaf.
- All 17 public declaration closures pass strict `assert_pure_kernel`. Six complete printed closures use only `propext`, `Classical.choice`, and `Quot.sound`.
- The final raw log has SHA256 `1c3844fd2f152509976d9ea753cc7775b9ca6d22ade08dd7fb7579758ce8fcfe`. It contains zero new warnings, errors, or PANIC, and 31 inherited style warnings from finite-root and finite-certificate leaves. No admission warning occurs in this target log.
- Eight scoped advisory scans report zero findings. Missing headline/registry fields concern the intentionally isolated scan scope; this is not a whole-repository scan certification.
- All 2377 preexisting tracked Lean files and four build/configuration files remain byte-identical to the initial baseline. The receipt pins 26 selected inputs, comprising the recursively found PhysProof import closure and selected Mathlib API sources, five config/guard hashes, eight compiler artifacts, and ten clean dependency repository revisions. It does not hash every Mathlib file in the import closure.
- All four attempts retain exact source snapshots and original raw logs plus tracked deterministic gzip copies. Attempts01–03 failed during API elaboration: explicit finite-root membership, literal matrix indices, and direct-sum typeclass/dimension arguments. Attempt04 passes the full unchanged mathematical target.
- Every attempt inherited hard CPU affinity 20–21 before the unchanged wrapper, with `LEAN_NUM_THREADS=2`. The environment variable alone is not claimed to cap OS threads.
- The managed worktree completed registration: operation `285a168c-4d28-4536-b3c6-01dfa6ba40f9`, revision77. Exact claims preceded source writes. The private cache was reflink-copied from the reviewed Killing-form predecessor with distinct inodes checked.
- `session-record.py check --session 1023` passes on the predecessor's authored history. It is not this worker's lifecycle completion; the attributed task outcome is recorded separately and the root integrator retains canonical lifecycle ownership.

## Scope and handoff

The result concerns the actual generated real matrix Lie algebra and its actual Cartan/root spaces. No compact real form or compact group is constructed in this leaf. The separate compact-dual lane is not an input, and no Lie equivalence to that compact form is asserted. The original E8/GUT interfaces and axioms remain unchanged.

This package records a private incremental targeted build and explicit declaration-closure checks, not an independent clean kernel replay. Independent review, signed submission, canonical integration, and publication are separate stages. This report and validation receipt freeze the source/build evidence before independent review. A peer receipt may be added verbatim without changing these historical records.
