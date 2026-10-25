# Actual E8 Killing geometry

The actual real Geck matrix Lie algebra now has a proved nondegenerate Killing form and is semisimple. The application discharges all three inputs to the generic positive-adjoint theorem: the actual positive Gram matrix, stability under its actual weighted adjoint, and the actual zero-center theorem. No replacement hypotheses were added.

For every nonzero element x, the new leaf proves K(dagger x,x)>0. Its proof restricts the weighted Hilbert–Schmidt inner product to the actual algebra, applies the trace sum-of-squares identity, and uses the proved zero center to eliminate the zero sum. This also establishes the positivity property for the existing negative-adjoint Lie involution. The ordinary Killing form is positive on nonzero symmetric elements and negative on nonzero skew elements. Actual Cartan generators h_i and skew generators e_i−f_i witness both signs, including the concrete base index 0. The untwisted indefiniteness and negative controls prevent confusing these two forms.

## Frozen validation

- Exact predecessor: `47ce56a73fa96e7789052107fcf9376dc8dd0855`, the root integrator's signed private source assembly of independently reviewed dependencies. Source assembly is not canonical integration or a full-build certificate.
- New source: 157 lines, SHA256 `883ae7a1c68a52ab89ff5d6b435fe71ec72525c91dcb58f1f800cfc2027144c1`.
- Private `bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckKillingForm`, with `LAKE_NO_EMIT=1`, passed all 3033 jobs. Attempt02 took 5.870 seconds (4.1 seconds reported for the leaf). Both dependency branches are covered by the wrapper's dependency union; the real-structure leaf was freshly built in attempt01.
- All 12 public theorem closures pass strict `assert_pure_kernel`. Six complete printed closures use only `propext`, `Classical.choice`, and `Quot.sound`.
- Zero new warnings, errors, or PANIC. The raw log retains 31 inherited style warnings from the finite-root and finite-certificate leaves. No admission warning occurs in this target log.
- Eight scoped advisory scans report zero findings. Their missing headline/registry fields reflect the intentionally isolated scan scope and are not whole-repository verification.
- All 2374 preexisting tracked Lean files and four build/configuration files remain byte-identical to the initial baseline. The receipt pins 24 selected inputs (the full recursively found PhysProof import closure and selected Mathlib APIs), five config/guard hashes, twelve compiler artifacts for the application and both direct dependencies, and ten clean dependency repository revisions. This is not a hash of every Mathlib source file in the closure.
- Both attempts retain exact source snapshots and original raw logs plus tracked deterministic gzip copies. Attempt01 failed only an explicit Lie-equivalence coercion in the involution corollary; no source statement was weakened. Attempt02 is the frozen pass.
- Both builds inherited hard CPU affinity 20–21 before the wrapper and `LEAN_NUM_THREADS=2`. The environment variable alone is not claimed to cap OS threads.
- The managed worktree completed registration (operation `9ace6091-caf3-4606-b5c9-180fe4740d52`, revision75). Exact claims preceded source writes. Its private cache was reflink-copied from the reviewed generic predecessor and checked for distinct inodes.
- `session-record.py check --session 1023` passes on the predecessor's authored history; this is not a worker lifecycle completion. This task's attributed outcome is separate, and the root retains canonical lifecycle ownership.

## Scope and handoff

The original E8/GUT interfaces and axioms are unchanged. No dimension of the entire Lie algebra, compact real form, or compact E8 group is asserted. This package is a private incremental target build with explicit declaration-closure checks; it is not an independent clean kernel replay. Independent review, signed submission, canonical integration, and publication are separate stages.

This report and validation receipt freeze the source/build evidence before peer review. A peer receipt may be added verbatim without changing these historical records.
